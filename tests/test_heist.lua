Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police",
  "shared/text_medic", "shared/text_work", "shared/text_party", "shared/text_progress", "server/core",
  "server/sha256", "server/data", "server/role", "server/account", "server/progress", "server/party", "server/police", "server/robbery", "server/medic",
  "server/case", "server/director", "server/work", "server/heist")

Config.daily.first = {} -- bez kursu na start
Config.levelReward = 0 -- oddzielamy premię za dostawę od awansu
Config.event.kinds = { "hot" } -- znaleźne za walizkę przy banku zmieniałoby kwoty
local bank, cfg = Config.robbery.kinds.bank, Config.heist
local vault, docks, id
for i, place in ipairs(Config.places) do
  if place.kind == "bank" then vault, id = place, i end
  if place.kind == "docks" then docks = place end
end
local function pos(p, place)
  Mock.fire(p.id, "cnr:pos", place.x, place.y, place.z, true)
end
local function enter(n, role, mode)
  Mock.fire(n, "cnr:join", "rs" .. n, "pl")
  Mock.fire(n, "cnr:auth", mode or "register", "tajne123")
  local p = CnR.players[n]
  assert(p.account)
  p.role = role or "civ"
  pos(p, vault)
  return p
end
local function invite(a, b)
  Mock.fire(a.id, "cnr:party:invite", b.id)
  Mock.fire(b.id, "cnr:party:accept")
  assert(CnR.sameParty(a, b))
end
local function hold(ms, ...)
  while ms > 0 do
    for _, p in ipairs({...}) do pos(p, vault) end
    Mock.run(math.min(ms, Config.pos.interval))
    ms = ms - Config.pos.interval
  end
end

local a, b, cop = enter(1), enter(2), enter(3, "cop")
Mock.fire(1, "cnr:heist")
assert(not a.job and not a.cooldowns.heist)
invite(a, b)
hold(Config.pos.maxAge + 1000, a)
Mock.fire(1, "cnr:heist")
assert(not a.job, "stara pozycja wspólnika")
hold(1000, a, b)
Mock.fire(1, "cnr:heist", 99999)
assert(not a.job)
hold(1000, a, b)
Mock.fire(1, "cnr:rob:start", id)
assert(not a.rob and bank.eventOnly)
-- wyścig, tor i misja: nie zaczyna skoku ani nie zostaje do niego dopisany
for _, p in ipairs({ a, b }) do
  for _, busy in ipairs({ "race", "bike", "mission" }) do
    p[busy] = {}
    Mock.fire(1, "cnr:heist")
    p[busy] = nil
    assert(not a.job and not b.job, busy)
    hold(1000, a, b)
  end
end
a.job = { kind = "delivery", startedAt = Mock.now }
Mock.fire(1, "cnr:heist")
assert(Mock.chat[#Mock.chat].text == CnR.t("pl", "job_busy") and not b.job, "odmowa skoku mówi, jak zakończyć pracę")
a.job = nil
hold(1000, a, b)
Mock.fire(1, "cnr:heist")
assert(a.job.kind == "vault" and b.job and a.bounty == bank.stars[1] and b.stars == a.stars)
assert(Mock.last(3, "cnr:alarm")[2])
local c, d = enter(4), enter(5)
invite(c, d)
CnR.bankOpen = true
Mock.fire(4, "cnr:rob:start", id)
Mock.fire(1, "cnr:job:reach")
assert(not c.rob and a.job and a.loot == 0)
hold(bank.time - 1000, a, b)
assert(a.loot == 0 and b.loot == 0)
hold(1500, a, b)
local cut = a.loot
assert(cut == b.loot and cut >= bank.min // 2 and cut <= bank.max // 2)
assert(not Mock.last(3, "cnr:alarm")[2] and a.job.kind == "delivery")
local money = a.money
pos(a, docks)
assert(CnR.near(a, vault, Config.robbery.radius), "skok pozycji odrzucony")
Mock.run(math.ceil(a.job.minTime) - 2000)
pos(a, docks)
Mock.fire(1, "cnr:job:reach")
Mock.run(Config.tick)
assert(CnR.near(a, docks, Config.job.radius) and a.job and a.loot == cut, "za szybki dojazd")
Mock.run(2500)
Mock.fire(1, "cnr:job:reach")
assert(not a.job and a.loot == cut + cfg.bonus and a.money == money and a.xp >= bank.xp)
hold(cfg.delivery, a, b, c, d)
assert(not b.job and b.loot == cut and b.xp == 0, "po terminie tylko łup")
Mock.fire(4, "cnr:heist")
assert(not c.job and not c.cooldowns.heist, "przerwa serwera")

-- Przeskok zegara bez uruchamiania zdarzeń świata.
Mock.now = a.cooldowns.heist - cfg.playerCooldown + cfg.cooldown
Mock.builtin("playerDisconnect", 1)
a = enter(1, "civ", "login")
invite(b, a)
pos(b, vault)
Mock.fire(1, "cnr:heist")
assert(not a.job and a.cooldowns.heist > Mock.now, "przerwa konta po powrocie")
pos(c, vault) pos(d, vault) pos(cop, vault)
Mock.fire(4, "cnr:heist")
assert(c.job and d.job)
assert(CnR.pairReady("bounty", c, cop))
local before = cop.money
hold(Config.rewardCooldown, c, d, cop)
Mock.fire(3, "cnr:arrest:start", 4)
hold(Config.police.arrestTime + Config.tick, c, d, cop)
assert(CnR.able(c) and not c.job and cop.money == before, "zabicie blokuje też odwrotny areszt")
assert(d.job and CnR.vaultId)
Mock.fire(5, "cnr:med:down")
assert(not d.job and not CnR.vaultId and not Mock.last(3, "cnr:alarm")[2])

Mock.now = a.cooldowns.heist
pos(a, vault) pos(b, vault)
Mock.fire(2, "cnr:heist")
assert(a.job and b.job)
local old = a.loot
hold(bank.time + 500, a, b)
assert(a.loot > old)
Mock.fire(1, "cnr:party:leave")
assert(not a.job and a.loot == old and b.job, "rozpad ekipy nie przerywa pozostałemu")
Mock.builtin("playerDisconnect", 2)
b = enter(2, "civ", "login")
assert(not b.job and b.loot == cut, "wyjście nie zapisuje niedostarczonego udziału")
Mock.now = b.cooldowns.heist
local e, f = enter(6), enter(7)
invite(e, f)
Mock.fire(6, "cnr:heist")
assert(e.job and f.job)
Mock.run(Config.pos.maxAge + Config.tick)
assert(not CnR.vaultId and not e.job and not f.job and e.loot + f.loot == 0, "pusty bank")
pos(b, vault)
CnR.bankOpen = true
Mock.fire(2, "cnr:rob:start", id)
assert(b.rob, "zwykły napad podczas zdarzenia nadal działa")
