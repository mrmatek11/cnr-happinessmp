-- Gangi: server/gang.lua na prawdziwym SQLite, trafienia z police.lua, potem client/gang.lua na udawanym kliencie.
local base = { "shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police", "shared/text_medic",
  "shared/text_party", "shared/text_progress", "shared/text_achievements", "shared/text_gang" }
Mock.load(table.unpack(base))
Mock.load("server/core", "server/data", "server/role", "server/progress", "server/achievements", "server/party", "server/gang", "server/police")
local cfg, turf = Config.gang, Config.gang.turf

local function wait(ms) Mock.now = Mock.now + (ms or 1000) end
local function send(id, name, ...) wait(); Mock.fire(id, name, ...) end
local function said(id, key, ...)
  local text, n = CnR.t("pl", key, ...), 0
  for _, m in ipairs(Mock.chat) do
    if m.id == id and m.text == text then n = n + 1 end
  end
  return n
end
local function clear() Mock.sent, Mock.chat = {}, {} end
local function one(sql, ...) return Database.Select(sql, { ... })[1] end
local function money(id) return one("SELECT money FROM accounts WHERE id = ?", id).money end
local function rank(id) local r = one("SELECT rank FROM gang_members WHERE account_id = ?", id) return r and r.rank end

local p = {}
local function enter(i)
  p[i] = Mock.join(i, "civ")
  p[i].money = money(i)
  CnR.enterProgress(p[i])
  return p[i]
end
for i = 1, 8 do
  Database.Execute("INSERT INTO accounts (name, rockstar_id, salt, hash, money, created_at, seen_at) VALUES (?, ?, '', '', ?, 0, 0)",
    { "nick" .. i, "rs" .. i, i == 3 and 100 or 20000 })
  enter(i)
end
assert(next(Mock.ui(1, "gang")) == nil, "bez gangu strona dostaje pustą tabelę")

-- założenie: nazwa, tag, pieniądze, duplikaty
local function create(id, name, tag, colour) send(id, "cnr:gang:create", name, tag, colour or "red") end
for _, name in ipairs({ "ab", ("x"):rep(21), "<b>gang</b>", "{FF0000}Wilki", "Wil\u{202E}ki", "\xff\xfeabc", "   a   ", "Гонг" }) do create(1, name, "WLK") end
assert(said(1, "gang_bad_name", 3, 20) == 8, "zła nazwa ")
for _, tag in ipairs({ "A", "ABCDE", "A B", "ŻĄ", "A-B" }) do create(1, "Wilki", tag) end
assert(said(1, "gang_bad_tag") == 5, "zły tag")
create(1, "Wilki", "WLK", "czarny")
create(3, "Biedni", "BDN")
assert(said(3, "no_money") == 1 and not p[3].gang and money(3) == 100, "brak pieniędzy")
assert(not one("SELECT 1 AS hit FROM gangs"), "nic nie powinno powstać")
create(1, "  Żółte   Wilki  ", "wlk")
assert(p[1].gang.name == "Żółte Wilki" and p[1].gang.tag == "WLK" and p[1].gangRank == 3)
assert(money(1) == 15000 and p[1].money == 15000 and rank(1) == 3, "koszt i ranga")
local ui = Mock.ui(1, "gang")
assert(ui.colour == "B41D00" and ui.level == 1 and ui.members[1].name == "nick1" and ui.members[1].online)
create(1, "Drugi", "DR"); assert(said(1, "gang_already") == 1)
create(2, "Inni", "WLK"); create(2, "Żółte wilki", "INN")
assert(said(2, "gang_taken") == 2 and money(2) == 20000, "duplikat tagu i nazwy")
do -- NOCASE w SQLite nie łączy Ł z ł
  Database.Execute("INSERT INTO gangs (name, tag, colour, created) VALUES (?, ?, ?, ?)", { "Łódź", "LDZ", "red", 0 })
  local before = said(2, "gang_taken")
  create(2, "łÓDŹ", "LDX")
  assert(said(2, "gang_taken") == before + 1 and money(2) == 20000, "polska wielkość liter")
  Database.Execute("DELETE FROM gangs WHERE tag = ?", { "LDZ" })
