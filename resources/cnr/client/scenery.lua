-- Sceneria: obiekty z Config.scenery, tylko u tego klienta. Bez obiektów sieciowych.
local scenery = Config.scenery
local placed, failed, stopped = {}, {}, false

-- NIESPRAWDZONE w grze: obrys, osadzenie i blokada pojazdu i otwarcie maski.
local function park(model, spot, ground, z1)
  local car = Game.CreateCar(model, spot.x + 0.0, spot.y + 0.0, ground - z1 + 0.0, false)
  if not Game.DoesVehicleExist(car) then return end
  Game.SetCarHeading(car, spot.heading + 0.0)
  if not Game.SetCarOnGroundProperly(car) then Game.DeleteCar(car) return end
  CnR.paint(car, spot.colour, spot.colour2)
  if spot.bonnet then Game.OpenCarDoor(car, spot.bonnet) end
  Game.LockCarDoors(car, scenery.lock)
  Game.SetVehicleIsConsideredByPlayer(car, false)
  Game.SetCarEngineOn(car, false, true)
  Game.SetCarCanBeDamaged(car, false)
  Game.FreezeCarPosition(car, true)
  return car
end

-- Sprawdzamy całą bryłę po załadowaniu modelu, tuż przed utworzeniem.
function CnR.putObject(spot, vehicle, slot)
  local z = spot.z - (slot and scenery.lift or 0)
  local found, ground = Game.GetGroundZFor3dCoord(spot.x + 0.0, spot.y + 0.0, z + 3.0)
  if not found or math.abs(ground - z) > scenery.drop then return nil, "ground" end
  local model = CnR.loadModel(spot.model)
  if not model then return nil, "model" end
  local object, why
  local x1, y1, z1, x2, y2, z2 = Game.GetModelDimensions(model)
  local bay, r = spot.bay or scenery.bay, scenery.radius
  if slot then x1, y1, x2, y2 = -r, -r, r, r end
  if stopped then
    why = "stopped"
  elseif vehicle and (x1 < -bay.x or x2 > bay.x or y1 < -bay.y or y2 > bay.y) then
    why = "model"
  elseif vehicle and CnR.carBlocked(spot, ground, x1, y1, x2, y2, z2 - z1) then
    why = "blocked"
  elseif slot then
    CnR.updateCrew(slot, spot, CnR.here(), model, ground + scenery.lift)
  elseif vehicle then
    object = park(model, spot, ground, z1)
  else
    -- CreateObject stawia spód modelu na podanej wysokości
    object = Game.CreateObject(model, spot.x + 0.0, spot.y + 0.0, ground + 0.0, false)
    Game.SetObjectHeading(object, spot.heading + 0.0)
    Game.SetObjectInvincible(object, true)
    Game.FreezeObjectPosition(object, true)
  end
  Game.MarkModelAsNoLongerNeeded(model)
  return object, why
end

function CnR.dropObject(object)
  if object and Game.DoesObjectExist(object) then Game.DeleteObject(object) end
end

local function remove(i)
  local handle = placed[i]
  if i <= #scenery.objects then
    CnR.dropObject(handle)
  elseif Game.DoesVehicleExist(handle) then
    if CnR.rideBusy(handle) then
      if stopped then Game.MarkCarAsNoLongerNeeded(handle) end
      return
    end
    Game.DeleteCar(handle)
    if Game.DoesVehicleExist(handle) then return end
  end
  placed[i] = nil
end

CnR.onStop(function()
  stopped = true
  for i in pairs(placed) do remove(i) end
end)

