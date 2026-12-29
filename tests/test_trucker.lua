-- NIESPRAWDZONE w grze. Dwa konta, wspólne oferty i atrapy natywów.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_ui",
  "server/core", "server/data", "server/director", "server/work", "server/trucker")
local cfg, p, q = Config.trucker, Mock.join(1, "civ"), Mock.join(2, "civ")
function CnR.bonus() return 1 end
function CnR.roleFree() return true end
function CnR.pay(a, n) a.money = a.money + n end
function CnR.addXp(a, n) a.xp = a.xp + n end
function CnR.did() end
local function at(a, point, foot)
  CnR.allowTeleport(a, point.x, point.y, point.z)
  a.onFoot, a.speed = foot or false, 0
end
local function fire(a, name, ...)
  Mock.now = Mock.now + 1000
  Mock.fire(a.id, "cnr:trucker:" .. name, ...)
end
local function list(a)
  fire(a, "poll")
  return Mock.ui(a.id, "trucker").orders
end
local function report(health)
  at(p, p.job)
  fire(p, "state", true, health or cfg.full)
end
local base = cfg.spots[1]
at(p, base, true)
local rows = list(p)
assert(#rows == cfg.orders and list(q)[1].id == rows[1].id)
fire(q, "load", rows[1].id)
assert(not q.job)
at(q, base, true)
fire(q, "load", rows[2].id)
assert(not q.job)
Mock.now = Mock.now + cfg.ttl + cfg.orders * cfg.stagger
at(p, base, true)
fire(p, "load", rows[1].id)
assert(not p.job)
rows = list(p)
fire(p, "load", rows[1].id)
at(q, base, true)
fire(q, "load", rows[1].id)
assert(not q.job and p.job.pay == rows[1].pay)
fire(p, "load", rows[5].id)
assert(p.job.pay == rows[1].pay)
Mock.fire(1, "cnr:job:reach")
report(500)
assert(not p.job.since and p.money == 0)
local saved, total, metres, best = p.job, 0, 0, 0
p.leaving = true
CnR.reset(p)
p.leaving = nil
assert(not p.job and CnR.pausedRole(p) == "civ")
CnR.resumeJob(p)
assert(p.job == saved and p.job.health == 500)
for count = 1, cfg.limit do
  local j = p.job
  assert(j.count == count and j.kind == "truck")
  local expected = math.floor((cfg.base + cfg.perKm * CnR.distance(count == 1 and base or saved.target, j) / 1000)
    * (100 + (count - 1) * cfg.chain) / 100)
  assert(j.pay == expected)
  saved = j
  Mock.now = Mock.now + math.ceil(j.minTime)
  report(99999)
  assert(j.health == 500)
  p.speed = cfg.stop + 1
  Mock.run(Config.tick)
  assert(not j.since)
  for i = 1, cfg.unload / 1000 do report() end
  assert(p.money == total)
  report()
  local paid = math.floor(expected * (1 - cfg.cargo[1].loss / 2))
  total, metres, best = total + paid, metres + j.metres, math.max(best, paid)
  assert(p.money == total and j.kind == "truckback")
  local nextRows = list(p)
  if count < cfg.limit then fire(p, "load", nextRows[1].id)
  else assert(#nextRows == 0) end
end
assert(list(p)[1] == nil)
local stats = CnR.truckStats(p)
assert(stats.runs == cfg.limit and stats.metres == metres and stats.earned == total and stats.best == best)
Mock.now = Mock.now + math.ceil(p.job.minTime)
report()
assert(not p.job and p.money == total + cfg.back)
at(q, base, true)
fire(q, "load", list(q)[1].id)
assert(q.job)
Mock.fire(2, "cnr:job:quit")
fire(q, "load", list(q)[1].id)
assert(not q.job and q.money == 0 and CnR.truckStats(q).runs == 0)
-- strata auta: kurs czeka w bazie, stan spada o połowę, nowe auto tylko pieszo u dyspozytora
Mock.now = Mock.now + Config.job.cooldown
at(q, base, true)
fire(q, "load", list(q)[1].id)
local lost = q.job
at(q, lost)
fire(q, "lost")
assert(q.job == lost and lost.kind == "trucklost" and lost.health == cfg.full / 2)
fire(q, "lost")
fire(q, "state", true, cfg.full)
fire(q, "start", 1)
assert(lost.health == cfg.full / 2 and lost.kind == "trucklost" and q.money == 0)
at(q, base, true)
fire(q, "start", 1)
assert(q.job == lost and lost.kind == "truck" and lost.x == lost.target.x)
-- auto utknęło, ale jest całe: pieszo u dyspozytora też jest nowe
lost.health = cfg.full
at(q, base)
fire(q, "start", 1)
assert(lost.health == cfg.full, "z auta nie ma wymiany")
at(q, base, true)
fire(q, "start", 1)
assert(q.job == lost and lost.kind == "truck" and lost.health == cfg.full / 2)
-- śmierć zostawia kurs, areszt i zmiana roli go kończą
q.dead = true
CnR.reset(q)
assert(q.job == lost and lost.kind == "trucklost" and lost.health == cfg.full / 4)
q.dead = false
CnR.reset(q)
assert(not q.job)
-- seria: tylko ładunki na to samo auto
Mock.now = Mock.now + Config.job.cooldown
at(q, base, true)
fire(q, "load", list(q)[1].id)
q.job.kind, q.job.driver = "truckback", Mock.now
for _, row in ipairs(list(q)) do assert(row.van, "bus bierze tylko małe paczki") end
Mock.fire(2, "cnr:job:quit")

Mock.now = Mock.now + Config.job.cooldown
at(q, base, true)
q.level = cfg.cargo[3].level
fire(q, "load", list(q)[3].id)
Mock.now = Mock.now + q.job.limit
at(q, q.job)
fire(q, "state", true, -1)
assert(not q.job and q.money == 0)

dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work",
  "client/main", "client/ui", "client/work", "client/trucker")
function CnR.npcAt() end
local n, driver = Client.natives, 0
n.IsAreaOccupied = function(x) return x == cfg.lane[1] - cfg.halfLength end
n.WarpCharIntoCar = function(char) driver = char end
n.IsCharInCar = function(char) return char == driver end
n.GetDriverOfCar = function() return driver end
n.WarpCharFromCarToCoord = function() driver = 0 end
Mock.builtin("scriptInit")
CnR.spawned = true
Mock.fire(0, "cnr:trucker:spawn", 1, "BURRITO")
Mock.run(1500)
local created, call = Client.count(Client.calls, "Game.CreateCar")
assert(created == 1 and call.args[2] == cfg.lane[2] and call.args[5] == true and driver ~= 0)
assert(Client.count(Client.sent, "cnr:trucker:state") > 0)
Mock.fire(0, "cnr:job", "", 0, 0, 0)
assert(driver == 0 and Client.count(Client.calls, "Game.DeleteCar") == 1)
Mock.fire(0, "cnr:trucker:spawn", 1, "MULE")
Mock.run(500)
n.IsCarDead = function() return true end
Mock.run(Config.pos.interval + 500)
assert(Client.count(Client.sent, "cnr:trucker:lost") == 1 and Client.count(Client.sent, "cnr:job:quit") == 0)
n.IsCarDead = function() return false end
Mock.fire(0, "cnr:trucker:spawn", 1, "MULE")
Mock.run(500)
Mock.builtin("resourceStop", "cnr")
assert(Client.count(Client.calls, "Game.DeleteCar") == 3)