end
-- duplikat dopiero w zapisie: pieniądze zostają
local real = Database.Select
Database.Select = function(sql, params) return sql:find("^SELECT name, tag FROM gangs") and {} or real(sql, params) end
create(2, "Inni", "WLK")
Database.Select = real
assert(said(2, "payment_failed") == 1 and money(2) == 20000 and p[2].money == 20000 and not p[2].gang)
create(2, "Mewy", "MEW", "blue")
p[8].cooldowns.mute = Mock.now + 1e6
create(8, "Cisza", "CSZ"); assert(not p[8].gang, "wyciszony nie nada nazwy")

-- zaproszenia
local function join(boss, id)
  send(boss, "cnr:gang:invite", id)
  assert(Mock.ui(id, "ganginvite").tag == p[boss].gang.tag)
  send(id, "cnr:gang:accept")
  assert(p[id].gang == p[boss].gang and rank(id) == 1)
end
send(3, "cnr:gang:invite", 4); assert(said(3, "gang_none") == 1)
send(1, "cnr:gang:invite", 2); assert(said(1, "gang_target_busy", "nick2") == 1)
send(1, "cnr:gang:invite", 1); send(1, "cnr:gang:invite", 99); assert(said(1, "no_target") == 2)
send(1, "cnr:gang:invite", 3)
send(1, "cnr:gang:invite", 3); assert(said(1, "wait") == 1, "spam zaproszeń")
Mock.run(cfg.inviteTime + 2000)
assert(next(Mock.ui(3, "ganginvite")) == nil, "wygasłe znika ze strony")
send(3, "cnr:gang:accept"); assert(said(3, "gang_no_invite") == 1 and not p[3].gang)
wait(cfg.inviteTime); join(1, 3); join(1, 4)
local size = cfg.size
cfg.size = 3
send(1, "cnr:gang:invite", 5); assert(said(1, "gang_full") == 1)
cfg.size = size
wait(cfg.inviteTime); join(1, 5)

-- rangi: członek nic nie może, oficer zaprasza i wyrzuca tylko członków
local function member(id, name, action) send(id, "cnr:gang:member", name, action) end
clear()
send(3, "cnr:gang:invite", 6); member(3, "nick4", "kick"); member(3, "nick4", "promote")
send(3, "cnr:gang:disband", "WLK"); send(3, "cnr:gang:bank", "withdraw", 1)
assert(said(3, "gang_rank_low") == 5)
member(1, "NICK3", "promote"); assert(p[3].gangRank == 2 and rank(3) == 2, "nick bez względu na wielkość liter")
member(1, "nick3", "promote"); member(1, "nick1", "kick"); assert(said(1, "gang_no_change") == 2)
member(1, "nick2", "kick"); assert(said(1, "gang_not_member") == 1, "cudzy gang")
member(3, "nick1", "kick"); member(3, "nick4", "promote"); assert(rank(1) == 3 and rank(4) == 1)
member(1, "nick4", "promote"); member(3, "nick4", "kick"); assert(rank(4) == 2, "oficer nie wyrzuca oficera")
member(1, "nick4", "demote"); member(3, "nick4", "kick")
assert(not rank(4) and not p[4].gang and next(Mock.ui(4, "gang")) == nil and said(4, "gang_you_kicked", "Żółte Wilki") == 1)
-- zaproszenie nie przeżywa wyjścia zapraszającego, bo gang mógł w tym czasie zniknąć
wait(cfg.inviteTime); send(3, "cnr:gang:invite", 6)
CnR.players[3] = nil
send(6, "cnr:gang:accept"); assert(said(6, "gang_no_invite") == 1 and not p[6].gang and not rank(6), "zapraszający wyszedł")
CnR.players[3] = p[3]
wait(cfg.inviteTime); join(3, 4)

-- członek poza grą
Mock.builtin("playerDisconnect", 4)
assert(not Mock.ui(1, "gang").members[3].online or not Mock.ui(1, "gang").members[4].online, "nieobecny na liście")
member(1, "nick4", "promote"); assert(rank(4) == 2)
enter(4); assert(p[4].gangRank == 2 and p[4].gang == p[1].gang, "awans czeka w bazie")
Mock.builtin("playerDisconnect", 4)
member(1, "nick4", "kick"); assert(not rank(4))
enter(4); assert(not p[4].gang)

