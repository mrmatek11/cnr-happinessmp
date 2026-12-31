-- Sceneria: układ z configu i client/scenery.lua na udawanym świecie.
if DEFS then
  dofile(ROOT .. "/tests/mock_client.lua")
  Client.reset()
end
Mock.load("shared/config", "shared/util")
local scenery = Config.scenery

---------------------------------------------------------------- układ
-- osie pasów pętli przy bazie i dwóch wyjazdów, odczytane z plików dróg gry
local roads = {
  { { -260.735, -595.804 }, { -266.752, -598.057 }, { -275.518, -602.657 }, { -284.804, -608.651 }, { -282.254, -615.685 }, { -277.155, -624.565 }, { -272.759, -632.038 }, { -267.835, -633.533 }, { -262.648, -630.631 }, { -260.274, -623.949 }, { -260.625, -610.937 }, { -260.735, -595.804 } },
  { { -260.735, -595.804 }, { -253.943, -591.85 }, { -248.006, -589.882 }, { -241.824, -588.225 }, { -236.415, -586.776 } },
  { { -272.759, -632.038 }, { -282.269, -636.487 }, { -298.535, -645.518 }, { -311.936, -653.32 } },
  { { -243.557, -598.754 }, { -248.566, -579.854 } },
  { { -293.853, -632.754 }, { -283.65, -649.178 } },
  { { -242.922, -605.686 } }, -- samotny węzeł paths4
}

local models = {}
local doc = assert(io.open(ROOT .. "/docs/SCENERIA.md", "rb"))
for name, x, y, u, v in doc:read("a"):gmatch("| `([%w_]+)` | `[%w_]+%.ide` | ([-.%d]+) | ([-.%d]+) | ([-.%d]+) | ([-.%d]+) |") do
  models[name] = { tonumber(x), tonumber(y), tonumber(u), tonumber(v) }
end
doc:close()

-- Prostokąt także dla odcinka drogi (zerowa szerokość).
local function box(x, y, angle, w, h)
  local c, s = math.cos(angle), math.sin(angle)
  return { x = x, y = y, axes = { { c, s, w }, { -s, c, h } } }
end

local function radius(b, axis)
  local r = 0
  for _, a in ipairs(b.axes) do r = r + math.abs(a[1] * axis[1] + a[2] * axis[2]) * a[3] end
  return r
end

-- Wystarczy odstęp na jednej osi rozdzielającej.
local function gap(a, b)
  local best = -math.huge
  for _, axis in ipairs({ a.axes[1], a.axes[2], b.axes[1], b.axes[2] }) do
    local d = math.abs((a.x - b.x) * axis[1] + (a.y - b.y) * axis[2])
    best = math.max(best, d - radius(a, axis) - radius(b, axis))
  end
  return best
end

local function distance(b, p)
  local sum = 0
  for _, a in ipairs(b.axes) do
    local d = math.abs((p.x - b.x) * a[1] + (p.y - b.y) * a[2])
    sum = sum + math.max(0, d - a[3]) ^ 2
  end
  return math.sqrt(sum)
end

