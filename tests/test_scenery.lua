-- Sceneria: układ z configu i client/scenery.lua na udawanym świecie.
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util")
local scenery = Config.scenery

---------------------------------------------------------------- układ
-- osie pasów pętli przy bazie i dwóch wyjazdów, odczytane z plików dróg gry
local roads = {
  { { -260.7, -595.8 }, { -266.8, -598.1 }, { -275.5, -602.7 }, { -284.8, -608.7 }, { -282.3, -615.7 }, { -277.2, -624.6 }, { -272.8, -632.0 }, { -267.8, -633.5 }, { -262.6, -630.6 }, { -260.3, -623.9 }, { -260.6, -610.9 }, { -260.7, -595.8 } },
  { { -260.7, -595.8 }, { -253.9, -591.9 }, { -248.0, -589.9 }, { -241.8, -588.2 }, { -236.4, -586.8 } },
  { { -272.8, -632.0 }, { -282.3, -636.5 }, { -298.5, -645.5 }, { -311.9, -653.3 } },
}
local function fromSegment(p, a, b)
  local dx, dy = b[1] - a[1], b[2] - a[2]
  local t = math.max(0, math.min(1, ((p.x - a[1]) * dx + (p.y - a[2]) * dy) / (dx * dx + dy * dy)))
  return math.sqrt((p.x - a[1] - t * dx) ^ 2 + (p.y - a[2] - t * dy) ^ 2)
end

local models = {} -- z tabeli w dokumencie: nazwa -> połowa przekątnej podstawy
local doc = assert(io.open(ROOT .. "/docs/SCENERIA.md", "rb"))
for name, file, w, l, draw in doc:read("a"):gmatch("| `([%w_]+)` | `([%w_/]+%.%a+)` | ([%d.]+) × ([%d.]+) × [%d.]+ | [%d.]+ | (%d+) |") do
  assert(file:lower():match("%.ide$") and tonumber(draw) > 0)
  models[name] = math.sqrt(tonumber(w) ^ 2 + tonumber(l) ^ 2) / 2
end
doc:close()

local spots = { Config.spawn }
for _, place in ipairs(Config.places) do spots[#spots + 1] = place end
for _, spot in ipairs(Config.parking) do spots[#spots + 1] = spot end
assert(#spots > 1 + #Config.places, "miejsca na auta")
assert(#scenery.objects > 0 and #scenery.objects <= scenery.limit, "limit obiektów")
for i, o in ipairs(scenery.objects) do
  local half = assert(models[o.model], o.model .. " nie ma w docs/SCENERIA.md")
  assert(o.heading >= 0 and o.heading < 360 and math.abs(o.z - (Config.spawn.z - 1)) <= scenery.drop, o.model)
  for _, spot in ipairs(spots) do
    local d = math.sqrt((o.x - spot.x) ^ 2 + (o.y - spot.y) ^ 2) - half
    assert(d >= 5, ("obiekt %d (%s) %.1f m od miejsca %s, %s"):format(i, o.model, d, spot.x, spot.y))
  end
  for _, line in ipairs(roads) do
    for n = 1, #line - 1 do
      local d = fromSegment(o, line[n], line[n + 1]) - half
      assert(d >= 4, ("obiekt %d (%s) %.1f m od osi drogi"):format(i, o.model, d))
    end
  end
end

---------------------------------------------------------------- klient
local objects, me, ground, nextHandle, hasModel = {}, nil, nil, 100, true
local function count() local n = 0 for _ in pairs(objects) do n = n + 1 end return n end
local function fresh(on)
  Client.reset()
  objects, me, ground, hasModel = {}, { x = 900.0, y = 0.0, z = 5.0 }, 4.0, true
  local n = Client.natives
  n.GetCharCoordinates = function() return me.x, me.y, me.z end
  n.GetCharHeading = function() return 90.0 end
  n.GetOffsetFromCharInWorldCoords = function(_, _, y, z) return me.x, me.y + y, me.z + z end
  n.HasModelLoaded = function() return true end
  n.IsModelInCdimage = function() return hasModel end
  n.GetGroundZFor3dCoord = function() return ground ~= nil, ground or 0.0 end
  n.CreateObject = function(model, x, y, z, networked)
    assert(networked == false, "obiekt tylko lokalny")
    nextHandle = nextHandle + 1
    objects[nextHandle] = { x = x, y = y, z = z }
    return nextHandle
  end
  n.DoesObjectExist = function(o) return objects[o] ~= nil end
  n.DeleteObject = function(o) assert(objects[o], "drugi raz kasowany obiekt") objects[o] = nil return 0 end
  n.FreezeObjectPosition = function(o, frozen) objects[o].frozen = frozen end
  Mock.load("shared/config", "shared/util", "shared/locale")
  Config.scenery.on, Config.dev = on, true
  Mock.load("client/main", "client/scenery", "client/dev")
  Mock.builtin("scriptInit")
  CnR.spawned = true
  Mock.run(1500)
end
local function go(x, y) me.x, me.y = x + 0.0, y + 0.0 Mock.run(2500) end
local base, all = Config.spawn, #scenery.objects

fresh(true)
assert(count() == 0, "z daleka nic")
go(base.x, base.y)
assert(count() == all)
for _, o in pairs(objects) do assert(o.frozen and o.z == ground) end
go(base.x, base.y)
assert(count() == all, "bez drugich kopii")
objects[next(objects)] = nil -- gra usunęła obiekt
go(base.x, base.y)
assert(count() == all)
go(base.x + 1000, base.y)
assert(count() == 0, "po odejściu wszystko znika")

-- grunt: brak, za wysoko, za nisko; potem się wczytał
for _, z in ipairs({ false, 5.7, 2.5 }) do
  ground = z or nil
  go(base.x, base.y)
  assert(count() == 0, "zła wysokość")
end
ground = 4.6
go(base.x, base.y)
assert(count() == all)

-- wyłączenie zasobu, także z obiektem próbnym
Mock.builtin("chatCommand", "/obj BM_CONE_1")
Mock.run(100)
assert(count() == all + 1 and Client.said('{ model = "BM_CONE_1", x = -275.5, y = -599.7, z = 4.0, heading = 90 },'))
Mock.builtin("chatCommand", "/obj BM_CONE_3")
Mock.run(100)
assert(count() == all + 1, "nowy zastępuje poprzedni")
Mock.builtin("chatCommand", "/obj")
assert(count() == all)
Mock.builtin("chatCommand", "/obj BM_CONE_1")
Mock.run(100)
Mock.builtin("resourceStop", "cnr")
assert(count() == 0, "onStop sprząta")

-- limit, zły model pytany raz, wyłącznik
fresh(true)
Config.scenery.limit = 2
go(base.x, base.y)
assert(count() == 2)
fresh(true)
hasModel = false
go(base.x, base.y)
local logs = #Client.log
go(base.x, base.y)
assert(count() == 0 and #Client.log == logs, "zły model nie jest ładowany w kółko")
fresh(false)
go(base.x, base.y)
assert(count() == 0, "wyłącznik")