-- bank: obie strony w jednej transakcji
local gang = p[1].gang
local function bank(id, action, amount) send(id, "cnr:gang:bank", action, amount) end
local function stored() return one("SELECT bank FROM gangs WHERE id = ?", gang.id).bank end
bank(5, "deposit", 0); bank(5, "deposit", -5); bank(5, "deposit", 1.5); bank(5, "deposit", 99999)
assert(money(5) == 20000 and stored() == 0 and said(5, "no_money") == 1)
bank(5, "deposit", 8000)
assert(money(5) == 12000 and stored() == 8000 and gang.bank == 8000 and Mock.ui(1, "gang").bank == 8000)
bank(1, "withdraw", 9000); assert(said(1, "gang_bank_low", 8000) == 1)
-- dwie wypłaty naraz: drugą zatrzymuje cooldown, a nieaktualny stan w pamięci warunek w zapytaniu
wait(); Mock.fire(1, "cnr:gang:bank", "withdraw", 5000); Mock.fire(1, "cnr:gang:bank", "withdraw", 5000)
assert(money(1) == 20000 and stored() == 3000, "podwójna wypłata")
gang.bank = 8000
bank(1, "withdraw", 5000)
assert(money(1) == 20000 and p[1].money == 20000 and stored() == 3000 and said(1, "payment_failed") == 1, "wyścig wypłat")
gang.bank = 3000

-- czat gangu: zasady czatu ekipy
clear()
send(5, "cnr:gang:chat", "  {FF0000}hej  ")
assert(said(1, "gang_chat", "WLK", "nick5", "FF0000hej") == 1 and said(2, "gang_chat", "WLK", "nick5", "FF0000hej") == 0)
send(5, "cnr:gang:chat", ("ż"):rep(150)); assert(said(1, "gang_chat", "WLK", "nick5", ("ż"):rep(120)) == 1)
p[5].cooldowns.mute = Mock.now + 5000
send(5, "cnr:gang:chat", "cisza"); assert(said(1, "gang_chat", "WLK", "nick5", "cisza") == 0)
send(6, "cnr:gang:chat", "hej"); assert(said(6, "gang_none") == 1)

-- XP i poziom
local before = CnR.bonus(p[1], "rob")
CnR.addXp(p[5], cfg.levelXp - 1); assert(gang.level == 1)
CnR.addXp(p[1], 1)
assert(gang.level == 2 and gang.xp == cfg.levelXp and one("SELECT xp FROM gangs WHERE id = ?", gang.id).xp == cfg.levelXp)
assert(said(5, "gang_level_up", 2) == 1)
assert(math.abs(CnR.bonus(p[1], "rob") / before - (1 + cfg.levelBonus)) < 1e-9, "premia gangu")
CnR.addXp(p[6], 500); assert(gang.xp == cfg.levelXp, "obcy nie dodaje")

