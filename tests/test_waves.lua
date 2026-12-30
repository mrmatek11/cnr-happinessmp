local director
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police",
  "shared/text_medic", "shared/text_work", "shared/text_party", "shared/text_progress", "shared/text_achievements",
  "shared/text_waves", "server/core", "server/sha256", "server/data", "server/role", "server/account", "server/progress", "server/achievements",
  "server/party", "server/police", "server/robbery", "server/medic", "server/case", "server/director", "server/work", "server/heist", "server/smuggle")
CnR.addActivity = function(kind, fits, start, running)
  director = { kind = kind, fits = fits, start = start, running = running }
end
Mock.load("server/waves")

Config.daily.first = {} -- bez kursu na start
Config.levelReward = 0
local cfg = Config.waves
local function enter(n, role)
  Mock.fire(n, "cnr:join", "rs" .. n, "pl")
  Mock.fire(n, "cnr:auth", "register", "tajne123")
  local p = CnR.players[n]
  assert(p.account)
  p.role = role or "civ"
  CnR.allowTeleport(p, 0.0, 0.0, 0.0)
  return p
end

-- ms czasu gry; walk = gracz chodzi tam i z powrotem po 5 m na sekundę, w kole
local step = 0
local function play(p, ms, walk, x)
  repeat
    step = step + 1
    p.pos = { x = (x or 0.0) + (walk and step % 2 * 5.0 or 0.0), y = 0.0, z = 0.0, at = Mock.now }
    p.onFoot = true
    local d = math.min(ms, 1000)
    Mock.run(d)
    ms = ms - d
  until ms <= 0
end
local function start(p)
  p.cooldowns.waves = nil
  CnR.allowTeleport(p, 0.0, 0.0, 0.0)
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(p.id, "cnr:waves")
end
local function first(p)
  start(p)
  assert(p.waves)
  play(p, cfg.prep + Config.tick)
  assert(p.waves.wave == 1 and p.waves.count == cfg.levels[1].peds)
  return p.waves
end
local function stop(p) if p.waves then CnR.reset(p) end p.loot, p.stars = 0, 0 end

-- odmowy
local a, cop = enter(1), enter(2, "cop")
Mock.fire(2, "cnr:waves")
assert(not cop.waves)
a.stars = 1; start(a); assert(not a.waves); a.stars = 0
a.job = {}; start(a); assert(not a.waves); a.job = nil
a.rob = {}; start(a); assert(not a.waves); a.rob = nil
assert(CnR.free(a)); a.race = {}; assert(not CnR.free(a), "wyścig wyklucza fale z reżysera"); a.race = nil
a.dead = true; start(a); assert(not a.waves); a.dead = false
a.pos.at = Mock.now - Config.pos.maxAge - 1
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:waves")
assert(not a.waves, "stara pozycja")

-- pięć fal: dokładna płaca i XP, przerwa po zapłaconej walce
local r = first(a)
local bonus = CnR.bonus(a, "waves")
local money, xp = 0, 0
for i, level in ipairs(cfg.levels) do
  if i > 1 then
    play(a, cfg.pause, true)
    assert(r.wave == i and r.count == math.min(level.peds, cfg.maxPeds))
  end
  -- "wybita" od razu: serwer i tak czeka do level.min
  Mock.fire(1, "cnr:waves:clear", i)
  play(a, level.min - 3000, true)
  assert(a.loot == money, "przed minimalnym czasem")
  level = cfg.levels[i]
  play(a, 3000 + Config.tick, true)
  money, xp = money + math.floor(level.pay * bonus), xp + math.floor(level.xp * bonus)
  assert(a.loot == money, "fala " .. i)
  bonus = CnR.bonus(a, "waves")
end
assert(not a.waves and a.xp >= xp and a.stars == 0)
assert(Mock.last(1, "cnr:waves")[1] == 0)
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:waves")
assert(not a.waves, "przerwa na konto")
stop(a)

-- bez zgłoszenia fala trwa pełny czas; zła fala w zgłoszeniu nic nie daje
r = first(a)
Mock.fire(1, "cnr:waves:clear", 2)
play(a, cfg.levels[1].time - 1000, true)
assert(a.loot == 0)
play(a, 1000, true)
assert(a.loot > 0)

