-- Redzone: bez policji cywile biją się o kasę w kole. Reguły trafień woła police.lua, śmierć medic.lua.
local cfg = Config.redzone
local zone        -- { id, place, moveAt, closeAt, score = {[konto]}, armed = {[konto]}, leader }
local quietSince  -- od kiedy nie ma policji
local sentAt = 0

local function inside(player)
  return zone ~= nil and player.role == "civ" and CnR.near(player, zone.place, cfg.radius)
end
CnR.inRedzone = inside

local function timeLeft(now) return math.max(1, (zone.closeAt or zone.moveAt) - now) end

local function send(player, now)
  local p = zone.place
  CnR.send(player, "cnr:redzone", p.x, p.y, p.z, cfg.radius, timeLeft(now), player.inZone == true)
end

local function forget(player)
  player.inZone, player.zoneCash, player.zoneStreak = nil, nil, nil
end
-- śmierć, areszt, zmiana roli: seria przepada (po rozliczeniu zabójcy)
CnR.onReset(function(player) player.zoneStreak = nil end)

local function pickPlace(current)
  local list = {}
  for _, id in ipairs(cfg.places) do
    if id ~= current and not Config.places[id].disabled then list[#list + 1] = id end
  end
  if #list > 0 then return list[math.random(#list)] end
end

local function move(now, id)
  zone.id, zone.place, zone.moveAt = id, Config.places[id], now + cfg.move
  sentAt = 0
end

local function open(now)
  local id = pickPlace()
  if not id then return end
  zone = { score = {}, armed = {} }
  move(now, id)
  CnR.sayAll("rz_open")
end

local function close()
  for _, player in pairs(CnR.players) do
    CnR.send(player, "cnr:redzone", 0.0, 0.0, 0.0, cfg.radius, 0, false)
    forget(player)
  end
  zone, quietSince = nil, nil
  CnR.sayAll("rz_closed")
end

local function enter(player, now)
  player.inZone = true
  CnR.say(player, "rz_in")
  local account, gun = player.account, Config.weapons[cfg.gun.weapon]
  if not player.dead and not zone.armed[account] and CnR.ready(player, "zone_gun", cfg.gun.cooldown) then
    zone.armed[account] = true
    CnR.send(player, "cnr:weapon:give", gun.id, gun.ammo)
    CnR.say(player, "rz_gun")
  end
  send(player, now)
end

local function watch(player, now)
  local here = inside(player)
  -- stara pozycja cywila nic nie zmienia, żeby zgubiony pakiet nie kasował serii
  if player.role == "civ" and not CnR.position(player) then return end
  if here and not player.inZone then
    enter(player, now)
  elseif not here and player.inZone then
    forget(player) -- kto wyszedł, ma kasę ze strefy bezpieczną
    CnR.say(player, "rz_out")
    send(player, now)
  elseif player.zoneCash then
    player.zoneCash = math.min(player.zoneCash, player.loot) -- po /bank albo grzywnie nie ma czego tracić
  end
end

local function leader()
  local best = zone.leader
  if best and (CnR.players[best.id] ~= best or (best.zoneStreak or 0) < cfg.leader) then best = nil end
  for _, player in pairs(CnR.players) do
    local n = player.zoneStreak or 0
    if n >= cfg.leader and (not best or n > best.zoneStreak) then best = player end
  end
  if best and best ~= zone.leader then CnR.sayAll("rz_leader", best.name, best.zoneStreak, cfg.bounty) end
  zone.leader = best
end

-- Zabójstwo potwierdzone przez CnR.killed. Nagroda i seria tylko w limicie pary, nigdy z tego samego IP.
function CnR.redzoneKill(killer, target)
  if not zone or target.zoneKilled then return end
  target.zoneKilled = true -- strzały w leżącego nic już nie dają
  if CnR.sameParty(killer, target) or Player.GetIP(killer.id) == Player.GetIP(target.id)
    or not CnR.pairReady("redzone", killer, target) then return CnR.say(killer, "rz_no_reward", target.name) end

  local n = (killer.zoneStreak or 0) + 1
  killer.zoneStreak = n
  local factor = 1
  for _, step in ipairs(cfg.streaks) do
    if n >= step[1] then factor = step[2] end
    if n == step[1] then CnR.sayAll("rz_streak", killer.name, n) end
  end
  local cash = math.floor(cfg.cash * factor)
  if target == zone.leader then
    cash, zone.leader = cash + cfg.bounty, nil
    CnR.sayAll("rz_bounty", killer.name, target.name, cfg.bounty)
  end
  target.zoneStreak = nil -- zanim wybierzemy nowego lidera
  killer.loot, killer.zoneCash = killer.loot + cash, (killer.zoneCash or 0) + cash
  local score = zone.score[killer.account] or { kills = 0 }
  score.name, score.kills = killer.name, score.kills + 1
  zone.score[killer.account] = score
  CnR.say(killer, "rz_kill", target.name, cash, n)
  CnR.addXp(killer, cfg.xp) -- wysyła też nowy stan z łupem
  leader()
end

-- Woła CnR.setDead przed CnR.killed. Zwraca środek strefy, gdy to śmierć na zasadach strefy:
-- poszukiwany, więzień i aresztowany idą zwykłą drogą, więc śmierć nie jest ucieczką.
function CnR.redzoneDeath(player)
  if player.stars > 0 or CnR.jailed(player) or CnR.arrested(player) or not inside(player) then return end
  local lost = math.min(player.loot, player.zoneCash or 0)
  player.loot, player.zoneCash = player.loot - lost, nil
  CnR.sendState(player)
  CnR.say(player, "rz_died", lost)
  return zone.place
end

-- prawdziwe miejsce przy brzegu strefy, a gdy żadnego nie ma: środek; nil = zwykły szpital
function CnR.redzoneSpot(centre)
  local list = {}
  for _, place in ipairs(Config.places) do
    if place ~= centre and not place.disabled and not place.inside and math.abs(CnR.distance(centre, place) - cfg.radius) <= cfg.edge then
      list[#list + 1] = place
    end
  end
  if #list > 0 then return list[math.random(#list)] end
  if not centre.disabled then return centre end
end

-- true = trafienie anulować (ochrona po wstaniu); trafienie kogoś kończy własną ochronę
function CnR.redzoneShield(attacker, target)
  if target.stars == 0 and System.GetTime() < (target.protectUntil or 0) then return true end
  attacker.protectUntil = nil
  return false
end

CnR.on("cnr:redzone:info", {}, {}, function(player)
  if not zone then return CnR.say(player, "rz_none") end
  local distance = CnR.near(player, player, 0) and math.floor(CnR.distance(player.pos, zone.place)) or "?"
  CnR.say(player, zone.closeAt and "rz_info_closing" or "rz_info", math.ceil(timeLeft(System.GetTime()) / 1000), distance)
  local top = {}
  for _, score in pairs(zone.score) do top[#top + 1] = score end
  table.sort(top, function(a, b) return a.kills > b.kills or a.kills == b.kills and a.name < b.name end)
  for i = 1, math.min(3, #top) do CnR.say(player, "rz_top", i, top[i].name, top[i].kills) end
end)

CnR.onLeave(function(player)
  if zone and zone.leader == player then zone.leader = nil end
end)

CnR.every(Config.tick, function()
  local now, online = System.GetTime(), CnR.online()
  quietSince = online.cop == 0 and (quietSince or now) or nil
  if not zone then
    if quietSince and now - quietSince >= cfg.quiet and online.civ >= cfg.civs then open(now) end
    if not zone then return end
  end

  if zone.closeAt then
    if now >= zone.closeAt then return close() end
  elseif online.cop > 0 or online.civ < cfg.civs then
    zone.closeAt, sentAt = now + cfg.closing, 0
    CnR.sayAll(online.cop > 0 and "rz_cops" or "rz_few", math.ceil(cfg.closing / 1000))
  elseif now >= zone.moveAt or zone.place.disabled then
    local id = pickPlace(zone.id)
    if id then
      move(now, id)
      CnR.sayAll("rz_moved")
    elseif zone.place.disabled then
      return close()
    else
      zone.moveAt = now + cfg.move
    end
  end

  for _, player in pairs(CnR.players) do
    if player.account then watch(player, now) end
  end
  leader()
  if now - sentAt >= cfg.broadcast then -- dla tych, którzy weszli w trakcie
    sentAt = now
    for _, player in pairs(CnR.players) do
      if player.account then send(player, now) end
    end
  end
end)
