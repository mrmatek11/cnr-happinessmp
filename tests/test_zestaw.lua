-- Zestaw naprawczy: zakup w warsztacie, limit, użycie przy własnym aucie, przerwanie, wrak, >=60%, szybkie klikanie.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_work",
  "shared/text_ui", "shared/text_police", "server/core", "server/data", "server/shop")

local p = Mock.join(1, "civ", 0.0)
p.account = Database.Insert([[INSERT INTO accounts
  (name, rockstar_id, salt, hash, money, created_at, seen_at)
  VALUES ('Test', '1', '', '', 5000, 0, 0)]], {})
p.money, p.loot, p.xp, p.level = 5000, 0, 0, 1
CnR.allowTeleport(p, Config.base.x, Config.base.y, Config.base.z)
p.pos.at = Mock.now
assert(CnR.addCar(p, "blista", 27))

local function fire(name, ...)
  Mock.now = Mock.now + Config.defaultCooldown + 1
  p.pos.at = Mock.now
  Mock.fire(1, name, ...)
end
local function lastSaid(key, ...)
  return #Mock.chat > 0 and Mock.chat[#Mock.chat].text == CnR.t("pl", key, ...)
end
local function kits() return select(2, CnR.kitsOf(p)) end
local function countEvents(name)
  local n = 0
  for _, e in ipairs(Mock.sent) do if e.id == 1 and e.name == name then n = n + 1 end end
  return n
end
local function wait(ms)
  local stop = Mock.now + ms
  while Mock.now < stop do
    p.pos.at = Mock.now
    Mock.run(50)
  end
end

-- Zakup w warsztacie i limit ekwipunku.
fire("cnr:goods:buy", "repairkit")
assert(p.money == 5000 - Config.goods.repairkit.price and kits() == 1 and lastSaid("kit_bought", CnR.t("pl", "item_repairkit"), Config.goods.repairkit.price))
fire("cnr:goods:buy", "repairkit")
assert(p.money == 5000 - 2 * Config.goods.repairkit.price and kits() == Config.kitLimit)
fire("cnr:goods:buy", "repairkit")
assert(lastSaid("kit_full", Config.kitLimit) and kits() == Config.kitLimit and p.money == 5000 - 2 * Config.goods.repairkit.price)

-- Przywołane własne auto z numerem wydania.
p.cooldowns.car, p.cooldowns.carWreck = nil, nil
Mock.now = Mock.now + 1000
CnR.allowTeleport(p, Config.base.x, Config.base.y, Config.base.z)
p.pos.at = Mock.now
Mock.sent = {}
Mock.fire(1, "cnr:car:call", "blista")
Mock.waitCar(p)
local spawn = assert(Mock.last(1, "cnr:car:spawn"))
local issue = spawn[9]
assert(p.garageTruck and p.garageTruck.issue == issue)

local function use(carIssue, dx)
  Mock.now = Mock.now + Config.defaultCooldown + 1
  p.pos.at = Mock.now
  Mock.fire(1, "cnr:kit:use", carIssue or issue, p.pos.x + (dx or 0), p.pos.y, p.pos.z)
end
local function damage(value) fire("cnr:car:health", issue, value) end
local cfg = Config.carHealth

-- Pełne auto i stan >= 60%: odmowa bez startu i bez zużycia.
Mock.sent = {}
use()
assert(lastSaid("kit_good", 60) and countEvents("cnr:kit:start") == 0 and kits() == Config.kitLimit)
damage(900)
Mock.sent = {}
use()
assert(lastSaid("kit_good", 60) and countEvents("cnr:kit:start") == 0)
damage(200)
assert(CnR.ownedCar(p, "blista").health == 200)

-- Przerwanie przez odwołanie klienta nie zużywa sztuki.
Mock.sent = {}
use()
assert(p.kit and countEvents("cnr:kit:start") == 1)
Mock.fire(1, "cnr:kit:cancel", issue)
assert(not p.kit and countEvents("cnr:kit:cancel") == 1 and kits() == Config.kitLimit and CnR.ownedCar(p, "blista").health == 200)

