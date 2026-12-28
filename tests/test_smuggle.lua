Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police",
  "shared/text_medic", "shared/text_work", "shared/text_party", "shared/text_progress", "shared/text_achievements", "server/core",
  "server/sha256", "server/data", "server/role", "server/account", "server/progress", "server/achievements", "server/party", "server/police", "server/robbery", "server/medic",
  "server/case", "server/director", "server/work", "server/heist", "server/smuggle", "server/doublehit")

Config.levelReward = 0
local cfg = Config.smuggle
local function enter(n, role)
  Mock.fire(n, "cnr:join", "rs" .. n, "pl")
  Mock.fire(n, "cnr:auth", "register", "tajne123")
  local p = CnR.players[n]
  assert(p.account)
  p.role = role or "civ"
  CnR.allowTeleport(p, Config.spawn.x, Config.spawn.y, Config.spawn.z)
  return p
end
local function at(p, place) CnR.allowTeleport(p, place.x, place.y, place.z) end
local function stay(p, place, ms)
  repeat
    at(p, place)
    local step = math.min(ms, 1000)
    Mock.run(step)
    ms = ms - step
  until ms <= 0
end
local function start(p)
  Mock.now = Mock.now + cfg.cooldown
  at(p, Config.spawn)
  Mock.fire(p.id, "cnr:smuggle")
end
local function pickup(p)
  start(p)
  assert(p.job and p.job.kind == "pickup" and p.stars == 0)
  local from = p.job.target
  stay(p, from, Config.tick)
  assert(p.job.kind == "smuggle" and p.stars == Config.crimes.smuggling.stars[1] and p.bounty == p.stars)
  assert(CnR.distance(from, p.job.target) >= cfg.minDistance)
  return p.job
end

-- odmowy
local a, cop = enter(1), enter(2, "cop")
cop.onFoot = true
Mock.fire(2, "cnr:smuggle")
assert(not cop.job)
a.stars = 1
start(a)
assert(not a.job)
a.stars = 0
Mock.now = Mock.now + cfg.cooldown
Mock.fire(1, "cnr:smuggle")
assert(not a.job, "stara pozycja")
start(a)
assert(a.job)
local target = a.job.target
Mock.fire(1, "cnr:smuggle")
assert(a.job.target == target)
Mock.fire(1, "cnr:job:quit")
assert(not a.job)
at(a, Config.spawn)
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:smuggle")
assert(not a.job, "przerwa po porzuceniu")

-- zgłoszenie dojazdu nic nie płaci
local job = pickup(a)
at(a, job.target)
Mock.now = Mock.now + job.minTime
Mock.fire(1, "cnr:job:reach")
assert(a.job == job and a.loot == 0)

-- szybka dostawa płaci więcej niż wolna, obie najwyżej raz
a.job = nil
CnR.clearStars(a, false)
local function run(wait)
  local j = pickup(a)
  Mock.now = j.startedAt + wait(j)
  stay(a, j.target, Config.tick)
  assert(not a.job)
  local paid = a.loot
  stay(a, j.target, 2000)
  assert(a.loot == paid, "jedna wypłata")
  CnR.clearStars(a, false)
  return paid / CnR.bonus(a, "smuggle"), j
end
local fast, j = run(function(j) return math.ceil(j.minTime) end)
assert(fast > cfg.base + cfg.perKm * j.km + cfg.fast * 0.9)
a.level = 1
local slow, k = run(function(j) return j.deadline - 1000 end)
assert(slow >= cfg.base and slow < cfg.base + cfg.perKm * k.km + cfg.fast * 0.1)

-- teleport do celu: trzeba czekać, a premii za szybkość nie ma
job = pickup(a)
at(a, job.target)
Mock.run(2000)
assert(a.job == job and a.loot == 0 and job.rushed)
a.level = 1
local bonus = CnR.bonus(a, "smuggle")
stay(a, job.target, math.ceil(job.minTime))
assert(not a.job and a.loot == math.floor((cfg.base + cfg.perKm * job.km) * bonus))
CnR.clearStars(a, false)

-- po terminie, areszt, śmierć i wyjście: nic
job = pickup(a)
Mock.now = job.startedAt + job.deadline
stay(a, job.target, Config.tick)
assert(not a.job and a.loot == 0)
CnR.clearStars(a, false)

job = pickup(a)
at(a, job.target) at(cop, job.target)
Mock.fire(2, "cnr:arrest:start", 1)
for _ = 1, Config.police.arrestTime // 1000 + 1 do
  at(a, job.target) at(cop, job.target)
  Mock.run(1000)
end
assert(CnR.jailed(a) and not a.job and a.loot == 0)
Mock.now = a.cooldowns.jail

job = pickup(a)
Mock.fire(1, "cnr:med:down")
assert(not a.job)
stay(a, job.target, 1000)
assert(a.loot == 0)

local b = enter(3)
pickup(b)
Mock.builtin("playerDisconnect", 3)
assert(not b.job)
