-- NIESPRAWDZONE w grze: Sanchez, kolizje, kierunek barierek, HUD i sprzątanie.
local cfg = Config.bike
local drawStart, startAction = CnR.starts("bike", cfg)
local ride, stopped
local pending = {}

local function clear(objects)
  for _, object in ipairs(objects) do CnR.dropObject(object) end
end

local function timer(key, ms)
  if ride.timer == key then return end
  if ride.timer then CnR.timer(ride.timer, 0) end
  ride.timer = key
  if key then CnR.timer(key, ms) end
end

-- Po wysadzeniu gra może jeszcze przez chwilę zgłaszać kierowcę.
local function remove(car)
  if not Game.DoesVehicleExist(car) then pending[car] = nil; return end
  local _, char = CnR.me()
  if Game.IsCharInCar(char, car) or Game.GetDriverOfCar(car) ~= 0 or Game.GetNumberOfPassengers(car) > 0 then
    if stopped then Game.MarkCarAsNoLongerNeeded(car) else pending[car] = true end
  else
    pending[car] = nil
    Game.DeleteCar(car)
  end
end

local function stop()
  if not ride then return end
  timer(nil)
  CnR.unmark("bike")
  for _, objects in pairs(ride.objects) do clear(objects) end
  local car = ride.car
  ride = nil
  if not car or not Game.DoesVehicleExist(car) then return end
  Game.FreezeCarPosition(car, false)
  local _, char = CnR.me()
  if Game.IsCharInCar(char, car) then
    local p = CnR.here()
    Game.WarpCharFromCarToCoord(char, p.x + 0.0, p.y + 0.0, p.z + 0.0)
  end
  remove(car)
end

local function cancel()
  stop()
  Events.CallRemote("cnr:bike:cancel", {})
end

CnR.hear("cnr:bike:stop", stop)
CnR.onStop(function()
  stopped = true
  stop()
  for car in pairs(pending) do remove(car) end
end)
CnR.addAction(function()
  local id, char = CnR.me()
  if not ride and not Game.IsPlayerDead(id) then return startAction(char) end
end)

-- Osobny wątek, bo putObject czeka na model.
local function scenery(run)
  local gates = run.track.gates
  while ride == run and gates[run.next] do
    for i = run.next, math.min(#gates, run.next + cfg.ahead - 1) do
      if not run.objects[i] then
        local a, b = gates[i - 1], gates[i]
        -- daleki teren jeszcze się wczytuje, więc czekamy z całą bramką
        if not Game.GetGroundZFor3dCoord(b.x + 0.0, b.y + 0.0, b.z + 3.0) then break end
        local objects = {}
        run.objects[i] = objects
        local dx, dy = b.x - a.x, b.y - a.y
        local len = math.sqrt(dx * dx + dy * dy)
        local heading = Game.GetHeadingFromVector2d(dx + 0.0, dy + 0.0)
        local function put(model, p, offset)
          if ride ~= run or i < run.next then return end
          local object = CnR.putObject({ model = model, heading = heading, z = p.z - cfg.height,
            x = p.x - dy / len * offset, y = p.y + dx / len * offset })
          if ride ~= run or i < run.next then CnR.dropObject(object) else objects[#objects + 1] = object end
        end
        put(cfg.cone, b, cfg.side)
        put(cfg.cone, b, -cfg.side)
        local mid = { x = (a.x + b.x) / 2, y = (a.y + b.y) / 2, z = (a.z + b.z) / 2 }
        local barrier = (i - 1) % cfg.barrierEvery == 0
        local offset = i % 2 == 0 and cfg.offset or -cfg.offset
        -- Początek barierki jest na końcu modelu, lokalna oś X biegnie w prawo.
        put(barrier and cfg.barrier or cfg.drum, mid, offset + (barrier and cfg.width / 2 or 0))
      end
    end
    Thread.Pause(cfg.tick)
  end
end

local function mark(run)
  local p = run.track.gates[run.next]
  if p then
    CnR.marker("bike", p.x, p.y, p.z, cfg.sprite, false)
  else
    timer(nil)
    CnR.unmark("bike")
    Events.CallRemote("cnr:bike:finish", {})
  end
end

CnR.hear("cnr:bike:go", function(id)
  if stopped or ride then return end
  local run = { track = cfg.tracks[id], next = 2, objects = {} }
  ride = run
  CnR.unmark("bike")
  Thread.Create(function() scenery(run) end)
  Thread.Create(function()
    local model = CnR.loadModel(cfg.model)
    if ride ~= run then
      if model then Game.MarkModelAsNoLongerNeeded(model) end
      return
    end
    if not model then return cancel() end
    local a, b = run.track.gates[1], run.track.gates[2]
    local car = Game.CreateCar(model, a.x + 0.0, a.y + 0.0, a.z + 0.0, true)
    Game.MarkModelAsNoLongerNeeded(model)
    if not Game.DoesVehicleExist(car) then return cancel() end
    run.car = car
    Game.SetCarHeading(car, Game.GetHeadingFromVector2d(b.x - a.x + 0.0, b.y - a.y + 0.0) + 0.0)
    Game.SetCarOnGroundProperly(car)
    local _, char = CnR.me()
    Game.WarpCharIntoCar(char, car)
    Game.FreezeCarPosition(car, true)
    for count = cfg.countdown, 1, -1 do
      CnR.show("race_count", count)
      Thread.Pause(1000)
      if ride ~= run then return end
    end
    if not Game.DoesVehicleExist(car) or Game.IsCarDead(car) or Game.GetDriverOfCar(car) ~= char then return cancel() end
    Game.FreezeCarPosition(car, false)
    Events.CallRemote("cnr:bike:run", {})
    run.at = System.GetTime()
    CnR.show("bike_go")
    mark(run)
  end)
end)

local function frame(run)
  if run.car and (not Game.DoesVehicleExist(run.car) or Game.IsCarDead(run.car)) then return cancel() end
  local p = run.track.gates[run.next]
  if not run.at or not p then return end
  local elapsed = System.GetTime() - run.at
  local medal
  for _, key in ipairs(cfg.medals) do
    if elapsed < run.track[key] * 1000 then medal = key; break end
  end
  timer(medal, medal and run.track[medal] * 1000 - elapsed)
  Game.DrawCheckpoint(p.x + 0.0, p.y + 0.0, p.z - 1.0, cfg.radius + 0.0, 230, 60, 160)
  local _, char = CnR.me()
  if Game.GetDriverOfCar(run.car) == char and CnR.distance(CnR.here(), p) <= cfg.radius then
    if run.objects[run.next] then
      clear(run.objects[run.next])
      run.objects[run.next] = nil
    end
    run.next = run.next + 1
    mark(run)
  end
end

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while not CnR.spawned and not stopped do Thread.Pause(500) end
    while not stopped do
      for car in pairs(pending) do remove(car) end
      if ride then frame(ride); Thread.Pause(0)
      else Thread.Pause(drawStart() and 0 or cfg.tick) end
    end
  end)
end)
