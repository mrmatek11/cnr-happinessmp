-- Stan klienta po zdarzeniach z autem: śmierć poza autem i w aucie, wrak z ciałem, kradzież przez przechodnia,
-- a potem zwykłe wezwanie i auto z panelu admina. Zajęte blokuje gracz w starym aucie (kierowca albo pasażer).
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "client/main", "client/ui", "client/work")
local n, me = Client.natives, Config.base
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.IsCarModel = function() return true end
n.IsAreaOccupied = function() return false end
local function count(name) return Client.count(Client.calls, "Game." .. name) end
local function hear(...) Mock.fire(0, "cnr:car:spawn", ...) end
Mock.builtin("scriptInit")
CnR.spawned = true

local current, cars = 100, { [100] = true }
CnR.dispatchCar(current, "blista")
n.CreateCar = function()
  current = current + 1
  cars[current] = true
  return current
end
n.DoesVehicleExist = function(h) return cars[h] == true end
n.DeleteCar = function(h) cars[h] = nil end

local function spawn(state, ...)
  local h = current
  Client.sent, Client.log, Client.calls = {}, {}, {}
  n.IsCharInCar = function(char, car) return state == "gracz" and car == h end
  n.IsCarDead = function() return state == "wrak" end
  n.GetDriverOfCar = function()
    if state == "brak" then return nil end
    if state == "minus" then return -1 end
    if state == "martwy" then return 8 end
    if state == "gracz" then return 1 end
    if state == "kradziez" or state == "kolega" then return 7 end
    return 0
  end
  n.DoesCharExist = function(ped) return ped > 0 end
  n.IsCharDead = function(ped) return ped == 8 end
  n.IsThisPedAPlayer = function() return state == "kolega" or state == "martwy" end
  n.GetNumberOfPassengers = function() return (state == "cialo" or state == "wrak") and 1 or 0 end
  hear(...)
  Mock.run(2500)
  assert(next(cars) == current and not next(cars, current), "zostało tylko bieżące auto")
  return h
end

