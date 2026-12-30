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

local nextHandle = 100
-- state: nil, "puste", "cialo", "wrak", "kradziez", "gracz", "kolega". Zwraca numer starego auta.
local function spawn(state, ...)
  local h = nextHandle
  nextHandle = nextHandle + 1
  CnR.dispatchCar(nil)
  Client.sent, Client.log, Client.calls = {}, {}, {}
  n.IsCharInCar = function(char, car) return state == "gracz" and car == h end
  n.IsCarDead = function() return state == "wrak" end
  n.GetDriverOfCar = function()
    if state == "gracz" then return 1 end
    if state == "kradziez" or state == "kolega" then return 7 end
    return 0
  end
  n.DoesCharExist = function(ped) return ped > 0 end
  n.IsThisPedAPlayer = function() return state == "kolega" end
  n.GetNumberOfPassengers = function() return state == "cialo" and 1 or 0 end
  if state then CnR.dispatchCar(h, "blista") end
  hear(...)
  Mock.run(2500)
  return h
end

-- śmierć poza autem: stare auto puste, wezwanie podstawia nowe
spawn("puste", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 1 and Client.count(Client.sent, "cnr:car:failed") == 0, "puste auto: postawione")
assert(Client.log[#Client.log]:find("car:spawn model=BLISTA ok ") and Client.log[#Client.log]:find("exists=yes"), "puste auto: log")

-- inny gracz prowadzi stare auto: nie wolno go skasować
spawn("kolega", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 0 and count("DeleteCar") == 0, "kolega za kierownicą: odmowa")

-- ktoś na miejscu pasażera: gra nie mówi, czy to gracz, więc odmowa
spawn("cialo", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 0 and count("DeleteCar") == 0, "pasażer: odmowa")

-- wrak z ciałem: nie blokuje nowego auta
spawn("wrak", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 1, "wrak z ciałem: postawione")

-- auto zabrane przez przechodnia: żywy kierowca-ped nie blokuje
spawn("kradziez", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 1 and Client.count(Client.sent, "cnr:car:failed") == 0, "kradzież: postawione")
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
spawn(nil, "BLISTA", -2, "", -1, -1, -1, -1, -1, 44)
assert(count("CreateCar") == 1 and Client.log[#Client.log]:find("car:spawn model=BLISTA ok "), "admin: postawione")
