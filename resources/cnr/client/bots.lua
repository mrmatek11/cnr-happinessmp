-- Tylko uchwyty utworzone tutaj. Brak odnowienia przydziału sprząta też po utracie połączenia.
local cfg, peds, cars = Config.bots, {}, {}
local level, expires, loading, stopped, testing

-- Widocznych na ekranie nie kasujemy, tylko oddajemy grze: żywi odjeżdżają lub odchodzą, a gra usuwa ich poza kadrem.
local function removePed(i)
  local unit = peds[i]
  local ped, car = unit.id, unit.car
  peds[i] = nil
  if not Game.DoesCharExist(ped) then return end
  if stopped or not Game.IsCharOnScreen(ped) then return Game.DeleteChar(ped) end
  if not Game.IsCharDead(ped) then
    Game.ClearCharTasks(ped)
    Game.SetBlockingOfNonTemporaryEvents(ped, false)
    if car and Game.DoesVehicleExist(car) and Game.IsCharInCar(ped, car) then
      if unit.driver then Game.TaskCarDriveWander(ped, car, cfg.leaveSpeed, cfg.leaveMode) end
    else
      Game.TaskWanderStandard(ped)
    end
  end
  Game.MarkCharAsNoLongerNeeded(ped)
end

local function removeCar(i)
  local car = cars[i]
  cars[i] = nil
  if not Game.DoesVehicleExist(car) then return end
  local _, char = CnR.me()
  -- gracz mógł zabrać radiowóz: wtedy tylko oddajemy go grze
  if Game.IsCharInCar(char, car) or not stopped and Game.IsCarOnScreen(car) then Game.MarkCarAsNoLongerNeeded(car)
  else Game.DeleteCar(car) end
end

local function release()
  if not loading then return end
  Game.MarkModelAsNoLongerNeeded(loading.ped)
  if loading.car then Game.MarkModelAsNoLongerNeeded(loading.car) end
  loading = nil
end

