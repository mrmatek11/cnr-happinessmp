-- Szlabany na budkach (z mapy albo stawiane przez klienta): lokalne ramiona, podnoszone dla aut. NIESPRAWDZONE w grze.
-- Przy policyjnych tylko policjant albo radiowóz; wyjazdu od środka nie ustalamy (brak pewnego kierunku wnętrza).
local BOOTH_MODEL = 21350196
local ARMS = {
  { model = -1046467484, x = 3.97, y = -0.101, z = 0.458, sign = 1 },
  { model = -869586478, x = -3.97, y = -0.178, z = 0.458, sign = -1 },
}
local NEAR, FAR = 80, 100
local BOOTH_NEAR, PAIR = 5, 30
local TRIGGER, LEAVE, SLOW = 6, 10, 5
local OPEN_DEG, OPEN_MS = 84, 2000

local places = Config.barriers.places
local states = {}
for i = 1, #places do states[i] = { angle = 0.0, opening = false } end

local stopped, nextScan, policeModels = false, 0, nil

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

local function pose(state)
  if not state.arms then return end
  local heading = state.boothHeading or 0.0
  for i, arm in ipairs(state.arms) do
    if Game.DoesObjectExist(arm) then
      local sign = ARMS[i].sign
      Game.SetObjectRotation(arm, 0.0, sign * state.angle + 0.0, heading + 0.0)
    end
  end
end

local function removeArms(state)
  if state.arms then
    for _, arm in ipairs(state.arms) do
      if arm and Game.DoesObjectExist(arm) then Game.DeleteObject(arm) end
    end
  end
  state.arms, state.angle, state.opening = nil, 0.0, false
  state.boothPos, state.boothHeading = nil, 0.0
end

local function clear(state)
  removeArms(state)
  if state.own and state.booth and Game.DoesObjectExist(state.booth) then Game.DeleteObject(state.booth) end
  state.booth = nil
  state.own = nil
end

-- Klient wymaga tablicy liczb z gotowym rozmiarem (pusta: "Array with invalid size") i ma nieznany nam limit,
-- więc bierzemy największą, jaką przyjmie. NIESPRAWDZONE w grze.
local poolSize = 4096
local function allObjects()
  while poolSize >= 64 do
    local objs = {}
    for i = 1, poolSize do objs[i] = 0 end
    if pcall(Game.GetAllObjects, objs) then return objs end
    poolSize = poolSize // 2
  end
  return {}
end

local function findBooths(list)
  local found = {}
  for _, obj in ipairs(allObjects()) do
    if obj and obj ~= 0 and Game.DoesObjectExist(obj) and Game.GetObjectModel(obj) == BOOTH_MODEL then
      local x, y, z = Game.GetObjectCoordinates(obj)
      for _, idx in ipairs(list) do
        local place = places[idx]
        local d = math.sqrt((x - place.x) ^ 2 + (y - place.y) ^ 2 + (z - place.z) ^ 2)
        if d <= BOOTH_NEAR and (not found[idx] or d < found[idx].d) then
          found[idx] = { obj = obj, d = d }
        end
      end
    end
  end
  return found
end

-- nil także wtedy, gdy zasób zatrzymał się w trakcie ładowania
local function loadModel(hash)
  local model = CnR.loadModel("szlaban", hash)
  if not stopped then return model end
  if model then Game.MarkModelAsNoLongerNeeded(model) end
end

