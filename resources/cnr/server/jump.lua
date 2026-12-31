-- Skok ze spadochronem: serwer wynosi gracza w górę i płaci za lądowanie według własnej, przyjętej pozycji.
local cfg = Config.jump

CnR.on("cnr:jump", {}, {}, function(player) CnR.startRoute(player, "jump", cfg.spots) end)

CnR.on("cnr:jump:start", { CnR.int(1, #cfg.spots) }, { alive = true }, function(player, id)
  local spot = cfg.spots[id]
  if not player.onFoot or not CnR.near(player, spot, cfg.talk + 2) then return end
  if player.stars > 0 or not CnR.free(player) then return CnR.say(player, "jump_no") end
  player.jump = { id = id, at = System.GetTime() }
  CnR.allowTeleport(player, spot.x, spot.y, spot.z + cfg.height)
  CnR.send(player, "cnr:jump:go", id)
end)

CnR.on("cnr:jump:land", {}, { alive = true }, function(player)
  local jump, now = player.jump, System.GetTime()
  player.jump = nil
  if not jump or now - jump.at < cfg.minTime or now - jump.at > cfg.time or not CnR.near(player, player, 0) then return end
  local target = cfg.spots[jump.id].to
  if player.pos.z > target.z + 15 then return end -- jeszcze w powietrzu albo na dachu
  local metres = math.floor(math.sqrt((player.pos.x - target.x) ^ 2 + (player.pos.y - target.y) ^ 2))
  if metres > cfg.radius then return CnR.say(player, "jump_miss", metres, cfg.radius) end
  if not CnR.ready(player, "jump", cfg.cooldown) then
    return CnR.say(player, "jump_wait", metres, math.ceil((player.cooldowns.jump - now) / Config.minute))
  end
  local share = metres <= cfg.bull and 1 or 1 - 0.5 * metres / cfg.radius
  share = share * CnR.bonus(player, "jump")
  local money, xp = math.floor(cfg.money * share), math.floor(cfg.xp * share)
  CnR.pay(player, money)
  CnR.addXp(player, xp, true)
  CnR.say(player, "jump_done", metres, money, xp)
end)

CnR.onReset(function(player) player.jump = nil end)

-- klient po cfg.time kończy skok u siebie, bez zgłoszenia
CnR.every(Config.tick, function()
  for _, player in pairs(CnR.players) do
    if player.jump and System.GetTime() - player.jump.at > cfg.time then player.jump = nil end
  end
end)
