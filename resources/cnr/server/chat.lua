-- Zwykły czat, gdy Config.chat.own. Tekst idzie przez serwer, więc wyciszenie działa bez pomocy klienta.
CnR.on("cnr:chat", { CnR.str(Config.party.chatBytes) }, { cooldown = Config.chat.cooldown }, function(player, text)
  if CnR.cleanChat(text) == "" then return end
  text = CnR.chatText(player, text)
  if not text then return end
  -- Plakietka idzie osobno od tekstu, więc nikt nie podrobi jej nickiem ani wiadomością.
  local badge = CnR.isAdmin(player) and "admin" or player.role
  local line = ("{%s}%s: {FFFFFF}%s"):format(Config.chat.colours[badge] or "FFFFFF", CnR.cleanChat(player.name), text)
  for _, other in pairs(CnR.players) do
    if other.account then CnR.send(other, "cnr:chat", line, badge) end
  end
end)
