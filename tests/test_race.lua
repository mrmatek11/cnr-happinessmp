Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police",
  "shared/text_medic", "shared/text_work", "shared/text_party", "shared/text_progress", "shared/text_achievements",
  "shared/text_race", "server/core", "server/sha256", "server/data", "server/role", "server/account", "server/progress", "server/achievements",
  "server/party", "server/police", "server/robbery", "server/medic", "server/director", "server/case", "server/work")
local activity
CnR.addActivity = function(kind, fits, start, running)
  activity = { kind = kind, fits = fits, start = start, running = running }
end
Mock.load("server/race")

Config.daily.first = {} -- bez kursu na start
local cfg = Config.race
local overtime = cfg.overtime
cfg.overtime = 3600000 -- w testach zawodnicy jadą po kolei, nie naraz
Config.event.kinds = { "hot" } -- znaleźne za walizkę na trasie zmieniałoby kwoty

local function auth(n, action)
  Mock.now = Mock.now + 1000
  Mock.fire(n, "cnr:join", "rs" .. n, "pl")
  Mock.fire(n, "cnr:auth", action or "register", "tajne123")
  local p = CnR.players[n]
  assert(p.account)
  p.role = "civ"
  CnR.allowTeleport(p, Config.spawn.x, Config.spawn.y, Config.spawn.z)
  return p
end

local function said(p, key, from)
  local prefix = CnR.t("pl", key, 0, 0, 0, 0, 0):sub(1, 12)
  for i = from or 1, #Mock.chat do
    if Mock.chat[i].id == p.id and Mock.chat[i].text:sub(1, 12) == prefix then return true end
  end
  return false
end

local function at(p, spot)
  CnR.allowTeleport(p, spot.x, spot.y, spot.z)
  p.onFoot = false
end

local function fire(p, name)
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(p.id, name)
end

-- cel z ostatniego cnr:race; nil po wyjściu z wyścigu
local function target(p)
  local e = Mock.last(p.id, "cnr:race")
  if e and e[1] ~= "" then return { x = e[2], y = e[3], z = e[4] } end
end

-- czas płynie, a podani gracze stoją tam, gdzie stali, i nadal wysyłają pozycję
local function stay(players, ms)
  repeat
    for _, p in ipairs(players) do CnR.allowTeleport(p, p.pos.x, p.pos.y, p.pos.z) end
    local step = math.min(ms, 1000)
    Mock.run(step)
    ms = ms - step
  until ms <= 0
end

local function step(p)
  local t = assert(target(p))
  Mock.now = Mock.now + math.ceil(CnR.distance(p.pos, t) / Config.job.maxSpeed * 1000)
  at(p, t)
  Mock.run(Config.tick)
end

local function drive(p)
  for _ = 1, cfg.checkpointsMax + 1 do
    if not target(p) then return end
    step(p)
  end
  assert(not target(p))
end

local function money(p, amount)
  if p.money ~= amount then assert(CnR.addMoney(p, amount - p.money)) end
end

local function bank() -- konta razem z tym, co należne
  return Database.Select("SELECT (SELECT SUM(money) FROM accounts) + (SELECT IFNULL(SUM(amount), 0) FROM owed) AS n", {})[1].n
end

-- ci gracze na starcie, zapisani i po odliczaniu
local function enter(players)
  for _, p in ipairs(players) do
    money(p, 1000)
    p.cooldowns.race, p.cooldowns["race:solo"] = nil, nil
  end
  local first = players[1]
  at(first, Config.spawn)
  fire(first, "cnr:race")
  assert(first.race, "otwarcie")
  local start = target(first)
  for i = 2, #players do
    at(players[i], Config.spawn)
    fire(players[i], "cnr:race")
    assert(players[i].race)
  end
  for _, p in ipairs(players) do at(p, start) end
  return start
end

