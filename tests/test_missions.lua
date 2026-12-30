-- Strzelaniny: skład, odmowy, czas, teren i zapłata na serwerze; przeciwnicy na kliencie.
local function load(...)
  Mock.load("shared/config", "shared/missions", "shared/util", "shared/locale", "shared/text_missions", ...)
end
Mock.subs = {}
load("server/core", "server/missions")
local cfg = Config.missions
-- Numery pokoi według kolejności stanowisk w każdym MLO.
local rooms = {
  mission_clubhouse = { "E1_Lost_stair2nd", "E1_Lost_stair1st", "E1_Lost_1stfloor", "E1_Lost_grndsave",
    "E1_Lost_grnddrink", "E1_Lost_grndbar", order = "112233333445555666" },
  mission_dragon = { "GtaMloRoom15", "GtaMloRoom08", "GtaMloRoom14", "E2_Office_C_room2", "GtaMloRoom13",
    "GtaMloRoom17", "GtaMloRoom09", "GtaMloRoom10", "GtaMloRoom11", a = "GtaMloRoom07", b = "GtaMloRoom02",
    c = "E2_XJ_OFFICE", order = "11234556678898aaaabbcccc" },
  mission_warehouse = { "Factory_room01", "Factory_Room02", "Factory_Room03", "Factory_Room04",
    order = "301112111111111144" },
}
for _, spot in ipairs(cfg.spots) do
  local m = rooms[spot.name]
  if m then assert(#m.order == #spot.enemies) end
  assert(#CnR.t("pl", "place_" .. spot.name) > 0)
  for i, e in ipairs(spot.enemies) do
    local k = m and m.order:sub(i, i)
    assert(e.room == (m and m[tonumber(k) or k]), spot.name .. i)
    assert(not m or e.room or e.outside)
    assert(Config.weapons[e.weapon], e.weapon)
    assert(CnR.distance(spot, e) < spot.radius - 10, spot.name .. " " .. i .. " poza terenem")
  end
  for _, at in ipairs(spot.inside or {}) do assert(CnR.distance(spot, at) < spot.radius - 10) end
  assert(#spot.enemies * cfg.perEnemy < cfg.time)
  assert(#spot.enemies * 7 <= cfg.ids, "lista numerów się zmieści")
end

local xp, mates = {}, {}
function CnR.bonus() return 1 end
function CnR.sendState() end
function CnR.addXp(p, n) xp[p.id] = (xp[p.id] or 0) + n end
function CnR.mates(p) return mates[p.id] or {} end
local a, b, c = Mock.join(1, "civ", 0.0), Mock.join(2, "civ", 0.0), Mock.join(3, "civ", 0.0)
mates[1] = { b, c }
local ID = 4
local spot = cfg.spots[ID]
local function at(p, dx, dy) p.pos, p.onFoot = { x = spot.x + dx, y = spot.y + (dy or 0), z = spot.z, at = Mock.now }, true end
local function play(ms, step, who)
  for i = 1, ms // 1000 do
    for _, p in ipairs(who) do at(p, i % 2 * step) end
    Mock.run(1000)
  end
end
local function start(...)
  for _, p in ipairs({ a, b, c }) do p.cooldowns.mission, p.stars = nil, 0; at(p, 500) end
  for _, p in ipairs({ ... }) do at(p, 0) end
  Mock.now = Mock.now + 1000
  for _, p in ipairs({ a, b, c }) do p.pos.at = Mock.now end
  Mock.fire(1, "cnr:mission:start", ID)
end
local function clear() Mock.now = Mock.now + 1000; Mock.fire(1, "cnr:mission:clear") end

-- odmowy
start(b); assert(not a.mission, "za daleko")
start(a); assert(a.mission and #a.mission.members == 1 and not b.mission, "sam, partner za daleko")
assert(not CnR.free(a), "misja to zajęcie")
assert(CnR.missionSafe(a, "shooting") and not CnR.missionSafe(a, "theft") and not CnR.missionSafe(b, "shooting"))
-- zajęte miejsce
at(c, 0); Mock.fire(3, "cnr:mission:start", ID); assert(not c.mission)
-- meldunek za wcześnie nie płaci, dopiero po najkrótszym czasie
clear(); play(3000, 5, { a }); assert(a.mission and a.loot == 0, "za szybko")
play(#spot.enemies * cfg.perEnemy, 5, { a })
assert(not a.mission and a.loot == cfg.pay * #spot.enemies and xp[1] == cfg.xp * #spot.enemies)
at(a, 0); Mock.now = Mock.now + 1000; a.pos.at = Mock.now
Mock.fire(1, "cnr:mission:start", ID); assert(not a.mission, "przerwa po wygranej")

-- we dwóch: trzeci nie wchodzi, płaca dla obu, stojący bez zapłaty
a.loot = 0
start(a, b, c)
assert(#a.mission.members == 2 and b.mission == a.mission and not c.mission)
assert(Mock.last(1, "cnr:mission:go")[3] == 2 and Mock.last(2, "cnr:mission:go")[2] == 2)
Mock.fire(1, "cnr:mission:peds", "11,12"); assert(Mock.last(2, "cnr:mission:peds")[1] == "11,12")
Mock.now = Mock.now + 1000
Mock.fire(1, "cnr:mission:peds", "x"); assert(Mock.last(2, "cnr:mission:peds")[1] == "11,12")
Mock.fire(2, "cnr:mission:clear"); assert(not a.mission.cleared, "melduje tylko otwierający")
clear()
for i = 1, #spot.enemies * cfg.perEnemy // 1000 + 1 do at(a, i % 2 * 5); at(b, 0); Mock.run(1000) end
assert(not a.mission and not b.mission and a.loot > 0 and b.loot == 0, "stanie się nie liczy")

-- wyjście z terenu, śmierć jednego i koniec czasu kończą misję obu
a.loot = 0
start(a, b); at(b, spot.radius + 5); at(a, 0); Mock.run(Config.tick); assert(not a.mission and not b.mission)
start(a, b); b.dead = true; CnR.reset(b); b.dead = false; assert(not a.mission and not b.mission)
start(a); play(cfg.time + 2000, 5, { a }); assert(not a.mission and a.loot == 0)
a.cooldowns.mission = nil; a.stars = 1; at(a, 0); Mock.now = Mock.now + 1000; a.pos.at = Mock.now
Mock.fire(1, "cnr:mission:start", ID); assert(not a.mission, "z gwiazdką nie")

-- policja: jedno zgłoszenie, także dla zaczynającego służbę w trakcie; gwiazdki raz i dopiero po przyjeździe
do
  local crimes, alarms, send = {}, {}, CnR.send
  function CnR.addCrime(p, crime, verified) crimes[#crimes + 1] = { p, crime, verified } end
  function CnR.send(p, name, id, on)
    if name == "cnr:mission:alarm" then alarms[#alarms + 1] = { p.id, id, on } end
    return send(p, name, id, on)
  end
  local cop = Mock.join(4, "civ", 0.0)
  local function wait(dx)
    for i = 1, 3 do at(a, i % 2 * 5); at(b, 0); at(cop, dx); Mock.run(1000) end
  end
  start(a, b); wait(900)
  assert(a.mission and #alarms == 0 and #crimes == 0, "cywil bez zgłoszenia")
  cop.role = "cop"; wait(cfg.police + 40)
  assert(#alarms == 1 and alarms[1][1] == 4 and alarms[1][2] == ID and alarms[1][3] == true, "jedno zgłoszenie")
  assert(#crimes == 0, "z daleka bez gwiazdek")
  cop.dead = true; wait(10); assert(#crimes == 0, "martwy nie łapie"); cop.dead = false
  wait(10)
  assert(#crimes == 2 and crimes[1][1] == a and crimes[2][1] == b and crimes[1][2] == Config.crimes.shootout and crimes[1][3])
  assert(Config.crimes.shootout.stars[1] >= Config.police.arrestStars, "można aresztować")
  CnR.reset(a)
  assert(not b.mission and #alarms == 2 and alarms[2][3] == false, "areszt kończy i gasi znacznik")
  CnR.send, cop.role = send, "civ"
end

---------------------------------------------------------------- klient
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
local n = Client.natives
local peds, handle, killed, pos, networked
local function fresh(id)
  Client.reset()
  load("client/main", "client/ui", "client/missions")
  cfg, spot = Config.missions, Config.missions.spots[id]
  peds, handle, killed, pos, networked = {}, 100, {}, { x = spot.x, y = spot.y, z = spot.z }, nil
  n.HasModelLoaded = function() return true end
  n.GetInteriorAtCoords = function() return 42 end
  n.GetInteriorFromChar = function() return 42 end
  n.GetGameViewportId = function() return 7 end
  n.GetKeyForViewportInRoom = function(id) assert(id == 7); return 99 end
  n.GetKeyForCharInRoom = function(ped) return peds[ped] and (peds[ped].key or 0) or 0 end
  n.SetRoomForCharByKey = function(ped, key) if peds[ped] then peds[ped].key = key end end
  n.IsInteriorScene = function() return true end
  n.IsPlayerDead = function() return false end
  n.IsPedInCombat = function() return true end
  n.IsCharShooting = function() return false end
  n.HasCharBeenDamagedByChar = function() return false end
  n.DoesCharExist = function(ped) return ped == 1 or peds[ped] ~= nil end
  n.IsCharDead = function(ped) return killed[ped] == true end
  n.CreateChar = function(_, _, x, y, z, net)
    handle, networked = handle + 1, net
    peds[handle] = { x = x, y = y, z = z }
    return handle
  end
  n.DeleteChar = function(ped) peds[ped] = nil end
  n.GetCharCoordinates = function(ped) local p = peds[ped] or pos; return p.x + 0.0, p.y + 0.0, p.z + 0.0 end
  n.SetCharCoordinates = function(_, x, y, z) pos = { x = x, y = y, z = z } end
  n.GetNetworkIdFromPed = function(ped) return ped + 1000 end
  Mock.builtin("scriptInit")
  Client.log = {}
  CnR.spawned = true
end
local function alive() local k = 0 for _ in pairs(peds) do k = k + 1 end return k end
local function count(name) return (Client.count(Client.calls, "Game." .. name)) end

-- sam: lokalni przeciwnicy, uśpieni do strzału, po wybiciu meldunek
fresh(4)
Mock.fire(0, "cnr:mission:go", 4, 1, 0, 1000)
Mock.run(Config.tick * 3)
assert(alive() == #spot.enemies and networked == false and count("TaskCombat") == 0)
n.IsCharShooting = function() return true end
Mock.run(Config.tick * 2)
assert(count("TaskCombat") > 0, "strzał budzi")
for ped in pairs(peds) do killed[ped] = true end
Mock.run(cfg.renew + Config.tick * 3)
assert(Client.count(Client.sent, "cnr:mission:clear") >= 1)
Mock.fire(0, "cnr:mission:end", 4, false)
Mock.run(Config.tick * 2)

-- wnętrze: wejście i powrót na ulicę; odległych wczytuje dopiero z bliska
fresh(3)
assert(spot.room == "GtaMloRoom19")
n.GetInteriorAtCoords = function(_, _, z)
  if not next(peds) then assert(z == spot.inside[1].z + 1) end
  return count("GetInteriorAtCoords") < 3 and 0 or 42
end
Mock.fire(0, "cnr:mission:go", 3, 1, 0, 1000)
Mock.run(150)
assert(count("LoadSceneForRoomByKey") == 0 and alive() == 0)
Mock.run(Config.tick * 2)
assert(pos.x == spot.inside[1].x and alive() == #spot.enemies)
for _, c in ipairs(Client.calls) do
  if c.name == "Game.SetRoomForCharByKey" and c.args[1] == 1 then assert(c.args[2] == Game.GetHashKey(spot.room)) end
  if c.name == "Game.LoadSceneForRoomByKey" then assert(c.args[1] == 42 and c.args[2] == Game.GetHashKey(spot.room)) end
end
assert(count("SetRoomForCharByKey") == 25 and count("LoadSceneForRoomByKey") == 1)
for ped, p in pairs(peds) do assert(p.key == Game.GetHashKey(spot.enemies[125 - ped].room)) end
peds[101].key, peds[102].key = 999, 0
Mock.run(600)
assert(peds[101].key == 999 and peds[102].key == Game.GetHashKey(spot.enemies[23].room))
peds[102].key = 0
Mock.run(4000)
assert(count("SetRoomForCharByKey") == 26 and #Client.log == 1 and Client.log[1]:find("roomZero=1 roomNonzero=23"))
Mock.fire(0, "cnr:mission:end", 3, true)
assert(pos.x == spot.x and alive() == 0 and count("ClearRoomForChar") == 1, "koniec sprząta żywych i pokój")

fresh(1)
assert(spot.room == "E1_Lost_stair3rd")
Mock.fire(0, "cnr:mission:go", 1, 1, 0, 1000)
Mock.run(500)
assert(alive() == 18 and count("SetRoomForCharByKey") == 19)
for ped, p in pairs(peds) do assert(p.key == Game.GetHashKey(spot.enemies[119 - ped].room)) end

fresh(3)
n.GetInteriorAtCoords = function() return 0 end
n.GetInteriorFromChar = function() return 0 end
n.GetKeyForCharInRoom = function() return 0 end
n.IsInteriorScene = function() return false end
Mock.fire(0, "cnr:mission:go", 3, 2, 1, 10000)
Mock.run(3500)
assert(pos.x == spot.inside[2].x and #Client.log == 0)
assert(count("LoadSceneForRoomByKey") == 0 and count("SetRoomForCharByKey") == 0)

fresh(3)
Mock.fire(0, "cnr:mission:go", 3, 1, 2, 10000)
Mock.run(50)
Mock.fire(0, "cnr:mission:end", 3, true)
Mock.run(500)
assert(count("GetInteriorAtCoords") == 0 and count("ReserveNetworkMissionPeds") == 0 and alive() == 0)

fresh(5)
Mock.fire(0, "cnr:mission:go", 5, 1, 0, 1000)
Mock.run(Config.tick * 2)
assert(alive() > 0 and alive() < #spot.enemies and Client.count(Client.sent, "cnr:mission:clear") == 0)

-- we dwóch: sieciowi, numery idą do partnera, partner sam nikogo nie tworzy ani nie usuwa
fresh(4)
Mock.fire(0, "cnr:mission:go", 4, 1, 2, 1000)
Mock.run(Config.tick * 2)
local _, ids = Client.count(Client.sent, "cnr:mission:peds")
assert(networked == true and ids and #ids.args[1] <= cfg.ids)
local list = ids.args[1]
assert(count("SetRoomForCharByKey") == 17)
fresh(4)
local ready = false
n.GetInteriorAtCoords = function() return ready and 42 or 0 end
n.GetPedFromNetworkId = function(id) return id - 1000 end
for i = 101, 118 do peds[i] = {} end
Mock.fire(0, "cnr:mission:go", 4, 2, 1, 10000)
Mock.fire(0, "cnr:mission:peds", list)
Mock.run(500)
assert(count("SetRoomForCharByKey") == 0)
ready = true
Mock.run(750)
for i, e in ipairs(spot.enemies) do assert(peds[119 - i].key == (e.room and Game.GetHashKey(e.room))) end
assert(count("SetRoomForCharByKey") == 17)
fresh(4)
peds[500] = { x = 0, y = 0, z = 0 }
n.GetPedFromNetworkId = function(id) return id == 77 and 500 or 0 end
Mock.fire(0, "cnr:mission:go", 4, 2, 2, 1000)
Mock.fire(0, "cnr:mission:peds", ("9"):rep(300) .. ",77,78") -- za duża liczba nie przerywa listy
Mock.run(Config.tick * 2)
assert(count("CreateChar") == 0 and count("AddBlipForChar") == 1)
Mock.fire(0, "cnr:mission:end", 4, false)
assert(alive() == 1, "cudzych nie usuwa")
