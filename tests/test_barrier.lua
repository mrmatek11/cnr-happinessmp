-- Szlabany na mapie: lokalne ramiona, otwieranie policyjne i ogólne, dwie budki East Holland, sprzątanie.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "client/main", "client/barrier")
local n = Client.natives
local places = Config.barriers.places
local BOOTH_MODEL = 21350196
local me, inCar, speed, carModel, role = { x = 0.0, y = 0.0, z = 0.0 }, false, 0.0, 0, "civ"
local alive, nextHandle, created = {}, 1000, {}
for i, p in ipairs(places) do
  alive[100 + i] = { model = BOOTH_MODEL, x = p.x, y = p.y, z = p.z }
end
n.GetPlayerId = function() return 1 end
n.GetPlayerChar = function() return 7 end
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.IsPlayerDead = function() return false end
n.IsCharInAnyCar = function() return inCar end
n.GetCarCharIsUsing = function() return 51 end
n.GetCarSpeed = function() return speed end
n.GetCarModel = function() return carModel end
n.GetAllObjects = function(t)
  local count = 0
  for h, o in pairs(alive) do
    if o.model == BOOTH_MODEL then
      count = count + 1
      t[count] = h
    end
  end
  return count
end
n.DoesObjectExist = function(h) return alive[h] ~= nil end
n.GetObjectModel = function(h)
  if alive[h] then return alive[h].model end
  return 0
end
n.GetObjectCoordinates = function(h)
  local o = alive[h]
  if o then return o.x, o.y, o.z end
  return 0.0, 0.0, 0.0
end
n.GetObjectHeading = function() return 90.0 end
n.GetOffsetFromObjectInWorldCoords = function(h, x, y, z)
  local o = alive[h]
  return o.x + x, o.y + y, o.z + z
