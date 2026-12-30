-- Areszt rannego kierowcy kończy jego kurs, a sama śmierć kurs zostawia.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police", "shared/text_medic",
  "shared/text_work", "server/core", "server/data", "server/role", "server/police", "server/medic",
  "server/director", "server/work", "server/company", "server/trucker")
function CnR.sameParty() return true end -- bez nagrody
local civ, cop = Mock.join(1, "civ"), Mock.join(2, "cop")
for _, p in ipairs({ civ, cop }) do
  CnR.allowTeleport(p, 100, 100, 10)
  p.onFoot, p.speed = true, 0
end
local base = Config.trucker.spots[1]
civ.job = { kind = "truck", cargo = {}, base = base, target = base, health = 1000, startedAt = Mock.now, minTime = 1000, x = base.x, y = base.y, z = base.z }
CnR.setDead(civ, true)
assert(civ.job and civ.job.kind == "trucklost", "śmierć zostawia kurs")
Mock.fire(1, "cnr:job:quit")
assert(civ.job, "ranny nie rezygnuje")
Mock.now = Mock.now + 2000
civ.pos.at, cop.pos.at = Mock.now, Mock.now
CnR.addCrime(civ, { stars = { 3, 3 } }, true)
Mock.fire(2, "cnr:arrest:start", 1)
Mock.run(Config.police.arrestTime + 1000)
assert(CnR.jailed(civ) and not civ.dead, "w więzieniu")
assert(not civ.job, "areszt kończy kurs")
