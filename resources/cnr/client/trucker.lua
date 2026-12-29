-- NIESPRAWDZONE w grze: sieć, wolny pas, wysiadanie i stan auta.
local cfg = Config.trucker
local draw, action = CnR.starts("trucker", cfg)
local truck, loading, stopped
local pending = {}

CnR.command("/company", function(action, ...)
  local arg = table.concat({ ... }, " ")
  Events.CallRemote("cnr:company", { action or "info", arg ~= "" and arg or "-" })
end)

CnR.sends("/kurier", "cnr:trucker")
CnR.sends("/courier", "cnr:trucker")
CnR.command("/load", function(id)
  if tonumber(id) then Events.CallRemote("cnr:trucker:load", { tonumber(id) }) end
end)
CnR.addAction(function()
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) then return end
  local offer = action(char)
  if offer and truck then offer.text = CnR.t(CnR.lang, "truck_new") end -- utknęło albo zostało daleko
  return offer
end)

function CnR.clearTruck()
  loading = nil
  if CnR.menu == "trucker" then CnR.closeMenu() end
  local car = truck
  truck = nil
  if not car or not Game.DoesVehicleExist(car) then return end
  local _, char = CnR.me()
  if Game.IsCharInCar(char, car) then
    local p = CnR.here()
    Game.WarpCharFromCarToCoord(char, p.x + 0.0, p.y + 0.0, p.z + 0.0)
  end
  CnR.removeRide(car, pending, stopped)
end

CnR.onStop(function()
  stopped = true
  CnR.clearTruck()
  for car in pairs(pending) do CnR.removeRide(car, pending, true) end
end)

local function cancel()
  CnR.clearTruck()
  CnR.show("truck_failed")
  Events.CallRemote("cnr:job:quit", {})
end

local function create(model, slot, from)
  local z, l, w = from.z + 0.0, cfg.halfLength, cfg.halfWidth
  for i = 0, #from.lane - 1 do
    local spot = from.lane[(slot + i - 1) % #from.lane + 1]
    local x, y = spot[1] + 0.0, spot[2] + 0.0
    if not Game.IsAreaOccupied(x-l, y-w, z-w, x+l, y+w, z+w, false, true, true, false, false) then -- te same flagi co przy parkingu bazy
      return Game.CreateCar(model, x, y, z, true)
    end
  end
end

CnR.hear("cnr:trucker:spawn", function(slot, name, base, colour)
  CnR.clearTruck()
  CnR.unmark("trucker")
  local request = {}
  loading = request
  Thread.Create(function()
    while loading == request and not CnR.spawned do Thread.Pause(Config.tick) end
    if loading ~= request then return end
    local model = CnR.loadModel(name)
    if loading ~= request then
      if model then Game.MarkModelAsNoLongerNeeded(model) end
      return
    end
    loading = nil
    if not model then return cancel() end
    truck = create(model, slot, base == 2 and cfg.yard or cfg)
    Game.MarkModelAsNoLongerNeeded(model)
    if not truck or truck == 0 then return cancel() end
    if colour then Game.ChangeCarColour(truck, colour, colour) end -- NIESPRAWDZONE w grze
    Game.SetCarHeading(truck, cfg.heading + 0.0)
    Game.SetCarOnGroundProperly(truck)
    local _, char = CnR.me()
    Game.WarpCharIntoCar(char, truck)
  end)
end)

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    local poll, report = 0, 0
    while not stopped do
      for car in pairs(pending) do CnR.removeRide(car, pending, stopped) end
      local now = System.GetTime()
      if CnR.menu == "trucker" and now >= poll then
        poll = now + cfg.poll
        Events.CallRemote("cnr:trucker:poll", {})
      end
      if truck and now >= report then
        report = now + Config.pos.interval
        if not Game.DoesVehicleExist(truck) or Game.IsCarDead(truck) then
          CnR.clearTruck()
          Events.CallRemote("cnr:trucker:lost", {})
        else
          local _, char = CnR.me()
          Events.CallRemote("cnr:trucker:state", { Game.GetDriverOfCar(truck) == char, Game.GetCarHealth(truck) })
        end
      end
      Thread.Pause(CnR.spawned and draw() and 0 or Config.tick)
    end
  end)
end)
