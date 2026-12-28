-- Redzone: cywile biją się o kasę w kole. Stałe strefy są zawsze, ruchoma tylko bez policji. Reguły trafień woła police.lua, śmierć medic.lua.
local cfg = Config.redzone
local zone        -- ruchoma: { id, place, radius, moveAt, closeAt }
local score, best = {}, nil -- zabójstwa kont od startu serwera; gracz z najdłuższą serią
local quietSince  -- od kiedy nie ma policji
local sentAt = 0

local always = {}
for i, place in ipairs(cfg.always) do always[i] = { place = place, radius = place.radius } end

-- strefa, w której stoi cywil, albo nil
local function inside(player)
  if player.role ~= "civ" then return end
  if zone and CnR.near(player, zone.place, zone.radius) then return zone end
  for _, area in ipairs(always) do
    if CnR.near(player, area.place, area.radius) then return area end
  end
end
function CnR.inRedzone(player) return inside(player) ~= nil end

local function timeLeft(now) return math.max(1, (zone.closeAt or zone.moveAt) - now) end

local function send(player, now) -- stałe strefy klient zna z configu
  if not zone then return end
  local p = zone.place
  CnR.send(player, "cnr:redzone", p.x, p.y, p.z, cfg.radius, timeLeft(now), player.inZone == zone)
end

local function forget(player)
  player.inZone, player.zoneCash, player.zoneStreak = nil, nil, nil
end
-- śmierć, areszt, zmiana roli: seria przepada (po rozliczeniu zabójcy)
CnR.onReset(function(player)
  player.zoneStreak = nil
  -- wyjście z gry pod ostrzałem kosztuje tyle, co śmierć w strefie
  local hit = player.hitBy
  if player.leaving and player.inZone and hit and System.GetTime() - hit.at <= Config.wanted.killWindow then
    player.loot, player.zoneCash = player.loot - math.min(player.loot, player.zoneCash or 0), nil
  end
end)

