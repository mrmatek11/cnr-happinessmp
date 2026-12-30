-- Nitro: X w aucie za kierownicą, płomień z wydechu i przyspieszenie na sekundę.
-- Źródło efektów: TBOGT Nitrous, marjo, MIT.
-- NIESPRAWDZONE w grze: siła, prędkość i płomień z wydechu.
local cfg = Config.nitro
local shots, handles, bursts = {}, {}, {} -- strzały, uchwyty i płomienie po numerze sieciowym auta
local currentNet, currentHandle, shown, nextGone, stopped = nil, nil, "", 0, false
local EXHAUSTS = { 41, 42, 43, 44 }

local function carById(netId)
  local handle = handles[netId]
  if handle and Game.DoesVehicleExist(handle) then return handle end
  local car = Game.GetVehicleFromNetworkId(netId)
  if car and car ~= 0 and Game.DoesVehicleExist(car) then
    handles[netId] = car
    return car
  end
end

local function driven()
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) or not Game.IsCharInAnyCar(char) then return end
  local car = Game.GetCarCharIsUsing(char)
  if not car or car == 0 or not Game.DoesVehicleExist(car) or Game.GetDriverOfCar(car) ~= char then return end
  local netId = math.tointeger(Game.GetNetworkIdFromVehicle(car))
  if not netId or netId <= 0 then return end
  handles[netId] = car
  return car, netId
end

local function setShots(netId, count)
  count = math.tointeger(count) or 0
  shots[netId] = count > 0 and count or nil
end

local function stopFx(ids)
  for _, id in ipairs(ids) do
    if id and id > 0 then Game.StopPtfx(id) end
  end
end

local function cleanBurst(netId)
  local burst = bursts[netId]
  if burst then stopFx(burst.ids) end
  bursts[netId] = nil
end

local function exhausts(car)
  local list = {}
  for _, id in ipairs(EXHAUSTS) do
    local a, b, c, d, e, f, g = Game.GetVehicleComponentInfo(car, id, true)
    local x, y, z, rx, ry, rz
    if type(a) == "boolean" then
      if a then x, y, z, rx, ry, rz = b, c, d, e, f, g end
    else
      x, y, z, rx, ry, rz = a, b, c, d, e, f
    end
    if type(x) == "number" and type(y) == "number" and type(z) == "number" then
      list[#list + 1] = { x, y, z, type(rx) == "number" and rx or 0.0,
        type(ry) == "number" and ry or 0.0, type(rz) == "number" and rz or 0.0 }
    end
  end
  return list
end

local function startFx(burst, car)
  for _, e in ipairs(exhausts(car)) do
    local id = Game.StartPtfxOnVeh("nitro_burst", car, e[1] + 0.0, e[2] + 0.0, e[3] + 0.0,
      e[4] + 0.0, e[5] + 0.0, e[6] + 0.0, 1.0)
    if id and id > 0 then burst.ids[#burst.ids + 1] = id end
  end
  burst.started = true
end

local function boost(car)
  if not Game.IsVehicleOnAllWheels(car) or Game.IsCarInAirProper(car) or Game.IsCarUpsidedown(car) then return end
  local speed = Game.GetCarSpeed(car)
  if speed and speed >= cfg.maxSpeed then return end
  Game.ApplyForceToCar(car, 0, 0.0, cfg.force + 0.0, 0.0, 0.0, 0.0, 0.0, 0, true, true, true)
end

CnR.hear("cnr:nitro:state", function(netId, count)
  netId = math.tointeger(netId)
  if netId then setShots(netId, count) end
end)

CnR.hear("cnr:nitro:start", function(netId, remain)
  netId = math.tointeger(netId)
  if not netId then return end
  if remain ~= nil then setShots(netId, remain) end
  cleanBurst(netId)
  bursts[netId] = { ids = {}, endsAt = System.GetTime() + cfg.burst, started = false }
end)

local function step(now)
  local car, netId = driven()
  if netId ~= currentNet then
    currentNet, currentHandle = netId, car
    if netId then Events.CallRemote("cnr:nitro:query", { netId }) end
  else
    currentHandle = car
  end

  -- HUD tylko w aucie, które ma nitro
  local count = currentNet and shots[currentNet] or 0
  local key = currentNet and count > 0 and (count .. ":" .. cfg.shots .. ":" .. cfg.key.name) or ""
  if key ~= shown then
    shown = key
    if key == "" then CnR.ui("nitro", {})
    else CnR.ui("nitro", { shots = count, max = cfg.shots, key = cfg.key.name }) end
  end

  if currentNet and count > 0 and not CnR.menu and not CnR.chatOpen() and not Game.IsPauseMenuActive()
    and Game.IsGameKeyboardKeyJustPressed(cfg.key.id) then
    Events.CallRemote("cnr:nitro:use", { currentNet })
  end

  local _, char = CnR.me()
  for id, burst in pairs(bursts) do
    if now >= burst.endsAt then
      cleanBurst(id)
    else
      local handle = carById(id)
      if handle then
        if not burst.started then startFx(burst, handle) end
        if currentNet == id and currentHandle == handle and Game.GetDriverOfCar(handle) == char then boost(handle) end
      elseif burst.started then
        cleanBurst(id) -- auto zniknęło: sprzątamy płomień od razu
      end
    end
  end

  if now >= nextGone then
    nextGone = now + 500
    for id, handle in pairs(handles) do
      if not Game.DoesVehicleExist(handle) then
        local fresh = Game.GetVehicleFromNetworkId(id)
        if fresh and fresh ~= 0 and Game.DoesVehicleExist(fresh) then
          handles[id] = fresh
        else
          handles[id], shots[id] = nil, nil
          cleanBurst(id)
          if currentNet == id then currentNet, currentHandle = nil, nil end
        end
      end
    end
  end
end

-- Kupno z menu warsztatu albo komendy /nitro: numer sieciowy auta, za którego kierownicą siedzi gracz.
local function buy()
  local car, netId = driven()
  if not car or not netId then return CnR.show("nitro_no_car") end
  Events.CallRemote("cnr:nitro:buy", { netId })
end

CnR.onPage("nitro", buy)
CnR.command("/nitro", buy)

CnR.onStop(function()
  stopped = true
  local id = next(bursts)
  while id do
    cleanBurst(id)
    id = next(bursts)
  end
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while not stopped do
      local spawned = CnR.spawned
      if spawned then step(System.GetTime()) end
      -- co klatkę tylko w aucie z nitrem albo podczas zrywu: klawisz i siła działają na klatkę
      Thread.Pause(not spawned and 250 or (next(bursts) or shots[currentNet or 0]) and 0 or 50)
    end
  end)
end)
