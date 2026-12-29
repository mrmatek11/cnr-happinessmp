-- Spadochron: własny lot na modelu z gry. Skrypty spadochronu z TBoGT wymagają stanu kampanii, więc ich nie uruchamiamy.
-- Klawisz otwiera go przy każdym spadaniu, nie tylko w skoku z mapy.
local cfg = Config.jump
local blips, stopped = {}, false
local jumping         -- skok z mapy: numer
local chute           -- { object, heading }
local opening = false
local nearest

local function key(id) return Game.IsGameKeyboardKeyPressed(id) end

local function close()
  if not chute then return end
  local _, char = CnR.me()
  CnR.dropObject(chute.object)
  chute = nil
  Game.UnlockRagdoll(char, true)
end

local function height(char) return Game.GetCharHeightAboveGround(char) end

local function falling(char)
  if Game.IsCharInAnyCar(char) or Game.IsCharInWater(char) or height(char) < cfg.open then return false end
  local _, _, z = Game.GetCharVelocity(char)
  return z < -3
end

local function open()
  if chute or opening then return end
  opening = true
  Thread.Create(function()
    local model = CnR.loadModel(cfg.model)
    local id, char = CnR.me()
    opening = false
    if stopped or not model or Game.IsPlayerDead(id) or not falling(char) then return end
    local x, y, z = Game.GetCharCoordinates(char)
    -- true: obiekt sieciowy, żeby czaszę widzieli inni; NIESPRAWDZONE
    local object = Game.CreateObject(model, x, y, z + cfg.canopy, true)
    Game.MarkModelAsNoLongerNeeded(model)
    if Game.IsPedRagdoll(char) then Game.SwitchPedToAnimated(char, true) end
    Game.UnlockRagdoll(char, false)
    Game.SetObjectCollision(object, false)
    Game.AttachObjectToPed(object, char, 0, 0.0, 0.0, cfg.canopy + 0.0, 0.0, 0.0, 0.0, false)
    chute = { object = object, heading = Game.GetCharHeading(char) }
  end)
end

-- jedna klatka lotu; dt w sekundach
local function fly(char, dt)
  if Game.IsCharInAnyCar(char) or Game.IsCharInWater(char) or height(char) < 1.6 then return close() end
  local stickX, stickY = Game.GetPositionOfAnalogueSticks(0)
  local side = (key(30) and 1 or 0) - (key(32) and 1 or 0) -- A, D
  if side == 0 and math.abs(stickX) > 30 then side = -stickX / 128 end
  chute.heading = (chute.heading + side * cfg.turn * dt) % 360.0
  local speed, sink = cfg.speed, cfg.sink
  if key(17) or stickY < -60 then speed, sink = cfg.fast[1], cfg.fast[2] -- W
  elseif key(31) or stickY > 60 then speed, sink = cfg.slow[1], cfg.slow[2] end -- S
  local angle = math.rad(chute.heading)
  Game.SetCharHeading(char, chute.heading)
  Game.SetCharVelocity(char, -math.sin(angle) * speed, math.cos(angle) * speed, -sink + 0.0)
end

local function finish()
  jumping = nil
  CnR.unmark("jump")
end

CnR.hear("cnr:jump:route", function(id)
  local spot = cfg.spots[id]
  CnR.unmark("jump")
  if spot then CnR.marker("jump", spot.x, spot.y, spot.z, cfg.sprite, true) end
end)

CnR.hear("cnr:jump:go", function(id)
  local spot = cfg.spots[id]
  local _, char = CnR.me()
  close()
  finish()
  jumping = id
  Game.SetCharCoordinates(char, spot.x + 0.0, spot.y + 0.0, spot.z + cfg.height + 0.0)
  CnR.marker("jump", spot.to.x, spot.to.y, spot.to.z, cfg.sprite, false)
  CnR.show("jump_go", Config.keys.use.name)
  Thread.Create(function()
    local untilAt = System.GetTime() + cfg.time
    Thread.Pause(3000)
    while jumping == id and not stopped do
      local player, ped = CnR.me()
      if Game.IsPlayerDead(player) or System.GetTime() > untilAt then return finish() end
      if not chute and height(ped) < cfg.open and not falling(ped) then
        Thread.Pause(Config.pos.interval + 500) -- serwer musi dostać pozycję z ziemi
        if jumping == id then
          finish()
          Events.CallRemote("cnr:jump:land", {})
        end
        return
      end
      Thread.Pause(200)
    end
  end)
end)

CnR.sends("/jump", "cnr:jump")

CnR.addAction(function()
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) then return end
  if chute then return { text = CnR.t(CnR.lang, "jump_cut"), run = close } end
  if falling(char) then return { text = CnR.t(CnR.lang, "jump_open"), run = open } end
  if not nearest or Game.IsCharInAnyCar(char) or CnR.distance(CnR.here(), cfg.spots[nearest]) > cfg.talk then return end
  return { text = CnR.t(CnR.lang, "jump_action"), run = function() Events.CallRemote("cnr:jump:start", { nearest }) end }
end)

CnR.onStop(function()
  stopped = true
  close()
  for _, blip in pairs(blips) do Game.RemoveBlip(blip) end
end)

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while not CnR.spawned do Thread.Pause(500) end
    if stopped then return end
    for i, spot in ipairs(cfg.spots) do blips[i] = CnR.placeBlip(spot, cfg.sprite, "jump") end
    local before, slow = System.GetTime(), 0
    while not stopped do
      local now = System.GetTime()
      local id, char = CnR.me()
      if chute then
        if Game.IsPlayerDead(id) then close() else fly(char, math.min(100, now - before) / 1000) end
      elseif jumping and falling(char) and height(char) < cfg.auto then
        open()
      end
      before = now
      if now >= slow then
        slow, nearest = now + 500, nil
        local me = CnR.here()
        for i, spot in ipairs(cfg.spots) do
          if CnR.distance(me, spot) <= Config.markers.distance then nearest = i end
        end
      end
      if not CnR.menu then
        local mark = jumping and cfg.spots[jumping].to or nearest and cfg.spots[nearest]
        if mark then Game.DrawCheckpoint(mark.x + 0.0, mark.y + 0.0, mark.z - 1.0, jumping and cfg.bull + 0.0 or 1.5, 230, 60, 160) end
      end
      Thread.Pause((chute or jumping or nearest) and 0 or 250)
    end
  end)
end)
