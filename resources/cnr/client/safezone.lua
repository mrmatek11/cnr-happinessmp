-- Strefa bezpieczna na spawnie: zielone koło na radarze i nieśmiertelność bez gwiazdek. Trafienia anuluje serwer.
local cfg = Config.safezone
local COLOUR, ALPHA = 28, 110 -- zielony i przezroczystość pola; NUMERY.md
local blip
local shielded = false    -- nieśmiertelność ustawiona przeze mnie
local hunted = false      -- uciekam w obławie: bez ochrony, tak jak na serwerze
local lastShot = -1000000 -- System.GetTime() po własnym strzale

CnR.hear("cnr:manhunt:runner", function(on) hunted = on end)

local function drop()
  if blip then Game.RemoveBlip(blip) end
  blip = nil
end

local function shield(id, on)
  Game.SetPlayerInvincible(id, on)
  shielded = on
end

CnR.onStop(function()
  drop()
  if shielded then Game.SetPlayerInvincible(Game.GetPlayerId(), false) end
  shielded = false
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while not CnR.spawned do Thread.Pause(500) end
    local id = Game.GetPlayerId()
    blip = Game.AddBlipForRadius(cfg.x + 0.0, cfg.y + 0.0, cfg.z + 0.0, cfg.radius)
    Game.ChangeBlipColour(blip, COLOUR)
    Game.ChangeBlipAlpha(blip, ALPHA)

    local inside = false
    while true do
      local now = System.GetTime()
      local _, char = CnR.me()
      local alive = Game.DoesCharExist(char) and not Game.IsCharDead(char)
      if alive then
        local inZone = CnR.distance(CnR.here(), cfg) <= cfg.radius
        if inZone and Game.IsCharShooting(char) then lastShot = now end
        if inZone ~= inside then
          CnR.show(inZone and "sz_in" or "sz_out")
          lastShot = now -- strzału sprzed wejścia nie widać, więc nieśmiertelność dopiero po `armed`; trafienia graczy serwer anuluje od razu
        end
        inside = inZone
      end
      local safe = inside and alive and not hunted and CnR.state.stars == 0 and now - lastShot >= cfg.armed
      if safe and not shielded then shield(id, true)
      elseif not safe and shielded then shield(id, false) end
      Thread.Pause(inside and 100 or 500) -- w strefie gęściej, żeby nie przegapić pojedynczego strzału
    end
  end)
end)
