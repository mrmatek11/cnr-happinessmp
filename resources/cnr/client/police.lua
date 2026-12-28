-- sprite'y: https://happinessmp.net/docs/game/blips
local sprites = { food = 57, shop = 78, clothes = 50, bar = 47, club = 51, garage = 79, dealer = 32, guns = 59, bank = 72 }
local drawDistance = 60

local wantedPlayers = {} -- serverID -> { name, stars, visible, x, y, z, at }
local painted = {}       -- serverID -> { stars, original = kolor nicku sprzed gwiazdek }
local alarms = {}        -- placeId -> true
local timers = {}        -- klucz tekstu odliczania -> koniec
local reported = {}

-- najbliższe miejsce do obrabowania w promieniu; serwer i tak sprawdza sam
local function nearestPlace(radius)
  local me, best, bestDist = CnR.here(), nil, radius
  for id, place in ipairs(Config.places) do
    if Config.robbery.kinds[place.kind] then
      local d = CnR.distance(me, place)
      if d <= bestDist then best, bestDist = id, d end
    end
  end
  return best
end

local function report(kind)
  local now = System.GetTime()
  if now < (reported[kind] or 0) then return end
  reported[kind] = now + Config.crimes[kind].cooldown
  Events.CallRemote("cnr:crime:report", { kind })
end

local function forgetAlarms()
  for id in pairs(alarms) do CnR.unmark("alarm:" .. id) end
  alarms = {}
end

-- nick w kolorze gwiazdek, tylko na tym ekranie; GetIDFromServerID działa tylko dla graczy w tej samej sesji
local function paint(target, stars)
  local paintedNow = painted[target]
  if (paintedNow and paintedNow.stars or 0) == stars then return end
  local ok, id = pcall(Player.GetIDFromServerID, target)
  if not ok or not id or id < 0 then painted[target] = nil return end
  local original = paintedNow and paintedNow.original or Game.GetPlayerColour(id)
  Game.SetPlayerColour(id, stars > 0 and Config.wanted.levels[stars].colour or original)
  painted[target] = stars > 0 and { stars = stars, original = original } or nil
end

local function forget(target)
  wantedPlayers[target] = nil
  CnR.unmark("wanted:" .. target)
  paint(target, 0)
end

-- najbliższy poszukiwany, którego gwiazdki spełniają warunek
local function nearestWanted(fits)
  local me, target, best = CnR.here(), nil, math.huge
  for id, w in pairs(wantedPlayers) do
    local d = w.visible and fits(w.stars) and CnR.distance(me, w) or math.huge
    if d < best then target, best = id, d end
  end
  return target
end

CnR.command("/rob", function()
  local placeId = nearestPlace(Config.robbery.radius)
  if not placeId then return CnR.show("police_rob_none") end
  Events.CallRemote("cnr:rob:start", { placeId })
end)

local function copCommand(name, event, fits)
  CnR.command(name, function(arg)
    local target
    if arg then target = math.tointeger(tonumber(arg)) else target = nearestWanted(fits) end
    if not target then return CnR.show(arg and "no_target" or "police_no_wanted") end
    Events.CallRemote(event, { target })
  end)
end
copCommand("/arrest", "cnr:arrest:start", function(stars) return stars >= Config.police.arrestStars end)
copCommand("/ticket", "cnr:ticket:give", function(stars) return stars < Config.police.arrestStars end)
CnR.command("/pay", function() Events.CallRemote("cnr:ticket:pay", {}) end)

-- co wolno policji przy tylu gwiazdkach
local function reaction(stars)
  if stars >= Config.hunt.stars then return "police_react_hunt" end
  if stars >= Config.police.lethalStars then return "police_react_lethal" end
  return stars >= Config.police.arrestStars and "police_react_arrest" or "police_react_ticket"
end

CnR.command("/wanted", function()
  if not next(wantedPlayers) then return CnR.show("police_no_wanted") end
  for id, w in pairs(wantedPlayers) do
    CnR.show("police_wanted_line", Config.wanted.levels[w.stars].chat, w.name, id, w.stars, CnR.t(CnR.lang, reaction(w.stars)))
  end
end)

