-- Obława: zgoda uciekającego, atak bez gwiazdek, nagrody raz i przegrana za stanie.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "shared/text_medic",
  "shared/text_director", "server/core")
local cfg = Config.manhunt
Config.director.pause = 60000
function CnR.mates(p)
  local list = {}
  for _, other in pairs(CnR.players) do
    if CnR.sameParty(p, other) then list[#list + 1] = other end
  end
  return list
end
function CnR.sameParty(a, b) return a ~= b and a.party ~= nil and a.party == b.party end
function CnR.bonus() return 1 end
function CnR.sendState() end
function CnR.did() end
function CnR.inBase(p) return p.base == true end
function CnR.addXp(p, xp) p.xp = p.xp + xp end
function CnR.addMoney(p, delta) p.money = p.money + delta; return true end
Mock.load("server/police", "server/robbery", "server/medic", "server/director", "server/manhunt")

local civ, cop, med = Mock.join(1, "civ", 0.0), Mock.join(2, "cop", 0.0), Mock.join(3, "med", 0.0)
local x = 0.0
local still = {}
local function play(ms)
  for _ = 1, ms // 1000 do
    x = x == 0.0 and 5.0 or 0.0
    for id, p in pairs(CnR.players) do
      if not still[p] then p.movedAt = Mock.now end
      p.loot = p.loot or 0
      CnR.allowTeleport(p, x, 0.0, 0.0)
    end
    Mock.run(1000)
  end
end
local function offered()
  local n = 0
  for _, line in ipairs(Mock.chat) do
    if line.id == 1 and line.text:find("Chcesz uciekać") then n = n + 1 end
  end
  return n
end
local function start()
  civ.cooldowns.manhunt, civ.stars, civ.bounty, civ.loot, civ.dead = 0, 0, 0, 0, false
  Mock.chat = {}
  repeat play(1000) until offered() > 0
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(1, "cnr:manhunt")
  assert(CnR.runner == civ)
end
local function hit(attacker, target)
  Mock.canceled, Mock.source = false, attacker.id
  Mock.builtin("playerDamage", target.id)
  Mock.source = nil
  return not Mock.canceled
end
local function die() Mock.now = Mock.now + Config.defaultCooldown Mock.fire(1, "cnr:med:down") end

-- bez /manhunt nic się nie dzieje
play(Config.director.pause + 2000)
assert(offered() == 1 and not CnR.runner)
assert(not hit(cop, civ), "przed obławą policja nie strzela do niewinnego")
play(cfg.accept + 1000)
Mock.fire(1, "cnr:manhunt")
assert(not CnR.runner)

-- atak na uciekającego: dozwolony policji i medykowi, bez gwiazdek; przetrwanie płaci do ręki
CnR.players[3].role = "med"
start()
assert(Mock.last(2, "cnr:event")[1] == "manhunt")
assert(hit(cop, civ) and hit(med, civ) and civ.stars == 0 and med.stars == 0)
play(cfg.duration + 1000)
assert(not CnR.runner and civ.loot == cfg.prize and civ.money == 0)
assert(Mock.last(2, "cnr:event")[5] == 0)
assert(not hit(cop, civ), "po obławie znów nie wolno")
assert(civ.hitBy == nil, "trafienie z obławy nie daje potem gwiazdek za morderstwo")

-- cywil zatrzymuje uciekającego: nagroda, żadnych gwiazdek za morderstwo
CnR.players[3].role = "civ"
med.cooldowns.manhunt = math.huge -- zaproszenie zawsze dla pierwszego, inaczej losowanie przesuwa zegar i wygasa limit pary
start()
assert(hit(med, civ))
die()
assert(not CnR.runner and med.money == cfg.reward and med.stars == 0 and civ.loot == 0)

-- ta sama para nie dostaje drugi raz od razu
CnR.setDead(civ, false)
start()
hit(med, civ); die()
assert(med.money == cfg.reward, "limit pary")
CnR.setDead(civ, false)

-- zgłoszenie śmierci przed trafieniem też płaci i nie daje gwiazdek; policjant też
start()
die()
assert(CnR.runner == civ)
assert(hit(cop, civ))
assert(not CnR.runner and cop.money == cfg.reward and cop.stars == 0)
CnR.setDead(civ, false)

-- zabił go lokalny patrol: strzał w leżącego nie płaci
start()
civ.botLevel = 1
die()
civ.botLevel = nil
local paid = cop.money
hit(cop, civ)
assert(cop.money == paid and CnR.runner == civ)
play(cfg.lateHit + 1000)
CnR.setDead(civ, false)

-- śmierć bez sprawcy: nikt nic nie dostaje
start()
die()
play(cfg.lateHit + 1000)
assert(not CnR.runner and civ.loot == 0 and med.money == cfg.reward and cop.money == cfg.reward)
CnR.setDead(civ, false)

-- stanie, baza, ekipa i wyjście = przegrana
local function forfeits(how, ms)
  start()
  how(true)
  play(ms)
  assert(not CnR.runner and civ.loot == 0)
  how(false)
end
forfeits(function(on) still[civ] = on or nil end, cfg.still + 2000)
forfeits(function(on) civ.base = on end, cfg.still + 2000)
forfeits(function(on) local party = on and {} or nil civ.party, cop.party = party, party end, 1000)
start()
Mock.builtin("playerDisconnect", 1)
assert(not CnR.runner)

-- poszukiwany, w zadaniu, napadzie i z ekipą w większości nie dostaje zaproszenia
civ = Mock.join(1, "civ", 0.0)
for _, change in ipairs({ { "stars", 1 }, { "job", { startedAt = Mock.now } }, { "party", {} } }) do
  civ[change[1]] = change[2]
  if change[1] == "party" then cop.party = civ.party end
  med.role, Mock.chat = "med", {}
  play(Config.director.pause + 2000)
  assert(offered() == 0, change[1])
  civ.stars, civ.job, civ.party, cop.party = 0, nil, nil, nil
end

-- we dwóch za mało
CnR.players[3], Mock.chat = nil, {}
play(Config.director.pause + 2000)
assert(offered() == 0)
