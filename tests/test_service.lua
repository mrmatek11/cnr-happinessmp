-- Transport krwi i poszukiwanie świadka: kolejność etapów, czas, odmowy i nadużycia.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_service", "server/core")

local did = {}
function CnR.bonus() return 1 end
function CnR.did(p, kind) did[p.id .. kind] = (did[p.id .. kind] or 0) + 1 end
function CnR.addMoney(p, delta) p.money = p.money + delta return true end
function CnR.addXp(p, n) p.xp = p.xp + n end
Mock.load("server/case", "server/director", "server/work", "server/service")
Config.event.kinds = {} -- losowa walizka na trasie świadka dopłacałaby do kwot

local function fire(id, name, ...)
  Mock.now = Mock.now + 600 -- cooldown strażnika zdarzeń
  Mock.fire(id, name, ...)
end
local function at(p, place) CnR.allowTeleport(p, place.x, place.y, place.z) end
local function tick() Mock.run(Config.tick * 2) end
-- uczciwy dojazd: czekamy minimalny czas etapu i stajemy w celu
local function drive(p)
  local job = assert(p.job)
  Mock.now = math.max(Mock.now, job.legAt + math.ceil(job.minTime))
  at(p, job)
  tick()
end
local function start(p, kind)
  Mock.now = Mock.now + Config.job.cooldown
  at(p, Config.spawn)
  fire(p.id, "cnr:job:start", kind)
  return p.job
end

