-- Drift po stronie serwera: granica punktów, limity wypłat, rekordy, konkurs i driftowozy w salonie.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_work", "shared/text_progress",
  "shared/text_achievements", "shared/text_director", "shared/text_drift", "server/core", "server/sha256", "server/data", "server/role",
  "server/account", "server/progress", "server/achievements", "server/party")
local activity
CnR.addActivity = function(kind, fits, start, running, stop)
  activity = { kind = kind, fits = fits, start = start, running = running, stop = stop }
end
CnR.crowd = function() return 1 end
CnR.bonus = function() return 1 end
Mock.load("server/drift", "server/shop")
Config.levelReward, Config.daily.first, Config.daily.groups = 0, {}, {}
Config.achievements.tiers = { { goal = 1000, groupGoal = 1000, money = 0, xp = 0 } }

local cfg = Config.drift
for _, lang in ipairs({ "pl", "en" }) do
  for _, key in ipairs({ "daily_drift", "ach_drift" }) do
    assert(CnR.allTexts(lang)[key]:find(tostring(cfg.goalScore), 1, true), "liczba w tekście jak w configu: " .. key)
  end
end

local did = 0
local realDid = CnR.did
CnR.did = function(player, kind) if kind == "drift" then did = did + 1 end return realDid(player, kind) end

local function enter(n)
  Mock.now = Mock.now + 1000
  Mock.fire(n, "cnr:join", "rs" .. n, "pl")
  Mock.fire(n, "cnr:auth", "register", "tajne123")
  local p = CnR.players[n]
  p.role = "civ"
  CnR.allowTeleport(p, 0, 0, 0)
  p.onFoot, Mock.log = false, nil -- pierwsze konto zostawia w logu ostrzeżenie o haśle
  return p
end
-- przejazd: pozycja co sekundę, z podaną prędkością; na końcu zgłoszenie punktów
local function slide(p, points, seconds, speed, foot)
  Mock.now = Mock.now + 1000
  p.pos.at = Mock.now
  Mock.fire(p.id, "cnr:drift:start")
  for _ = 1, seconds do
    Mock.run(1000)
    Mock.fire(p.id, "cnr:pos", p.pos.x + (speed or 15), p.pos.y, p.pos.z, foot or false)
  end
  Mock.sent = {}
  Mock.fire(p.id, "cnr:drift:stop", points)
  assert(not Mock.log, Mock.log)
  return Mock.ui(p.id, "driftEnd")
end
local function said(p, text)
  local n = 0
  for _, c in ipairs(Mock.chat) do if c.id == p.id and c.text:find(text, 1, true) then n = n + 1 end end
  return n
end

local a = enter(1)
local money = a.money
local r = assert(slide(a, 400, 4))
assert(r.score == 400 and r.best and r.money == math.floor(400 * cfg.money) and r.xp == math.floor(r.money * cfg.xp))
assert(a.money == money + r.money and a.xp == r.xp and did == 0, "słabe combo nie liczy się do osiągnięcia")

-- przerwa: wynik i rekord są, pieniędzy nie ma
money = a.money
r = slide(a, 500, 4)
assert(r.score == 500 and r.best and r.note == "wait" and a.money == money)
assert(not slide(a, 450, 4).best, "gorszy nie jest rekordem")

