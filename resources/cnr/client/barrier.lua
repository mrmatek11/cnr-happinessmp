-- Szlaban na komisariacie: lokalne ramiona budki, podnoszone dla policji albo radiowozu. NIESPRAWDZONE w grze.
local BOOTH_MODEL = 21350196
local BOOTH_POS = { x = -935.48, y = 1329.53, z = 23.33 }
local ARMS = {
  { model = -1046467484, x = 3.97, y = -0.101, z = 0.458, sign = 1 },
  { model = -869586478, x = -3.97, y = -0.178, z = 0.458, sign = -1 },
}
local NEAR, FAR = 80, 100
local TRIGGER, LEAVE, SLOW = 6, 10, 5
local OPEN_DEG, OPEN_MS = 84, 2000

local stopped, booth, boothPos, boothHeading, arms = false, nil, nil, 0.0, nil
local angle, opening, nextScan, policeModels = 0.0, false, 0, nil

local function isPoliceCar(car)
  if not policeModels then
    policeModels = {}
    for _, entry in ipairs(Config.serviceCars.cop) do policeModels[#policeModels + 1] = Game.GetHashKey(entry.model) end
  end
  local model = Game.GetCarModel(car)
  for _, hash in ipairs(policeModels) do
    if model == hash then return true end
  end
  return false
end

local function pose()
  if not arms then return end
  local heading = boothHeading or 0.0
  for i, arm in ipairs(arms) do
    if Game.DoesObjectExist(arm) then
      local sign = ARMS[i].sign
      Game.SetObjectRotation(arm, 0.0, sign * angle + 0.0, heading + 0.0)
    end
  end
end

local function removeArms()
  if arms then
    for _, arm in ipairs(arms) do
      if arm and Game.DoesObjectExist(arm) then Game.DeleteObject(arm) end
    end
  end
  arms, angle, opening = nil, 0.0, false
end

local function findBooth()
  local list = {}
  local count = Game.GetAllObjects(list) or 0
  if #list > count then count = #list end
  local from = list[0] ~= nil and 0 or 1
  local last = from == 0 and count - 1 or count
  local best, bestDist
  for i = from, last do
    local obj = list[i]
    if obj and obj ~= 0 and Game.DoesObjectExist(obj) and Game.GetObjectModel(obj) == BOOTH_MODEL then
      local x, y, z = Game.GetObjectCoordinates(obj)
      local d = math.sqrt((x - BOOTH_POS.x) ^ 2 + (y - BOOTH_POS.y) ^ 2 + (z - BOOTH_POS.z) ^ 2)
      if d <= 30 and (not bestDist or d < bestDist) then best, bestDist = obj, d end
    end
  end
  return best
end

local function createArms()
  if not booth or not Game.DoesObjectExist(booth) then return end
  local x, y, z = Game.GetObjectCoordinates(booth)
  boothPos, boothHeading = { x = x, y = y, z = z }, Game.GetObjectHeading(booth) or 0.0
  local created = {}
  for _, def in ipairs(ARMS) do
    local model = CnR.loadModel("szlaban", def.model)
    if not model then
      removeArms()
      return
    end
    local ox, oy, oz = Game.GetOffsetFromObjectInWorldCoords(booth, def.x + 0.0, def.y + 0.0, def.z + 0.0)
    local arm = Game.CreateObject(model, ox + 0.0, oy + 0.0, oz + 0.0, false)
    if arm and arm ~= 0 and Game.DoesObjectExist(arm) then
      Game.SetObjectHeading(arm, boothHeading + 0.0)
      created[#created + 1] = arm
    end
    Game.MarkModelAsNoLongerNeeded(model)
  end
  if #created < #ARMS then
    for _, arm in ipairs(created) do if Game.DoesObjectExist(arm) then Game.DeleteObject(arm) end end
    return
  end
  arms, angle = created, 0.0
  pose()
end

local function step(now, dt)
  local me = CnR.here()
  local anchor = CnR.distance(me, BOOTH_POS)
  if anchor > FAR then
    if arms or booth then
      removeArms()
      booth = nil
    end
  elseif anchor < NEAR and now >= nextScan then
    nextScan = now + 1000
    local found = findBooth()
    if found ~= booth then
      removeArms()
      booth = found
      if booth then createArms() end
    end
  end
  if booth and not Game.DoesObjectExist(booth) then
    removeArms()
    booth = nil
  end
  if arms then
    for _, arm in ipairs(arms) do
      if not Game.DoesObjectExist(arm) then
        removeArms()
        break
      end
    end
  end
  if not arms or not booth then return end

  local id, char = CnR.me()
  local car
  if not Game.IsPlayerDead(id) and Game.IsCharInAnyCar(char) then car = Game.GetCarCharIsUsing(char) end
  if car == 0 or car and not Game.DoesVehicleExist(car) then car = nil end
  local dist = CnR.distance(me, boothPos or BOOTH_POS)
  local role = CnR.state.role
  local allowed = car ~= nil and (role == "cop" or isPoliceCar(car))
  if not allowed or dist > LEAVE then
    opening = false
  elseif dist <= TRIGGER and (Game.GetCarSpeed(car) or 0) < SLOW then
    opening = true
  end

  local target = opening and math.min(OPEN_DEG, angle + OPEN_DEG * dt / OPEN_MS)
    or math.max(0.0, angle - OPEN_DEG * dt / OPEN_MS)
  if target ~= angle then
    angle = target
    pose()
  end
end

CnR.onStop(function()
  stopped = true
  removeArms()
  booth = nil
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    local before = System.GetTime()
    while not stopped do
      local now = System.GetTime()
      local dt = math.min(250, math.max(0, now - before))
      before = now
      if CnR.spawned then step(now, dt) end
      Thread.Pause(50)
    end
  end)
end)
