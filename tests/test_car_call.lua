Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "server/core", "server/data", "server/shop")
local cfg = Config.carCall
function CnR.inChase(p) return p.stars > 0 end
function CnR.did() end
function CnR.sendCars() end
function CnR.addMoney(p, amount, fn) if fn() then p.money = p.money + amount return true end end
function CnR.rankOf(p) return p.rank end
local p = Mock.join(1, "civ", 0.0)
assert(CnR.addCar(p, "blista", 27) and CnR.addCar(p, "faggio", 1))
local function call(key)
  Mock.sent = {}
  Mock.now = Mock.now + Config.defaultCooldown
  p.pos.at = Mock.now
  Mock.fire(1, "cnr:car:call", key or "blista")
end
local function spawn() return Mock.last(1, "cnr:car:spawn") end
call()
local first = assert(p.carCall)
assert(not spawn() and Mock.last(1, "cnr:car:wait")[1] == cfg.wait)
call("faggio")
assert(p.carCall == first and not spawn())
Mock.now = first.due - Config.tick
p.pos.at = Mock.now
Mock.run(Config.tick - 1)
assert(not spawn())
Mock.run(Config.tick)
local issue = assert(spawn())[9]
assert(spawn()[3] == "blista" and not p.carCall)
call()
local due = p.carCall.due
Mock.fire(1, "cnr:car:wreck", issue + 1)
assert(p.carCall.due == due)
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:car:wreck", issue)
due = Mock.now + cfg.wreck
assert(p.carCall.due == due and Mock.last(1, "cnr:car:wait")[1] == cfg.wreck)
Mock.now = due - Config.tick
p.pos.at = Mock.now
Mock.fire(1, "cnr:car:wreck", issue)
Mock.run(Config.tick - 1)
assert(not spawn() and p.carCall.due == due)
Mock.run(Config.tick)
assert(spawn()[9] ~= issue and #CnR.carsOf(p) == 2)

for field, value in pairs({ dead = true, role = "cop", race = {}, mission = {}, waves = {}, rob = {},
    station = 1, bike = {}, job = { cargo = {}, own = "blista" }, drift = {} }) do
  call()
  local old = p[field]
  p[field] = value
  Mock.waitCar(p)
  assert(not p.carCall and not spawn(), field)
  p[field] = old
end
call()
Mock.fire(1, "cnr:pos", 0, 0, 0, "insideFoot")
assert(p.interior and p.onFoot)
Mock.waitCar(p)
assert(not spawn())
Mock.fire(1, "cnr:pos", 0, 0, 0, "insideCar")
assert(p.interior and not p.onFoot)
Mock.now = Mock.now + Config.pos.interval
Mock.fire(1, "cnr:pos", 0, 0, 0, false)
assert(not p.interior and not p.onFoot)
call()
p.cooldowns.jail = p.carCall.due + cfg.wait
Mock.waitCar(p)
assert(not spawn())
p.cooldowns.jail = nil
call()
local hit = p.carCall.due -- walka odsuwa wydanie, nie kasuje zamówienia
p.hitBy = { at = hit }
Mock.now = hit
p.pos.at = Mock.now
Mock.run(Config.tick)
assert(not spawn() and p.carCall.due == hit + cfg.combat)
Mock.waitCar(p)
assert(spawn() and not p.carCall)
p.hitBy = nil
p.stars = 3 -- poszukiwany cywil też dostaje auto
call()
Mock.waitCar(p)
assert(spawn())
p.stars = 0
p.job = { kind = "patrol" } -- zwykłe zadanie nie blokuje
call()
Mock.waitCar(p)
assert(spawn())
p.job = nil
call()
CnR.reset(p)
assert(not p.carCall)
call()
assert(CnR.removeCar(p, "blista"))
Mock.waitCar(p)
assert(not spawn())

call("faggio")
CnR.allowTeleport(p, Config.spawn.x, Config.spawn.y, Config.spawn.z)
p.money = 0
local cash = p.money
Mock.fire(1, "cnr:car:sell", "faggio")
assert(not p.carCall and not CnR.ownedCar(p, "faggio"))
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:car:sell", "faggio")
assert(p.money == cash + math.floor(Config.cars.faggio.price * Config.carSell))
CnR.allowTeleport(p, 0, 0, 0)
p.role, p.rank, p.stars = "cop", 1, 1
p.station = 1 -- hol przed pierwszym raportem o wnętrzu
Mock.fire(1, "cnr:car:service", "best")
assert(not p.interior and not p.carCall)
p.station = nil
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:car:service", "best")
Mock.waitCar(p)
assert(spawn()[3] == "", "radiowóz poza bazą bez nowej blokady gwiazdek")
Mock.sent = {}
Mock.fire(1, "cnr:car:wreck", p.carIssue)
Mock.fire(1, "cnr:car:service", "best")
assert(p.carCall.due == Mock.now + cfg.wreck)
Mock.builtin("playerDisconnect", 1)
Mock.run(cfg.wreck + Config.tick)
assert(not spawn() and not p.carCall)