-- wyjście z koła i śmierć: koniec, zapłata zostaje
local paid = a.loot
play(a, Config.tick, false, cfg.radius + 10.0)
assert(not a.waves and a.loot == paid)
assert(a.cooldowns.waves - Mock.now > cfg.retry)
stop(a)
r = first(a)
a.loot = 500
Config.medic.dropTime = 0 -- kupkę w miejscu śmierci sprawdza test_drop
play(a, cfg.levels[1].time, true)
paid = r.earned
assert(paid > 0)
Mock.fire(1, "cnr:med:down")
assert(not a.waves and a.dead and a.keptLoot == paid)
Mock.run(Config.medic.respawnDelay + Config.tick * 2)
assert(a.loot == paid, "szpital zabiera resztę, nie zapłatę za fale")
CnR.setDead(a, false)
assert(not a.keptLoot)
stop(a)

-- stanie w miejscu i siedzenie w aucie nie płaci
r = first(a)
play(a, cfg.levels[1].time + Config.tick, false)
assert(not a.waves and a.loot == 0 and a.cooldowns.waves - Mock.now <= cfg.retry)
r = first(a)
for i = 1, cfg.levels[1].time // 1000 + 1 do
  a.pos, a.onFoot = { x = i % 2 * 5.0, y = 0.0, z = 0.0, at = Mock.now }, false
  Mock.run(1000)
end
assert(not a.waves and a.loot == 0)

-- gwiazdki i zadanie przerywają (napad zawsze daje gwiazdki)
for _, key in ipairs({ "stars", "job" }) do
  r = first(a)
  local old = a[key]
  a[key] = key == "stars" and 1 or {}
  play(a, Config.tick, true)
  assert(not a.waves, key)
  a[key] = old
  a.job = nil
  stop(a)
end

-- zgłoszone strzały i pobicia: ignorowane tylko w czasie walki i w kole
r = first(a)
for _, kind in ipairs({ "shooting", "assault" }) do
  Mock.fire(1, "cnr:crime:report", kind)
  assert(a.stars == 0, kind)
end
Mock.fire(1, "cnr:crime:report", "theft")
assert(a.stars > 0)
stop(a)
r = first(a)
a.pos = { x = cfg.radius + 10.0, y = 0.0, z = 0.0, at = Mock.now }
a.cooldowns["crime:report"] = nil
Mock.fire(1, "cnr:crime:report", "shooting")
assert(a.stars > 0, "poza kołem")
stop(a)
a.cooldowns["crime:report"] = nil
Mock.fire(1, "cnr:crime:report", "shooting")
assert(a.stars > 0, "bez walki")
CnR.clearStars(a, false)
-- atak na prawdziwego gracza liczy się normalnie
local b = enter(3)
r = first(a)
a.pos = { x = 0.0, y = 0.0, z = 0.0, at = Mock.now }
Mock.source = 1
Mock.builtin("playerDamage", 3)
Mock.source = nil
assert(a.stars > 0)
stop(a)
CnR.clearStars(a, false)

-- limit bandytów na serwerze: mniej, a przy pełnym odmowa
cfg.maxPeds = 3
first(a)
start(b)
assert(b.waves)
for _ = 1, cfg.prep // 1000 + 1 do
  a.pos.at = Mock.now
  play(b, 1000)
end
assert(a.waves)
assert(b.waves.count == 1, "dostaje tyle, ile zostało")
local c = enter(4)
start(c)
assert(not c.waves, "limit zajęty")
stop(a)
stop(b)
cfg.maxPeds = 1
r = (function() start(a) play(a, cfg.prep + Config.tick) return a.waves end)()
assert(r.count == 1)
stop(a)
cfg.maxPeds = 12

-- wyjście z serwera
first(b)
Mock.builtin("playerDisconnect", 3)
assert(not b.waves)

-- zdarzenie reżysera
assert(director.kind == "waves" and director.fits({ civ = 1 }) and not director.fits({ civ = 0 }))
assert(not director.running())
a.cooldowns.waves = nil
a.stars = 0 -- losowe gwiazdki z wcześniejszej części; ścigany nie wchodzi w fale
assert(director.start(Mock.now) and director.running() and not director.start(Mock.now))
play(a, Config.tick * 2, false, 5000.0)
local site = Mock.last(1, "cnr:waves:site")
local spot = { x = site[1], y = site[2], z = site[3] }
local known = false
for _, place in ipairs(Config.places) do
  if place.kind == "point" and CnR.distance(place, spot) == 0 then known = true end