-- Policja z gry. Gwiazdki gry idą za naszymi: mnożnik 0 i poprawka co cfg.renew, więc sama ich nie dodaje ani nie zdejmuje.
local function native(stars)
  local id = CnR.me()
  if stars == 0 then
    if not CnR.nativeCops then return end
    CnR.nativeCops = nil
    Game.ClearWantedLevel(id)
    return Game.SetMaxWantedLevel(0)
  end
  if not CnR.nativeCops then
    CnR.nativeCops = true
    Game.SetMaxWantedLevel(#cfg.levels)
    Game.SetWantedMultiplier(0.0)
    Game.SetPoliceIgnorePlayer(id, false)
    Game.DontDispatchCopsForPlayer(id, false)
    Game.SetCreateRandomCops(true)
    Game.AllowEmergencyServices(true)
    Game.SetPoliceRadarBlips(true)
    for _, part in ipairs(cfg.starsHud) do Game.DisableHud(part, true) end -- gwiazdki pokazuje nasz HUD
  end
  if Game.IsWantedLevelGreater(id, stars) or not Game.IsWantedLevelGreater(id, stars - 1) then
    Game.AlterWantedLevel(id, stars)
    Game.ApplyWantedLevelChangeNow(id)
  end
end

local function stop()
  level = nil
  native(0)
  release()
  for i in pairs(peds) do removePed(i) end
  for i in pairs(cars) do removeCar(i) end
end

local function distance(me, x, y, z)
  return CnR.distance(me, { x = x, y = y, z = z })
end

-- Prędkość celu w aucie jako vx, vy albo nil, gdy stoi lub idzie pieszo.
local function driving()
  local _, char = CnR.me()
  if not Game.IsCharInAnyCar(char) then return end
  local vx, vy = Game.GetCarSpeedVector(Game.GetCarCharIsUsing(char), false)
  if vx * vx + vy * vy > cfg.driving ^ 2 then return vx, vy end
end

local function road(me)
  local vx, vy = driving()
  return CnR.roadSpot(me, cfg, function(spot, d)
    if d > cfg.maxSpawn then return false end
    if vx and (spot.x - me.x) * vx + (spot.y - me.y) * vy <= 0 then return false end -- z tyłu już nie dogonią
    for _, car in pairs(cars) do
      if distance(spot, Game.GetCarCoordinates(car)) < cfg.spacing then return false end
    end
    return true
  end)
end

local function equip(i, unit)
  local ped = unit.id
  Game.RemoveAllCharWeapons(ped)
  if level.accuracy then
    local weapon = i <= (level.mp5 or 0) and Config.weapons.mp5 or Config.weapons.pistol
    Game.SetCharAccuracy(ped, level.accuracy)
    Game.GiveWeaponToChar(ped, weapon.id, weapon.ammo, true)
  end
  unit.task = nil
end

local function fill(me)
  for i = loading.first, level.peds do
    if not peds[i] then
      local slot = math.ceil(i / cfg.seats)
      local car, ped = cars[slot]
      local driver = slot <= level.cars and not car
      if driver then
        local x, y, z, h = road(me)
        if not x then goto continue end
        car = Game.CreateCar(loading.car, x, y, z, false)
        if not car or car == 0 or not Game.DoesVehicleExist(car) then goto continue end
        cars[slot] = car
        Game.SetCarHeading(car, h)
        Game.SwitchCarSiren(car, true)
        ped = Game.CreateCharInsideCar(car, cfg.charType, loading.ped)
      elseif car and peds[i - 1] and peds[i - 1].car == car
        and Game.IsCharInCar(peds[i - 1].id, car) and Game.IsCarPassengerSeatFree(car, 0) then
        ped = Game.CreateCharAsPassenger(car, cfg.charType, loading.ped, 0)
      else
        local x, y, z = road(me)
        if not x then goto continue end
        car = nil
        ped = Game.CreateChar(cfg.charType, loading.ped, x, y, z, false)
      end
      if ped and ped ~= 0 and Game.DoesCharExist(ped) then
        peds[i] = { id = ped, car = car, driver = driver }
        Game.SetBlockingOfNonTemporaryEvents(ped, true)
        Game.SetCharDropsWeaponsWhenDead(ped, false)
        Game.SetCharHealth(ped, level.health)
        equip(i, peds[i])
      elseif driver and car then
        removeCar(slot)
      end
    end
    ::continue::
  end
end

local function chase(unit, target, d)
  local ped, car = unit.id, unit.car
  if car and Game.DoesVehicleExist(car) and Game.IsCharInCar(ped, car) then
    if d <= cfg.exit and not driving() or Game.IsCarDead(car) or Game.GetDriverOfCar(car) == 0 then
      if unit.task ~= "exit" then Game.TaskLeaveCar(ped, car) end
      unit.task = "exit"
    elseif unit.driver and unit.task ~= "drive" then
      Game.TaskCarMissionPedTarget(ped, car, target, cfg.mission, cfg.speed, cfg.drivingMode, cfg.stop, cfg.straight)
      unit.task = "drive"
    end
  elseif unit.task ~= "foot" or not level.accuracy and d > cfg.seekRadius and System.GetTime() >= unit.seekAt then
    unit.car, unit.task = nil, "foot"
    unit.seekAt = System.GetTime() + cfg.renew
    if level.accuracy then Game.TaskCombat(ped, target)
    else Game.TaskGoToChar(ped, target, cfg.seekTime, cfg.seekRadius) end
  end
end

local function tick()
  local id, target = CnR.me()
  local now = System.GetTime()
  if now >= expires or Game.IsPlayerDead(id) or not Game.DoesCharExist(target) then return stop() end
  local me = CnR.here()
  for i, unit in pairs(peds) do
    local ped = unit.id
    if not Game.DoesCharExist(ped) or Game.IsCharDead(ped) then
      removePed(i)
    else
      local d = distance(me, Game.GetCharCoordinates(ped))
      if d > cfg.remove then removePed(i) else chase(unit, target, d) end
    end
  end
  for i, car in pairs(cars) do
    if not Game.DoesVehicleExist(car) or Game.IsCarDead(car)
      or distance(me, Game.GetCarCoordinates(car)) > cfg.remove then removeCar(i) end
  end

  if not loading then return end
  if Game.HasModelLoaded(loading.ped) and (not loading.car or Game.HasModelLoaded(loading.car)) then
    fill(me)
    release()
  elseif now >= loading.untilAt then
    Console.Log("[cnr] Nie wczytano modelu patrolu: " .. tostring(
      Game.HasModelLoaded(loading.ped) and loading.car or loading.ped))
    release()
  end
end

CnR.hear("cnr:bots", function(n, refill)
  if stopped or n == 0 then return stop() end
  expires = System.GetTime() + cfg.expiry
  local old = level
  if not old then testing = Config.dev and CnR.state.stars == 0 end
  level = cfg.levels[n]
  if cfg.native then return native(n) end
  if old == level and not refill then return end
  local first = refill and 1 or (loading and loading.first or (old and old.peds + 1 or 1))
  release()
  if old ~= level then
    for i, unit in pairs(peds) do
      if i > level.peds or not Game.DoesCharExist(unit.id) then removePed(i)
      else equip(i, unit) end
    end
    for i in pairs(cars) do if i > level.cars then removeCar(i) end end
  end
  for i = first, level.peds do
    if not peds[i] then
      loading = { first = first, untilAt = System.GetTime() + cfg.loadTimeout,
        ped = Game.GetHashKey(Config.skins.cop[1].model) }
      Game.RequestModel(loading.ped)
      if level.cars > 0 then
        loading.car = Game.GetHashKey(Config.serviceCars.cop[1].model)
        Game.RequestModel(loading.car)
      end
      break
    end
  end
end)

CnR.hear("cnr:state", function(role, _, _, _, stars)
  if role ~= "civ" or stars == 0 and not testing then stop() end
end)
CnR.hear("cnr:jailed", stop)
CnR.onStop(function()
  stopped = true
  stop()
end)

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while not stopped do
      if level then tick() end
      Thread.Pause(Config.tick)
    end
  end)
end)

if Config.dev then
  CnR.command("/testbots", function(word)
    local n = tonumber(word)
    if n and math.tointeger(n) then Events.CallRemote("cnr:dev:bots", { math.tointeger(n) }) end
  end)
end
