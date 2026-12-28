-- Komendy testowe. Na publicznym serwerze Config.dev = false.
if not Config.dev then return end
Console.Log("[cnr] UWAGA: Config.dev = true, komendy testowe sa wlaczone")

CnR.on("cnr:dev:self", {}, { cooldown = 1000 }, function(player)
  if player.dead then CnR.revive(player) end
end)