end
assert(known and not a.waves and not Mock.last(2, "cnr:waves:site"))
CnR.allowTeleport(a, spot.x, spot.y, spot.z)
Mock.run(Config.tick)
assert(a.waves and a.waves.x == spot.x)
-- fala ze zdarzenia płaci z mnożnikiem zdarzeń, zwykła bez
local crowd = CnR.crowd
CnR.crowd = function() return 1.5 end
local function wave()
  local base = a.waves
  for i = 1, (cfg.prep + cfg.levels[1].time) // 1000 + 2 do
    a.pos, a.onFoot = { x = base.x + i % 2 * 5.0, y = base.y, z = base.z, at = Mock.now }, true
    Mock.run(1000)
  end
  return a.waves.earned
end
local base = cfg.levels[1].pay * CnR.bonus(a, "waves")
assert(wave() == math.floor(base * 1.5))
stop(a)
first(a)
assert(wave() == math.floor(base))
stop(a)
CnR.crowd = crowd
CnR.allowTeleport(a, spot.x, spot.y, spot.z)
CnR.allowTeleport(a, 5000.0, 0.0, 0.0)
Mock.run(Config.tick)
assert(not a.waves)
a.cooldowns.waves = nil
CnR.allowTeleport(a, spot.x, spot.y, spot.z)
Mock.run(Config.tick)
assert(not a.waves, "to samo miejsce tylko raz")
CnR.allowTeleport(a, 0.0, 0.0, 0.0)
Mock.run(cfg.duration)
assert(not director.running() and Mock.last(1, "cnr:waves:site")[4] == 0)

---------------------------------------------------------------- klient
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_waves",
  "client/main", "client/ui", "client/waves")
cfg = Config.waves
local n = Client.natives
local peds, handle, dead, killed, road = {}, 100, false, false, true
local function alive() local c = 0 for _ in pairs(peds) do c = c + 1 end return c end
n.CreateChar = function(_, _, _, _, _, network) assert(not network); handle = handle + 1; peds[handle] = true; return handle end
n.DeleteChar = function(id) assert(peds[id]); peds[id] = nil end
n.GetCharCoordinates = function(id)
  if id == 1 then return 0.0, 0.0, 0.0 end
  return cfg.minSpawn + 1.0, 0.0, 0.0
end
n.GetClosestCarNodeWithHeading = function() return road, cfg.minSpawn + 1.0, 0.0, 0.0, 0.0 end
n.HasModelLoaded = function() return true end
n.IsPlayerDead = function() return dead end
n.IsCharDead = function() return killed end
Mock.builtin("scriptInit")
Mock.builtin("chatCommand", "/waves")
assert(Client.sent[#Client.sent].name == "cnr:waves")
local function send(wave, count)
  Mock.fire(0, "cnr:waves", wave, count, 0, 0, 0, 10000)
  Mock.run(Config.tick * 2)
end
send(1, 0)
assert(alive() == 0)
send(1, 2)
assert(alive() == 2 and Client.count(Client.calls, "Game.TaskCombat") == 2)
send(1, 2)
assert(alive() == 2, "odnowienie nie dostawia")
killed = true
Mock.run(Config.tick * 4)
assert(alive() == 0 and Client.count(Client.sent, "cnr:waves:clear") == 1)
killed = false
send(2, 3)
assert(alive() == 3)
send(0, 0)
assert(alive() == 0)
road = false
send(1, 2)
assert(alive() == 0 and Client.count(Client.sent, "cnr:waves:clear") == 1, "bez spawnu nie ma wybitej fali")
road = true
Mock.run(Config.tick)
assert(alive() == 2)
dead = true
Mock.run(Config.tick)
assert(alive() == 0)
dead = false
send(1, 2)
Mock.run(cfg.expiry)
assert(alive() == 0, "cisza serwera")
send(1, 2)
Mock.builtin("resourceStop", "cnr")
assert(alive() == 0)
send(1, 2)
assert(alive() == 0)
