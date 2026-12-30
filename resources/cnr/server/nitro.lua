-- Nitro: kupno w warsztacie i strzały pamiętane na serwerze dla konkretnego auta (numer sieciowy, bez bazy).
local cfg = Config.nitro
-- ponytail: wpisy zostają do restartu serwera; klient nie może ich kasować, bo auto znika też temu, kto tylko odjechał.
local shots = {} -- numer sieciowy auta -> liczba strzałów

-- NIESPRAWDZONE w grze: serwer nie widzi auta, wierzy numerowi z klienta i stanowi onFoot z cnr:pos.
CnR.on("cnr:nitro:buy", { CnR.int(1) }, { alive = true, cooldown = 0 }, function(player, netId)
  local pos = CnR.position(player)
  if not pos or not CnR.atWorkshop(pos) then return CnR.say(player, "workshop_where") end
  if player.onFoot or player.driving == false then return CnR.say(player, "nitro_in_car") end
  if (shots[netId] or 0) >= cfg.shots then return CnR.say(player, "nitro_full") end
  if player.money < cfg.price then return CnR.say(player, "no_money") end
  if not CnR.addMoney(player, -cfg.price) then return CnR.say(player, "payment_failed") end
  shots[netId] = cfg.shots
  CnR.send(player, "cnr:nitro:state", netId, cfg.shots)
  CnR.say(player, "nitro_bought", cfg.price, cfg.shots)
end)

CnR.on("cnr:nitro:use", { CnR.int(1) }, { alive = true, cooldown = 0 }, function(player, netId)
  if player.onFoot or player.driving == false then return end
  if player.race or player.drift or player.jump then return CnR.say(player, "nitro_blocked") end
  local have = shots[netId] or 0
  if have <= 0 then return CnR.say(player, "nitro_empty") end
  if not CnR.ready(player, "nitro", cfg.cooldown) then return end
  have = have - 1
  shots[netId] = have > 0 and have or nil
  for _, other in pairs(CnR.players) do CnR.send(other, "cnr:nitro:start", netId, have) end
end)

CnR.on("cnr:nitro:query", { CnR.int(1) }, { guest = true, cooldown = 0 }, function(player, netId)
  CnR.send(player, "cnr:nitro:state", netId, shots[netId] or 0)
end)