local function createArms(state)
  local booth = state.booth
  if not booth or not Game.DoesObjectExist(booth) then return end
  local x, y, z = Game.GetObjectCoordinates(booth)
  local pos = { x = x, y = y, z = z }
  local heading = Game.GetObjectHeading(booth) or 0.0
  local created = {}
  -- od razu w stanie: czekamy na modele, a onStop ma skasować także pierwsze ramię
  state.boothPos, state.boothHeading, state.arms, state.angle = pos, heading, created, 0.0
  for _, def in ipairs(ARMS) do
    local model = loadModel(def.model)
    if not model then
      removeArms(state)
      state.booth = nil
      return
    end
    local ox, oy, oz = Game.GetOffsetFromObjectInWorldCoords(booth, def.x + 0.0, def.y + 0.0, def.z + 0.0)
    -- NoOffset: punkt jest początkiem modelu, zwykłe CreateObject postawiłoby na nim spód i ramię wisiałoby
    local arm = Game.CreateObjectNoOffset(model, ox + 0.0, oy + 0.0, oz + 0.0, false)
    if arm and arm ~= 0 and Game.DoesObjectExist(arm) then
      Game.SetObjectHeading(arm, heading + 0.0)
      created[#created + 1] = arm
    end
    Game.MarkModelAsNoLongerNeeded(model)
  end
  if #created < #ARMS then
    removeArms(state)
    state.booth = nil
    return
  end
  pose(state)
end

-- Własna budka tam, gdzie nie ma jej na mapie (own = true). Środek modelu jest 0.61 m nad gruntem.
local function createBooth(state, place)
  if state.booth and Game.DoesObjectExist(state.booth) then return end
  local found, ground = Game.GetGroundZFor3dCoord(place.x + 0.0, place.y + 0.0, place.z + 3.0)
  if not found then return end -- kamera przy logowaniu wyładowuje teren: czekamy, następny skan za sekundę
  local z = ground + 0.61
  local model = loadModel(BOOTH_MODEL)
  if not model then return end
  local booth = Game.CreateObjectNoOffset(model, place.x + 0.0, place.y + 0.0, z + 0.0, false)
  Game.MarkModelAsNoLongerNeeded(model)
  if booth and booth ~= 0 and Game.DoesObjectExist(booth) then
    Game.SetObjectHeading(booth, place.heading + 0.0)
    Game.FreezeObjectPosition(booth, true)
    state.booth, state.own = booth, true -- przed createArms: czeka na modele, a onStop ma skasować budkę
    createArms(state)
    if state.booth ~= booth then
      state.own = nil
      if Game.DoesObjectExist(booth) then Game.DeleteObject(booth) end
    end
  end
end

local function pick(me)
  local nearest, nearestDist
  for i = 1, #places do
    local d = CnR.distance(me, places[i])
    if d <= FAR and (not nearestDist or d < nearestDist) then nearest, nearestDist = i, d end
  end
  if not nearest then return nil end
  local list = { nearest }
  for i = 1, #places do
    if i ~= nearest and CnR.distance(me, places[i]) <= FAR
      and CnR.distance(places[i], places[nearest]) <= PAIR then
      list[#list + 1] = i
    end
  end
  return list, nearestDist
end

local function step(now, dt)
  local me = CnR.here()
  local list, nearestDist = pick(me)
  if not list then
    for _, state in ipairs(states) do
      if state.arms or state.booth then clear(state) end
    end
    return true
  end
  local active = {}
  for _, idx in ipairs(list) do active[idx] = true end
  for i, state in ipairs(states) do
    if not active[i] and (state.arms or state.booth) then clear(state) end
  end

  local id, char = CnR.me()
  local car
  if not Game.IsPlayerDead(id) and Game.IsCharInAnyCar(char) then car = Game.GetCarCharIsUsing(char) end
  if car == 0 or car and not Game.DoesVehicleExist(car) then car = nil end
  -- Budki i ramion nie stawiamy na graczu ani jego aucie (5 m od miejsca).
  local function free(place)
    if CnR.distance(me, place) <= 5 then return false end
    if car then
      local x, y, z = Game.GetCarCoordinates(car)
      if math.sqrt((x - place.x)^2 + (y - place.y)^2 + (z - place.z)^2) <= 5 then return false end
    end
    return true
  end

  for _, idx in ipairs(list) do
    local state = states[idx]
    if state.booth and not Game.DoesObjectExist(state.booth) then clear(state) end
    if state.arms then
      for _, arm in ipairs(state.arms) do
        if not Game.DoesObjectExist(arm) then
          clear(state)
          break
        end
      end
    end
  end
  if nearestDist <= NEAR and now >= nextScan then
    nextScan = now + 1000
    local wantScan = false
    for _, idx in ipairs(list) do
      if not places[idx].own then wantScan = true break end
    end
    local found = wantScan and findBooths(list) or nil
    for _, idx in ipairs(list) do
      local state, place = states[idx], places[idx]
      if place.own then
        if free(place) then createBooth(state, place) end
      else
        local booth = found[idx] and found[idx].obj or nil
        if booth ~= state.booth then
          removeArms(state)
          state.booth = booth
        end
        if state.booth and not state.arms and free(place) then createArms(state) end
      end
    end
  end

  local role = CnR.state.role
  local policeCar = false
  if car and role ~= "cop" then
    for _, idx in ipairs(list) do
      if places[idx].police then
        policeCar = isPoliceCar(car)
        break
      end
    end
  end
  local speed = car and (Game.GetCarSpeed(car) or 0) or 0
  for _, idx in ipairs(list) do
    local state, place = states[idx], places[idx]
    if state.arms and state.booth then
      local dist = CnR.distance(me, state.boothPos)
      local allowed = car ~= nil and (not place.police or role == "cop" or policeCar)
      if not allowed or dist > LEAVE then
        state.opening = false
      elseif dist <= TRIGGER and speed < SLOW then
        state.opening = true
      end
      local target = state.opening and math.min(OPEN_DEG, state.angle + OPEN_DEG * dt / OPEN_MS)
        or math.max(0.0, state.angle - OPEN_DEG * dt / OPEN_MS)
      if target ~= state.angle then
        state.angle = target
        pose(state)
      end
    end
  end
  return false
end

CnR.onStop(function()
  stopped = true
  for _, state in ipairs(states) do clear(state) end
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    local before = System.GetTime()
    while not stopped do
      local now = System.GetTime()
      local dt = math.min(250, math.max(0, now - before))
      before = now
      local far = false
      if CnR.spawned then far = step(now, dt) end
      Thread.Pause(far and 1000 or 50)
    end
  end)
end)