-- Odejście dalej niż kitDistance przerywa i zostawia sztukę.
Mock.sent = {}
use()
assert(p.kit)
local at = p.pos.at
Mock.now = at + 1000
p.pos.at = at
Mock.fire(1, "cnr:pos", Config.base.x + cfg.kitDistance + 1, Config.base.y, Config.base.z, true)
wait(Config.tick + 50)
assert(not p.kit and countEvents("cnr:kit:cancel") == 1 and kits() == Config.kitLimit and CnR.ownedCar(p, "blista").health == 200)
CnR.allowTeleport(p, Config.base.x, Config.base.y, Config.base.z)
p.pos.at = Mock.now

-- Wejście do auta przerywa.
Mock.sent = {}
use()
assert(p.kit)
p.onFoot = false
wait(Config.tick + 50)
assert(not p.kit and countEvents("cnr:kit:cancel") == 1 and kits() == Config.kitLimit and CnR.ownedCar(p, "blista").health == 200)
p.onFoot = true

-- Śmierć przerywa.
Mock.sent = {}
use()
assert(p.kit)
p.dead = true
wait(Config.tick + 50)
assert(not p.kit and countEvents("cnr:kit:cancel") == 1 and kits() == Config.kitLimit and CnR.ownedCar(p, "blista").health == 200)
p.dead = false

-- Koniec naprawy: stan 600, sztuka znika w tej samej transakcji.
Mock.sent = {}
use()
assert(p.kit)
wait(cfg.kitTime + 2 * Config.tick)
assert(not p.kit and CnR.ownedCar(p, "blista").health == cfg.kitHealth and p.garageTruck.health == cfg.kitHealth)
local done = Mock.last(1, "cnr:kit:done")
assert(done and done[1] == issue and done[2] == cfg.kitHealth and lastSaid("kit_done", 60))
assert(kits() == Config.kitLimit - 1 and Mock.ui(1, "kits").list.repairkit == Config.kitLimit - 1)
local entry
for _, car in ipairs(Mock.ui(1, "cars").list) do if car.key == "blista" then entry = car end end
assert(entry and entry.health == 60)

-- Szybkie dwa kliknięcia: jedna sztuka, jeden timer.
fire("cnr:goods:buy", "repairkit")
damage(200)
Mock.sent = {}
p.pos.at = Mock.now
Mock.fire(1, "cnr:kit:use", issue, p.pos.x, p.pos.y, p.pos.z)
Mock.fire(1, "cnr:kit:use", issue, p.pos.x, p.pos.y, p.pos.z)
assert(countEvents("cnr:kit:start") == 1)
wait(cfg.kitTime + 2 * Config.tick)
assert(CnR.ownedCar(p, "blista").health == cfg.kitHealth and kits() == Config.kitLimit - 1)

-- Wrak: komunikat o ubezpieczalni, sztuka zostaje.
damage(50)
Mock.sent = {}
use()
assert(lastSaid("kit_wreck") and countEvents("cnr:kit:start") == 0 and kits() == Config.kitLimit - 1 and CnR.ownedCar(p, "blista").health == 50)
Database.Execute("UPDATE cars SET health = 200 WHERE account_id = ? AND car_key = ?", { p.account, "blista" })
p.garageTruck.health = 200

-- Cudze auto, brak przywołanego auta i ciężarówka z kursu.
Mock.sent = {}
use(issue + 1)
assert(lastSaid("kit_no_car") and countEvents("cnr:kit:start") == 0)
local tracked = p.garageTruck
p.garageTruck = nil
Mock.sent = {}
use()
assert(lastSaid("kit_no_car") and countEvents("cnr:kit:start") == 0)
p.garageTruck = tracked
p.job = { own = "blista" }
Mock.sent = {}
use()
assert(lastSaid("kit_no_car") and countEvents("cnr:kit:start") == 0)
p.job = nil
Mock.sent = {}
use(issue, cfg.kitDistance + 1)
assert(lastSaid("too_far") and countEvents("cnr:kit:start") == 0)

