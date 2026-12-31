Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_data",
  "server/core", "server/data", "server/shop", "server/patrol")
local did = 0
function CnR.did() did = did + 1 end
local function distance(a, b)
  return math.sqrt((a.x - b.x)^2 + (a.y - b.y)^2)
end
local id, all, kinds = nil, {}, {}
for k, place in ipairs(Config.places) do
  if place.patrol then
    assert(place.kind == "police" and not place.disabled)
    assert(#place.patrol >= 2 and #place.patrol <= 3)
    local basic, higher
    for _, spot in ipairs(place.patrol) do
      local level = spot.car.level
      kinds[spot.car.model] = true
      basic, higher = basic or level == 1, higher or level > 1
      assert(distance(spot, place) > Config.patrol.take)
      assert(CnR.distance(spot, place) + Config.patrol.distance < Config.patrol.sync)
      for _, other in ipairs(all) do assert(distance(spot, other) > 5) end
      for _, gate in ipairs(Config.barriers.places) do assert(distance(spot, gate) > 8) end
      all[#all + 1] = spot
    end
    assert(basic and higher)
    id = id or k
  end
end
for _, car in ipairs(Config.serviceCars.cop) do assert(kinds[car.model], car.model .. " nie stoi nigdzie") end
local bays = Config.places[assert(id)].patrol
local p, q, far = Mock.join(1, "civ"), Mock.join(2, "cop"), Mock.join(3, "med", 0.0)
local function take(who, i, at)
  local s = at or bays[i]
  CnR.allowTeleport(who, s.x, s.y, s.z)
  Mock.fire(who.id, "cnr:patrol:take", id, i)
  return Mock.last(who.id, "cnr:car:spawn")
end
p.onFoot, q.onFoot = true, true
for _, role in ipairs({ "civ", "med", "mech" }) do
  p.role = role
  assert(not take(p, 1))
  Mock.now = Mock.now + 1000
end
p.role = "cop"
assert(not take(p, 2), "poziom")
Mock.now = Mock.now + 1000
assert(not take(p, 1, bays[2]), "za daleko")
Mock.now = Mock.now + 1000
Config.places[id].disabled = true
assert(not take(p, 1))
Config.places[id].disabled = nil
Mock.now = Mock.now + 1000
p.dead = true
assert(not take(p, 1))
Mock.now = Mock.now + 1000
p.dead = false
p.onFoot = false
assert(not take(p, 1))
Mock.now = Mock.now + 1000
p.onFoot = true
-- miejsce z mapy bywa 4 m nad ziemią, po której chodzi gracz
local below = { x = bays[1].x, y = bays[1].y, z = bays[1].z - 4 }
assert(not take(p, 1, { x = below.x, y = below.y, z = below.z - 5 }), "inne piętro")
Mock.now = Mock.now + 1000
local spawn = assert(take(p, 1, below), "z ziemi pod miejscem")
assert(spawn[1] == bays[1].car.model and spawn[10] == id and spawn[11] == 1)
assert(not take(q, 1), "drugi policjant w tej samej chwili")
assert(Mock.last(2, "cnr:patrol:empty")[2] == 1 and not Mock.last(far.id, "cnr:patrol:empty"))
Mock.sent = {}
local station = Config.places[id]
CnR.allowTeleport(p, station.x, station.y, station.z)
Mock.fire(1, "cnr:car:service", "best")
assert(not Mock.last(1, "cnr:car:spawn"), "wspólna przerwa")
Mock.now = Mock.now + Config.patrol.respawn - 1000
assert(not take(q, 1))
Mock.now = Mock.now + 1000
Mock.run(100)
assert(Mock.last(2, "cnr:patrol:empty")[2] == 0)
assert(take(q, 1), "odnowienie")

-- klient odmówił: miejsce wraca od razu, przerwa krótka; drugie zgłoszenie nic nie daje
Mock.fire(2, "cnr:patrol:failed")
assert(Mock.last(2, "cnr:patrol:empty")[2] == 0, "miejsce wolne po odmowie")
Mock.now, Mock.sent = Mock.now + Config.patrol.retry + 1000, {}
assert(take(q, 1), "ponowna próba")
Mock.now, Mock.sent = Mock.now + Config.patrol.respawn + 1000, {}
CnR.players[1].cooldowns.car = nil
assert(take(p, 1))
Mock.sent = {}
Mock.fire(2, "cnr:patrol:failed")
assert(not Mock.last(1, "cnr:patrol:empty"), "stara odmowa nie zwalnia cudzego miejsca")
assert(did == 0, "radiowóz liczy się dopiero, gdy stoi")
Mock.fire(1, "cnr:car:ready", p.carIssue)
assert(did == 1, "potwierdzony radiowóz")

if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "client/main", "client/ui", "client/work")
local action
function CnR.addAction(fn) action = fn end
Mock.load("client/patrol")
local n, me, blocked = Client.natives, bays[1], true
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.IsAreaOccupied = function() return blocked end
local ground
n.GetGroundZFor3dCoord = function(_, _, z) return ground ~= nil, ground and z - ground or 0.0 end
local function count(name) return Client.count(Client.calls, "Game." .. name) end
Mock.builtin("scriptInit")
CnR.spawned = true
Mock.fire(0, "cnr:patrol:empty", id, 2)
Mock.run(1000)
assert(count("CreateCar") == 0, "teren się nie wczytał")
ground = 4.5 -- ziemia 4 m pod miejscem z mapy
Mock.run(1000)
assert(count("CreateCar") == 0, "zajęte miejsce")
blocked = false
me = { x = bays[1].x, y = bays[1].y, z = bays[1].z - 3 }
Mock.run(1000)
local total, created = count("CreateCar")
assert(total == 1 and created.args[5] == false)
assert(count("LockCarDoors") == 1 and count("FreezeCarPosition") == 1)
for _, role in ipairs({ "civ", "med", "mech" }) do
  CnR.state.role = role
  assert(not action())
end
CnR.state.role, CnR.state.rank = "cop", 1
action().run()
assert(Client.count(Client.sent, "cnr:patrol:take") == 1)
Mock.fire(0, "cnr:patrol:empty", id, 3)
assert(count("DeleteCar") == 1)
Mock.fire(0, "cnr:role", "cop")
Mock.fire(0, "cnr:car:spawn", table.unpack(spawn))
me = bays[2]
Mock.run(1000)
local _, service = count("CreateCar")
assert(math.abs(service.args[4] - (bays[1].z - 3)) < 0.001 and service.args[5] == true and service.args[2] == bays[1].x and service.args[3] == bays[1].y)
local _, heading = count("SetCarHeading")
assert(heading.args[2] == bays[1].heading)
Mock.fire(0, "cnr:role", "civ")
assert(count("DeleteCar") == 2)
Mock.fire(0, "cnr:patrol:empty", id, 1)
CnR.state.role = "cop"
Mock.run(1000)
local car = bays[2].car
assert(action().text == CnR.t(CnR.lang, "patrol_level", car.model, car.level))
me = Config.base
Mock.run(1000)
assert(count("DeleteCar") == 3)
-- zajęte miejsce i śmierć: auto nie powstaje, serwer dostaje odmowę
local made = count("CreateCar")
me, blocked = { x = bays[1].x, y = bays[1].y, z = bays[1].z - 3 }, true
Mock.fire(0, "cnr:patrol:empty", id, 3)
Mock.fire(0, "cnr:car:spawn", table.unpack(spawn))
Mock.run(500)
blocked = false
n.IsPlayerDead = function() return true end
Mock.fire(0, "cnr:car:spawn", table.unpack(spawn))
Mock.run(500)
assert(count("CreateCar") == made and Client.count(Client.sent, "cnr:patrol:failed") == 2, "odmowa")
n.IsPlayerDead = function() return false end
Mock.fire(0, "cnr:patrol:empty", id, 1)
local loaded, asked = false, false
n.HasModelLoaded = function() asked = true return loaded end
me = bays[2]
Mock.run(700)
assert(asked)
Mock.builtin("resourceStop", "cnr")
loaded = true
Mock.run(1500)
assert(count("CreateCar") == 3, "zatrzymanie w trakcie ładowania")
