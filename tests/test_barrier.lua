-- Szlaban na komisariacie: lokalne ramiona, podnoszenie dla policji i radiowozu, sprzątanie.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "client/main", "client/barrier")
local n = Client.natives
local BOOTH = { x = -935.48, y = 1329.53, z = 23.33 }
local me, inCar, speed, carModel, role = { x = 0.0, y = 0.0, z = 0.0 }, false, 0.0, 0, "civ"
local alive, nextHandle, created = { [100] = true }, 200, {}
n.GetPlayerId = function() return 1 end
n.GetPlayerChar = function() return 7 end
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.IsPlayerDead = function() return false end
n.IsCharInAnyCar = function() return inCar end
n.GetCarCharIsUsing = function() return 51 end
n.GetCarSpeed = function() return speed end
n.GetCarModel = function() return carModel end
n.GetAllObjects = function(t)
  t[1] = 100
  return 1
end
n.DoesObjectExist = function(h) return alive[h] ~= nil end
n.GetObjectModel = function(h)
  if h == 100 then return 21350196 end
  return alive[h] and alive[h].model or 0
end
n.GetObjectCoordinates = function() return BOOTH.x, BOOTH.y, BOOTH.z end
n.GetObjectHeading = function() return 90.0 end
n.GetOffsetFromObjectInWorldCoords = function(_, x, y, z) return BOOTH.x + x, BOOTH.y + y, BOOTH.z + z end
n.CreateObject = function(model, x, y, z, network)
  local handle = nextHandle
  nextHandle = nextHandle + 1
  alive[handle] = { model = model }
  created[#created + 1] = { handle = handle, model = model, x = x, y = y, z = z, network = network }
  return handle
end
n.DeleteObject = function(h) alive[h] = nil end
local police = Game.GetHashKey("POLICE")
local regular = Game.GetHashKey("BLISTA")

Mock.builtin("scriptInit")
CnR.spawned = true
CnR.state.role = role
local function rot(handle)
  for i = #Client.calls, 1, -1 do
    local c = Client.calls[i]
    if c.name == "Game.SetObjectRotation" and c.args[1] == handle then return { select(2, table.unpack(c.args)) } end
  end
end
local function at(x)
  me = { x = BOOTH.x + x, y = BOOTH.y, z = BOOTH.z }
end

-- daleko: bez szukania budki
Mock.run(1200)
assert(Client.count(Client.calls, "Game.GetAllObjects") == 0)
at(90)
Mock.run(1200)
assert(Client.count(Client.calls, "Game.GetAllObjects") == 0, "od 80 m bez szukania")

-- przy budce (50 m): ramiona lokalne, kierunek jak budka, przesunięcia
at(50)
Mock.run(1100)
assert(Client.count(Client.calls, "Game.GetAllObjects") >= 1)
assert(#created == 2 and created[1].model == -1046467484 and created[2].model == -869586478)
assert(created[1].network == false and created[2].network == false, "obiekty lokalne")
assert(math.abs(created[1].x - (BOOTH.x + 3.97)) < 1e-6 and math.abs(created[2].x - (BOOTH.x - 3.97)) < 1e-6)
assert(Client.count(Client.calls, "Game.SetObjectHeading") == 2)
assert(math.abs(rot(created[1].handle)[3] - 90.0) < 1e-9)

-- cywil w zwykłym aucie, za szybko, pieszo: ramiona zostają na dole
inCar, speed, carModel, role = true, 4.0, regular, "civ"
at(3)
Mock.run(2200)
assert(math.abs(rot(created[1].handle)[2]) < 1e-9, "cywil bez radiowozu")
role, speed = "cop", 5.0
CnR.state.role = role
Mock.run(2200)
assert(math.abs(rot(created[1].handle)[2]) < 1e-9, "za szybko")

-- policjant wolno przy budce: ramiona w górę w 2 s do 84 stopni (pierwsze +, drugie -)
speed = 4.9
Mock.run(2200)
local a, b = rot(created[1].handle), rot(created[2].handle)
assert(math.abs(a[2] - 84) < 1e-9 and math.abs(b[2] + 84) < 1e-9)

-- radiowóz też podnosi, nawet u cywila
role, carModel, speed = "civ", regular, 4.9
CnR.state.role = role
at(11)
Mock.run(2200)
assert(math.abs(rot(created[1].handle)[2]) < 1e-9, "odjazd ponad 10 m opuszcza")
carModel, speed = police, 4.0
at(3)
Mock.run(2200)
assert(math.abs(rot(created[1].handle)[2] - 84) < 1e-9, "radiowóz")

-- pieszo opada
inCar = false
Mock.run(2200)
assert(math.abs(rot(created[1].handle)[2]) < 1e-9)

-- dalej niż 100 m: ramiona usunięte
at(101)
Mock.run(200)
assert(#created == 2 and Client.count(Client.calls, "Game.DeleteObject") == 2)

-- powrót: znowu tworzy ramiona; sprzątanie w CnR.onStop
at(50)
Mock.run(1100)
assert(#created == 4)
Mock.builtin("resourceStop", "cnr")
assert(Client.count(Client.calls, "Game.DeleteObject") == 4)
