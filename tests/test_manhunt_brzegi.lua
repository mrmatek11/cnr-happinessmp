-- Brzegi obławy: złe dane, areszt, dwóch łowców, wyjście łowcy, jedna wypłata i stop zasobu bez nagrody.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "shared/text_medic",
  "shared/text_director", "server/core", "server/data")
local cfg = Config.manhunt
Config.director.pause = 60000
function CnR.mates(p) local l = {}; for _, o in pairs(CnR.players) do if CnR.sameParty(p, o) then l[#l + 1] = o end end return l end
function CnR.sameParty(a, b) return a ~= b and a.party ~= nil and a.party == b.party end; function CnR.bonus() return 1 end; function CnR.sendState() end; function CnR.did() end
function CnR.inBase(p) return p.base == true end; function CnR.addXp(p, n) p.xp = p.xp + n end; function CnR.addMoney(p, d) p.money = p.money + d; return true end
Mock.load("server/police", "server/robbery", "server/medic", "server/director", "server/manhunt")
CnR.crowd = function() return 1 end
local civ, cop, med, cop2 = Mock.join(1, "civ", 0.0), Mock.join(2, "cop", 0.0), Mock.join(3, "med", 0.0), Mock.join(4, "cop", 0.0)
for id = 1, 4 do -- prawdziwe konta, bo zapis przy zatrzymaniu sprawdza, czy trafił w wiersz
  Database.Execute([[INSERT INTO accounts (id, name, rockstar_id, salt, hash, money, created_at, seen_at)
    VALUES (?, ?, '', '', '', 0, 0, 0)]], { id, "nick" .. id })
end
local x, still = 0.0, {}
local function play(ms)
  for _ = 1, ms // 1000 do
    x = x == 0.0 and 5.0 or 0.0
    for _, p in pairs(CnR.players) do
      if not still[p] then p.movedAt = Mock.now end; p.loot = p.loot or 0; CnR.allowTeleport(p, x, 0.0, 0.0)
    end
    Mock.run(1000)
  end
end
local function offered() local n = 0; for _, l in ipairs(Mock.chat) do if l.id == 1 and l.text:find("Chcesz uciekać", 1, true) then n = n + 1 end end return n end
local function start()
  civ.cooldowns.manhunt, civ.stars, civ.bounty, civ.loot, civ.dead = 0, 0, 0, 0, false; Mock.chat = {}
  repeat play(1000) until offered() > 0; Mock.now = Mock.now + Config.defaultCooldown; Mock.fire(1, "cnr:manhunt"); assert(CnR.runner == civ)
end
local function hit(attacker, target) Mock.canceled, Mock.source = false, attacker.id; Mock.builtin("playerDamage", target.id); Mock.source = nil; return not Mock.canceled end
local function die() Mock.now = Mock.now + Config.defaultCooldown; Mock.fire(1, "cnr:med:down") end
-- złe dane nie przyjmują oferty, ważna oferta działa dalej
civ.cooldowns.manhunt, civ.stars, civ.bounty, civ.loot, civ.dead = 0, 0, 0, 0, false; Mock.chat = {}
repeat play(1000) until offered() > 0
Mock.now = Mock.now + Config.defaultCooldown; Mock.fire(1, "cnr:manhunt", 123)
assert(not CnR.runner and offered() > 0, "złe dane nie przyjmują oferty")
Mock.now = Mock.now + Config.defaultCooldown; Mock.fire(1, "cnr:manhunt"); assert(CnR.runner == civ and Mock.last(1, "cnr:manhunt:runner")[1] == true, "oferta nadal ważna")
-- areszt w trakcie przerywa bez nagrody, kolejne ticki nic nie płacą
local m0, c0 = med.money, cop.money; CnR.reset(civ)
assert(not CnR.runner and civ.loot == 0 and med.money == m0 and cop.money == c0, "areszt bez nagrody")
assert(Mock.last(1, "cnr:manhunt:runner")[1] == false)
play(cfg.lateHit + 1000); assert(civ.loot == 0 and med.money == m0 and cop.money == c0, "po areszcie bez wypłaty")
-- dwóch łowców naraz: płaci tylko ostatnie trafienie i tylko raz
CnR.clearPairs(); start(); local m1, c1 = med.money, cop.money
assert(hit(cop, civ) and hit(med, civ)); die()
assert(med.money - m1 == cfg.reward and cop.money == c1 and civ.loot == 0, "płaci ostatni łowca raz")
hit(cop, civ); play(cfg.lateHit + 1000); assert(med.money - m1 == cfg.reward and cop.money == c1 and civ.loot == 0, "druga śmierć nie płaci")
CnR.setDead(civ, false)
-- wyjście łowcy nie przerywa obławy i nagroda za przetrwanie wpada raz
start()
Mock.builtin("playerDisconnect", cop.id)
assert(CnR.runner == civ, "obława trwa bez jednego łowcy")
local m2 = med.money
play(cfg.duration + 1000)
assert(not CnR.runner and civ.loot == cfg.prize and med.money == m2, "przetrwanie płaci raz")
play(cfg.update + 1000)
assert(civ.loot == cfg.prize and med.money == m2, "po czasie nic więcej")
-- zatrzymanie zasobu w trakcie nie wypłaca nagrody
start()
local before = civ.loot
Mock.builtin("resourceStop", "cnr")
assert(civ.loot == before and med.money == m2 and not Mock.log, "resourceStop bez nagrody")
