local cfg = Config.radio

CnR.on("cnr:radio", { CnR.str(Config.party.chatBytes) }, { role = "cop", cooldown = cfg.cooldown }, function(player, text)
  if not CnR.canChat(player) then return end
  local length = utf8.len(text)
  text = CnR.cleanChat(text)
  if not length or length > Config.party.chatLength or text == "" then return CnR.say(player, "radio_usage") end
  for _, other in pairs(CnR.players) do
    if other.account and other.role == "cop" then CnR.say(other, "radio_chat", player.name, text) end
  end
end)

CnR.on("cnr:backup", {}, { role = "cop", alive = true, cooldown = cfg.backupCooldown }, function(player)
  if not CnR.canChat(player) then return end
  local pos = CnR.position(player)
  if not pos then return end
  for _, other in pairs(CnR.players) do
    if other ~= player and other.account and other.role == "cop" then
      CnR.say(other, "radio_backup", player.name)
      CnR.send(other, "cnr:backup", player.id, pos.x, pos.y, pos.z)
    end
  end
end)
