-- Auta, broń, zadania i zdarzenia: pieniądze i odmowy.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "server/core", "server/data")

function CnR.inBase(p) return p.base == true end
function CnR.carSlots(p) return p.slots or 9 end
function CnR.sendCars() end
function CnR.rankOf(p) return p.rank or p.level end
local guns = {}
function CnR.addWeapon(_, key) guns[key] = true return true end
function CnR.bonus() return 1 end
local did = {}
function CnR.did(p, kind) did[p.id .. kind] = (did[p.id .. kind] or 0) + 1 end
function CnR.addMoney(p, delta, write)
  if p.money + delta < 0 or (write and not write()) then return false end
  p.money = p.money + delta
  return true
end
function CnR.addXp(p, n) p.xp = p.xp + n end
function CnR.inChase(p) return p.chase == true end
function CnR.addCrime(p, crime) p.stars = p.stars + crime.stars[1] end
function CnR.atPlace(p) return p.base == true end
function CnR.sendState() end

function CnR.atMarket() return false end
Mock.load("server/director", "server/work", "server/shop")
Config.event.kinds = { "bank", "convoy", "hot" } -- walizkę sprawdza test_case.lua

local function fire(id, name, ...)
  Mock.now = Mock.now + 600 -- cooldown strażnika zdarzeń
  Mock.fire(id, name, ...)
end
local function at(p, place) CnR.allowTeleport(p, place.x, place.y, place.z) end
local function spawned(id) local a = Mock.last(id, "cnr:car:spawn") return a and a[1] end

local civ = Mock.join(1, "civ", 0.0)
civ.base, civ.money = true, 1000