local hospitals = {}
for _, place in ipairs(Config.places) do
  if place.kind == "hospital" and not place.disabled then hospitals[#hospitals + 1] = place end
end

local med = Mock.join(1, "med", 0.0)
local cop = Mock.join(2, "cop", 0.0)
local civ = Mock.join(3, "civ", 0.0)

-- odmowy
assert(not start(civ, "blood") and not start(cop, "blood") and not start(med, "witness"), "zła rola")
cop.stars = 1
assert(not start(cop, "witness"), "poszukiwany")
cop.stars = 0
med.dead = true
assert(not start(med, "blood"), "ranny")
med.dead = false

-- świadek: tylko bieżący cel, kolejność u serwera
local job = assert(start(cop, "witness"))
local first = job.target
fire(2, "cnr:job:start", "witness"); fire(2, "cnr:job:start", "patrol")
assert(cop.job == job and job.target == first, "drugie zadanie w trakcie")
at(cop, job)
fire(2, "cnr:job:reach")
tick()
assert(job.stop == 1 and job.target == first and cop.money == 0, "teleport przed czasem nic nie daje")
Mock.now = Mock.now + math.ceil(job.minTime)
at(cop, Config.spawn)
for _ = 1, 5 do fire(2, "cnr:job:reach") end
tick()
assert(job.stop == 1 and cop.money == 0, "nie ten punkt")
for stop = 1, Config.service.witness.stops - 1 do
  drive(cop)
  assert(cop.job == job and job.stop == stop + 1 and cop.money == 0, "kolejny trop bez wypłaty")
  tick()
  assert(job.stop == stop + 1, "stanie w miejscu nie przeskakuje etapu")
end
assert(Mock.last(2, "cnr:job")[1] == "witness")
local km = job.km
drive(cop)
assert(not cop.job and cop.money == math.floor(Config.job.base + Config.job.perKm * km) and cop.xp > 0)
assert(Mock.last(2, "cnr:job")[1] == "" and did["2patrol"] == 1)
local paid = cop.money
fire(2, "cnr:job:reach")
tick()
assert(cop.money == paid, "wypłata raz")

-- przerwa między zadaniami: rzucanie i branie nowego nie przechodzi
start(cop, "witness")
fire(2, "cnr:job:quit")
fire(2, "cnr:job:start", "witness")
assert(not cop.job, "cooldown po /quit")

-- śmierć, areszt, zmiana roli i wyjście idą przez CnR.reset
start(cop, "witness")
CnR.reset(cop)
assert(not cop.job and Mock.last(2, "cnr:job")[1] == "" and cop.money == paid)
start(cop, "witness")
Mock.run(Config.job.timeout + 1000)
assert(not cop.job and cop.money == paid, "limit całego zadania")

-- Centrala: samo dotarcie ani zgłoszenie z miejsca bez przejazdu nie płaci.
at(cop, Config.spawn)
tick()
local offer = assert(cop.offer)
fire(2, "cnr:job:start", "patrol")
job = assert(cop.job)
assert(job.target == offer and offer.kind == "point")
Mock.now = Mock.now + math.ceil(job.minTime)
at(cop, job)
cop.onFoot = true
Mock.run(Config.jobs.patrol.cuffTime + Config.tick * 2)
fire(2, "cnr:job:reach")
fire(2, "cnr:patrol", "arrest")
assert(cop.job and job.metres == 0 and cop.money == paid)
civ.stars = 1
tick()
assert(not cop.job and not start(cop, "patrol"))
civ.stars = 0

for _, result in ipairs({ "arrest", "force" }) do
  job = assert(start(cop, "patrol"))
  local origin, before = cop.pos, cop.xp
  local steps = math.ceil(CnR.distance(origin, job) / 40)
  for i = 1, steps do
    Mock.run(1000)
    local function part(k) return origin[k] + (job[k] - origin[k]) * i / steps end
    Mock.fire(2, "cnr:pos", part("x"), part("y"), part("z"), false)
  end
  tick()
  fire(2, "cnr:patrol", result)
  assert(cop.job and not job.since and job.metres >= job.required)
  Mock.fire(2, "cnr:pos", job.x, job.y, job.z, true)
  tick()
  fire(2, "cnr:patrol", result)
  assert(cop.job, "za krótko na miejscu")
  Mock.now = math.max(Mock.now, job.startedAt + math.ceil(job.minTime))
  at(cop, job)
  Mock.run(Config.jobs.patrol.cuffTime)
  fire(2, "cnr:patrol", "invalid")
  assert(cop.job)
  civ.stars = 1
  fire(2, "cnr:patrol", result)
  assert(cop.job and cop.money == paid, "poszukiwany przed następnym taktem")
  civ.stars = 0
  at(cop, Config.spawn)
  fire(2, "cnr:patrol", result)
  assert(cop.job and cop.money == paid, "wypłata poza miejscem")
  at(cop, job)
  local scale = result == "arrest" and 1 or Config.jobs.patrol.force
  local earned = math.floor(job.xp * scale)
  paid = paid + math.floor(job.pay * scale)
  fire(2, "cnr:patrol", result)
  fire(2, "cnr:patrol", result)
  assert(not cop.job and cop.money == paid and cop.xp == before + earned)
  CnR.reset(cop)
  fire(2, "cnr:job:start", "patrol")
  assert(not cop.job, "reset nie skraca przerwy")
end
assert(did["2patrol"] == 3)
job = assert(start(cop, "patrol"))
Mock.run(job.limit + Config.tick)
assert(not cop.job and cop.money == paid)
assert(start(cop, "patrol"))
cop.dead = true
CnR.reset(cop)
cop.dead = false
assert(not cop.job and cop.money == paid)
assert(start(cop, "patrol"))
cop.leaving = true
CnR.reset(cop)
cop.leaving = nil
assert(not cop.job and not CnR.pausedRole(cop) and cop.money == paid)
assert(start(med, "patient").kind == "patient")
fire(1, "cnr:job:quit")

-- krew: odbiór w szpitalu, potem dostawa na czas
assert(#hospitals >= 2)
job = assert(start(med, "blood"))
local pickup = job.target
assert(pickup.kind == "hospital" and not job.deadline and not Mock.last(1, "cnr:job")[5])
drive(med)
assert(med.job == job and job.kind == "blooddrop" and job.target.kind == "hospital" and job.target ~= pickup)
local sent = Mock.last(1, "cnr:job")
assert(sent[1] == "blooddrop" and sent[5] > job.minTime and med.money == 0)
at(med, job)
fire(1, "cnr:job:reach")
tick()
assert(med.job and med.money == 0, "teleport z krwią przed minimalnym czasem")
km = job.km
drive(med)
assert(not med.job and med.money == math.floor(Config.job.base + Config.job.perKm * km) and did["1patient"] == 1)

-- po terminie bez wypłaty, nawet stojąc w celu
paid = med.money
job = assert(start(med, "blood"))
drive(med)
Mock.now = job.deadline
at(med, job)
tick()
assert(not med.job and med.money == paid, "spóźniona krew")

-- jeden szpital: dostawa w inne miejsce; żadnego: odmowa bez przerwy
for i = 2, #hospitals do hospitals[i].disabled = true end
job = assert(start(med, "blood"))
assert(job.target == hospitals[1])
drive(med)
assert(job.kind == "blooddrop" and job.target ~= hospitals[1] and not job.target.disabled)
CnR.reset(med)
hospitals[1].disabled = true
assert(not start(med, "blood"))
