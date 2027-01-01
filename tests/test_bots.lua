Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "shared/text_medic", "server/core")
function CnR.sendState() end
function CnR.bonus() return 1 end
function CnR.sameParty() return false end
function CnR.addMoney(p, n) p.money = p.money + n return true end
function CnR.addXp(p, n) p.xp = p.xp + n end
Mock.load("server/police", "server/robbery", "server/bots", "server/medic")
local cfg = Config.bots
cfg.delay = 15000 -- test liczy zdarzenia w trakcie dłuższego czekania
local target, cop = Mock.join(1, "civ", 0), Mock.join(2, "cop", 150)
target.stars, target.bounty, target.lastCrimeAt, target.crimeAt = 6, 6, Mock.now, target.pos

local function run(ms)
  while ms > 0 do
    for _, p in pairs(CnR.players) do
      if p.pos then p.pos.at = Mock.now end
    end
    local step = math.min(ms, Config.tick)
    Mock.run(step)
    ms = ms - step
  end
  assert(not Mock.log, Mock.log)
end

run(cfg.delay + Config.tick)
assert(not target.botLevel)
cop.dead, cop.deadAt = true, Mock.now + 5000 -- jeszcze przed szpitalem
run(5000)
cop.dead, cop.cooldowns.jail = false, Mock.now + 5000
run(5000)
cop.movedAt = Mock.now - Config.police.afk
run(5000)
assert(not target.botLevel)
run(Config.tick)
assert(target.botLevel == 6 and Mock.last(1, "cnr:bots")[2])
Mock.fire(1, "cnr:dev:bots", 0)
run(Config.tick)
assert(target.botLevel == 6)
cop.movedAt = Mock.now
run(Config.tick)
assert(not target.botLevel and Mock.last(1, "cnr:bots")[1] == 0)
cop.pos.x = 151
Mock.fire(2, "cnr:pos", 0, 0, 0, true)
-- Pierwsza pozycja po długiej przerwie może być przyjęta. Od tej chwili odrzucamy skok.
cop.pos.x = 151
run(500)
Mock.fire(2, "cnr:pos", 0, 0, 0, true)
assert(cop.pos.x == 151)
run(cfg.retry - 500)
assert(not target.botLevel)
run(Config.tick)
assert(target.botLevel == 6)
run(cfg.wave - Config.tick)
assert(not Mock.last(1, "cnr:bots")[2])
run(Config.tick)
assert(Mock.last(1, "cnr:bots")[2])

-- Stare trafienie i spóźnione obrażenia rannego nie płacą za lokalny patrol.
local hunter = Mock.join(3, "civ", 0)
target.loot, target.money = 900, 500
Mock.source = hunter.id
Mock.builtin("playerDamage", target.id)
assert(target.hitBy.by == hunter)
Mock.fire(1, "cnr:med:down", true)
assert(not target.dead)
run(Config.defaultCooldown)
Mock.fire(1, "cnr:med:down")
assert(target.dead and not target.botLevel)
Mock.source = hunter.id
Mock.builtin("playerDamage", target.id)
run(Config.medic.respawnDelay + Config.tick)
assert(Mock.last(1, "cnr:med:hospital") and target.loot == 0 and target.money == 500 - Config.medic.hospitalFee)
assert(target.stars == 0 and target.bounty == 0 and hunter.money == 0 and hunter.xp == 0)
Mock.fire(1, "cnr:med:up")
assert(not target.botDown and not target.dead)
Mock.builtin("playerDisconnect", 1)

-- Granice komendy, wspólny limit, zwolnienie miejsc także po wyjściu.
for _, n in ipairs({ -1, 7, 2.5, "6" }) do
  Mock.fire(3, "cnr:dev:bots", n)
  run(Config.defaultCooldown)
  assert(not hunter.botLevel)
end
Mock.fire(2, "cnr:dev:bots", 6)
run(Config.tick)
assert(not cop.botLevel)
for id = 4, 7 do
  Mock.join(id, "civ", 0)
  Mock.fire(id, "cnr:dev:bots", 6)
  run(Config.defaultCooldown)
end
assert(CnR.players[6].botLevel and not CnR.players[7].botLevel)
Mock.builtin("playerDisconnect", 4)
run(Config.tick)
assert(CnR.players[7].botLevel)
Mock.fire(7, "cnr:dev:bots", 0)
assert(not CnR.players[7].botLevel)
Mock.run(Config.pos.maxAge + Config.tick)
assert(not CnR.players[5].botLevel)
Config.dev = false
Mock.subs["cnr:dev:bots"] = nil
Mock.load("server/bots")
assert(not Mock.subs["cnr:dev:bots"] and not Mock.subs["cnr:bots"])
