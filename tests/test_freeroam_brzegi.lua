-- Brzegi freeroam: złe dane, dwóch graczy naraz, śmierć/więzienie, wyjście, jedna wypłata i zapis na resourceStop.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police", "shared/text_medic",
  "shared/text_work", "shared/text_service", "shared/text_party", "shared/text_progress", "shared/text_achievements",
  "shared/text_freeroam", "shared/text_drift", "server/core", "server/sha256", "server/data", "server/role",
  "server/account", "server/progress", "server/achievements", "server/party", "server/police", "server/robbery",
  "server/medic", "server/case", "server/director", "server/work", "server/shop", "server/service", "server/freeroam")
Config.levelReward, Config.levelBonus, Config.event.kinds = 0, 0, {}
CnR.bonus = function() return 1 end
Config.daily.first, Config.daily.groups = {}, {}
Config.achievements.tiers = { { goal = 1000, groupGoal = 1000, money = 0, xp = 0 } }
local function enter(n)
  Mock.fire(n, "cnr:join", "rs" .. n, "pl"); Mock.fire(n, "cnr:auth", "register", "tajne123")
  local p = CnR.players[n]; p.role, p.onFoot, p.speed, Mock.log = "civ", true, 0, nil
  return p
end
local function at(p, x, y, z) if type(x) == "table" then x, y, z = x.x, x.y, x.z end CnR.allowTeleport(p, x, y, z) end
local function fire(p, name, ...) Mock.now = Mock.now + 5000; if p.pos then p.pos.at = Mock.now end; Mock.fire(p.id, name, ...) end
local function said(p, key, ...) local text, n = CnR.t("pl", key, ...), 0; for _, c in ipairs(Mock.chat) do if c.id == p.id and c.text == text then n = n + 1 end end return n end
-- jeden wolny punkt jako jedyna skrytka dnia, żeby test zależał tylko od Config
local place
for _, pl in ipairs(Config.places) do
  if not pl.disabled and not pl.inside and not pl.atBase and pl.kind ~= "base" then place = place or pl; if place ~= pl then pl.disabled = true end end
end
local a, b, c, d = enter(1), enter(2), enter(3), enter(4)
-- złe dane od gracza: nadmiarowe argumenty, brak pozycji i zła pozycja
local ma = a.money
fire(a, "cnr:stash", 1, 2, 3); assert(said(a, "work_no_pos") == 0 and a.money == ma, "nadmiarowy argument odrzucony")
fire(a, "cnr:stash"); assert(said(a, "work_no_pos") == 1 and a.money == ma, "bez pozycji bez wypłaty")
fire(a, "cnr:pos", "x", 0.0, 0.0, true); assert(not a.pos and a.money == ma and not Mock.log, "zła pozycja odrzucona")
-- mug: nagroda raz i to samo miejsce bez drugiej wypłaty
at(a, 9000, 9000, 0.0); local loot, xp0 = a.loot, a.xp
fire(a, "cnr:mug", 123); assert(a.loot == loot and a.xp == xp0, "nadmiarowe dane do mug odrzucone")
fire(a, "cnr:mug"); assert(a.loot > loot and a.stars > 0 and a.xp == xp0 + Config.mug.xp, "mug płaci raz")
local cash = a.loot; fire(a, "cnr:mug")
assert(a.loot == cash and said(a, "mug_moved", Config.mug.move) == 1, "to samo miejsce bez drugiej wypłaty")
CnR.clearStars(a, true)
-- dwóch graczy naraz w tej samej skrytce, każdy dostaje nagrodę dokładnie raz
local mb, mc, xb, xc = b.money, c.money, b.xp, c.xp
at(b, place); at(c, place); Mock.run(Config.tick * 4)
local gain, xpGain = Config.stash.money + Config.stash.allMoney, Config.stash.xp + Config.stash.allXp
assert(b.money - mb == gain and c.money - mc == gain and b.xp - xb == xpGain and c.xp - xc == xpGain, "dwóch naraz po razie")
Mock.run(Config.tick * 4)
assert(b.money - mb == gain and c.money - mc == gain and b.xp - xb == xpGain, "kolejne ticki bez drugiej wypłaty")
-- śmierć i więzienie blokują mug i skrytkę
local md = d.money; at(d, place); CnR.setDead(d, true); Mock.run(Config.tick * 4)
fire(d, "cnr:mug"); assert(d.money == md and d.loot == 0 and said(d, "not_now") == 1, "martwy nic nie robi")
CnR.setDead(d, false); d.cooldowns.jail = Mock.now + Config.police.jailTime; Mock.run(Config.tick * 4)
fire(d, "cnr:mug"); assert(d.money == md and d.loot == 0 and said(d, "not_now") == 2, "więzień nic nie robi")
d.cooldowns.jail = nil
-- wyjście gracza przed tickiem skrytki nic nie płaci
at(d, place); Mock.builtin("playerDisconnect", d.id); Mock.run(Config.tick * 4)
assert(d.money == md and not CnR.players[d.id], "wyjście w trakcie bez wypłaty")
-- nieudany zapis skrytki albo premii za komplet: nic nie przepada, po powrocie bazy każda nagroda dokładnie raz
local execute = Database.Execute
for i, case in ipairs({ { "stash:", true }, { "stash:", false }, { "stash:all", true }, { "stash:all", false } }) do
  local e = enter(10 + i)
  local before, first = e.money, case[1] == "stash:all" and Config.stash.money or 0
  Database.Execute = function(sql, params)
    if sql:find("INTO daily", 1, true) and params[3]:sub(1, #case[1]) == case[1] then
      if case[2] then error("odmowa zapisu") end
      return 0
    end
    return execute(sql, params)
  end
  at(e, place); Mock.run(Config.tick * 4)
  assert(e.money - before == first, "wypłata bez zapisu")
  Database.Execute = execute
  at(e, place); Mock.run(Config.tick * 8)
  assert(e.money - before == gain, "skrytka przepadła po błędzie zapisu")
end
-- zatrzymanie zasobu zapisuje gotówkę z ręki i nie wypłaca jej drugi raz
Mock.builtin("resourceStop", "cnr")
local row = Database.Select("SELECT cash FROM accounts WHERE id = ?", { a.account })[1]
assert(row.cash == a.loot and a.loot > 0, "resourceStop zapisuje stan")
