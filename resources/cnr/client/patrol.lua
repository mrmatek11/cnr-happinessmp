-- Lokalna wystawa. Zmiana stanu miejsca unieważnia też trwające ładowanie.
local cfg, slots, stopped = Config.patrol, {}, false

local function drop(slot)
  if slot.car and Game.DoesVehicleExist(slot.car) then Game.DeleteCar(slot.car) end
  slot.car, slot.loading = nil, nil
end

CnR.onStop(function()
  stopped = true
  for _, slot in pairs(slots) do drop(slot) end
end)

CnR.hear("cnr:patrol:empty", function(id, mask)
  local place = Config.places[id]
  if stopped or place.disabled or place.kind ~= "police" then return end
  for i, spot in ipairs(place.patrol) do
    if mask & (1 << (i - 1)) ~= 0 then
      if slots[spot] then drop(slots[spot]) end
      slots[spot] = nil
    elseif not slots[spot] then
      slots[spot] = { id = id, i = i, entry = Config.serviceCars.cop[cfg.cars[i]] }
    end
  end
end)

local function park(spot, slot, model)
  local x, y, z, heading = CnR.freeCarSpot(spot, model)
  local car = x and Game.CreateCar(model, x, y, z, false)
  if not car or car == 0 then return end
  slot.car = car
  Game.SetCarHeading(car, heading)
  if Game.SetCarOnGroundProperly(car) == false then return drop(slot) end
  Game.LockCarDoors(car, 2)
  Game.FreezeCarPosition(car, true)
end

local function needed(here, spot, slot)
  return not stopped and here and not Config.places[slot.id].disabled and CnR.distance(here, spot) <= cfg.distance
end

local function build(spot, slot)
  local request = {}
  slot.loading = request
  CnR.thread(function()
    local model = CnR.loadModel(slot.entry.model)
    if slot.loading == request then
      slot.loading = nil
      if model and needed(CnR.spawned and CnR.here(), spot, slot) then
        park(spot, slot, model)
      end
    end
    if model then Game.MarkModelAsNoLongerNeeded(model) end
  end)
end

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while not stopped do
      local here = CnR.spawned and CnR.here()
      for spot, slot in pairs(slots) do
        if not needed(here, spot, slot) then
          drop(slot)
        elseif not slot.loading and not (slot.car and Game.DoesVehicleExist(slot.car)) then
          build(spot, slot)
        end
      end
      Thread.Pause(cfg.tick)
    end
  end)
end)

CnR.addAction(function()
  if CnR.state.role ~= "cop" then return end
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) or Game.IsCharInAnyCar(char) then return end
  local here, best, distance = CnR.here(char), nil, cfg.take
  for spot, slot in pairs(slots) do
    if slot.car and Game.DoesVehicleExist(slot.car) then
      local d = CnR.distance(here, spot)
      if d <= distance then best, distance = slot, d end
    end
  end
  if not best then return end
  local car = best.entry
  if (CnR.state.rank or 0) < car.level then
    return { text = CnR.t(CnR.lang, "patrol_level", car.model, car.level), run = function() CnR.show("low_rank", car.level) end }
  end
  return { text = CnR.t(CnR.lang, "patrol_take", car.model),
    run = function() Events.CallRemote("cnr:patrol:take", { best.id, best.i }) end }
end)
