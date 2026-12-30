-- Brzegi driftu: złe dane, dwóch naraz, śmierć/areszt, wyjście, jedna wypłata i zapis rekordu na resourceStop.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_work", "shared/text_progress",
  "shared/text_achievements", "shared/text_director", "shared/text_drift", "server/core", "server/sha256", "server/data",
  "server/role", "server/account", "server/progress", "server/achievements", "server/party")
CnR.addActivity = function() end; CnR.crowd = function() return 1 end; CnR.bonus = function() return 1 end
Mock.load("server/drift")
Config.levelReward, Config.daily.first, Config.daily.groups = 0, {}, {}
Config.achievements.tiers = { { goal = 1000, groupGoal = 1000, money = 0, xp = 0 } }
local cfg = Config.drift
local function enter(n)
  Mock.now = Mock.now + 1000; Mock.fire(n, "cnr:join", "rs" .. n, "pl"); Mock.fire(n, "cnr:auth", "register", "tajne123")
  local p = CnR.players[n]; p.role, p.onFoot, Mock.log = "civ", false, nil; CnR.allowTeleport(p, 0, 0, 0); return p
end
local function begin(p) Mock.now = Mock.now + 1000; p.pos.at = Mock.now; Mock.fire(p.id, "cnr:drift:start") end
local function ride(p, seconds) for _ = 1, seconds do Mock.run(1000); Mock.fire(p.id, "cnr:pos", p.pos.x + 15, p.pos.y, p.pos.z, false) end end
local function stop(p, points) Mock.sent = {}; Mock.fire(p.id, "cnr:drift:stop", points); assert(not Mock.log, Mock.log); return Mock.ui(p.id, "driftEnd") end
local function reward(ms, points)
  local score = math.min(points, cfg.rate * ms * math.min(cfg.maxMult, 1 + ms // cfg.step) // 1000)
  return score, math.floor(math.min(score * cfg.money, cfg.maxMoney))
end
local pts, secs = cfg.minScore, 4; local ex, cash = reward(secs * 1000, pts)
-- jedna wypłata z Config, druga zgoda odrzucona
local a = enter(1); local a0 = a.money; begin(a); ride(a, secs); local r = stop(a, pts)
assert(r and r.score == ex and r.money == cash and a.money == a0 + cash and not r.note, "wypłata z Config")
Mock.now = Mock.now + Config.defaultCooldown; local am = a.money; local again = stop(a, pts)
assert(not again and a.money == am, "druga wypłata nie przechodzi")
-- dwóch graczy naraz: obaj płacą po razie
local b, c = enter(2), enter(3)
CnR.allowTeleport(b, 0, 100, 0); CnR.allowTeleport(c, 0, 200, 0)
local bb, cb = b.money, c.money
Mock.now = Mock.now + 1000; for _, p in ipairs({ b, c }) do p.pos.at = Mock.now; Mock.fire(p.id, "cnr:drift:start") end
for _ = 1, secs do Mock.run(1000); for _, p in ipairs({ b, c }) do Mock.fire(p.id, "cnr:pos", p.pos.x + 15, p.pos.y, p.pos.z, false) end end
Mock.sent = {}; Mock.fire(2, "cnr:drift:stop", pts); Mock.fire(3, "cnr:drift:stop", pts)
local rb, rc = Mock.ui(2, "driftEnd"), Mock.ui(3, "driftEnd")
assert(rb and rc and rb.score == ex and rc.score == ex and rb.money == cash and rc.money == cash and b.money - bb == cash and c.money - cb == cash and not Mock.log, "dwaj naraz po razie")
-- złe dane podczas aktywnego combo nie kończą go i nie płacą
local d = enter(4); begin(d); ride(d, secs); local dm = d.money; Mock.log = nil
for _, bad in ipairs({ cfg.minScore - 1, "5000", 5000.5, math.huge, 1000000001, { 5000 } }) do
  Mock.now = Mock.now + Config.defaultCooldown; Mock.fire(d.id, "cnr:drift:stop", bad)
end
Mock.now = Mock.now + Config.defaultCooldown; Mock.fire(d.id, "cnr:drift:stop", pts, "x"); Mock.now = Mock.now + Config.defaultCooldown
local rd = stop(d, pts); local be, bc = reward(secs * 1000 + 8 * Config.defaultCooldown, pts)
assert(rd and rd.score == be and d.money - dm == bc and not Mock.log, "złe dane nie psują combo")
-- śmierć i areszt w trakcie kasują combo bez wypłaty i rekordu
local e = enter(5)
for _, dead in ipairs({ true, false }) do
  begin(e); ride(e, 1); e.dead = dead; CnR.reset(e); e.dead = false
  local em = e.money; Mock.sent = {}; Mock.now = Mock.now + Config.defaultCooldown; Mock.fire(e.id, "cnr:drift:stop", pts)
  assert(not Mock.ui(5, "driftEnd") and e.money == em, dead and "śmierć kasuje drift" or "areszt kasuje drift")
end
assert(not Database.Select("SELECT score FROM drift_records WHERE account_id = ?", { e.account })[1], "bez rekordu po śmierci i areszcie")
-- wyjście gracza w trakcie kasuje combo bez wypłaty i rekordu
local f = enter(6); begin(f); ride(f, secs); local fm = f.money; Mock.sent = {}; Mock.builtin("playerDisconnect", f.id)
Mock.now = Mock.now + Config.defaultCooldown; Mock.fire(f.id, "cnr:drift:stop", pts)
assert(not CnR.players[6] and not Mock.ui(6, "driftEnd") and f.money == fm, "wyjście bez wypłaty")
assert(not Database.Select("SELECT score FROM drift_records WHERE account_id = ?", { f.account })[1], "brak rekordu po wyjściu")
-- resourceStop zachowuje rekord i nie wypłaca aktywnego driftu
local g = enter(7); begin(g); ride(g, 1); local gm, best = g.money, CnR.driftBoard(a).best; Mock.sent = {}
Mock.builtin("resourceStop", "cnr")
assert(best == ex and CnR.driftBoard(a).best == best and not Mock.ui(7, "driftEnd") and g.money == gm, "resourceStop bez wypłaty z rekordem")