-- auta
civ.base = false
fire(1, "cnr:car:buy", "faggio", Config.carColours[2][1])
assert(civ.money == 1000 and #CnR.carsOf(civ) == 0, "kupno poza bazą")
civ.base = true
fire(1, "cnr:car:buy", "futo", Config.carColours[2][1])
assert(civ.money == 1000, "za niski poziom")
local addCar = CnR.addCar
function CnR.addCar() return false end
fire(1, "cnr:car:buy", "faggio", Config.carColours[2][1])
assert(civ.money == 1000, "zwrot, gdy baza nie zapisała auta")
CnR.addCar = addCar
fire(1, "cnr:car:buy", "faggio", Config.carColours[2][1])
assert(civ.money == 200 and #CnR.carsOf(civ) == 1)
civ.money = 5000
fire(1, "cnr:car:buy", "faggio", Config.carColours[2][1])
assert(civ.money == 5000 and #CnR.carsOf(civ) == 1, "drugi raz to samo auto")
civ.slots = 1
fire(1, "cnr:car:buy", "manana", Config.carColours[2][1])
assert(civ.money == 5000 and #CnR.carsOf(civ) == 1, "brak miejsca")
civ.slots = 9
fire(1, "cnr:car:buy", "manana", 9999)
assert(#CnR.carsOf(civ) == 1, "kolor spoza listy")
fire(1, "cnr:car:buy", "manana", Config.carColours[2][1])
fire(1, "cnr:car:sell", "manana"); fire(1, "cnr:car:sell", "manana")
assert(#CnR.carsOf(civ) == 1 and civ.money == 5000 - Config.cars.manana.price + Config.cars.manana.price * Config.carSell, "sprzedaż raz")

-- drobne zakupy
civ.money = Config.goods.snack.price
fire(1, "cnr:goods:buy", "nic"); fire(1, "cnr:goods:buy", "heavy")
assert(not Mock.last(1, "cnr:goods:give"))
fire(1, "cnr:goods:buy", "snack"); fire(1, "cnr:goods:buy", "snack")
assert(civ.money == 0 and Mock.last(1, "cnr:goods:give")[1] == "snack")
fire(1, "cnr:car:call", "blista")
assert(not spawned(1), "cudze auto")
fire(1, "cnr:car:call", "faggio")
Mock.waitCar(civ)
assert(spawned(1) == "FAGGIO" and Mock.last(1, "cnr:car:spawn")[2] == Config.carColours[2][1])
fire(1, "cnr:car:service", "best")
assert(spawned(1) == "FAGGIO", "cywil bez kursu nie ma auta służbowego")

local cop = Mock.join(2, "cop", 0.0)
cop.base, cop.level, cop.rank = true, 1, 12
fire(2, "cnr:car:service", "best")
Mock.waitCar(cop)
assert(spawned(2) == "POLPATRIOT", "najlepsze auto na poziom")
Mock.sent = {}
fire(2, "cnr:car:service", "best")
assert(not spawned(2) and cop.carCall, "ponowne przywołanie też wymaga czekania")
CnR.reset(cop)
cop.cooldowns = {}
Mock.now = Mock.now + Config.carCooldown
fire(2, "cnr:car:service", "NOOSE")
assert(not spawned(2), "za niski poziom służby")
fire(2, "cnr:car:service", "COMET")
assert(not spawned(2), "tylko auta z listy")
fire(2, "cnr:car:service", "POLICEB")
Mock.waitCar(cop)
assert(spawned(2) == "POLICEB", "wybór radiowozu")

-- broń
civ.base, civ.money = false, 1000
fire(1, "cnr:weapon:buy", "bat")
assert(civ.money == 1000, "poza bazą i sklepem")
civ.base, civ.stars = true, 1
fire(1, "cnr:weapon:buy", "bat")
assert(civ.money == 1000, "poszukiwany")
civ.stars = 0
fire(1, "cnr:weapon:buy", "pistol")
assert(civ.money == 1000, "poziom")
fire(1, "cnr:weapon:buy", "bat")
fire(1, "cnr:weapon:buy", "bat") -- kij nie ma amunicji
assert(guns.bat and not guns.pistol)
assert(civ.money == 900 and Mock.last(1, "cnr:weapon:give")[1] == Config.weapons.bat.id)

-- zadania
civ.money, civ.xp = 0, 0
civ.role = "med"
civ.stars = 1
fire(1, "cnr:job:start", "patient")
assert(not civ.job, "poszukiwany bez zadań")
civ.stars = 0
fire(1, "cnr:job:start", "patrol")
assert(not civ.job, "zła rola")
at(civ, Config.spawn)
fire(1, "cnr:job:start", "patient")
local job = assert(civ.job)
local d = math.sqrt((job.x - Config.spawn.x) ^ 2 + (job.y - Config.spawn.y) ^ 2 + (job.z - Config.spawn.z) ^ 2)
assert(d >= Config.job.minDistance and d <= Config.job.maxDistance)
assert(job.pay == math.floor(Config.job.base + Config.job.perKm * d / 1000))

fire(1, "cnr:job:reach")
assert(civ.money == 0, "daleko od celu")
job.startedAt = Mock.now
at(civ, job)
fire(1, "cnr:job:reach")
assert(civ.money == 0 and civ.job, "za szybko")
Mock.now = Mock.now + math.ceil(job.minTime)
at(civ, job)
fire(1, "cnr:job:reach")
fire(1, "cnr:job:reach")
assert(civ.money == job.pay and civ.xp == job.xp and not civ.job, "wypłata dokładnie raz")
assert(did["1patient"] == 1)

local function startJob()
  Mock.now = Mock.now + Config.job.cooldown
  at(civ, Config.spawn)
  fire(1, "cnr:job:start", "patient")
  return assert(civ.job)
end
startJob()
CnR.reset(civ)
assert(not civ.job and Mock.last(1, "cnr:job")[1] == "")
startJob()
fire(1, "cnr:job:quit")
assert(not civ.job)
local paid = civ.money
startJob()
Mock.run(Config.job.timeout + 1000)
assert(not civ.job and civ.money == paid, "limit czasu bez wypłaty")

civ.role = "civ"
-- każde auto ma grupę z salonu, własny model w swojej części i nazwę
do
  local function read(path)
    local file <close> = assert(io.open(ROOT .. path))
    return file:read("a")
  end
  local addon = {}
  local block = read("/resources/cnr/shared/config.lua"):match("%-%- auta z addonu cnr_auta(.-)%-%- motocykle")
  for key in block:gmatch("(%w+)%s*=%s*{") do
    assert(not addon[key] and Config.cars[key].model == key:upper(), key)
    addon[key] = true
  end
  for key in read("/tools/addon_auta.py"):match("CARS%s*=%s*%[(.-)%]"):gmatch('"(%w+)"') do
    assert(addon[key], key)
    addon[key] = nil
  end
  assert(not next(addon), next(addon))
  assert(Config.cars.schafter.model == "SCHAFTER3" and Config.cars.schafter1.model == "SCHAFTER")
  assert(Config.cars.drift_buffalo.episode == "TBoGT" and Config.cars.slamvan.episode == "TLAD")
  local count = 0
  for _, car in pairs(Config.cars) do
    if car.addon == "tlad_vehicles" then assert(car.episode == "TLAD") end
    if car.addon == "cnr_auta2" then count = count + 1; assert(car.level <= 30) end
  end
  assert(count == 7)
  local groups, models = {}, {}
  for _, group in ipairs(Config.carGroups) do groups[group] = true end
  for key, car in pairs(Config.cars) do
    assert(key:match("^[a-z0-9_]+$") and car.model:match("^[A-Z0-9_]+$"), key)
    assert(math.type(car.price) == "integer" and car.price > 0 and car.level >= 1 and car.level <= Config.maxLevel, key)
    local base = Config.cars[key:match("^drift_(.+)$")]
    local model = (base and base.model == car.model and car.group == "drift" and "drift:" or "") .. car.model -- driftowóz może mieć model zwykłego auta
    assert(groups[car.group] and not models[model] and #key <= 16, key)
    models[model] = true
  end
end

-- eksport: jedno auto naraz, daleko od doków, gotówka do ręki raz i przerwa po dostawie
for _, model in ipairs(Config.export.models) do
  for _, car in pairs(Config.cars) do assert(car.model ~= model, "własne auto na eksport: " .. model) end
end
Mock.run(Config.export.broadcast)
local docks, wantedCar = Config.export.docks, Mock.last(1, "cnr:export")[1]
assert(not Mock.last(2, "cnr:export"), "tylko cywile")
civ.money, civ.loot, civ.stars = 0, 0, 0
at(civ, docks)
fire(1, "cnr:export:start")
assert(not civ.job, "za blisko")
at(civ, Config.spawn)
fire(2, "cnr:export:start")
fire(1, "cnr:export:start")
assert(civ.job.kind == "export" and civ.stars == 1 and not cop.job)
Mock.now = Mock.now + 5000
at(civ, docks)
fire(1, "cnr:job:reach")
assert(civ.job, "za szybko")
Mock.now = Mock.now + math.ceil(civ.job.minTime)
at(civ, docks)
fire(1, "cnr:job:reach"); fire(1, "cnr:job:reach")
assert(civ.loot == Config.export.reward and civ.money == 0 and not civ.job)
assert(Mock.last(1, "cnr:export")[1] ~= wantedCar, "po dostawie nowe auto")
at(civ, Config.spawn)
fire(1, "cnr:export:start")
assert(not civ.job, "przerwa po dostawie")
civ.loot, civ.stars = 0, 0

local models = Config.export.models
Config.export.models = { CnR.exportCar() }
local previous = Mock.last(1, "cnr:export")
Mock.now = Mock.now + Config.export.rotate
Mock.run(Config.export.broadcast)
local renewed = Mock.last(1, "cnr:export")
assert(renewed ~= previous and renewed[1] == Config.export.models[1], "jedyny model pozostaje dostępny po rotacji")
Config.export.models = models

-- zdarzenia: czekamy na wybrany rodzaj
local function waitFor(kind)
  for _ = 1, 100 do
    Mock.sent = {}
    local start = Mock.now
    repeat
      for _, p in pairs(CnR.players) do p.movedAt = Mock.now end -- reżyser pomija stojących
      Mock.run(1000)
    until Mock.last(1, "cnr:event") or Mock.now - start > Config.director.pause + 1000
    local e = assert(Mock.last(1, "cnr:event"), "brak zdarzenia")
    if e[1] == kind and e[5] == Config.event.duration then return e end
    Mock.run(Config.event.duration + 1000)
  end
  error("nie wylosowano " .. kind)
end

waitFor("bank")
assert(CnR.bankOpen)
local late = Mock.join(3, "med", 0.0)
Mock.run(6000)
assert(Mock.last(3, "cnr:event")[1] == "bank", "spóźniony też słyszy")
Mock.run(Config.event.duration)
assert(not CnR.bankOpen and Mock.last(1, "cnr:event")[5] == 0)

local e = waitFor("convoy")
local cache = { x = e[2], y = e[3], z = e[4] }
local function stand(ms, ...)
  for _ = 1, ms // 1000 do
    for _, p in ipairs({ ... }) do at(p, cache) end
    Mock.run(1000)
  end
end
civ.money, civ.loot, civ.stars = 0, 0, 0
cop.money = 0
stand(Config.event.holdTime + 2000, late)
assert(Mock.last(1, "cnr:event")[5] > 0, "medyk nie przejmuje")
stand(Config.event.holdTime - 2000, civ)
at(civ, Config.spawn)
Mock.run(1000)
stand(Config.event.holdTime - 2000, civ)
assert(civ.loot == 0, "wyjście z kręgu zeruje czas")
stand(4000, civ, cop)
assert(civ.loot >= Config.event.convoyMin and civ.loot <= Config.event.convoyMax)
assert(civ.stars == Config.crimes.convoy.stars[1] and civ.money == 0)
local loot = civ.loot
stand(Config.event.holdTime + 2000, civ, cop)
assert(civ.loot == loot and cop.money == 0, "jeden zwycięzca")

e = waitFor("convoy")
cache = { x = e[2], y = e[3], z = e[4] }
stand(Config.event.holdTime + 2000, cop)
assert(cop.money == Config.event.secureReward)

-- klient: komendy, znaczniki i stawianie auta na udawanym API (typy argumentów natyw)
if DEFS then
  dofile(ROOT .. "/tests/mock_client.lua")
  Client.reset()
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "client/main", "client/ui", "client/data", "client/work")
  local given
  function CnR.giveWeapon(id) given = id end
  function CnR.npcAt() end
  local function hear(name, ...) for _, sub in ipairs(Mock.subs[name]) do sub.fn(...) end end
  local function command(text) hear("chatCommand", text) end

  Mock.builtin("scriptInit")
  CnR.spawned, CnR.state.role = true, "civ"
  for _, text in ipairs({ "/cars", "/weapons", "/buy FAGGIO", "/sell nic", "/get snack", "/shop", "/car nic", "/weapon bat", "/service", "/job", "/quit" }) do
    command(text)
  end
  assert(Client.count(Client.sent, "cnr:car:buy") == 1 and Client.count(Client.sent, "cnr:car:call") == 0)
  assert(Client.count(Client.sent, "cnr:trucker") == 1)

  hear("cnr:weapon:give", 7, 120)
  assert(given == 7)
  hear("cnr:car:spawn", "FAGGIO", Config.carColours[2][1])
  Mock.run(500)
  hear("cnr:car:spawn", "FAGGIO", -1)
  Mock.run(500)
  assert(Client.count(Client.calls, "Game.CreateCar") == 2 and Client.count(Client.calls, "Game.DeleteCar") == 1)
  assert(Client.count(Client.calls, "Game.ChangeCarColour") == 1, "-1 = kolor fabryczny")
  for key in pairs(Config.goods) do hear("cnr:goods:give", key) end

  -- eksport: jedno zgłoszenie na wejście do auta, cel zaliczony tylko w tym aucie
  local inside = false
  Client.natives.IsCharInModel = function() return inside end
  local function offers() return (Client.count(Client.sent, "cnr:export:start")) end
  hear("cnr:export", "ORACLE"); hear("cnr:export", "ORACLE")
  Mock.run(2000)
  assert(offers() == 0)
  inside = true
  Mock.run(3000)
  assert(offers() == 1)
  command("/export")
  Mock.run(1000)
  assert(offers() == 2, "/export zgłasza ponownie")
  hear("cnr:job", "export", 0, 0, 0)
  inside = false
  Mock.run(3000)
  assert(Client.count(Client.sent, "cnr:job:reach") == 0, "bez auta")
  inside = true
  Mock.run(1000)
  assert(Client.count(Client.sent, "cnr:job:reach") == 1)
  hear("cnr:job", "", 0, 0, 0)
  inside, Client.sent, Client.calls = false, {}, {}

  hear("cnr:job", "patient", 0, 0, 0) -- gracz stoi w celu (atrapa daje 0,0,0)
  hear("cnr:event", "convoy", 1, 1, 1, 300000)
  Mock.run(1000)
  assert(Client.count(Client.calls, "Game.DrawCheckpoint") == 0, "od środka koło zalewałoby ekran")
  hear("cnr:event", "convoy", 40, 1, 1, 295000)
  Mock.run(4000)
  local reports = Client.count(Client.sent, "cnr:job:reach")
  assert(reports >= 2 and reports <= 3, "cel zgłaszany najwyżej co 2 s")
  assert(Client.count(Client.calls, "Game.DrawCheckpoint") > 0 and Client.count(Client.calls, "Game.AddBlipForCoord") == 2)
  hear("cnr:job", "", 0, 0, 0)
  hear("cnr:event", "convoy", 40, 1, 1, 0)
  assert(Client.count(Client.calls, "Game.RemoveBlip") == 2)
  command("/hot")
  command("/blackmarket")
  assert(Client.count(Client.sent, "cnr:hot") == 1 and Client.count(Client.sent, "cnr:blackmarket") == 1)
  hear("cnr:event", "hot", 1, 2, 3, 60000)
  hear("cnr:event", "hot", 1, 2, 3, 55000)
  assert(Client.count(Client.calls, "Game.AddBlipForRadius") == 1)
  hear("cnr:event", "hot", 1, 2, 3, 0)
  assert(Client.count(Client.calls, "Game.RemoveBlip") == 3)
end