-- tereny
assert(count(6, "cnr:turf") == #turf.places and Mock.last(6, "cnr:turf")[7] == 0, "tereny raz na wejściu, bez gangu")
clear()
local id = turf.places[1]
local spot = Config.places[id]
local function put(i, x) wait(); p[i].pos = nil; Mock.fire(i, "cnr:pos", spot.x + (x or 0), spot.y, spot.z, true) end
local function stay(ms, ...) -- pozycje muszą być świeże, jak u żywego klienta
  for _ = 1, ms // 1000 do
    for _, i in ipairs({ ... }) do Mock.fire(i, "cnr:pos", spot.x, spot.y, spot.z, true) end
    Mock.run(1000)
  end
end
local function owner() local r = one("SELECT gang_id FROM turfs WHERE place = ?", id) return r and r.gang_id end
put(6); stay(turf.time + 5000, 6); assert(not owner(), "bez gangu nie ma terenu")
put(6, 500)
p[5].role = "cop"; put(5); stay(turf.time + 5000, 5); assert(not owner(), "policjant nie przejmuje")
p[5].role = "civ"; put(5, 500)
put(1); stay(turf.time // 2, 1); assert(not owner())
assert(Mock.last(1, "cnr:turf:timer")[1] <= turf.time)
put(1, 500); stay(3000); assert(Mock.last(1, "cnr:turf:timer")[1] == 0, "odejście zeruje")
put(1); stay(turf.time - 5000, 1); assert(not owner(), "liczy od nowa")
stay(8000, 1)
assert(owner() == gang.id and said(5, "turf_taken", "Żółte Wilki", CnR.t("pl", "turf_" .. id)) == 1)
local field = Mock.last(6, "cnr:turf")
assert(field[1] == id and field[5] == turf.radius and field[6] == cfg.colours[1].blip and field[7] == 0, "kolor i tryb widzą wszyscy")
assert(Mock.last(1, "cnr:turf")[7] == 2 and Mock.last(2, "cnr:turf")[7] == 1, "własny i cudzy teren")

-- sporny: nikt nie zyskuje, a różne gangi walczą bez gwiazdek
clear()
put(1); put(2); stay(turf.time + 10000, 1, 2)
assert(owner() == gang.id and said(2, "turf_contested") == 1, "sporny teren")
local function hit(a, b) Mock.canceled = false; Mock.source = a; Mock.builtin("playerDamage", b); Mock.source = nil; return Mock.canceled end
assert(not hit(1, 2) and p[1].stars == 0, "bez gwiazdek na spornym")
Mock.fire(1, "cnr:crime:report", "shooting"); assert(p[1].stars == 0)
p[2].dead = true; CnR.killed(p[2]); assert(p[1].stars == 0, "zabicie na spornym to nie morderstwo")
p[2].dead = false
put(3); assert(hit(1, 3) and hit(3, 1), "swoi się nie ranią")
p[3].role = "cop"; p[1].stars = 5; assert(not hit(3, 1), "policjant z gangu dalej łapie")
p[3].role, p[1].stars = "civ", 0; put(3, 500)
assert(CnR.linked(p[1], p[3]) and not CnR.linked(p[1], p[2]))
put(6); assert(not hit(1, 6) and p[1].stars > 0, "cywil bez gangu jest pod ochroną prawa")
p[1].stars = 0; put(6, 500)
-- przeciwnik zostaje sam i odbiera teren, właściciel dostaje ostrzeżenie
put(1, 500); stay(3000, 2); assert(said(5, "turf_attack", "Mewy", CnR.t("pl", "turf_" .. id)) == 1)
Mock.fire(2, "cnr:crime:report", "shooting"); assert(p[2].stars == 0, "chwilę po walce jeszcze sporny")
stay(turf.time + 2000, 2)
assert(owner() == p[2].gang.id and said(1, "turf_taken", "Mewy", CnR.t("pl", "turf_" .. id)) == 1)
Mock.fire(2, "cnr:crime:report", "shooting"); assert(p[2].stars > 0, "poza walką strzał to przestępstwo")
p[2].stars = 0

-- wypłata z terenu: tylko gdy ktoś z gangu gra
clear()
local mew = p[2].gang
local paidBefore = mew.bank
p[2].movedAt = Mock.now + turf.payEvery; Mock.run(turf.payEvery)
assert(mew.bank == paidBefore + turf.pay and one("SELECT bank FROM gangs WHERE id = ?", mew.id).bank == mew.bank, "wypłata")
assert(gang.bank == 3000, "bez terenu nic")
Mock.builtin("playerDisconnect", 2)
Mock.run(turf.payEvery); assert(mew.bank == paidBefore + turf.pay, "nikogo w grze, nic nie przybywa")
enter(2)

-- /place wyłącza teren
spot.disabled = true
Mock.run(1000); assert(Mock.last(1, "cnr:turf")[5] == 0)
spot.disabled = nil; Mock.run(1000)

-- ranking i podgląd
send(6, "cnr:gang", "menu")
local board = Mock.ui(6, "gangs")
assert(board.top[1].tag == "WLK" and board.top[1].members == 3 and board.top[2].turfs == 1 and #board.turfs == #turf.places)
assert(board.turfs[1].tag == "MEW" and board.turfs[2].tag == nil)
for _, mode in ipairs({ "top", "turfs", "chat" }) do send(2, "cnr:gang", mode) end
assert(said(2, "gang_top_line", 1, "Żółte Wilki", "WLK", 2, 0) == 1 and said(2, "gang_info_line", "Mewy", "MEW", 1, 0, mew.bank, 1) == 1)

-- szef nie odchodzi bez przekazania; nigdy dwóch szefów
send(1, "cnr:gang:leave"); assert(said(1, "gang_boss_stays") == 1 and rank(1) == 3)
member(1, "nick3", "boss")
assert(rank(1) == 2 and rank(3) == 3 and p[1].gangRank == 2 and p[3].gangRank == 3)
assert(one("SELECT COUNT(*) AS n FROM gang_members WHERE gang_id = ? AND rank = 3", gang.id).n == 1)
bank(1, "withdraw", 1); assert(stored() == 3000, "były szef nie wypłaca")
send(1, "cnr:gang:leave"); assert(not p[1].gang and not rank(1))

-- ponowne wczytanie z bazy: te same gangi, bank, XP i tereny
local function count(sql) return one(sql).n end
local again = {}
do
  local subs, every, wrapped = Mock.subs, CnR.every, { CnR.addXp, CnR.bonus, CnR.enterProgress }
  Mock.subs = {}
  CnR.every = function() end
  Mock.load("server/gang")
  Mock.fire(6, "cnr:gang", "menu")
  again = Mock.ui(6, "gangs")
  Mock.subs, CnR.every = subs, every
  CnR.addXp, CnR.bonus, CnR.enterProgress = table.unpack(wrapped)
end
assert(again.top[1].name == "Żółte Wilki" and again.top[1].level == 2 and again.turfs[1].tag == "MEW", "po restarcie")

-- rozwiązanie: tag jako potwierdzenie, bank do szefa, tereny wolne, zapis cały albo wcale
clear()
local bankBefore, cash = mew.bank, money(2)
send(2, "cnr:gang:disband", "WLK"); assert(said(2, "gang_disband_tag", "MEW") == 1 and p[2].gang)
mew.bank = bankBefore + 1000 -- nieaktualna pamięć: transakcja się wycofuje
send(2, "cnr:gang:disband", "mew")
assert(money(2) == cash and rank(2) == 3 and owner() == mew.id and p[2].gang, "nieudane rozwiązanie niczego nie usuwa")
mew.bank = bankBefore
send(2, "cnr:gang:disband", "mew")
assert(money(2) == cash + bankBefore and not p[2].gang and not rank(2) and not owner())
assert(count("SELECT COUNT(*) AS n FROM gangs") == 1 and Mock.last(6, "cnr:turf")[6] == turf.freeColour
  and Mock.last(6, "cnr:turf")[7] == 0)
create(2, "Mewy", "MEW"); assert(p[2].gang and p[2].gang.id ~= mew.id, "nazwa znów wolna")

-- ponowna wysyłka po zmianie składu: dołączenie, wyjście, wyrzucenie; bez wysyłki przy wyjściu z gry
local function turfSends(id)
  local n = 0
  for _, e in ipairs(Mock.sent) do
    if e.id == id and e.name == "cnr:turf" then n = n + 1 end
  end
  return n
end
clear()
join(2, 6)
assert(turfSends(6) == #turf.places and Mock.last(6, "cnr:turf")[7] == 1, "dołączenie: wszystkie tereny, cudzy")
local beforeSends = turfSends(6)
send(6, "cnr:gang:leave")
assert(turfSends(6) == beforeSends + #turf.places and Mock.last(6, "cnr:turf")[7] == 0, "wyjście: wszystkie tereny, bez gangu")
wait(cfg.inviteTime); join(2, 6)
p[6].leaving = true
beforeSends = turfSends(6)
send(2, "cnr:gang:member", "nick6", "kick")
assert(turfSends(6) == beforeSends and not p[6].gang, "wychodzącemu nic nie wysyłamy")
p[6].leaving = nil

-- każdy teren jest na dworze (albo za drzwiami od ulicy, jak Perseus z ID 1 i bank z ID 22), ma nazwę w obu językach i nie nachodzi na inny
for i, a in ipairs(turf.places) do
  assert(Config.places[a] and (a == 1 or a == 22 or not Config.places[a].inside), a)
  for _, lang in ipairs({ "pl", "en" }) do assert(CnR.allTexts(lang)["turf_" .. a], a) end
  for j = 1, i - 1 do assert(CnR.distance(Config.places[a], Config.places[turf.places[j]]) > 2 * turf.radius, a) end
end

-- klient ------------------------------------------------------------------
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load(table.unpack(base))
Mock.load("client/main", "client/ui", "client/gang")
Mock.builtin("scriptInit")
local function called(name) return Client.count(Client.calls, "Game." .. name) end
Mock.fire(0, "cnr:turf", 1, 1, 2, 3, 40, 29, 0)
Mock.fire(0, "cnr:turf", 1, 1, 2, 3, 40, 47, 0)
assert(called("AddBlipForRadius") == 2 and called("RemoveBlip") == 1 and called("ChangeBlipColour") == 2)
assert(called("AddBlipForGangTerritory") == 0 and called("AddBlipForCoord") == 0, "bez gangu tylko koło")
Mock.fire(0, "cnr:turf", 1, 1, 2, 3, 0, 1, 0); assert(called("RemoveBlip") == 2 and called("AddBlipForRadius") == 2)
Mock.fire(0, "cnr:turf:timer", 5000)

-- członek gangu: koło, pole na mapie i ikona z nazwą dla cudzego i własnego terenu
local function lastCall(name) return select(2, Client.count(Client.calls, "Game." .. name)).args end
local function ascii(s)
  local map = { ["ą"] = "a", ["ć"] = "c", ["ę"] = "e", ["ł"] = "l", ["ń"] = "n", ["ó"] = "o", ["ś"] = "s", ["ź"] = "z", ["ż"] = "z" }
  return (s:gsub("[ąćęłńóśźż]", map))
end
Client.calls = {}
Mock.fire(0, "cnr:turf", 1, 100, 200, 3, 40, 29, 1)
assert(called("AddBlipForRadius") == 1 and called("AddBlipForGangTerritory") == 1 and called("AddBlipForCoord") == 1)
local fa = lastCall("AddBlipForGangTerritory")
assert(fa[1] == 30.0 and fa[2] == 270.0 and fa[3] == 140.0 and fa[4] == 140.0 and fa[5] == 29, "pole: lewy górny róg i promień")
assert(lastCall("ChangeBlipAlpha")[2] == 150, "alpha pola")
assert(lastCall("ChangeBlipSprite")[2] == turf.sprite, "ikona terenu")
assert(lastCall("ChangeBlipNameFromAscii")[2] == ascii(CnR.t(CnR.lang, "turf_blip_take", CnR.t(CnR.lang, "turf_1"))), "nazwa cudzego")
local removes = called("RemoveBlip")
Mock.fire(0, "cnr:turf", 1, 100, 200, 3, 40, 47, 2)
assert(called("RemoveBlip") == removes + 3 and called("AddBlipForGangTerritory") == 2 and called("AddBlipForCoord") == 2, "odtworzenie kompletu")
assert(lastCall("ChangeBlipNameFromAscii")[2] == ascii(CnR.t(CnR.lang, "turf_blip_own", CnR.t(CnR.lang, "turf_1"))), "nazwa własnego")
assert(lastCall("ChangeBlipColour")[2] == 47, "kolor gangu")
removes = called("RemoveBlip")
Mock.fire(0, "cnr:turf", 1, 100, 200, 3, 0, 47, 2)
assert(called("RemoveBlip") == removes + 3 and called("AddBlipForRadius") == 2, "promień 0 sprząta komplet")
Mock.fire(0, "cnr:turf", 1, 100, 200, 3, 40, 47, 2)
Mock.fire(0, "cnr:turf", 2, 300, 400, 3, 40, 13, 1)
removes = called("RemoveBlip")
Mock.builtin("resourceStop", "cnr")
assert(called("RemoveBlip") == removes + 6, "onStop sprząta tereny")

local function command(text) Mock.builtin("chatCommand", text) end
local function lastSent(name) return select(2, Client.count(Client.sent, name)).args end
command("/gang create WLK red Nocne Wilki")
local args = lastSent("cnr:gang:create")
assert(args[1] == "Nocne Wilki" and args[2] == "WLK" and args[3] == "red")
command("/gang create WLK czerwony"); command("/gang create WLK")
assert(Client.count(Client.sent, "cnr:gang:create") == 1)
command("/gang kick Jan Kowalski"); args = lastSent("cnr:gang:member"); assert(args[1] == "Jan Kowalski" and args[2] == "kick")
command("/gang deposit 500"); args = lastSent("cnr:gang:bank"); assert(args[1] == "deposit" and args[2] == 500)
command("/gang invite 3"); assert(lastSent("cnr:gang:invite")[1] == 3)
command("/gang accept"); command("/gang leave"); assert(lastSent("cnr:gang:accept") and lastSent("cnr:gang:leave"))
command("/gang disband WLK"); assert(lastSent("cnr:gang:disband")[1] == "WLK")
command("/gang"); assert(lastSent("cnr:gang")[1] == "chat")
command("/gang top"); assert(lastSent("cnr:gang")[1] == "top")
command("/g hej  wam"); assert(lastSent("cnr:gang:chat")[1] == "hej wam")
local n = #Client.sent
command("/g"); command("/gang deposit x"); command("/gang nic"); command("/gang kick")
assert(#Client.sent == n and Client.said(CnR.t(CnR.lang, "gang_usage_chat")) and Client.said(CnR.t(CnR.lang, "help_gang")))
Mock.builtin("resourceStop", "cnr")