local function begin(players)
  enter(players)
  stay(players, cfg.join + cfg.countdown + 1000)
  for _, p in ipairs(players) do assert(p.race and Mock.last(p.id, "cnr:race")[1] == "cp", "start") end
  local places = {}
  for _, p in ipairs(players) do
    local hud = Mock.ui(p.id, "race")
    assert(hud.of == #players and hud.cp == 0 and hud.cps >= cfg.checkpointsMin, "HUD na starcie")
    places[hud.place] = true
  end
  assert(#places == #players, "każde miejsce raz")
end

local function expire()
  Mock.run(30 * Config.minute)
end

local a, b, c, d = auth(1), auth(2), auth(3), auth(4)

-- zapisy: kasa, za późno, zajętość, rezygnacja przed startem
money(a, cfg.fee - 1)
at(a, Config.spawn)
fire(a, "cnr:race")
assert(not a.race and said(a, "no_money"))
local total
money(a, 1000)
money(b, 0)
money(c, 1000)
money(d, 1000)
total = bank()
at(a, Config.spawn)
fire(a, "cnr:race")
assert(a.race and a.money == 1000 - cfg.fee and bank() == total)
at(b, Config.spawn)
fire(b, "cnr:race")
assert(not b.race and said(b, "no_money"))
fire(a, "cnr:race")
assert(a.money == 1000 - cfg.fee, "drugi raz się nie płaci")
Mock.now = Mock.now + Config.job.cooldown
Mock.fire(1, "cnr:job:start", "truck")
assert(not a.job and said(a, "race_busy"), "bez zadań w wyścigu")
at(c, Config.spawn)
fire(c, "cnr:race")
fire(c, "cnr:race:quit")
assert(not c.race and c.money == 1000 and Mock.last(3, "cnr:race")[1] == "")
fire(c, "cnr:race")
assert(c.race, "po rezygnacji w czasie zapisów można wrócić")
a.onFoot, c.onFoot = true, true
stay({ a, c }, cfg.join + 1000)
at(d, Config.spawn)
fire(d, "cnr:race")
assert(not d.race and said(d, "race_late") and d.money == 1000)
-- nikt nie dojechał na start: wpisowe wraca
stay({ a, c }, 1000)
stay({ a, c }, cfg.gather + cfg.countdown + 2000)
assert(not a.race and not c.race and a.money == 1000 and c.money == 1000 and said(a, "race_missed"))
assert(bank() == total)

-- kolejność i dokładne wypłaty: 4 zawodników, 60/30/10, reszta dla pierwszego
begin({ a, b, c, d })
total = bank()
for _, p in ipairs({ c, a, d, b }) do drive(p) end
local pot = 4 * cfg.fee
assert(c.money == 1000 - cfg.fee + pot - pot * 30 // 100 - pot * 10 // 100, c.money)
assert(a.money == 1000 - cfg.fee + pot * 30 // 100)
assert(d.money == 1000 - cfg.fee + pot * 10 // 100)
assert(b.money == 1000 - cfg.fee and bank() == total)
assert(said(b, "race_checkpoint") and said(b, "race_result"))

-- 3 zawodników: 70/30; 2: zwycięzca bierze wszystko
cfg.fee = 333
local from = #Mock.chat + 1
begin({ a, b, c })
drive(b)
drive(c)
drive(a)
local results = {}
for i = from, #Mock.chat do
  if Mock.chat[i].text:find("na mecie", 1, true) then results[Mock.chat[i].id] = true end
end
assert(results[a.id] and results[b.id] and not results[d.id], "wynik tylko dla uczestników")
pot = 3 * 333
assert(b.money == 1000 - 333 + pot - pot * 30 // 100 and c.money == 1000 - 333 + pot * 30 // 100 and a.money == 667)
begin({ a, b })
drive(b)
drive(a)
assert(b.money == 1333 and a.money == 667)
cfg.fee = 200

-- rezygnacja w trasie przepada, pula trafia do jedynego na mecie
begin({ a, b, c, d })
step(b)
fire(b, "cnr:race:quit")
assert(b.money == 800)
drive(a)
expire()
assert(a.money == 1000 - cfg.fee + 4 * cfg.fee and b.money == 800 and c.money == 800 and d.money == 800)

-- nikt nie dojechał przed limitem: wpisowe wraca wszystkim, także temu, kto zrezygnował
begin({ a, b, c })
fire(c, "cnr:race:quit")
assert(c.money == 800)
expire()
assert(a.money == 1000 and b.money == 1000 and c.money == 1000 and not a.race and said(a, "race_cancelled"))

-- za szybko: wypada i nie wygrywa; pieszo punkt się nie liczy
begin({ a, b })
local t = target(a)
at(a, t)
a.onFoot = true
Mock.run(Config.tick)
assert(a.race and target(a).x == t.x, "pieszo")
at(a, t)
Mock.run(Config.tick)
assert(not a.race and said(a, "race_too_fast") and a.money == 800)
drive(b)
assert(b.money == 1000 + cfg.fee)

-- śmierć i więzienie: przed startem zwrot, po starcie przepada
enter({ a, b, c })
CnR.setDead(a, true)
assert(not a.race and a.money == 1000)
CnR.setDead(a, false)
CnR.jail(b, 1000)
Mock.run(Config.tick)
assert(not b.race and b.money == 1000)
b.cooldowns.jail = nil
expire()
begin({ a, b, c })
CnR.setDead(a, true)
CnR.jail(b, 1000)
CnR.reset(b)
assert(not a.race and not b.race and a.money == 800 and b.money == 800)
CnR.setDead(a, false)
b.cooldowns.jail = nil
drive(c)
assert(c.money == 1000 - cfg.fee + 3 * cfg.fee)
-- rozpoczęte zadanie albo napad też
begin({ a, b })
a.job = { kind = "vault", heist = true, startedAt = Mock.now }
Mock.run(Config.tick)
assert(not a.race)
a.job = nil
drive(b)

-- solo: wpisowe wraca, mała nagroda serwera raz na soloCooldown
begin({ a })
assert(a.money == 1000)
drive(a)
assert(a.money == 1000 + cfg.solo)
local ready = a.cooldowns["race:solo"]
enter({ a })
a.cooldowns["race:solo"] = ready
stay({ a }, cfg.join + cfg.countdown + 1000)
drive(a)
assert(a.money == 1000, "przerwa solo")
-- drugi odpadł na starcie: nie ma puli, otwierający sam nie zarabia na cudzym wpisowym
enter({ a, b })
b.onFoot = true
stay({ a, b }, cfg.join + cfg.gather + cfg.countdown + 2000)
assert(a.race and not b.race and b.money == 1000 and a.money == 1000)
drive(a)
assert(a.money == 1000 + cfg.solo and b.money == 1000)

-- wyjście z gry: przed startem zwrot, a nagroda i zwrot dla nieobecnego czekają na logowanie
enter({ a, b })
Mock.builtin("playerDisconnect", 2)
b = auth(2, "login")
assert(b.money == 1000)
begin({ a, b, c })
total = bank()
drive(b)
Mock.builtin("playerDisconnect", 2)
drive(c)
drive(a)
assert(bank() == total)
b = auth(2, "login")
assert(b.money == 1000 - cfg.fee + 3 * cfg.fee - 3 * cfg.fee * 30 // 100 and bank() == total)
-- wyjście i powrót w trakcie nie oddaje wpisowego
begin({ a, b })
Mock.builtin("playerDisconnect", 2)
b = auth(2, "login")
assert(b.money == 800)
fire(b, "cnr:race")
assert(not b.race)
drive(a)
assert(a.money == 1000 + cfg.fee and b.money == 800)
-- restart serwera w środku wyścigu: zostaje wiersz w owed, wraca przy logowaniu
money(d, 0)
CnR.setOwed(d.account, cfg.fee)
Mock.builtin("playerDisconnect", 4)
d = auth(4, "login")
assert(d.money == cfg.fee)

-- poprawione miejsce z trasy: wyścig odwołany, wpisowe wraca
begin({ a, b })
local moved
for _, place in ipairs(Config.places) do
  if place.x == target(a).x and place.y == target(a).y then moved = place end
end
CnR.stopPlaceWork(moved)
assert(not a.race and not b.race and a.money == 1000 and b.money == 1000)

-- reżyser: bez wpisowego, nagroda serwera z limitem na parę
assert(activity.kind == "race" and not activity.fits({ civ = 1 }) and activity.fits({ civ = 2 }))
local function directed()
  for _, p in ipairs({ a, b, c, d }) do
    money(p, 0)
    p.movedAt = Mock.now
    at(p, Config.spawn)
  end
  assert(not activity.running() and activity.start(Mock.now) and activity.running())
  assert(not activity.start(Mock.now))
  for _, p in ipairs({ a, b, c }) do
    fire(p, "cnr:race")
    assert(p.race and p.money == 0)
  end
  local start = target(a)
  for _, p in ipairs({ a, b, c }) do at(p, start) end
  stay({ a, b, c }, cfg.join + cfg.countdown + 1000)
  drive(a)
  drive(b)
  drive(c)
  assert(not activity.running())
end
Mock.now = Mock.now + Config.pairCooldown
directed()
assert(a.money == cfg.prize - cfg.prize * 30 // 100 and b.money == cfg.prize * 30 // 100 and c.money == 0)
Mock.now = Mock.now + Config.pairCooldown
local crowd = CnR.crowd
CnR.crowd = function() return 1.5 end
directed() -- godzina zdarzeń: większa nagroda i taka sama w ogłoszeniu
CnR.crowd = crowd
local prize = math.floor(cfg.prize * 1.5)
assert(a.money + b.money == prize)
local offered = false
for _, line in ipairs(Mock.chat) do offered = offered or line.text:find("$" .. prize, 1, true) ~= nil end
assert(offered, "ogłoszona kwota")
directed() -- ta sama para: zwycięzca nic nie dostaje
assert(a.money == 0)

-- nagroda serwera: kolega, który tylko stoi, jej nie daje, a po dogrywce nie blokuje następnego wyścigu
local function pair(second)
  for _, p in ipairs({ a, b }) do
    money(p, 0)
    p.movedAt = Mock.now
    at(p, Config.spawn)
  end
  assert(activity.start(Mock.now))
  fire(a, "cnr:race") fire(b, "cnr:race")
  local start = target(a)
  at(a, start) at(b, start)
  stay({ a, b }, cfg.join + cfg.countdown + 1000)
  drive(a)
  if second then drive(b) end
end
Mock.now = Mock.now + Config.pairCooldown
cfg.overtime = overtime
pair()
assert(b.race and Mock.last(2, "cnr:race")[5] <= overtime and a.money == 0)
stay({ a, b }, overtime + Config.tick)
assert(not activity.running() and not b.race and a.money == cfg.solo and b.money == 0)
cfg.overtime = 3600000
Mock.now = Mock.now + cfg.soloCooldown
local ip = Player.GetIP
Player.GetIP = function() return "1.2.3.4" end
pair(true)
assert(a.money == cfg.solo and b.money == 0, "drugie konto z tego samego IP")
Player.GetIP = ip
pair(true)
assert(a.money == cfg.prize, "prawdziwy rywal")

-- szybkie auto: punkt leży między dwiema pozycjami, żadna nie jest w kole
begin({ a, b })
local cp = target(a)
Mock.now = Mock.now + math.ceil(CnR.distance(a.pos, cp) / Config.job.maxSpeed * 1000)
CnR.allowTeleport(a, cp.x - 35.0, cp.y, cp.z)
Mock.now = Mock.now + Config.pos.interval
Mock.fire(1, "cnr:pos", cp.x + 35.0, cp.y, cp.z, false)
assert(not CnR.near(a, cp, cfg.radius) and a.race.next == 2)
Mock.run(Config.tick)
assert(a.race.next == 3, "punkt przejechany między pozycjami")
assert(Mock.ui(1, "race").place == 1 and Mock.ui(1, "race").cp == 1 and Mock.ui(2, "race").place == 2, "HUD po punkcie")
fire(a, "cnr:race:quit") fire(b, "cnr:race:quit")
assert(not Mock.ui(1, "race").of, "HUD znika")
Mock.run(Config.tick)

-- stałe trasy: z każdego miejsca da się ją ułożyć, zawsze tę samą
local function near(p) Mock.now = Mock.now + 1000 return CnR.nearRecord(p) end
for i, place in ipairs(Config.places) do
  if not place.disabled and not place.inside then
    at(a, place)
    assert(near(a) or place.kind == "yard" or place.noRace, "brak trasy z miejsca " .. i)
  end
end
-- rekord: pierwszy cicho, lepszy ogłoszony wszystkim, gorszy nic nie zmienia
Database.Execute("DELETE FROM race_records", {})
at(a, Config.spawn)
assert(near(a).name == "")
local function solo(p, wait)
  begin({ p })
  local route = {}
  Mock.now = Mock.now + wait
  while target(p) do
    route[#route + 1] = target(p).x
    step(p)
  end
  return table.concat(route, " ")
end
from = #Mock.chat + 1
local track = solo(a, 20000)
assert(said(a, "race_first_record", from) and not said(b, "race_new_record", from))
at(a, Config.spawn)
local first = near(a)
assert(first.name == a.name)
assert(solo(b, 0) == track, "ta sama trasa")
assert(said(a, "race_new_record", from) and said(b, "race_record", from))
at(a, Config.spawn)
assert(near(a).name == b.name and tonumber(near(a).time) < tonumber(first.time))
from = #Mock.chat + 1
solo(a, 20000)
at(a, Config.spawn)
assert(near(a).name == b.name and not said(a, "race_new_record", from))

-- nikt się nie zapisał: znika po czasie na zapisy
a.movedAt = Mock.now
at(a, Config.spawn)
assert(activity.start(Mock.now))
Mock.run(cfg.join + 1000)
assert(not activity.running())

-- Brak zapisu wpisowego nie obciąża konta ani nie zużywa przerwy.
local realExecute = Database.Execute
Database.Execute = function(sql, params)
  if sql:find("INSERT OR REPLACE INTO owed", 1, true) then return 0 end
  return realExecute(sql, params)
end
at(a, Config.spawn)
a.cooldowns.race = nil
money(a, 1000)
fire(a, "cnr:race")
assert(not a.race and not a.cooldowns.race and a.money == 1000 and not activity.running())
Database.Execute = realExecute

-- Błąd zatwierdzenia po mecie: żadne wpisowe nie wraca przy logowaniu przed ponowieniem.
begin({ a, b })
drive(a)
local execute = Database.Execute
Database.Execute = function(sql, params)
  if sql == "COMMIT" then error("brak miejsca") end
  return execute(sql, params)
end
drive(b)
assert(a.money == 800 and b.money == 800)
Database.Execute = execute
CnR.collectRace(b)
assert(b.money == 800 and not activity.start(Mock.now))
Mock.run(cfg.retry + Config.tick)
assert(a.money == 1200 and b.money == 800)
CnR.collectRace(a)
assert(a.money == 1200)

-- klient: komendy, znacznik i rysowanie tylko zgodnie z definicjami natywów
if DEFS then
  dofile(ROOT .. "/tests/mock_client.lua")
  Client.reset()
  Client.natives.GetCharCoordinates = function() return 0.0, 0.0, 0.0 end
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_race", "client/main")
  CnR.ui, CnR.timer = function() end, function() end
  Mock.load("client/race")
  CnR.spawned = true
  Mock.builtin("scriptInit")
  Mock.builtin("chatCommand", "/race")
  Mock.builtin("chatCommand", "/race quit")
  assert(Client.count(Client.sent, "cnr:race") == 1 and Client.count(Client.sent, "cnr:race:quit") == 1)
end

---------------------------------------------------------------- klient: helikopter wyklucza dopiero po starcie
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
local heli = true
Client.natives.IsCharInAnyHeli = function() return heli end
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_race", "client/main", "client/ui", "client/race")
Mock.builtin("scriptInit")
local function quits() return (Client.count(Client.sent, "cnr:race:quit")) end
Mock.fire(0, "cnr:race", "start", 500.0, 0.0, 0.0, 60000)
Mock.run(2000)
assert(quits() == 0)
heli = false
Mock.fire(0, "cnr:race", "cp", 500.0, 0.0, 0.0, 60000)
Mock.run(2000)
assert(quits() == 0)
heli = true
Mock.run(2000)
assert(quits() == 1 and Client.said(CnR.t(CnR.lang, "race_no_heli")))