-- kłamstwo o punktach kończy się na granicy z czasu serwera
Mock.now = Mock.now + cfg.cooldown
r = slide(a, 1000000000, 10)
assert(r.score == cfg.rate * 10 * math.min(cfg.maxMult, 1 + 10000 // cfg.step), r.score)
assert(r.money == math.min(cfg.maxMoney, math.floor(r.score * cfg.money)) and did == 1)
Mock.now = Mock.now + cfg.cooldown
r = slide(a, 1000000000, 300)
assert(r.score == cfg.rate * cfg.maxTime // 1000 * cfg.maxMult and r.money == cfg.maxMoney, "stare combo nie rośnie bez końca")

-- odrzucone bez śladu: w miejscu, za krótko, pieszo, bez startu, ranny, za mało punktów
money = a.money
Mock.now = Mock.now + cfg.cooldown
assert(not slide(a, 5000, 10, 1), "obracanie się w miejscu")
assert(not slide(a, 5000, 2), "za krótko")
assert(not slide(a, 5000, 6, 15, true), "pieszo")
a.onFoot = false
Mock.now = Mock.now + 1000
Mock.fire(1, "cnr:drift:stop", 5000)
assert(not Mock.ui(1, "driftEnd"), "bez startu")
assert(not slide(a, cfg.minScore - 1, 6) and not slide(a, "5000", 6), "zła liczba")
a.dead = true
assert(not slide(a, 5000, 6))
a.dead = false
Mock.fire(1, "cnr:drift:start")
CnR.reset(a)
assert(not a.drift, "śmierć i areszt kasują combo")
Mock.now = Mock.now + 1000
a.pos.at = Mock.now
Mock.fire(1, "cnr:drift:start")
assert(a.drift)
Mock.fire(1, "cnr:drift:cancel")
assert(not a.drift, "przerwane combo blokuje nitro i zamówienie auta")
assert(a.money == money)

-- teleport w trakcie nie udaje drogi
Mock.now = Mock.now + 1000
a.pos.at = Mock.now
Mock.fire(1, "cnr:drift:start")
Mock.run(1000)
CnR.allowTeleport(a, 5000, 0, 0)
Mock.run(3000)
Mock.sent = {}
Mock.fire(1, "cnr:drift:stop", 5000)
assert(not Mock.ui(1, "driftEnd"), "teleport")
CnR.allowTeleport(a, 0, 0, 0)

-- limit godzinowy konta, także po ponownym wejściu
local paid = 0
for _ = 1, 20 do
  CnR.allowTeleport(a, 0, 0, 0)
  Mock.now = Mock.now + cfg.cooldown
  r = slide(a, 1000000000, 20)
  paid = paid + r.money
  if r.note == "limit" then break end
end
assert(r.note == "limit" and r.money == 0 and paid <= cfg.hourMoney)
local account = a.account
Mock.builtin("playerDisconnect", 1)
Mock.now = Mock.now + 5000
Mock.fire(1, "cnr:join", "rs1", "pl")
Mock.fire(1, "cnr:auth", "login", "tajne123")
a = CnR.players[1]
assert(a.account == account)
a.role, a.onFoot = "civ", false
CnR.allowTeleport(a, 0, 0, 0)
Mock.now = Mock.now + cfg.cooldown
assert(slide(a, 1000000000, 20).note == "limit", "wyjście nie zeruje limitu")
Mock.now = Mock.now + 3600000
assert(slide(a, 1000000000, 20).money == cfg.maxMoney, "po godzinie znowu płaci")

-- rekordy
local b = enter(2)
CnR.allowTeleport(b, 0, 100, 0)
assert(slide(b, 700, 6).score == 700)
local board = CnR.driftBoard(b)
assert(board.best == 700 and #board.top == 2 and board.top[1].name == "nick1" and board.top[2].score == 700)
Mock.now = Mock.now + 1000
Mock.fire(2, "cnr:drift:info")
assert(said(b, "Twój najlepszy drift: 700") == 1 and said(b, "2. nick2: 700") == 1)

-- konkurs: najlepsze combo, ale tylko przy rywalu spoza ekipy i z innego adresu
assert(activity.kind == "drift" and not activity.fits({ total = 1 }) and activity.fits({ total = 2 }))
local function contest(...)
  assert(activity.start(Mock.now) and activity.running())
  assert(Mock.ui(2, "timer").key == "drift")
  for _, run in ipairs({ ... }) do
    CnR.allowTeleport(run[1], 0, 0, 0)
    slide(run[1], run[2], 8)
  end
  local before = { a.money, b.money }
  Mock.run(cfg.contest.time)
  assert(not activity.running() and Mock.ui(2, "timer").ms == 0)
  return a.money - before[1], b.money - before[2]
end
local wonA, wonB = contest({ a, 600 }, { b, 900 }, { a, 500 })
assert(wonA == 0 and wonB == cfg.contest.money and said(a, "nick2 wygrywa konkurs driftu: 900") == 1)
wonA, wonB = contest({ a, 600 })
assert(wonA == 0 and wonB == 0 and said(a, "bez zwycięzcy") == 1, "samemu nie ma nagrody")
local ip = Player.GetIP
Player.GetIP = function() return "10.0.0.1" end
wonA, wonB = contest({ a, 600 }, { b, 900 })
assert(wonA == 0 and wonB == 0, "ten sam adres")
Player.GetIP = ip

-- ten sam model pod dwoma kluczami: kupno, przywołanie i sprzedaż osobno
function CnR.inChase() return false end
a.level = 30
CnR.addMoney(a, 100000)
money = a.money
CnR.allowTeleport(a, Config.base.x, Config.base.y, Config.base.z)
local function deal(event, ...)
  Mock.now = Mock.now + 60000
  a.pos.at = Mock.now
  Mock.sent = {}
  Mock.fire(1, event, ...)
end
deal("cnr:car:buy", "futo", Config.carColours[1][1])
deal("cnr:car:buy", "drift_futo", Config.carColours[2][1])
assert(#CnR.carsOf(a) == 2 and a.money == money - Config.cars.futo.price - Config.cars.drift_futo.price)
deal("cnr:car:call", "drift_futo")
Mock.waitCar(a)
local spawn = Mock.last(1, "cnr:car:spawn")
assert(spawn[1] == "FUTO" and spawn[2] == Config.carColours[2][1] and spawn[3] == "drift_futo")
deal("cnr:car:sell", "futo")
assert(#CnR.carsOf(a) == 1 and CnR.carsOf(a)[1].car_key == "drift_futo" and Mock.last(1, "cnr:car:sold")[1] == "futo")