CnR.hear("cnr:wanted", function(target, name, stars, visible, x, y, z)
  if stars == 0 then return forget(target) end
  wantedPlayers[target] = { name = name, stars = stars, visible = visible, x = x, y = y, z = z, at = System.GetTime() }
  paint(target, stars)
  if visible then
    CnR.marker("wanted:" .. target, x, y, z, 6, false, Config.wanted.levels[stars].colour)
  else
    CnR.unmark("wanted:" .. target)
  end
end)

CnR.hear("cnr:alarm", function(placeId, active)
  local place = Config.places[placeId]
  if not active then
    alarms[placeId] = nil
    return CnR.unmark("alarm:" .. placeId)
  end
  alarms[placeId] = true
  CnR.marker("alarm:" .. placeId, place.x, place.y, place.z, 3)
end)

local function countdown(key, msLeft)
  timers[key] = msLeft > 0 and System.GetTime() + msLeft or nil
end
CnR.hear("cnr:rob", function(_, msLeft) countdown("police_rob_timer", msLeft) end)
CnR.hear("cnr:arrest", function(_, msLeft) countdown("police_arrest_timer", msLeft) end)
CnR.hear("cnr:ticket", function(msLeft) countdown("police_ticket_timer", msLeft) end)

CnR.hear("cnr:jailed", function(x, y, z, heading, ms)
  Thread.Create(function()
    Game.RequestCollisionAtPosn(x + 0.0, y + 0.0, z + 0.0)
    CnR.raise(x, y, z, heading)
    local id = Game.GetPlayerId()
    Game.SetPlayerControlForNetwork(id, false, false)
    Thread.Pause(ms)
    Game.SetPlayerControlForNetwork(id, true, false)
  end)
end)

Thread.Create(function()
  while not CnR.spawned do Thread.Pause(500) end

  for _, place in ipairs(Config.places) do
    if Config.robbery.kinds[place.kind] then
      local blip = Game.AddBlipForCoord(place.x + 0.0, place.y + 0.0, place.z + 0.0)
      Game.ChangeBlipSprite(blip, sprites[place.kind] or 3)
      Game.SetBlipAsShortRange(blip, true)
    end
  end
  Game.ClearPlayerHasDamagedAtLeastOnePed(Game.GetPlayerId())
  Game.UsePlayerColourInsteadOfTeamColour(true) -- inaczej nick nie pokaże koloru gwiazdek

  local nextSlow, near = 0, nil
  while true do
    local now, civ = System.GetTime(), CnR.state.role == "civ"
    local id, char = CnR.me()

    if civ and Game.IsCharShooting(char) then report("shooting") end
    if civ and Game.IsPedJacking(char) then report("theft") end
    -- flagę czyścimy zawsze, żeby nie przeszła ze zmianą roli
    if Game.HasPlayerDamagedAtLeastOnePed(id) then
      Game.ClearPlayerHasDamagedAtLeastOnePed(id)
      if civ then report("assault") end
    end

    if now >= nextSlow then
      nextSlow = now + 500
      Game.SetMaxWantedLevel(0) -- liczą się tylko nasze gwiazdki, bez policji z gry
      near = nearestPlace(drawDistance)
      if CnR.state.role ~= "cop" then forgetAlarms() end
      for target, w in pairs(wantedPlayers) do -- serwer powtarza co wanted.broadcast; cisza = już go nie ma
        if now - w.at > 3 * Config.wanted.broadcast then forget(target) end
      end
      for key, endsAt in pairs(timers) do
        if now < endsAt then
          local text = CnR.t(CnR.lang, key, math.ceil((endsAt - now) / 1000))
          Game.PrintStringWithLiteralStringNow("STRING", text, 1000, 1)
        end
      end
    end

    if near then
      local place = Config.places[near]
      -- z - 1: pozycja postaci jest ok. metr nad ziemią
      Game.DrawCheckpoint(place.x + 0.0, place.y + 0.0, place.z - 1.0, 1.5, 255, 170, 0)
    end
    -- co klatkę, gdy rysujemy albo łapiemy krótki strzał
    Thread.Pause((near or civ) and 0 or 500)
  end
end)
