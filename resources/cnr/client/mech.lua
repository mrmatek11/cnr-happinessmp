-- Mechanik: zgłaszanie własnego uszkodzonego auta, wezwania i naprawa, zepsute auto przy zadaniu "wreck".
local cfg = Config.mech
local RESEND = 3000

local car                    -- ostatnie auto, które sami prowadziliśmy
local reported, nextReport = nil, 0 -- zgłoszone auto
local calls, marked = {}, {} -- lista z serwera { {id, x, y, z, called} } i ID ze znacznikiem na mapie
local scene                  -- zadanie: { x, y, z, car, loading, done }, tylko na tym ekranie

---------------------------------------------------------------- własne auto

local function myCar()
  local _, char = CnR.me()
  if Game.IsCharInAnyCar(char) then
    local used = Game.GetCarCharIsUsing(char)
    if Game.GetDriverOfCar(used) == char then car = used end
  end
  if car and Game.DoesVehicleExist(car) and not Game.IsCarDead(car) then
    local driver = Game.GetDriverOfCar(car)
    if driver == 0 or driver == char then return car end -- z cudzym kierowcą zgłasza je on
  end
  car = nil
end

CnR.myCar = myCar

local function report(now)
  local mine = CnR.state.role ~= "" and myCar()
  if mine and math.min(Game.GetCarHealth(mine), Game.GetEngineHealth(mine)) < cfg.damaged then
    local x, y, z = Game.GetCarCoordinates(mine)
    -- przesiadka do innego zepsutego auta: najpierw odwołanie, potem nowe zgłoszenie
    if (not reported or reported == mine) and CnR.distance(CnR.here(), { x = x, y = y, z = z }) <= cfg.carDistance then
      if now >= nextReport then
        reported, nextReport = mine, now + RESEND
        Events.CallRemote("cnr:mech:broken", { x, y, z })
      end
      return
    end
  end
  if not reported then return end
  reported, nextReport = nil, 0
  Events.CallRemote("cnr:mech:fixed", { 0, 0 })
end

CnR.hear("cnr:mech:fix", function(order)
  local mine = myCar()
  if not mine or mine ~= reported then return end -- pętla sama odwoła zgłoszenie
  Game.FixCar(mine)
  reported, nextReport = nil, 0
  Events.CallRemote("cnr:mech:fixed", { order, CnR.truckIssue and CnR.truckIssue(mine) or 0 })
end)

CnR.sends("/mechanic", "cnr:mech:request")

---------------------------------------------------------------- praca mechanika

local function setCalls(list)
  local open = {}
  for _, c in pairs(list) do
    if c.called and not CnR.playerMap then
      open[c.id] = true
      CnR.marker("mech" .. c.id, c.x, c.y, c.z, cfg.sprite)
    end
  end
  for id in pairs(marked) do
    if not open[id] then CnR.unmark("mech" .. id) end
  end
  calls, marked = list, open
end

CnR.hear("cnr:mech:calls", setCalls)
CnR.hear("cnr:role", function(role)
  if role ~= "mech" then setCalls({}) end
end)

local function nearest()
  local here, best, bestDist = CnR.here(), nil, math.huge
  for _, c in pairs(calls) do
    local d = CnR.distance(here, c)
    if d < bestDist then best, bestDist = c.id, d end
  end
  return best, bestDist
end

CnR.addAction(function()
  if CnR.state.role ~= "mech" then return end
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) or Game.IsCharInAnyCar(char) then return end
  local target, distance = nearest()
  if not target or distance > cfg.repairDistance then return end
  return { text = CnR.t(CnR.lang, "mech_action"), run = function() Events.CallRemote("cnr:mech:repair", { target }) end }
end)

CnR.command("/repair", function(arg)
  local target
  if arg then
    target = math.tointeger(tonumber(arg))
    if not target then return CnR.show("mech_usage") end
  else
    target = nearest()
    if not target then return CnR.show(CnR.state.role == "mech" and "mech_no_calls" or "wrong_role") end
  end
  Events.CallRemote("cnr:mech:repair", { target })
end)

---------------------------------------------------------------- zepsute auto przy zadaniu

local function dropScene()
  if scene and scene.car and Game.DoesVehicleExist(scene.car) then Game.DeleteCar(scene.car) end
  scene = nil
end
CnR.onStop(dropScene)

CnR.hear("cnr:job", function(kind, x, y, z)
  if kind == "wreck" then
    dropScene()
    scene = { x = x + 0.0, y = y + 0.0, z = z + 0.0 }
  elseif scene and not scene.done then
    if not scene.car then return dropScene() end
    scene.done = true -- naprawione stoi, póki gracz nie odjedzie
    if CnR.distance(CnR.here(), scene) <= Config.job.radius then
      Game.FixCar(scene.car)
      Game.CloseAllCarDoors(scene.car)
    end
  end
end)

local function build(spot)
  spot.loading = true
  CnR.thread(function()
    local models = cfg.wreck.models
    local model = CnR.loadModel(models[math.random(#models)])
    if not model then spot.loading = nil return end -- spróbuje znowu
    if scene == spot and not spot.done then
      local found, x, y, z, heading = Game.GetClosestCarNodeWithHeading(spot.x, spot.y, spot.z)
      if not found then x, y, z, heading = spot.x + 3.0, spot.y, spot.z, 0.0 end
      spot.car = Game.CreateCar(model, x, y, z, false)
      Game.SetCarHeading(spot.car, heading)
      Game.SetCarOnGroundProperly(spot.car)
      Game.LockCarDoors(spot.car, 2)
      Game.FreezeCarPosition(spot.car, true)
      Game.SetEngineHealth(spot.car, cfg.wreck.health)
      Game.OpenCarDoor(spot.car, 4) -- maska
    end
    Game.MarkModelAsNoLongerNeeded(model)
  end)
end

-- auto stawiamy dopiero z bliska, bo daleko gra nie ma wczytanej drogi
local function updateScene()
  if not scene then return end
  local d = CnR.distance(CnR.here(), scene)
  if scene.done then
    if d > Config.npc.distance then dropScene() end
  elseif not scene.loading and d <= Config.npc.distance then
    build(scene)
  end
end

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while true do
      if CnR.spawned then
        report(System.GetTime())
        updateScene()
      end
      Thread.Pause(1000)
    end
  end)
end)