local spots = { Config.spawn, Config.jail, Config.hospital }
for _, place in ipairs(Config.places) do spots[#spots + 1] = place end
local dealer = scenery.dealer
local all = #scenery.objects + #scenery.cars
assert(#Config.parking > 0 and scenery.limit <= 100 and scenery.crewLimit <= 10)
for _, area in ipairs({ scenery, scenery.yard, dealer, scenery.meet }) do
  assert(#area.objects + #area.cars <= scenery.limit and #area.people <= scenery.crewLimit)
end
local function segment(x, y, u, v)
  local dx, dy = u - x, v - y
  return box(x + dx / 2, y + dy / 2, math.atan(dy, dx), math.sqrt(dx * dx + dy * dy) / 2, 0)
end

-- Pomiar z gry (cnr SCAN): wiersz to y, znak to x od -360. # dach, ? brak gruntu, - jezdnia, 0 i 1 chodnik.
local terrain = {}
for line in io.lines(ROOT .. "/tests/skan_bazy.txt") do
  local y, row = line:match("^(%S+) (%S+)")
  terrain[tonumber(y)] = row
end

-- Od bramy do pętli i dalej między rzędami. Pieszo od bazy do dyspozytora.
local lane = segment(-260.7, -595.8, -284.8, -608.65)
local dispatcher = Config.trucker.spots[1]
assert(dispatcher == scenery.people[1])
local walk = {
  segment(Config.spawn.x, Config.spawn.y, -287, -605.6),
  segment(-287, -605.6, -299.5, -605.6),
  segment(-299.5, -605.6, dispatcher.x, dispatcher.y),
}
-- Krzaki z plików mapy: x, y, promień pnia i gęstwiny. Wystrój nie może w nich stać.
local greens = { { -246.9, -633.1, 3 }, { -247.7, -619.8, 3 }, { -266.5, -618.3, 3 }, { -267.7, -611.4, 3 }, { -247.8, -603.2, 3 },
  { -302.1, -626.2, 1.7 }, { -300, -629.2, 1.7 }, { -297.9, -628, 1.7 }, { -299.9, -625, 1.7 },
  { -322.4, -590.9, 1.7 }, { -320, -589.9, 1.7 }, { -324.1, -588.3, 1.7 }, { -321.7, -586.6, 1.7 } }
-- Punkt usług zostaje na miejscu. Postać stoi na wysepce obok latarni.
local npc = Config.base.npc
assert(Config.base == Config.places[43] and Config.base.x == -278.9 and Config.base.y == -604.8)
assert(npc.kind == "base" and npc.heading == 30 and npc.z == 5)
assert(CnR.distance(npc, Config.spawn) >= 6 and CnR.distance(npc, Config.spawn) <= 15)
local cell = math.floor(npc.x + 0.5) + 361
assert(terrain[math.floor(npc.y + 0.5)]:sub(cell, cell) == "0")
assert(distance(lane, npc) > 4 and distance(walk[1], npc) > 4)
for _, p in ipairs(Config.parking) do assert(distance(box(p.x, p.y, math.rad(p.heading), 1.5, 3.5), npc) > 0.5) end
for _, g in ipairs(greens) do assert((npc.x - g[1])^2 + (npc.y - g[2])^2 > g[3]^2) end
-- Warsztat mechanika: postać przy stanowisku z autem, z dala od jezdni, i najwyżej 15 nowych obiektów.
local workshop = Config.places[44]
assert(workshop.kind == "garage" and workshop.atBase and workshop.npc and workshop.npc.kind == "garage")
assert(distance(lane, workshop.npc) > 3 and CnR.distance(workshop.npc, workshop) <= Config.robbery.radius)
local wsCell = math.floor(workshop.npc.x + 0.5) + 361
assert(terrain[math.floor(workshop.npc.y + 0.5)]:sub(wsCell, wsCell) == "-", "mechanik na asfalcie")
local wsModels = {}
for _, o in ipairs(scenery.objects) do wsModels[o.model] = (wsModels[o.model] or 0) + 1 end
assert(#scenery.objects == 41 and wsModels.CJ_IND_LIGHT_1 == 1 and wsModels.EC_hbr_trucktyre >= 3 and wsModels.BM_drum_1 >= 3,
  "warsztat: 26 starych i 15 nowych obiektów")
local boxes = {}
for i = 1, all + #scenery.people do
  local o = scenery.objects[i] or scenery.cars[i - #scenery.objects] or scenery.people[i - all]
  local car = i > #scenery.objects and i <= all
  local bay = o.bay or scenery.bay
  local bounds = i <= #scenery.objects and assert(models[o.model], o.model) or { -bay.x, -bay.y, bay.x, bay.y }
  if i > all then
    assert(Config.npc.idles[o.idle])
    local r = scenery.radius
    bounds = { -r, -r, r, r }
  end
  local x, y, u, v = table.unpack(bounds)
  local angle = math.rad(o.heading)
  local c, s = math.cos(angle), math.sin(angle)
  local b = box(o.x + (c * (x + u) - s * (y + v)) / 2, o.y + (s * (x + u) + c * (y + v)) / 2,
    angle, (u - x) / 2, (v - y) / 2)
  assert(o.heading >= 0 and o.heading < 360 and math.abs(o.z - (Config.spawn.z - 1)) <= scenery.drop, o.model)
  -- Tylko obszar sprawdzony z zapasem 4 m w paths*.ipl.
  local rx, ry = radius(b, { 1, 0 }), radius(b, { 0, 1 })
  assert(b.x - rx > -348 and b.x + rx < -246 and b.y - ry > -640 and b.y + ry < -579, o.model)
  for _, p in ipairs(spots) do assert(distance(b, p) >= 5, o.model .. " miejsce " .. p.x) end
  for j, other in ipairs(boxes) do assert(gap(b, other) >= 0.1, o.model .. " kolizja " .. j) end
  for _, g in ipairs(greens) do assert(distance(b, { x = g[1], y = g[2] }) >= g[3], o.model .. " w krzakach " .. g[1]) end
  -- Dwa poziomy: asfalt w liniach miejsc albo chodnik.
  local ground = o.z - (o.idle and scenery.lift or 0)
  local asphalt = math.abs(ground - Config.trucker.z) < 0.01
  assert(asphalt or ground == 4, o.model)
  if car then assert(o.bay and bay.x >= 1.2 and bay.y >= 2.5) end
  for px = math.ceil(b.x - rx - 0.5), math.floor(b.x + rx + 0.5) do
    for py = math.ceil(b.y - ry - 0.5), math.floor(b.y + ry + 0.5) do
      if distance(b, { x = px, y = py }) <= 0.5 then
        local cell = terrain[py]:sub(px + 361, px + 361)
        assert(cell:match(asphalt and "%-" or "[01]"), ("%s %d stoi na '%s' w %d %d"):format(o.model, i, cell, px, py))
      end
    end
  end
  assert(gap(b, lane) >= 3, o.model .. " pas między rzędami")
  if o ~= dispatcher then
    for _, path in ipairs(walk) do assert(gap(b, path) >= 0.55, o.model .. " dojście do pracy") end
  end
  for _, p in ipairs(Config.parking) do
    assert(gap(b, box(p.x, p.y, math.rad(p.heading), 1.5, 3.5)) >= Config.trucker.margin, o.model)
  end
  assert(distance(b, npc) > 1)
  boxes[i] = b
  for _, line in ipairs(roads) do
    for j, p in ipairs(line) do
      local q = line[j + 1] or p
      local road = segment(p[1], p[2], q[1], q[2])
      assert(gap(b, road) >= 4, o.model .. " droga " .. p[1])
    end
  end
end

-- Dojazd o szerokości 4 m do najbliższego węzła pętli.
for _, p in ipairs(spots) do
  if CnR.distance(Config.spawn, p) < scenery.distance then
    local nearest, best = nil, math.huge
    for _, node in ipairs(roads[1]) do
      local d = (p.x - node[1]) ^ 2 + (p.y - node[2]) ^ 2
      if d < best then nearest, best = node, d end
    end
    local access = segment(p.x, p.y, nearest[1], nearest[2])
    for i, b in ipairs(boxes) do assert(gap(b, access) >= 2, "dojazd " .. i) end
  end
end

-- Ciężarówki stają na jezdni, nie w ścianie ani na wystroju.
do
  local cfg = Config.trucker
  local bays = {}
  for _, p in ipairs(cfg.lane) do
    for px = math.ceil(p[1] - cfg.halfLength), math.floor(p[1] + cfg.halfLength) do
      for py = math.ceil(p[2] - cfg.halfWidth), math.floor(p[2] + cfg.halfWidth) do
        assert(terrain[py]:sub(px + 361, px + 361):match("[-01]"), ("ciężarówka w ścianie %d %d"):format(px, py))
      end
    end
    local truck = box(p[1], p[2], 0, cfg.halfLength, cfg.halfWidth)
    assert(distance(truck, npc) > 1)
    for _, b in ipairs(bays) do assert(gap(b, truck) > 0) end
    bays[#bays + 1] = truck
    for i, b in ipairs(boxes) do assert(gap(b, truck) > 1, "ciężarówka na wystroju " .. i) end
    -- Prosto na wschód do osi pętli, z zapasem jak przy podstawianiu auta.
    for _, path in ipairs(walk) do assert(gap(truck, path) >= 0.55) end
    local exit = segment(p[1], p[2], p[1] + cfg.halfLength + cfg.halfWidth, p[2])
    for i, b in ipairs(boxes) do assert(gap(b, exit) >= cfg.halfWidth + cfg.margin, "wyjazd " .. i) end
    for _, spot in ipairs(Config.parking) do assert(distance(truck, spot) >= 3, "ciężarówka na parkingu") end
  end
end

---------------------------------------------------------------- plac ciężarówek
local yard, yardPlace = scenery.yard, nil
for _, index in ipairs(Config.trucker.stops) do
  if index == Config.trucker.yard.place then yardPlace = Config.places[index] end
end
assert(yardPlace, "kursy jadą też na plac")
local function footprint(area, i)
  local car = i > #area.objects
  local o = area.objects[i] or area.cars[i - #area.objects] or area.people[i - #area.objects - #area.cars]
  local bay, r = o.bay or scenery.bay, scenery.radius
  local x, y, u, v = table.unpack(o.idle and { -r, -r, r, r } or car and { -bay.x, -bay.y, bay.x, bay.y } or assert(models[o.model], o.model))
  local a = math.rad(o.heading)
  local c, s = math.cos(a), math.sin(a)
  return box(o.x + (c * (x + u) - s * (y + v)) / 2, o.y + (s * (x + u) + c * (y + v)) / 2, a, (u - x) / 2, (v - y) / 2), o
end

-- Salon: pasy między witrynami a krawężnikami z manhat08, drzwi i węzły z paths*.ipl.
local showroom = Config.places[18]
assert(showroom.kind == "dealer" and showroom.x == 51 and showroom.y == 808)
local display = {}
local door = segment(51.805, 806.593, 54.486, 809.273)
local nodes = { { x = 49.348, y = 812.018 }, { x = 48.525, y = 804.055 }, { x = 63.704, y = 812.625 } }
for i = 1, #dealer.objects + #dealer.cars + #dealer.people do
  local b, o = footprint(dealer, i)
  assert(o.heading % 90 == 0 and math.abs(o.z - (o.idle and scenery.lift or 0) - 13.66) < 0.01, o.model)
  local rx, ry = radius(b, { 1, 0 }), radius(b, { 0, 1 })
  assert(b.x - rx > 45.5 and b.x + rx < 51.2 and b.y - ry > 786.3 and b.y + ry < 806.3
      or b.y - ry > 809.9 and b.y + ry < 815.6 and b.x - rx > 54.5 and b.x + rx < 84.9, i)
  assert(distance(b, showroom) > 3 and gap(b, door) > 1.4, "wejście " .. i)
  for _, p in ipairs(nodes) do assert(distance(b, p) > 3, "odbiór auta " .. i) end
  for j, other in ipairs(display) do assert(gap(b, other) > 0.1, "salon " .. i .. " i " .. j) end
  display[i] = b
end
assert(#display >= 12 and #display <= 25)

-- Zlot: wjazd od zachodu, skręt na południe i pas 7 m między rzędami.
local meet, reserved = scenery.meet, {
  box(-1122, 687, 0, 9, 4), box(-1115, 675, 0, 4, 10), box(-1107, 669, 0, 9, 4),
  box(-1102.5, 650, 0, 3.5, 15),
}
for _, x in ipairs({ -1109, -1096 }) do
  for y = 640, 660, 4 do
    local bay = box(x, y, 0, 3, 1.5)
    for _, b in ipairs(reserved) do assert(gap(b, bay) >= 0) end
    reserved[#reserved + 1] = bay
  end
end
for i = 1, #meet.objects + #meet.cars + #meet.people do
  local b, o = footprint(meet, i)
  for j, other in ipairs(reserved) do assert(gap(b, other) > 0, o.model .. " zlot " .. j) end
  reserved[#reserved + 1] = b
end

local yardBoxes = {}
for i = 1, #yard.objects + #yard.cars + #yard.people do
  local b, o = footprint(yard, i)
  local rx, ry, area = radius(b, { 1, 0 }), radius(b, { 0, 1 }), yard.area
  assert(b.x - rx > area.x1 and b.x + rx < area.x2 and b.y - ry > area.y1 and b.y + ry < area.y2, o.model .. " poza placem " .. i)
  assert(distance(b, yardPlace) >= 3, o.model .. " na punkcie " .. i)
  for j = 2, #yard.lane do
    local p, q = yard.lane[j - 1], yard.lane[j]
    assert(gap(b, segment(p[1], p[2], q[1], q[2])) >= 4, o.model .. " na przejeździe " .. i)
  end
  for j, other in ipairs(yardBoxes) do assert(gap(b, other) > 0, o.model .. " kolizja " .. i .. " " .. j) end
  yardBoxes[i] = b
end

local cfg = Config.trucker
for i, p in ipairs(cfg.yard.lane) do
  local b = box(p[1], p[2], 0, cfg.halfLength, cfg.halfWidth)
  assert(b.x - cfg.halfLength > yard.area.x1 and b.x + cfg.halfLength < yard.area.x2)
  assert(b.y - cfg.halfWidth > yard.area.y1 and b.y + cfg.halfWidth < yard.area.y2)
  assert(distance(b, { x = p[1], y = yard.lane[4][2] }) == 0)
  assert((p[3] or cfg.heading) == (i == 1 and 270 or 90))
  for j, other in ipairs(yardBoxes) do assert(gap(b, other) > 0, "pas Acter " .. i .. " kolizja " .. j) end
  yardBoxes[#yardBoxes + 1] = b
end

-- Nowe dyspozytornie: ciągnik z naczepą (21 m) i 12 m wyjazdu bez wystroju, sąsiada i postaci. Bryły mapy: zaladunek_*.png.
for id = 3, #cfg.sites do
  local site, spot, taken = cfg.sites[id], cfg.spots[id], {}
  for i = 1, #scenery.freight.objects do
    local o = scenery.freight.objects[i]
    if CnR.distance(o, spot) < 50 then
      local b = footprint({ objects = scenery.freight.objects, cars = {}, people = {} }, i)
      assert(o.z == site.z and distance(b, spot) > 0.8, o.model .. " na dyspozytorze " .. id)
      for _, other in ipairs(taken) do assert(gap(b, other) > 0.5, "wystrój " .. id) end
      taken[#taken + 1] = b
    end
  end
  assert(#taken == 2 and spot.z == site.z + scenery.lift)
  for i, p in ipairs(site.lane) do
    local way = (p[3] or cfg.heading) == 270 and 1 or -1
    assert(way == 1 or p[3] == 90, "klient sprawdza pas wzdłuż X")
    local b = segment(p[1] - way * 16, p[2], p[1] + way * 19, p[2])
    assert(distance(b, spot) > cfg.halfWidth, "postać na pasie " .. id)
    for j, other in ipairs(taken) do assert(gap(b, other) >= (j > 2 and 2 * cfg.halfWidth or cfg.halfWidth), "pas " .. id .. " " .. i) end
    taken[#taken + 1] = b
  end
end

---------------------------------------------------------------- klient
if not DEFS then return end
local objects, me, ground, nextHandle, hasModel = {}, nil, nil, 100, true
local function count() local n = 0 for _ in pairs(objects) do n = n + 1 end return n end
local crew, hour, lights, blocked, last, action, order, seenCars
local function fresh(on)
  Client.reset()
  objects, me, ground, hasModel = {}, { x = 900.0, y = 0.0, z = 5.0 }, 4.0, true
  crew, hour, lights, blocked, last = {}, 12, 0, false, nil
  order = {}
  local n = Client.natives
  n.GetTimeOfDay = function() return hour, 0 end
  n.DrawLightWithRange = function(x, y, z)
    assert((hour >= 20 or hour < 6) and CnR.distance(me, { x = x, y = y, z = z }) <= 60)
    lights = lights + 1
  end
  n.IsAreaOccupied = function(x, y, z, u, v, w, buildings, cars, people, props, dummy)
    assert(x < u and y < v and z < w and cars and people and not (buildings or props or dummy),
      "flaga budynków zgłasza zajęte wszędzie")
    seenCars = true
    return blocked
  end
  n.RequestModel = function()
    assert(last ~= Mock.now, "dwa modele w klatce")
    last = Mock.now
  end
  n.CreateChar = function(_, _, x, y, z, net)
    assert(not net)
    nextHandle = nextHandle + 1
    order[#order + 1] = { x = x, y = y, z = 5 }
    crew[nextHandle] = { x = x, y = y, z = z }
    return nextHandle
  end
  n.DoesCharExist = function(h) return crew[h] ~= nil end
  n.DeleteChar = function(h) crew[h] = nil return 0 end
  n.ChangeCarColour = function(h, c) objects[h].colour = c end
  n.GetCharCoordinates = function(h) local p = crew[h] or me return p.x, p.y, p.z end
  n.GetCharHeading = function() return 90.0 end
  n.GetOffsetFromCharInWorldCoords = function(_, _, y, z) return me.x, me.y + y, me.z + z end
  n.HasModelLoaded = function() return true end
  n.IsModelInCdimage = function() return hasModel end
  n.GetGroundZFor3dCoord = function() return ground ~= nil, ground or 0.0 end
  n.CreateObject = function(model, x, y, z, networked)
    assert(networked == false, "obiekt tylko lokalny")
    nextHandle = nextHandle + 1
    order[#order + 1] = { x = x, y = y, z = 4 }
    objects[nextHandle] = { x = x, y = y, z = z }
    return nextHandle
  end
  n.DoesObjectExist = function(o) return objects[o] ~= nil end
  n.DeleteObject = function(o) assert(objects[o], "drugi raz kasowany obiekt") objects[o] = nil return 0 end
  n.FreezeObjectPosition = function(o, frozen) objects[o].frozen = frozen end
  n.GetModelDimensions = function() return -1, -2.5, -1, 1, 2.5, 3 end
  n.OpenCarDoor = function(h, door) objects[h].bonnet = door end
  n.CreateCar = function(...)
    local car = n.CreateObject(...)
    objects[car].car = true
    return car
  end
  n.GetCarCoordinates = function(h) local o = objects[h] return o.x, o.y, o.z end
  n.IsCarDead = function(h) return objects[h].dead or false end
  n.DoesVehicleExist = function(o) return objects[o] and objects[o].car or false end
  n.SetCarOnGroundProperly = function(o) objects[o].z = ground return true end
  n.FreezeCarPosition = n.FreezeObjectPosition
  n.LockCarDoors = function(o, mode) objects[o].lock = mode end
  n.SetVehicleIsConsideredByPlayer = function(o, value) objects[o].usable = value end
  n.SetCarEngineOn = function(o, value) objects[o].engine = value end
  n.DeleteCar = function(o) assert(objects[o].car) objects[o] = nil end
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_dev")
  Config.scenery.on, Config.dev = on, true
  Config.places = {}
  Mock.load("client/main")
  CnR.addAction = function(fn) action = fn end
  CnR.onPage = function() end
  CnR.checkPreview = function() end
  CnR.characterView = function() return false end
  Mock.load("client/npc", "client/scenery", "client/dev")
  CnR.paint = function(h, c, c2) Game.ChangeCarColour(h, c, c2) end
  Mock.builtin("scriptInit")
  CnR.spawned = true
  Mock.run(1500)
end
local function go(x, y) me.x, me.y = x + 0.0, y + 0.0 Mock.run(6000) end
local base = Config.spawn

fresh(true)
assert(count() == 0, "z daleka nic")
go(base.x, base.y)
assert(count() == all)
for _, o in pairs(objects) do
  assert(o.frozen and o.z == ground)
  if o.car then
    local spot
    for _, p in ipairs(scenery.cars) do if p.x == o.x and p.y == o.y then spot = p end end
    assert(spot and o.bonnet == spot.bonnet)
    assert(o.colour and o.lock == 2 and o.usable == false and o.engine == false)
  end
end
go(base.x, base.y)
assert(count() == all, "bez drugich kopii")
objects[next(objects)] = nil -- gra usunęła obiekt
go(base.x, base.y)
assert(count() == all)
go(base.x + 1000, base.y)
assert(count() == 0, "po odejściu wszystko znika")

-- grunt: brak, za wysoko, za nisko; potem się wczytał
for _, z in ipairs({ false, 5.7, 2.3 }) do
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
assert(not next(crew))
assert(count() == 0, "onStop sprząta")

-- limit, zły model pytany raz, wyłącznik
fresh(true)
Config.scenery.limit = 2
go(base.x, base.y)
assert(count() == 2)
Config.scenery.crewLimit = 1
ground = 7.7
go(Config.meet.x, Config.meet.y)
assert(count() == 2 and next(crew), "odległe wpisy nie zużywają limitu zlotu")
fresh(true)
hasModel = false
go(base.x, base.y)
local logs = #Client.log
go(base.x, base.y)
assert(count() == 0 and #Client.log == logs, "zły model nie jest ładowany w kółko")
fresh(true)
Client.natives.GetModelDimensions = function() return -1, -7, -1, 1, 5, 3 end
go(base.x, base.y)
assert(count() == #scenery.objects, "auto wystaje poza stanowisko")
fresh(false)
go(base.x, base.y)
assert(count() == 0 and next(crew) and not next(crew, next(crew)), "wyłącznik zostawia samego dyspozytora")
ground = 3.5
go(yardPlace.x, yardPlace.y)
assert(count() == #yard.objects + #yard.cars, "plac stoi mimo wyłącznika")

fresh(true)
blocked = true
go(yardPlace.x, yardPlace.y)
assert(next(crew) and count() == #yard.objects, "zajęte miejsce zatrzymuje tylko ciężarówki")
for _, o in pairs(objects) do assert(not o.car) end
blocked = false
go(yardPlace.x, yardPlace.y)
assert(count() == #yard.objects + #yard.cars)
for _, change in ipairs({ { "dead", true }, { "x", 0 } }) do -- rozbite i przesunięte auto wraca na miejsce
  local old
  for h, o in pairs(objects) do
    if o.car then old = h end
  end
  objects[old][change[1]] = change[2]
  go(yardPlace.x, yardPlace.y)
  assert(not objects[old] and count() == #yard.objects + #yard.cars, change[1])
end
go(900, 0)
blocked, order = false, {}
go(-302, -604)
for i = 2, #order do
  assert(CnR.distance(me, order[i - 1]) <= CnR.distance(me, order[i]), "kolejność ładowania")
end
local n = 0
for _ in pairs(crew) do n = n + 1 end
assert(n == #scenery.people and not action() and lights == 0)
assert(seenCars, "ciężarówka nie może stanąć w aucie gracza")
hour = 20
Mock.run(500)
lights = 0
Mock.run(50)
assert(lights == 6)
hour = 6
Mock.run(500)
assert(lights == 6)
go(900, 0)
assert(not next(crew))
ground = 7.7
go(Config.meet.x, Config.meet.y)
assert(count() == #meet.objects and next(crew), "zlot z organizatorem")
go(900, 0)
assert(not next(crew) and count() == 0)
ground = 13.66
go(showroom.x, showroom.y)
assert(count() == #dealer.objects + #dealer.cars and next(crew), "wystrój salonu")
go(900, 0)
local issi, comet2 = Game.GetHashKey(Config.cars.issi.model), Game.GetHashKey(Config.cars.comet2.model)
Client.natives.IsModelInCdimage = function(hash) return hash ~= issi and hash ~= comet2 end
go(showroom.x, showroom.y)
assert(count() == #dealer.objects + 2, "bez cnr_auta zostają dwa auta")