-- Mapa terenu wokół startu do logu gry, raz na sesję i tylko u administratora: układ placu bierzemy z niej,
-- bo rozmieszczenia ścian nie ma w czytelnych plikach. Znak = metr: # dach, ? brak gruntu, 0-9 co 10 cm nad 3.9 m, + wyżej, - niżej.
local scanning
CnR.hear("cnr:ui", function(name)
  if name ~= "admin" or scanning then return end
  scanning = true
  CnR.thread(function()
    local s = scenery.scan
    while not CnR.spawned or CnR.distance(CnR.here(), Config.spawn) > s.near do
      if stopped then return end
      Thread.Pause(1000)
    end
    Thread.Pause(s.wait)
    for y = s.y2, s.y1, -1 do
      if stopped then return end
      local row = {}
      for x = s.x1, s.x2 do
        local low, ground = Game.GetGroundZFor3dCoord(x + 0.0, y + 0.0, s.z + 2.0)
        local high, roof = Game.GetGroundZFor3dCoord(x + 0.0, y + 0.0, 200.0)
        local step = low and math.floor((ground - 3.9) * 10 + 0.5)
        row[#row + 1] = high and roof > s.z + 2 and "#" or not low and "?" or step < 0 and "-" or step > 9 and "+" or tostring(step)
      end
      Console.Log(("[cnr] SCAN %d %s"):format(y, table.concat(row)))
      Thread.Pause(0)
    end
    Console.Log("[cnr] SCAN koniec")
  end)
end)

-- Baza, salon, zlot i plac ciężarówek razem. Bez wystroju bazy zostaje jej dyspozytor, bo to stanowisko pracy.
local function join(key, only)
  local list = { table.unpack(scenery[key], 1, not scenery.on and only or nil) }
  if scenery.on then
    if key == "objects" then table.move(scenery.freight.objects, 1, #scenery.freight.objects, #list + 1, list) end
    for _, area in ipairs({ scenery.dealer, scenery.meet }) do
      table.move(area[key], 1, #area[key], #list + 1, list)
    end
  end
  return table.move(scenery.yard[key], 1, #scenery.yard[key], #list + 1, list)
end
scenery = setmetatable({ objects = join("objects", 0), cars = join("cars", 0), lights = join("lights", 0),
  people = join("people", 1) }, { __index = scenery })

local admin, report
local function logSkipped()
  if report and (Config.dev or admin) then
    Console.Log("[cnr] " .. CnR.t(CnR.lang, "scenery_skipped", #report, table.concat(report, ", ")))
    report = nil
  end
end

CnR.hear("cnr:ui", function(name)
  if name == "admin" then admin = true logSkipped() end
end)

-- NIESPRAWDZONE w grze: po zepchnięciu wraca na swoje miejsce dopiero po usunięciu starego auta.
local function displaced(car, spot)
  if Game.IsCarDead(car) then return true end
  local x, y = Game.GetCarCoordinates(car)
  return (x - spot.x)^2 + (y - spot.y)^2 > scenery.moved^2
end

local function stream()
  local me, queue, skipped = CnR.here(), {}, {}
  local function enqueue(i, spot, d, vehicle, slot)
    if not failed[i] then
      queue[#queue + 1] = { i = i, spot = spot, d = d, vehicle = vehicle, slot = slot }
    end
  end
  -- Liczymy także pozostawione w pasie histerezy i auta czekające na usunięcie.
  local count, crew = 0, 0
  for i = 1, #scenery.objects + #scenery.cars do
    local vehicle = i > #scenery.objects
    local spot = scenery.objects[i] or scenery.cars[i - #scenery.objects]
    local exists = vehicle and Game.DoesVehicleExist or Game.DoesObjectExist
    local d = CnR.distance(me, spot)
    if placed[i] and (d > scenery.distance + scenery.hysteresis or not exists(placed[i])
      or vehicle and displaced(placed[i], spot)) then remove(i) end
    if d > scenery.distance + scenery.hysteresis then failed[i] = nil end
    if placed[i] then count = count + 1
    elseif d <= scenery.distance and d > (vehicle and scenery.bay.x + scenery.bay.y or scenery.clear) then
      enqueue(i, spot, d, vehicle)
    end
  end
  for i = 1, #scenery.people do
    local slot, spot = "crew" .. i, scenery.people[i]
    local d = CnR.distance(me, spot)
    if d > Config.npc.distance then failed[slot] = nil end
    if CnR.updateCrew then
      local needed, present = CnR.updateCrew(slot, spot, me)
      if present then crew = crew + 1 end
      if needed then enqueue(slot, spot, d, false, slot) end
    end
  end
  table.sort(queue, function(a, b) return a.d < b.d end)
  for _, item in ipairs(queue) do
    if stopped then return end
    local object, why
    if (item.slot and crew < scenery.crewLimit or not item.slot and count < scenery.limit)
      and CnR.distance(CnR.here(), item.spot) <= (item.slot and Config.npc.distance or scenery.distance) then
      object, why = CnR.putObject(item.spot, item.vehicle, item.slot)
      if object then count = count + 1
      elseif item.slot and not why then crew = crew + 1 end
    end
    if object then placed[item.i] = object end
    if why == "model" then
      failed[item.i] = true
      skipped[#skipped + 1] = item.i
    end
    Thread.Pause(0)
  end
  if #skipped > 0 then report = skipped logSkipped() end
end

-- NIESPRAWDZONE w grze: barwa, zasięg i czas świecenia.
local function lights()
  local night, hour = scenery.night, Game.GetTimeOfDay()
  if hour >= night.finish and hour < night.start then return false end
  local me, count = CnR.here(), 0
  for _, p in ipairs(scenery.lights) do
    if CnR.distance(me, p) <= night.distance then
      Game.DrawLightWithRange(p.x + 0.0, p.y + 0.0, p.z + 0.0, p.rgb[1], p.rgb[2], p.rgb[3],
        p.range + 0.0, night.intensity + 0.0)
      count = count + 1
      if count >= night.limit then break end
    end
  end
  return count > 0
end

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while not stopped do
      if CnR.spawned then stream() end
      Thread.Pause(scenery.poll)
    end
  end)
  CnR.loop(function()
    while not stopped do
      Thread.Pause(CnR.spawned and lights() and 0 or scenery.poll)
    end
  end)
end)
