-- Reżyser: kto jest online i co z tego można teraz uruchomić. Jedna rzecz naraz, przerwa, następna.
local cfg = Config.director
local activities = {}
local nextAt = System.GetTime() + cfg.pause
local last, previous, skipped

local function eventHour() return os.date("*t").hour == cfg.hour end
local function pause() return eventHour() and cfg.hourPause or cfg.pause end
local wasHour = eventHour()

-- aktywni gracze według ról; kto stoi dłużej niż police.afk, ten się nie liczy
function CnR.online()
  local n = { civ = 0, cop = 0, med = 0, mech = 0, total = 0 }
  for _, player in pairs(CnR.players) do
    if player.account and player.role and CnR.active(player) then
      n[player.role], n.total = n[player.role] + 1, n.total + 1
    end
  end
  return n
end

-- mnożnik nagród zdarzeń: więcej aktywnych graczy = trochę więcej, w godzinie zdarzeń jeszcze raz
function CnR.crowd()
  local crowd = 1 + math.min(cfg.maxBonus, cfg.perPlayer * math.max(0, CnR.online().total - cfg.freePlayers))
  return crowd * (eventHour() and cfg.hourBonus or 1)
end

-- fits(online) -> czy ma sens przy takim składzie; start(now) -> true, gdy ruszyło;
-- running() -> czy trwa[, ile ms zostało]; stop(now) kończy przed czasem (panel testowy)
function CnR.addActivity(kind, fits, start, running, stop)
  activities[#activities + 1] = { kind = kind, fits = fits, start = start, running = running, stop = stop }
end

-- cnr:event do wszystkich zalogowanych
function CnR.sendEvent(kind, x, y, z, msLeft, radius)
  for _, player in pairs(CnR.players) do
    if player.account then CnR.send(player, "cnr:event", kind, x, y, z, msLeft, radius) end
  end
end

-- ruszone zdarzenie jednak się nie odbyło (nikt nie przyjął zaproszenia): od razu inne
function CnR.skipActivity()
  skipped, last, nextAt = last, previous, System.GetTime()
end

local function current()
  for _, activity in ipairs(activities) do
    local on, msLeft = activity.running()
    if on then return activity, msLeft end
  end
end

-- Gość dostaje wyłącznie liczebność ról i publiczny harmonogram.
CnR.on("cnr:lobby", {}, { guest = true, cooldown = Config.login.cooldown }, function(player)
  if player.account then return end
  local activity, ms = current()
  local online = CnR.online()
  if not activity and online.total > 0 then ms = nextAt - System.GetTime() end
  CnR.sendUi(player, "lobby", { online = online, kind = activity and activity.kind,
    ms = ms and ms > 0 and ms or nil, hour = cfg.hour, bonus = math.floor((cfg.hourBonus - 1) * 100 + 0.5) })
end)

-- losowe z pasujących; poprzednie tylko wtedy, gdy żadne inne nie ruszy
local function startNext(now, online)
  local pool, again = {}, nil
  for _, activity in ipairs(activities) do
    if activity ~= skipped and activity.fits(online) then
      if activity == last then again = activity else pool[#pool + 1] = activity end
    end
  end
  skipped = nil
  while #pool > 0 or again do
    local activity
    if #pool > 0 then activity = table.remove(pool, math.random(#pool)) else activity, again = again, nil end
    if activity.start(now) then
      previous, last = last, activity
      return
    end
  end
end

-- Panel testowy: rodzaje i trwające zdarzenie, start bez patrzenia na skład, koniec przed czasem.
function CnR.activityKinds()
  local kinds, on = {}, current()
  for i, activity in ipairs(activities) do kinds[i] = activity.kind end
  return kinds, on and on.kind
end

function CnR.startActivity(kind)
  if current() then return false end
  for _, activity in ipairs(activities) do
    if activity.kind == kind and activity.start(System.GetTime()) then
      previous, last = last, activity
      return true
    end
  end
  return false
end

function CnR.stopActivity()
  local activity = current()
  if not activity then return false end
  activity.stop(System.GetTime())
  return true
end

CnR.every(Config.tick, function()
  local now, online = System.GetTime(), CnR.online()
  if eventHour() ~= wasHour then
    wasHour = not wasHour
    if wasHour then
      nextAt = math.min(nextAt, now + cfg.hourPause)
      CnR.sayAll("events_hour", math.floor((cfg.hourBonus - 1) * 100 + 0.5))
    end
  end
  -- w trakcie i na pustym serwerze przerwa liczy się od nowa
  if current() or online.total == 0 then
    nextAt = now + pause()
  elseif now >= nextAt then
    nextAt = now + pause()
    startNext(now, online)
  end
end)

CnR.on("cnr:events", { CnR.oneOf({ "menu", "chat" }) }, {}, function(player, mode)
  local activity, msLeft = current()
  if mode == "menu" then
    return CnR.sendUi(player, "events", { kind = activity and activity.kind,
      ms = activity and (msLeft or 0) or math.max(0, nextAt - System.GetTime()),
      drift = CnR.driftBoard and CnR.driftBoard(player),
      record = CnR.nearRecord and CnR.nearRecord(player), hour = cfg.hour, bonus = math.floor((cfg.hourBonus - 1) * 100 + 0.5) })
  end
  if activity then
    return CnR.say(player, "events_now", CnR.t(player.lang, "activity_" .. activity.kind),
      math.ceil((msLeft or 0) / Config.minute))
  end
  CnR.say(player, "events_next", math.max(1, CnR.minutesLeft(nextAt)))
end)
