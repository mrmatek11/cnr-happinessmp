-- Podgląd auta w salonie i kamera na własną postać. Jedna kamera dla obu, tylko na tym kliencie.
local stopped = false

local view     -- { x, y, z, heading, car, model, cam }
local wanted   -- ostatnia prośba strony { model, colour }; tylko ona się liczy

local cfg = Config.camera
local function closePreview()
  wanted = nil
  if not view then return end
  if view.car and Game.DoesVehicleExist(view.car) then Game.DeleteCar(view.car) end
  if view.cam then
    Game.SetCamActive(view.cam, false)
    Game.SetCamPropagate(view.cam, false)
    Game.DestroyCam(view.cam)
    Game.ActivateScriptedCams(false, false)
  end
  view = nil
end
CnR.closePreview = closePreview

-- Jeden uchwyt dla obu podglądów. Przesuwamy cel w lewo prostopadle do osi widoku.
local function camera(x, y, z, tx, ty, tz, offset, fov)
  local dx, dy = tx - x, ty - y
  local scale = offset / math.sqrt(dx * dx + dy * dy)
  local cam = view.cam or Game.CreateCam(cfg.kind)
  Game.SetCamPos(cam, x, y, z)
  Game.PointCamAtCoord(cam, tx - scale * dy, ty + scale * dx, tz)
  if fov then Game.SetCamFov(cam, fov + 0.0) end
  if view.cam then return end
  view.cam = cam
  Game.SetCamActive(cam, true)
  Game.SetCamPropagate(cam, true)
  Game.ActivateScriptedCams(true, true)
end

local function characterAllowed(id, ped, chat)
  return not stopped and Config.preview and CnR.spawned and CnR.logged and CnR.state.stars == 0
    and not CnR.inCustody() and not Game.IsPlayerDead(id) and not Game.IsCharInAnyCar(ped)
    and (chat and not CnR.menu or (CnR.menu == "base" or CnR.menu == "clothes" or CnR.menu == "police")
      and CnR.menuFocused())
end

local function updateCharacter()
  local id, ped = CnR.me()
  local health, armour = Game.GetCharHealth(ped), Game.GetCharArmour(ped)
  if not characterAllowed(id, ped, view.chat) or health < view.health or armour < view.armour then
    return CnR.closeMenu()
  end
  view.health, view.armour = health, armour
  local p, h = CnR.here(), math.rad(Game.GetCharHeading(ped) + view.angle)
  local w, height = Game.GetScreenResolution()
  -- FOV w pionie: ta sama pozycja na ekranie także po zbliżeniu i na 21:9.
  local shift = cfg.distance * math.tan(math.rad(view.fov) / 2) * 2 * cfg.offset * w / height
  local z = p.z + view.frame.z
  camera(p.x - cfg.distance * math.sin(h), p.y + cfg.distance * math.cos(h), z,
    p.x, p.y, z, shift, view.fov)
end

local function character(action, value, chat)
  if action == "off" then
    if view and view.frame then closePreview() end
    return
  end
  if action == "outfits" or action == "look" then
    local frame = cfg.full
    if action == "look" and value ~= nil then
      frame = cfg[cfg.parts[tonumber(value)]]
      if not frame then return end
    end
    local id, ped = CnR.me()
    if not characterAllowed(id, ped, chat) then return end
    if not view or not view.frame then
      closePreview()
      view = { angle = 0, health = Game.GetCharHealth(ped), armour = Game.GetCharArmour(ped), chat = chat }
    end
    if frame ~= view.frame then view.frame, view.fov = frame, frame.fov end
  elseif view and view.frame then
    if action == "left" then view.angle = view.angle - cfg.step
    elseif action == "right" then view.angle = view.angle + cfg.step
    elseif action == "drag" and type(value) == "number" and math.abs(value) <= Game.GetScreenResolution() then
      view.angle = view.angle + value * cfg.drag
    elseif action == "in" then view.fov = math.max(cfg.minFov, view.fov - cfg.zoom)
    elseif action == "out" then view.fov = math.min(cfg.maxFov, view.fov + cfg.zoom) end
  end
end

CnR.onPage("camera", function(action, value) character(action, value, false) end)
CnR.command("/camera", function(action, value) character(action, value, true) end)

local function mayPreview()
  return not stopped and Config.preview and (CnR.menu == "dealer" or CnR.menu == "base")
    and not Game.IsPlayerDead(Game.GetPlayerId())
end

-- kamera z przodu i z boku; patrzy obok auta, żeby było w prawej połowie ekranu (lewą zasłania menu)
local function carCamera()
  local h = math.rad(view.heading)
  local fx, fy = -math.sin(h), math.cos(h)
  local x, y = view.x + 5.0 * fx + 4.0 * fy, view.y + 5.0 * fy - 4.0 * fx
  camera(x, y, view.z + 1.8, view.x, view.y, view.z + 0.5, 2.2)
