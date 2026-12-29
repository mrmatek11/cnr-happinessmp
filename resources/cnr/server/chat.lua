-- Zwykły czat, gdy Config.chat.own. Tekst idzie przez serwer, więc wyciszenie działa bez pomocy klienta.
CnR.on("cnr:chat", { CnR.str(Config.party.chatBytes) }, { cooldown = Config.chat.cooldown }, function(player, text)
  if CnR.cleanChat(text) == "" then return end
  text = CnR.chatText(player, text)
  if not text then return end
  local line = ("{%s}%s: {FFFFFF}%s"):format(Config.chat.colours[player.role] or "FFFFFF", CnR.cleanChat(player.name), text)
  for _, other in pairs(CnR.players) do
    if other.account then CnR.send(other, "cnr:chat", line) end
  end
end)
