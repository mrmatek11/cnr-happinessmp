-- Próba ryzyka (etap 2): czy skrypt widzi śmierć i czy drugi gracz może podnieść rannego.
-- Usunąć w etapie 5, gdy powstanie medic.lua.

CnR.on("cnr:med:down", {}, { guest = true }, function(player)
  if player.dead then return end
  local now = System.GetTime()
  player.dead, player.deadAt = true, now
  -- stan zapisujemy zawsze, ograniczamy tylko komunikat do wszystkich
  if now < (player.nextCallAt or 0) then return end
  player.nextCallAt = now + 3000
  for _, other in pairs(CnR.players) do CnR.say(other, "down", player.name, player.id, player.id) end
end)

CnR.on("cnr:med:up", {}, { guest = true }, function(player)
  player.dead = false
end)

CnR.on("cnr:med:revive", { CnR.int(0) }, { guest = true, alive = true, cooldown = 1000 }, function(player, targetId)
  local target = CnR.players[targetId]
  if not target then return CnR.say(player, "no_target") end
  if target == player then return CnR.say(player, "self_not_allowed") end
  if not target.dead then return CnR.say(player, "not_down") end
  if not CnR.near(player, target, Config.medic.reviveDistance) then return CnR.say(player, "too_far") end
  CnR.send(target, "cnr:med:revived")
end)

-- tylko w próbie: pozwala sprawdzić samo podnoszenie bez drugiego gracza
CnR.on("cnr:probe:self", {}, { guest = true, cooldown = 1000 }, function(player)
  if player.dead then CnR.send(player, "cnr:med:revived") end
end)