end

local function place()
  local me = CnR.here()
  local found, x, y, z, heading = Game.GetClosestCarNodeWithHeading(me.x, me.y, me.z)
  if not found then x, y, z, heading = me.x + 5.0, me.y, me.z, 0.0 end
  return { x = x, y = y, z = z, heading = heading }
end

local function show(request)
  local model = CnR.loadModel(request.model)
  if not model then
    if wanted == request then closePreview() end
    return
  end
  if wanted ~= request or not mayPreview() then
    if not wanted or wanted.model ~= request.model then Game.MarkModelAsNoLongerNeeded(model) end
    return
  end
  view = view or place()
  if view.car and Game.DoesVehicleExist(view.car) then Game.DeleteCar(view.car) end
  local car = Game.CreateCar(model, view.x, view.y, view.z, false)
  view.car, view.model = car, request.model
  Game.SetCarHeading(car, view.heading)
  Game.SetCarOnGroundProperly(car)
  Game.FreezeCarPosition(car, true)
  Game.SetCarCanBeDamaged(car, false)
  Game.SetCarProofs(car, true, true, true, true, true)
  Game.ChangeCarColour(car, request.colour, request.colour)
  Game.MarkModelAsNoLongerNeeded(model)
  if not view.cam then carCamera() end
end

CnR.onPage("preview", function(key, colour)
  if key == nil then
    if wanted then closePreview() end
    return
  end
  local car = Config.cars[key]
  colour = math.tointeger(colour)
  local known = false
  for _, c in ipairs(Config.carColours) do
    if c[1] == colour then known = true end
  end
  if not car or not known or not mayPreview() then return end
  if view and view.frame then closePreview() end
  wanted = { model = car.model, colour = colour }
  if view and view.model == car.model and Game.DoesVehicleExist(view.car) then
    return Game.ChangeCarColour(view.car, colour, colour)
  end
  local request = wanted
  CnR.thread(function() show(request) end)
end)

function CnR.characterView() return view and view.frame end
CnR.updateCharacter = updateCharacter

function CnR.checkPreview()
  if wanted and not mayPreview() then closePreview() end
end

CnR.onStop(function()
  stopped = true
  if view and view.frame then CnR.closeMenu() else closePreview() end
end)

-- NIESPRAWDZONE w grze. Tło logowania: powolny łuk przed postacią na respie. Kamera zostaje przy graczu,
-- bo odległa wyładowuje teren (0.7.13: wiszący szlaban).
local loginCam
function CnR.closeLoginCam()
  local cam = loginCam
  if not cam then return end
  loginCam = nil
  pcall(Game.SetCamActive, cam, false)
  pcall(Game.SetCamPropagate, cam, false)
  pcall(Game.DestroyCam, cam)
  pcall(Game.ActivateScriptedCams, false, false)
end
CnR.onStop(CnR.closeLoginCam)
Events.Subscribe("sessionFail", CnR.closeLoginCam)

function CnR.openLoginCam()
  local c = Config.login.camera
  if stopped or loginCam or not c or not CnR.spawned then return end
  CnR.thread(function()
    if CnR.logged or stopped or loginCam or CnR.menu ~= "login" then return end
    local ok = pcall(function()
      local cam = Game.CreateCam(cfg.kind)
      if not cam or not Game.DoesCamExist(cam) then return end
      loginCam = cam
      local front, start = Config.spawn.heading, System.GetTime()
      local function frame()
        local me, phase = CnR.here(), (System.GetTime() - start) * 2 * math.pi / c.period
        local swing, rise = math.sin(phase), (1 - math.cos(phase)) / 2
        local angle, r = math.rad(front + c.arc * swing), c.near + (c.far - c.near) * rise
        local dx, dy = -math.sin(angle), math.cos(angle) -- od postaci do kamery
        Game.SetCamPos(cam, me.x + dx * r, me.y + dy * r, me.z + c.low + (c.high - c.low) * rise)
        Game.PointCamAtCoord(cam, me.x - dy * c.side, me.y + dx * c.side, me.z - 0.2) -- w lewo od postaci
      end
      frame()
      Game.SetCamFov(cam, c.fov)
      Game.SetCamActive(cam, true)
      Game.SetCamPropagate(cam, true)
      Game.ActivateScriptedCams(true, true)
      while loginCam == cam do
        if not Game.IsNetworkGameRunning() or not Game.DoesCamExist(cam) then return CnR.closeLoginCam() end
        frame()
        Thread.Pause(0)
      end
    end)
    if not ok then CnR.closeLoginCam() end
  end)
end
