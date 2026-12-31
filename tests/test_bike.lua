-- Tor solo. NIESPRAWDZONE w grze, tutaj pozycje i natywy z atrap.
local function load(...)
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_race", "shared/text_bike", ...)
end
Mock.subs = {}
load("server/core", "server/bike")
local cfg, records, money, xp = Config.bike, {}, 0, 0
function CnR.bonus(_, kind) assert(kind == "bike"); return 1 end
function CnR.pay(_, sum) money = money + sum end
function CnR.addXp(_, sum) xp = xp + sum end
function CnR.raceRecord(key) return records[key] end
function CnR.setRaceRecord(key, player, ms) records[key] = { name = player.name, ms = ms } end
local p, gates = Mock.join(1, "civ"), cfg.tracks[1].gates
local function fire(event, ...) Mock.fire(1, "cnr:bike:" .. event, ...) end
local function start(id)
  Mock.now = Mock.now + 1000
  gates = cfg.tracks[id].gates
  local a = gates[1]
  CnR.allowTeleport(p, a.x, a.y, a.z)
  p.onFoot = true
  fire("start", id)
end
local function at(i, delay, foot)
  Mock.now = Mock.now + (delay or 1000)
  local a = gates[i]
  Mock.fire(1, "cnr:pos", a.x, a.y, a.z, foot or false)
end
p.stars = 1
start(1)
assert(not p.bike)
p.stars = 0
start(2)
at(2)
fire("run")
assert(not p.bike, "odjechał przed startem")
Mock.fire(1, "cnr:bike")
assert(Mock.last(1, "cnr:bike:route")[1] == 2)
start(1)
fire("run")
local before = p.bike.run
at(1)
fire("run")
assert(p.bike.run == before)
at(3)
assert(p.bike.next == 4, "dwie bramki na jednym odcinku")
at(4, 1000, true)
assert(p.bike.next == 4)
fire("finish")
Mock.run(cfg.grace + 500)
assert(not p.bike and money == 0 and not records["bike:1"])
start(1)
fire("run")
at(5, 4000)
assert(not p.bike, "za daleko od pominiętej bramki")
start(2)
CnR.reset(p)
assert(not p.bike)
start(1)
p.job = {}
Mock.run(500)
assert(not p.bike)
p.job = nil
start(2)
Mock.now = Mock.now + cfg.time
fire("run")
assert(not p.bike)

-- szybki, poprawny przejazd z pozycją co sekundę zalicza każdą bramkę, także na zakrętach
for id = 1, #cfg.tracks do
  for _, speed in ipairs({ 12, 18, 25 }) do
    start(id)
    fire("run")
    local rest = speed
    for i = 2, #gates do
      local a, b = gates[i - 1], gates[i]
      local len, along = CnR.distance(a, b), rest
      while along <= len do
        local t = along / len
        Mock.now = Mock.now + 1000
        Mock.fire(1, "cnr:pos", a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t, false)
        along = along + speed
      end
      rest = along - len
    end
    at(#gates)
    assert(p.bike and p.bike.next == #gates + 1, ("tor %d, %d m/s: bramka %s"):format(id, speed, p.bike and p.bike.next))
    CnR.reset(p)
  end
end

local function finish(id, ms, delay)
  start(id)
  fire("run")
  local t = Mock.now
  for i = 2, #gates - 1 do at(i, 500) end
  Mock.now = t + ms
  if not delay then at(#gates, 0) end
  fire("finish")
  if delay then
    Mock.now = Mock.now + 500
    fire("finish")
    at(#gates, delay - 500)
  end
  assert(not p.bike)
end
finish(1, 9500)
assert(not records["bike:1"] and money == 0, "niemożliwy czas")
finish(1, 48000, 3001)
assert(not records["bike:1"] and money == 0, "za późna pozycja")
finish(1, 48000, 2000)
assert(records["bike:1"].ms == 48000 and money == 600 and xp == 60)
finish(2, 38000)
assert(records["bike:2"].ms == 38000 and money == 600, "wspólna przerwa")
for _, row in ipairs({ { 50000, 400, 45 }, { 70000, 250, 30 }, { 71000, 100, 15 } }) do
  Mock.now = p.cooldowns.bike
  money, xp = 0, 0
  finish(2, row[1])
  assert(money == row[2] and xp == row[3] and records["bike:2"].ms == 38000)
end

dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
load("client/main")
gates = Config.bike.tracks[2].gates
local n, pos, driver, action, medal = Client.natives, gates[1], 0
n.GetCharCoordinates = function() return pos.x, pos.y, pos.z end
n.GetGroundZFor3dCoord = function(_, _, z) return true, z - 3.0 end
n.WarpCharIntoCar = function(char) driver = char end
n.IsCharInCar = function(char) return char == driver end
n.GetDriverOfCar = function() return driver end
n.WarpCharFromCarToCoord = function() driver = 0 end
local delete = n.DeleteCar
n.DeleteCar = function(car) assert(driver == 0); delete(car) end
function CnR.addAction(fn) action = fn end
function CnR.timer(key, ms) medal = ms > 0 and key or nil end
Config.scenery.on = false
Mock.load("client/scenery", "client/bike")
Mock.builtin("scriptInit")
CnR.spawned = true
Mock.run(1000)
assert(Client.count(Client.calls, "Game.AddBlipForCoord") == #cfg.tracks)
action().run()
assert(Client.sent[#Client.sent].name == "cnr:bike:start")
local ground = n.GetGroundZFor3dCoord
n.GetGroundZFor3dCoord = function() return false, 0.0 end
Mock.fire(0, "cnr:bike:go", 2)
Mock.run(500)
assert(Client.count(Client.calls, "Game.CreateObject") == 0)
n.GetGroundZFor3dCoord = ground -- teren się wczytał: przeszkody muszą się pojawić
Mock.run(2400)
assert(Client.count(Client.sent, "cnr:bike:run") == 0)
assert(Client.count(Client.calls, "Game.CreateObject") == 12)
Mock.run(500)
assert(Client.count(Client.sent, "cnr:bike:run") == 1 and medal == "gold")
Mock.now = Mock.now + 38000
Mock.run(100)
assert(medal == "silver")
Mock.now = Mock.now + 12000
Mock.run(100)
assert(medal == "bronze")
driver, pos = 0, gates[2]
Mock.run(300)
assert(Client.count(Client.calls, "Game.DeleteObject") == 0)
driver = 1
for i = 2, #gates do pos = gates[i]; Mock.run(300) end
assert(Client.count(Client.sent, "cnr:bike:finish") == 1 and not medal)
n.WarpCharFromCarToCoord = function() end
Mock.fire(0, "cnr:bike:stop")
Mock.run(300)
assert(Client.count(Client.calls, "Game.DeleteCar") == 0, "wciąż siedzi")
driver = 0
Mock.run(300)
assert(Client.count(Client.calls, "Game.DeleteCar") == 1)
n.WarpCharFromCarToCoord = function() driver = 0 end
Mock.fire(0, "cnr:bike:go", 2)
Mock.run(500)
n.IsCarDead = function() return true end
Mock.run(300)
assert(Client.count(Client.sent, "cnr:bike:cancel") == 1)
n.IsCarDead = function() return false end
Mock.fire(0, "cnr:bike:go", 2)
Mock.run(500)
Mock.builtin("resourceStop", "cnr")
assert(Client.count(Client.calls, "Game.DeleteCar") == 3)
assert(Client.count(Client.calls, "Game.CreateObject") == Client.count(Client.calls, "Game.DeleteObject"))
