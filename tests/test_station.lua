Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_places",
  "server/core", "server/police", "server/medic", "server/places")
local p = Mock.join(1, "med")
local ids = {}
for i, place in ipairs(Config.places) do
  if place.kind == "police" and not place.disabled then ids[#ids + 1] = i end
end
local id = ids[#ids]
local outside, hall = Config.places[id], Config.station
local function at(place)
  CnR.allowTeleport(p, place.x, place.y, place.z)
  p.onFoot = true
end
local function use(n, delay)
  Mock.now = Mock.now + (delay or hall.cooldown)
  Mock.fire(p.id, "cnr:station", n)
  assert(not Mock.log, Mock.log)
end
local function deny()
  local pos, messages = p.pos, #Mock.chat
  use(id)
  assert(not p.station and pos == p.pos and #Mock.chat > messages)
end
local home = 0
for _, i in ipairs(ids) do
  if home == 0 or CnR.distance(Config.places[i], hall) < CnR.distance(Config.places[home], hall) then home = i end
end
assert(home ~= id)
at(outside)
use(0) -- z ulicy nie ma wyjścia
assert(CnR.near(p, outside, 0))
at(hall)
use(0) -- bez zapamiętanego wejścia: budynek z holem
assert(not p.station and CnR.near(p, Config.places[home], 0))
at(hall)
deny()
at(outside)
p.onFoot = false
deny()
p.onFoot = true
for _, key in ipairs({ "dead", "job", "rob", "race", "mission", "bike", "jump", "waves", "drift" }) do
  at(outside)
  p[key] = true
  deny()
  p[key] = nil
end
at(outside)
p.stars = 1
deny()
p.stars = 0
CnR.runner = p
deny()
CnR.runner = nil
at(outside)
outside.disabled = true
deny()
outside.disabled = nil
for _, i in ipairs(ids) do
  at(Config.places[i])
  use(i)
  assert(p.station == i and CnR.near(p, hall, 0) and not p.prev and p.speed == 0)
  use(0, Config.defaultCooldown)
  assert(p.station == i)
  use(0)
  assert(not p.station and CnR.near(p, Config.places[i], 0))
end
use(id)
Mock.now = Mock.now + 100
Mock.fire(1, "cnr:pos", hall.x, hall.door.y - 1, hall.z, true) -- spóźniona pozycja sprzed drzwi
assert(p.station == id)
for _, key in ipairs({ "job", "race", "drift" }) do -- zajęty wychodzi tuż obok, bez skracania drogi
  p[key] = true
  use(0)
  assert(not p.station and CnR.near(p, Config.places[home], 0))
  p[key] = nil
  at(outside)
  use(id)
end
CnR.runner = p
use(0)
assert(CnR.near(p, Config.places[home], 0))
CnR.runner = nil
at(outside)
use(id)
Mock.now = Mock.now + hall.cooldown
Mock.fire(1, "cnr:pos", hall.x, hall.y + hall.radius + 1, hall.z, true)
use(0)
assert(p.station == id)
Mock.fire(1, "cnr:pos", hall.x, hall.door.y - 1, hall.z, true)
assert(not p.station)
at(outside)
use(id)
CnR.jail(p, hall.cooldown)
assert(not p.station)
at(outside)
use(id)
assert(p.station)
CnR.setDead(p, true)
use(0)
CnR.setDead(p, false) -- medyk podnosi na miejscu, droga powrotna zostaje
assert(p.station == id)
Mock.builtin("playerDisconnect", 1)
assert(not CnR.players[1])

dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_places", "client/main", "client/places")
local frozen, ground, x
local n = Client.natives
n.FreezeCharPosition = function(_, on) frozen = on end
n.SetCharCoordinates = function(_, dest) x = dest end
n.GetGroundZFor3dCoord = function() return ground ~= nil, ground or 0.0 end
n.GetInteriorAtCoords = function(_, _, z)
  assert(z == hall.floor + 1)
  return 42
end
local function go(entering)
  Mock.fire(0, "cnr:station:go", id, entering)
  Mock.run(1) -- pierwszy przebieg wątku przeniesienia
  assert(frozen and x == (entering and hall.x or outside.x))
end
go(true)
ground = hall.floor - 0.6
Mock.run(200)
assert(frozen and Client.count(Client.calls, "Game.SetRoomForCharByKey") == 1)
ground = hall.floor
Mock.run(200)
assert(not frozen)
go(false)
assert(Client.count(Client.calls, "Game.ClearRoomForChar") == 1)
ground = outside.z - 1
Mock.run(200)
assert(not frozen and Client.count(Client.calls, "Game.ClearRoomForChar") == 1)
ground = nil
go(false)
Mock.run(Config.placeEdit.loadTime + 200)
assert(not frozen and Client.count(Client.sent, "cnr:station") == 0)
go(true)
Mock.run(Config.placeEdit.loadTime + 200)
local request = Client.sent[#Client.sent]
assert(frozen and request.name == "cnr:station" and request.args[1] == 0)
go(false)
Mock.run(200)
assert(frozen)
ground = outside.z - 1
Mock.run(200)
assert(not frozen)
go(true)
go(false)
Mock.run(200)
assert(not frozen and Client.count(Client.calls, "Game.SetRoomForCharByKey") == 2)
go(true)
n.IsPlayerDead = function() return true end
Mock.run(100)
assert(not frozen and Client.count(Client.calls, "Game.SetRoomForCharByKey") == 2)
n.IsPlayerDead = function() return false end
go(true)
Mock.builtin("resourceStop", "cnr")
assert(not frozen)
Mock.run(Config.placeEdit.loadTime + 200)
assert(Client.count(Client.sent, "cnr:station") == 1)