end
n.CreateObject = function(model, x, y, z, network)
  local handle = nextHandle
  nextHandle = nextHandle + 1
  alive[handle] = { model = model, x = x, y = y, z = z }
  created[#created + 1] = { handle = handle, model = model, x = x, y = y, z = z, network = network }
  return handle
end
n.DeleteObject = function(h) alive[h] = nil end
local police = Game.GetHashKey("POLICE")
local regular = Game.GetHashKey("BLISTA")

Mock.builtin("scriptInit")
CnR.spawned = true
local function setRole(r)
  role = r
  CnR.state.role = r
end
setRole("civ")
local function rot(handle)
  for i = #Client.calls, 1, -1 do
    local c = Client.calls[i]
    if c.name == "Game.SetObjectRotation" and c.args[1] == handle then return { select(2, table.unpack(c.args)) } end
  end
end
local function at(idx, dx, dy)
  local p = places[idx]
  me = { x = p.x + (dx or 0.0), y = p.y + (dy or 0.0), z = p.z }
end
local function deletedFrom(from, to)
  for i = from, to or #created do
    assert(not alive[created[i].handle], "ramię usunięte")
  end
end

-- daleko: bez szukania budki
Mock.run(1200)
assert(Client.count(Client.calls, "Game.GetAllObjects") == 0)

-- przy ogólnym miejscu (50 m): ramiona lokalne, kierunek jak budka, przesunięcia
at(4, 50)
Mock.run(1100)
assert(Client.count(Client.calls, "Game.GetAllObjects") >= 1)
assert(#created == 2 and created[1].model == -1046467484 and created[2].model == -869586478)
assert(created[1].network == false and created[2].network == false, "obiekty lokalne")
local p4 = places[4]
assert(math.abs(created[1].x - (p4.x + 3.97)) < 1e-6 and math.abs(created[2].x - (p4.x - 3.97)) < 1e-6)
assert(Client.count(Client.calls, "Game.SetObjectHeading") == 2)
assert(math.abs(rot(created[1].handle)[3] - 90.0) < 1e-9)

-- cywil w zwykłym aucie przy ogólnym miejscu: ramiona w górę w 2 s do 84 stopni (pierwsze +, drugie -)
inCar, speed, carModel, role = true, 4.0, regular, "civ"
setRole("civ")
at(4, 3)
Mock.run(2200)
local a, b = rot(created[1].handle), rot(created[2].handle)
assert(math.abs(a[2] - 84) < 1e-9 and math.abs(b[2] + 84) < 1e-9, "cywil przy ogólnym miejscu")

-- odjazd ponad 10 m opuszcza ramiona
at(4, 11)
Mock.run(2200)
assert(math.abs(rot(created[1].handle)[2]) < 1e-9, "odjazd ponad 10 m opuszcza")

-- policyjne miejsce: cywil bez radiowozu nie otwiera
local policeFrom = #created + 1
at(1, 50)
Mock.run(1100)
assert(#created == policeFrom + 1, "policyjne miejsce tworzy ramiona")
deletedFrom(1, 2) -- ramiona ogólnego miejsca posprzątane po zmianie miejsca
local pa, pb = created[policeFrom].handle, created[policeFrom + 1].handle
inCar, speed, carModel = true, 4.0, regular
setRole("civ")
at(1, 3)
Mock.run(2200)
assert(math.abs(rot(pa)[2]) < 1e-9, "cywil bez radiowozu")
setRole("cop")
speed = 5.0
Mock.run(2200)
assert(math.abs(rot(pa)[2]) < 1e-9, "za szybko")

-- policjant wolno przy budce: ramiona w górę
speed = 4.9
Mock.run(2200)
assert(math.abs(rot(pa)[2] - 84) < 1e-9 and math.abs(rot(pb)[2] + 84) < 1e-9, "policjant")

-- radiowóz też podnosi, nawet u cywila
setRole("civ")
carModel, speed = police, 4.0
at(1, 11)
Mock.run(2200)
assert(math.abs(rot(pa)[2]) < 1e-9, "odjazd ponad 10 m opuszcza")
at(1, 3)
Mock.run(2200)
assert(math.abs(rot(pa)[2] - 84) < 1e-9, "radiowóz")

-- pieszo opada
inCar = false
Mock.run(2200)
assert(math.abs(rot(pa)[2]) < 1e-9)

-- dalej niż 100 m: ramiona usunięte, następny skan od razu po powrocie
local deleteBefore = Client.count(Client.calls, "Game.DeleteObject")
me = { x = 0.0, y = 0.0, z = 0.0 }
Mock.run(1200)
assert(Client.count(Client.calls, "Game.DeleteObject") - deleteBefore == 2, "sprzątanie po odjechaniu")
deletedFrom(policeFrom)

-- dwie budki East Holland naraz: obie dostają ramiona, jeden GetAllObjects na skan
local scansBefore = Client.count(Client.calls, "Game.GetAllObjects")
local eastFrom = #created + 1
at(2, 0)
Mock.run(1100)
assert(Client.count(Client.calls, "Game.GetAllObjects") - scansBefore == 1, "jeden GetAllObjects dla wszystkich miejsc")
assert(#created == eastFrom + 3, "ramiona obu budek East Holland")
setRole("cop")
inCar, speed, carModel = true, 4.0, regular
at(2, 3)
Mock.run(2200)
assert(math.abs(rot(created[eastFrom].handle)[2] - 84) < 1e-9, "pierwsza budka East Holland")
assert(math.abs(rot(created[eastFrom + 2].handle)[2]) < 1e-9, "druga budka East Holland zamknięta")
at(3, 3)
Mock.run(2200)
assert(math.abs(rot(created[eastFrom].handle)[2]) < 1e-9, "pierwsza budka opada")
assert(math.abs(rot(created[eastFrom + 2].handle)[2] - 84) < 1e-9, "druga budka East Holland")

-- powrót: nowe ramiona, sprzątanie po odjechaniu i w CnR.onStop
local returnFrom = #created + 1
at(4, 50)
Mock.run(1100)
assert(#created == returnFrom + 1, "powrót tworzy ramiona")
deletedFrom(eastFrom, eastFrom + 3)
local stopDeletes = Client.count(Client.calls, "Game.DeleteObject")
Mock.builtin("resourceStop", "cnr")
assert(Client.count(Client.calls, "Game.DeleteObject") - stopDeletes == 2, "onStop usuwa ramiona")
deletedFrom(returnFrom)