-- śmierć poza autem: stare auto puste, wezwanie podstawia nowe
spawn("puste", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 1 and Client.count(Client.sent, "cnr:car:failed") == 0, "puste auto: postawione")
assert(Client.log[#Client.log]:find("car:spawn model=BLISTA ok ") and Client.log[#Client.log]:find("exists=yes"), "puste auto: log")

local ready, sent = Client.count(Client.sent, "cnr:car:ready")
assert(ready == 1 and sent.args[1] == 44, "postawione auto potwierdza numer")
for _, state in ipairs({ "brak", "minus", "martwy" }) do
  local old = spawn(state, "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
  assert(not cars[old] and count("CreateCar") == 1, state)
end

-- inny gracz prowadzi stare auto: nie wolno go skasować
spawn("kolega", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(Client.count(Client.sent, "cnr:car:ready") == 0, "odmowa niczego nie potwierdza")
assert(count("CreateCar") == 0 and count("DeleteCar") == 0, "kolega za kierownicą: odmowa")

-- ktoś na miejscu pasażera: gra nie mówi, czy to gracz, więc odmowa
spawn("cialo", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 0 and count("DeleteCar") == 0, "pasażer: odmowa")

-- wrak z ciałem: nie blokuje nowego auta
spawn("wrak", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 1, "wrak z ciałem: postawione")

-- auto zabrane przez przechodnia: żywy kierowca-ped nie blokuje
local stolen = spawn("kradziez", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 1 and Client.count(Client.sent, "cnr:car:failed") == 0 and not cars[stolen], "kradzież: postawione")
assert(Client.log[#Client.log]:find("car:spawn model=BLISTA ok "), "kradzież: log")

-- gracz siedzi w starym aucie: nadal odmowa z powodem
spawn("gracz", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
local failed, last = Client.count(Client.sent, "cnr:car:failed")
assert(failed == 1 and last.args[1] == 44 and last.args[2] == "garage_busy" and count("CreateCar") == 0, "gracz w aucie: odmowa")
assert(Client.log[#Client.log]:find("car:spawn model=BLISTA refuse=garage_busy"), "gracz w aucie: log odmowy")

-- zwykłe wezwanie po zdarzeniach
spawn(nil, "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 1 and Client.log[#Client.log]:find("exists=yes"), "wezwanie po: postawione")

-- auto z panelu admina: pusty klucz, kolor -2 (miejsce testowe)
spawn(nil, "BLISTA", -2, "")
assert(count("CreateCar") == 1 and Client.log[#Client.log]:find("car:spawn model=BLISTA ok "), "admin: postawione")
do -- przeszkoda przed graczem: następne miejsce zamiast odmowy
  local free, tries = n.IsAreaOccupied, 0
  n.IsAreaOccupied = function() tries = tries + 1 return tries <= 3 end
  spawn(nil, "BLISTA", -2, "")
  assert(tries == 4 and count("CreateCar") == 1 and Client.log[#Client.log]:find("car:spawn model=BLISTA ok "), "admin: wolne miejsce obok")
  n.IsAreaOccupied = free
end

-- naprawa podaje numer tylko własnej ciężarówki, z garażu i z kursu; każde inne auto to 0
local function repaired(used)
  Client.sent = {}
  n.IsCharInAnyCar = function() return true end
  n.GetCarCharIsUsing = function() return used end
  Mock.fire(0, "cnr:goods:give", "repair")
  local times, event = Client.count(Client.sent, "cnr:car:repaired")
  assert(times == 1)
  return event.args[1]
end
spawn(nil, "BURRITO", 27, "burrito", -1, -1, -1, -1, 500, 45)
local made = select(2, Client.count(Client.calls, "Game.SetCarOnGroundProperly")).args[1]
assert(repaired(made) == 45, "ciężarówka z garażu")
cars[made + 1] = true
assert(repaired(made + 1) == 0, "obce auto")
cars, current = { [900] = true }, 900
CnR.dispatchCar(900, "burrito", 7)
assert(repaired(900) == 7, "ciężarówka z kursu")
spawn(nil, "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 46)
made = select(2, Client.count(Client.calls, "Game.SetCarOnGroundProperly")).args[1]
assert(repaired(made) == 46, "osobówka ma numer wydania")

-- Zapisany stan wraca na aucie, silnik idzie za ogólnym stanem, a stan tylko spada.
n.GetCarHealth = function() return 900 end
n.GetEngineHealth = function() return 740.0 end
spawn(nil, "BLISTA", 27, "blista", -1, -1, -1, -1, 600, 47)
local saved = current -- spawn oddaje poprzednie auto
local body = select(2, Client.count(Client.calls, "Game.SetCarHealth"))
local engine = select(2, Client.count(Client.calls, "Game.SetEngineHealth"))
assert(body and body.args[1] == saved and body.args[2] == 600, "zapisany stan na karoserii")
assert(engine and engine.args[1] == saved and engine.args[2] == 600.0, "zapisany stan silnika")
assert(CnR.truckIssue(saved) == 47, "zwykłe auto ma numer wydania")
Client.sent = {}
n.GetEngineHealth = function() return 400.0 end
Mock.run(Config.pos.interval + 100)
local reports, report = Client.count(Client.sent, "cnr:car:health")
assert(reports == 1 and report.args[1] == 47 and report.args[2] == 400, "silnik zgłaszany jako stan")
Client.sent = {}
n.GetCarHealth = function() return 900 end
n.GetEngineHealth = function() return 900.0 end
Mock.run(Config.pos.interval + 100)
assert(Client.count(Client.sent, "cnr:car:health") == 0, "klient nie zgłasza wzrostu")

-- Stary wrak w świecie znika przy nowym aucie; drugiego sprawnego auta nie ma.
local old = saved
spawn("wrak", "BLISTA", 27, "blista", -1, -1, -1, -1, Config.carHealth.full, 48)
local full = current
assert(full ~= old and not cars[old], "stary wrak nie zostaje")
local set = select(2, Client.count(Client.calls, "Game.SetCarHealth"))
assert(set and set.args[2] == Config.carHealth.full, "po ubezpieczeniu pełny stan")
