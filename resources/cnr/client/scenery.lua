-- Sceneria: obiekty z Config.scenery, tylko u tego klienta. Bez obiektów sieciowych.
local scenery = Config.scenery
local hysteresis, clear = 20, 3 -- clear: nie stawiamy obiektu na graczu
local placed, failed, stopped = {}, {}, false

-- Tylko z wątku. Zwraca obiekt albo nil, "ground" (brak gruntu lub zła wysokość) lub "model".
function CnR.putObject(spot)
  local found, ground = Game.GetGroundZFor3dCoord(spot.x + 0.0, spot.y + 0.0, spot.z + 3.0)
  if not found or math.abs(ground - spot.z) > scenery.drop then return nil, "ground" end
  local model = CnR.loadModel(spot.model)
  if not model then return nil, "model" end
  local object
  if not stopped then -- zasób mógł się wyłączyć w czasie ładowania
    -- CreateObject stawia spód modelu na podanej wysokości
    object = Game.CreateObject(model, spot.x + 0.0, spot.y + 0.0, ground + 0.0, false)
    Game.SetObjectHeading(object, spot.heading + 0.0)
    Game.SetObjectInvincible(object, true)
    Game.FreezeObjectPosition(object, true)
  end
  Game.MarkModelAsNoLongerNeeded(model)
  return object
end

function CnR.dropObject(object)
  if object and Game.DoesObjectExist(object) then Game.DeleteObject(object) end
end

CnR.onStop(function()
  stopped = true
  for _, object in pairs(placed) do CnR.dropObject(object) end
  placed = {}
end)

if not scenery.on then return end

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while not CnR.spawned do Thread.Pause(500) end
    while not stopped do
      for i = 1, math.min(#scenery.objects, scenery.limit) do
        local spot = scenery.objects[i]
        local d = CnR.distance(CnR.here(), spot)
        if placed[i] and (d > scenery.distance + hysteresis or not Game.DoesObjectExist(placed[i])) then
          CnR.dropObject(placed[i])
          placed[i] = nil
        elseif not placed[i] and not failed[i] and d <= scenery.distance and d > clear then
          local object, why = CnR.putObject(spot)
          placed[i] = object
          failed[i] = why == "model" or nil -- brak gruntu bywa chwilowy, więc próbujemy dalej
        end
        if stopped then return end
      end
      Thread.Pause(1000)
    end
  end)
end)
