-- Strefa bezpieczna na spawnie: trafienia wokół startu anuluje police.lua. Koło i nieśmiertelność po stronie klienta.
local cfg = Config.safezone

local function inside(player)
  return CnR.near(player, cfg, cfg.radius)
end

-- true = trafienie anulować. Nie chroni poszukiwanego, uciekającego ani tego, kto sam trafił gracza.
function CnR.safeShield(attacker, target)
  if target.stars > 0 or target == CnR.runner then return false end
  local hit = target.lastShotAt
  if hit and System.GetTime() - hit <= cfg.armed then return false end
  return inside(attacker) or inside(target)
end
