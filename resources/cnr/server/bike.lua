-- Tor solo. NIESPRAWDZONE w grze: pozycje przy szybkiej jeździe i opóźnienie mety.
local cfg = Config.bike

local function stop(player)
  if not player.bike then return end
  player.bike = nil
  CnR.send(player, "cnr:bike:stop")
end

local function cancel(player)
  if not player.bike then return end
  stop(player)
  CnR.say(player, "bike_cancel")
end

CnR.onReset(stop)
CnR.on("cnr:bike:cancel", {}, {}, cancel)
CnR.on("cnr:bike", {}, {}, function(player)
  if not player.bike then CnR.startRoute(player, "bike", cfg.spots) end
end)

CnR.on("cnr:bike:start", { CnR.int(1, #cfg.tracks) }, { alive = true }, function(player, id)
  if not player.onFoot or not CnR.near(player, cfg.spots[id], cfg.talk) then return end
  if player.stars > 0 or not CnR.free(player) then return CnR.say(player, "bike_no") end
  player.bike = { id = id, at = System.GetTime(), next = 1 }
  CnR.send(player, "cnr:bike:go", id)
  local best = CnR.raceRecord("bike:" .. id)
  if best then CnR.say(player, "race_record", best.name, best.ms / 1000) end
end)

local function valid(player, ride, now)
  if not CnR.able(player) or player.job or player.rob or player.race or now - ride.at >= cfg.time
      or ride.finish and now - ride.finish > cfg.grace then
    cancel(player)
    return false
  end
  return true
end

CnR.on("cnr:bike:run", {}, { alive = true }, function(player)
  local ride, now = player.bike, System.GetTime()
  if not ride or ride.run or not valid(player, ride, now) then return end
  if not CnR.near(player, cfg.spots[ride.id], cfg.talk) then return cancel(player) end
  ride.run, ride.next = now, 2
end)

local function result(player, ride)
  local track = cfg.tracks[ride.id]
  if not ride.finish or track.gates[ride.next] then return end
  stop(player)
  local ms, metres = math.floor(ride.finish - ride.run), 0
  for i = 2, #track.gates do
    metres = metres + CnR.distance(track.gates[i - 1], track.gates[i])
  end
  if ms < metres / Config.job.maxSpeed * 1000 then return CnR.say(player, "race_too_fast") end
  CnR.checkRecord("bike:" .. ride.id, player, ms)
  local medal = "late"
  for _, key in ipairs(cfg.medals) do
    if ms <= track[key] * 1000 then medal = key; break end
  end
  local label = CnR.t(player.lang, "timer_" .. medal)
  if not CnR.ready(player, "bike", cfg.cooldown) then
    return CnR.say(player, "bike_wait", label, ms / 1000, CnR.minutesLeft(player.cooldowns.bike))
  end
  local prize, bonus = cfg.rewards[medal], CnR.bonus(player, "bike")
  local money, xp = math.floor(prize.money * bonus), math.floor(prize.xp * bonus)
  CnR.pay(player, money)
  CnR.addXp(player, xp, true)
  CnR.say(player, "bike_done", label, ms / 1000, money, xp)
end

CnR.on("cnr:bike:finish", {}, { alive = true }, function(player)
  local ride, now = player.bike, System.GetTime()
  if not ride or not ride.run or ride.finish or not valid(player, ride, now) then return end
  ride.finish = now
  result(player, ride)
end)

function CnR.bikePosition(player)
  local ride = player.bike
  if not valid(player, ride, System.GetTime()) then return end
  local gates, last = cfg.tracks[ride.id].gates, 0
  if ride.run and player.onFoot == false then
    for i = ride.next, #gates do
      local hit, t = CnR.crossed(player, gates[i], cfg.check)
      if not hit or t < last then break end
      last, ride.next = t, i + 1
    end
  end
  if CnR.distance(player.pos, gates[ride.next] or gates[#gates]) > cfg.limit then return cancel(player) end
  result(player, ride)
end

CnR.every(cfg.tick, function()
  for _, player in pairs(CnR.players) do
    if player.bike then valid(player, player.bike, System.GetTime()) end
  end
end)
