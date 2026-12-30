-- Kierunkowskazy, światła awaryjne, ręce do góry i kamera w menu pauzy. Tylko wygląd, serwer o tym nie wie.
-- NIESPRAWDZONE w grze: animacja, światła i to, czy widzą je inni gracze.
local keys = Config.keys
local SIGNAL_MS = 5000
local GROUP, ANIM, FREEZE = "busted", "idle_2_hands_up", 0.27 -- w tym miejscu animacji ręce są w górze
local down = {}                   -- klawisz -> był wciśnięty w poprzednim obiegu
local car, side, sideEnds -- side: "left", "right" albo nil
local hazards = {}                -- auta, na których włączyłem awaryjne
local hands                       -- nil, "load", "raise" albo "up"
local cameraOff = false

local function tapped(key)
  local now = Game.IsGameKeyboardKeyPressed(key.id)
  local first = now and not down[key.id]
  down[key.id] = now
  return first
end

local function signal(which)
  if side then Game.SetVehTurnIndicatorlights(car, side == "left", false) end
  side = which
  if side then
    Game.SetVehTurnIndicatorlights(car, side == "left", true)
    sideEnds = System.GetTime() + SIGNAL_MS
  end
end

local function setHazards(on)
  for old in pairs(hazards) do if not Game.DoesVehicleExist(old) then hazards[old] = nil end end
  hazards[car] = on or nil
  Game.SetVehHazardlights(car, on)
end

-- Kierunkowskaz gaśnie po wyjściu, awaryjne zostają na aucie.
local function leave()
  if car and Game.DoesVehicleExist(car) then signal(nil) end
  car, side = nil, nil
end

local function driven(char)
  if not Game.IsCharInAnyCar(char) then return end
  local now = Game.GetCarCharIsUsing(char)
  if now and now ~= 0 and Game.DoesVehicleExist(now) and Game.GetDriverOfCar(now) == char then return now end
end

local function lights(free)
  local left, right, both = tapped(keys.signalLeft), tapped(keys.signalRight), tapped(keys.hazards)
  if side and System.GetTime() >= sideEnds then signal(nil) end
  if not free then return end
  if both then
    signal(nil)
    setHazards(not hazards[car])
  elseif left or right then
    local which = left and "left" or "right"
    if hazards[car] then setHazards(false) end
    signal(side ~= which and which or nil)
  end
end

local function lower(char)
  if not hands then return end
  if hands ~= "load" and Game.DoesCharExist(char) and not Game.IsCharDead(char) and not Game.IsCharInAnyCar(char) then
    Game.ClearCharTasks(char)
  end
  Game.RemoveAnims(GROUP)
  hands = nil
end

local function raise(char)
  if not hands then
    Game.RequestAnims(GROUP)
    hands = "load"
  elseif hands == "load" and Game.HaveAnimsLoaded(GROUP) then
    Game.TaskPlayAnim(char, ANIM, GROUP, 8.0, true, false, false, false, -1)
    hands = "raise"
  elseif hands == "raise" and Game.IsCharPlayingAnim(char, GROUP, ANIM)
    and Game.GetCharAnimCurrentTime(char, GROUP, ANIM) >= FREEZE then
    Game.SetCharAnimCurrentTime(char, GROUP, ANIM, FREEZE)
    Game.SetCharAnimSpeed(char, GROUP, ANIM, 0.0)
    hands = "up"
  end
end

local function step()
  local paused = Game.IsPauseMenuActive()
  if paused ~= cameraOff then
    cameraOff = paused
    Game.SetGameCameraControlsActive(not paused) -- bez tego mysz w pauzie kręci kamerą
  end

  local id, char = CnR.me()
  local alive = not Game.IsPlayerDead(id)
  local free = alive and not paused and not CnR.menu and not CnR.chatOpen()
  local now = alive and driven(char) or nil
  if now ~= car then
    leave()
    car = now
  end
  if car then lights(free) end

  if free and not CnR.wheelOpen and not car and Game.IsGameKeyboardKeyPressed(keys.hands.id) and Game.IsCharOnFoot(char)
    and not Game.IsCharInAir(char) and not Game.IsCharInWater(char) and not CnR.inCustody() then
    raise(char)
  else
    lower(char)
  end
end

CnR.onStop(function()
  if cameraOff then Game.SetGameCameraControlsActive(true) end
  cameraOff = false
  leave()
  lower(select(2, CnR.me()))
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while true do
      if CnR.spawned then step() end
      Thread.Pause(CnR.spawned and 50 or 500) -- stan klawisza, nie "JustPressed", więc nie trzeba co klatkę
    end
  end)
end)