local function pickPlace(current)
  local list = {}
  for _, id in ipairs(cfg.places) do
    if id ~= current and not Config.places[id].disabled then list[#list + 1] = id end
  end
  return CnR.pick(list)
end

local function move(now, id)
  zone.id, zone.place, zone.moveAt = id, Config.places[id], now + cfg.move
  sentAt = 0
end

local function open(now)
  local id = pickPlace()
  if not id then return end
  zone = { radius = cfg.radius }
  move(now, id)
  CnR.sayAll("rz_open")
end

local function close()
  zone, quietSince = nil, nil
  for _, player in pairs(CnR.players) do
    CnR.send(player, "cnr:redzone", 0.0, 0.0, 0.0, cfg.radius, 0, false)
    if not inside(player) then forget(player) end
  end
  CnR.sayAll("rz_closed")
end

local function enter(player, area, now)
  player.inZone = area
  CnR.say(player, "rz_in")
  local gun = Config.weapons[cfg.gun.weapon]
  if not player.dead and CnR.ready(player, "zone_gun", cfg.gun.cooldown) then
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
    enter(player, here, now)
  elseif not here and player.inZone then
    forget(player) -- kto wyszedł, ma kasę ze strefy bezpieczną
    CnR.say(player, "rz_out")
    send(player, now)
  elseif here ~= player.inZone then -- z jednej strefy prosto w drugą
    player.inZone = here
    send(player, now)
  elseif player.zoneCash then
    player.zoneCash = math.min(player.zoneCash, player.loot) -- po /bank albo grzywnie nie ma czego tracić
  end
end

local function leader()
  local old = best
  if best and (CnR.players[best.id] ~= best or (best.zoneStreak or 0) < cfg.leader) then best = nil end
  for _, player in pairs(CnR.players) do
    local n = player.zoneStreak or 0
    if n >= cfg.leader and (not best or n > best.zoneStreak) then best = player end
  end
  if best and best ~= old then CnR.sayAll("rz_leader", best.name, best.zoneStreak, cfg.bounty) end
end

-- Zabójstwo potwierdzone przez CnR.killed. Nagroda i seria tylko w limicie pary, nigdy z tego samego IP.
function CnR.redzoneKill(killer, target)
  if target.zoneKilled then return end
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
  if target == best then
    cash, best = cash + cfg.bounty, nil
    CnR.sayAll("rz_bounty", killer.name, target.name, cfg.bounty)
  end
  target.zoneStreak = nil -- zanim wybierzemy nowego lidera
  killer.loot, killer.zoneCash = killer.loot + cash, (killer.zoneCash or 0) + cash
  local row = score[killer.account] or { kills = 0 }
  row.name, row.kills = killer.name, row.kills + 1
  score[killer.account] = row
  CnR.say(killer, "rz_kill", target.name, cash, n)
  CnR.addXp(killer, cfg.xp) -- wysyła też nowy stan z łupem
  leader()
end

-- Woła CnR.setDead przed CnR.killed. Zwraca środek strefy, gdy to śmierć na zasadach strefy:
-- poszukiwany, więzień i aresztowany idą zwykłą drogą, więc śmierć nie jest ucieczką.
function CnR.redzoneDeath(player)
  local area = inside(player)
  if not area or player.stars > 0 or CnR.jailed(player) or CnR.arrested(player) then return end
  local lost = math.min(player.loot, player.zoneCash or 0)
  player.loot, player.zoneCash = player.loot - lost, nil
  CnR.sendState(player)
  CnR.say(player, "rz_died", lost)
  return area.place
end

-- prawdziwe miejsce przy brzegu strefy, a gdy żadnego nie ma: środek; nil = zwykły szpital
function CnR.redzoneSpot(centre)
  if centre.up then return CnR.pick(centre.up) end
  return CnR.pick(CnR.placesWhere(function(place)
    return place ~= centre and math.abs(CnR.distance(centre, place) - cfg.radius) <= cfg.edge
  end)) or not centre.disabled and centre or nil
end

-- true = trafienie anulować (ochrona po wstaniu); trafienie kogoś kończy własną ochronę
function CnR.redzoneShield(attacker, target)
  if target.stars == 0 and System.GetTime() < (target.protectUntil or 0) then return true end
  attacker.protectUntil = nil
  return false
end

local function ranking()
  local top = {}
  for _, row in pairs(score) do top[#top + 1] = row end
  table.sort(top, function(a, b) return a.kills > b.kills or a.kills == b.kills and a.name < b.name end)
  return { top[1], top[2], top[3] }
end

CnR.on("cnr:redzone:info", { CnR.oneOf({ "menu", "chat" }) }, {}, function(player, mode)
  local here = CnR.near(player, player, 0) and player.pos
  local function metres(place) return here and math.floor(CnR.distance(here, place)) or "?" end
  if mode == "menu" then
    local areas = {}
    for i, area in ipairs(always) do areas[i] = { key = area.place.key, metres = metres(area.place) } end
    return CnR.sendUi(player, "redzones", { ms = zone and timeLeft(System.GetTime()), closing = zone and zone.closeAt ~= nil,
      metres = zone and metres(zone.place), always = areas, top = ranking() })
  end
  if zone then
    CnR.say(player, zone.closeAt and "rz_info_closing" or "rz_info", math.ceil(timeLeft(System.GetTime()) / 1000), metres(zone.place))
  else
    CnR.say(player, "rz_none")
  end
  for _, area in ipairs(always) do
    CnR.say(player, "rz_always_" .. area.place.key, metres(area.place))
  end
  for i, row in ipairs(ranking()) do CnR.say(player, "rz_top", i, row.name, row.kills) end
end)

CnR.onLeave(function(player)
  if best == player then best = nil end
end)

-- otwieranie, przenosiny i zamykanie ruchomej strefy
local function roam(now)
  local online = CnR.online()
  quietSince = online.cop == 0 and (quietSince or now) or nil
  if not zone then
    if quietSince and now - quietSince >= cfg.quiet and online.civ >= cfg.civs then open(now) end
    return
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
end

CnR.every(Config.tick, function()
  local now = System.GetTime()
  roam(now)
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