-- Błąd bazy przy końcu cofa też zużycie sztuki.
Mock.sent = {}
Database.Execute("CREATE TRIGGER reject_health BEFORE UPDATE OF health ON cars BEGIN SELECT RAISE(ABORT,'test'); END", {})
use()
assert(p.kit)
wait(cfg.kitTime + 2 * Config.tick)
assert(not p.kit and CnR.ownedCar(p, "blista").health == 200 and kits() == Config.kitLimit - 1)
assert(not Mock.last(1, "cnr:kit:done") and lastSaid("payment_failed"))
Database.Execute("DROP TRIGGER reject_health", {})

if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_ui",
  "shared/text_work", "shared/text_police", "client/main", "client/ui", "client/work")
local n = Client.natives
local me = { x = Config.base.x, y = Config.base.y, z = Config.base.z }
local carPos = { x = me.x, y = me.y, z = me.z }
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.GetCarCoordinates = function() return carPos.x, carPos.y, carPos.z end
n.IsCarModel = function(_, hash) return hash == Game.GetHashKey("BLISTA") end
n.IsAreaOccupied = function() return false end
n.IsPlayerDead = function() return false end
n.IsCharInAnyCar = function() return false end
Mock.builtin("scriptInit")
Client.ready()
CnR.spawned = true
Mock.fire(0, "cnr:car:spawn", "BLISTA", 27, "blista", -1, -1, -1, -1, 200, 44)
Mock.run(500)
local handle, kitIssue = CnR.kitCar()
assert(handle and kitIssue == 44, "auto z garażu z numerem wydania")
Client.sent = {}
Client.fromPage("send", "cnr:kit:use", "repairkit")
local ask = Client.sent[#Client.sent]
assert(ask and ask.name == "cnr:kit:use" and ask.args[1] == 44 and ask.args[2] == carPos.x, "klient podaje numer i pozycję auta")

-- Serwer zgodził się: pasek timera.
Mock.fire(0, "cnr:kit:start", 44, Config.carHealth.kitTime)
assert(Client.shown("timer").key == "kit" and Client.shown("timer").ms == Config.carHealth.kitTime)

-- Odejście dalej niż 6 m przerywa u klienta.
me.x = carPos.x + Config.carHealth.kitDistance + 1
Client.sent = {}
Mock.run(600)
assert(Client.count(Client.sent, "cnr:kit:cancel") == 1 and Client.shown("timer").ms == 0)
assert(Client.count(Client.calls, "Game.FixCar") == 0)

-- Zgodna naprawa ustawia karoserię i silnik na 600, bez FixCar.
me.x = carPos.x
Client.sent, Client.calls = {}, {}
Mock.fire(0, "cnr:kit:start", 44, Config.carHealth.kitTime)
Mock.fire(0, "cnr:kit:done", 44, 600)
local healthCalls, health = Client.count(Client.calls, "Game.SetCarHealth")
local engineCalls, engine = Client.count(Client.calls, "Game.SetEngineHealth")
assert(healthCalls == 1 and health.args[1] == handle and health.args[2] == 600)
assert(engineCalls == 1 and engine.args[1] == handle and engine.args[2] == 600.0)
assert(Client.count(Client.calls, "Game.FixCar") == 0 and Client.shown("timer").ms == 0)

-- Wejście do auta przerywa.
n.IsCharInAnyCar = function() return true end
Mock.fire(0, "cnr:kit:start", 44, Config.carHealth.kitTime)
Client.sent = {}
Mock.run(600)
assert(Client.count(Client.sent, "cnr:kit:cancel") == 1)
n.IsCharInAnyCar = function() return false end
