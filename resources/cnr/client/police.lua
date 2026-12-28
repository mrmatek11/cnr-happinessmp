-- sprite'y: https://happinessmp.net/docs/game/blips
local sprites = { food = 57, shop = 78, clothes = 50, bar = 47, club = 51, garage = 79, dealer = 32, guns = 59, bank = 72 }
local drawDistance = 60

local wantedPlayers = {} -- serverID -> { x, y, z }
local alarms = {}        -- placeId -> true
local timers = {}        -- "police_rob_timer" / "police_arrest_timer" -> koniec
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

local function forgetPoliceMarkers()
  for id in pairs(wantedPlayers) do CnR.unmark("wanted:" .. id) end
  for id in pairs(alarms) do CnR.unmark("alarm:" .. id) end
  wantedPlayers, alarms = {}, {}
end

CnR.command("/rob", function()
  local placeId = nearestPlace(Config.robbery.radius)
  if not placeId then return CnR.show("police_rob_none") end
  Events.CallRemote("cnr:rob:start", { placeId })
end)

CnR.command("/arrest", function(arg)
  local target = math.tointeger(tonumber(arg))
  if not arg then
    local me, best = CnR.here(), math.huge
    for id, pos in pairs(wantedPlayers) do
      local d = CnR.distance(me, pos)
      if d < best then target, best = id, d end
    end
  end
  if not target then return CnR.show(arg and "no_target" or "police_no_wanted") end
  Events.CallRemote("cnr:arrest:start", { target })
end)

CnR.hear("cnr:wanted", function(target, name, stars, x, y, z)
  if stars == 0 then
    wantedPlayers[target] = nil
    return CnR.unmark("wanted:" .. target)
  end
  wantedPlayers[target] = { x = x, y = y, z = z }
  CnR.marker("wanted:" .. target, x, y, z, 6)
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

CnR.hear("cnr:rob", function(_, msLeft)
  timers.police_rob_timer = msLeft > 0 and System.GetTime() + msLeft or nil
end)

CnR.hear("cnr:arrest", function(_, msLeft)
  timers.police_arrest_timer = msLeft > 0 and System.GetTime() + msLeft or nil
end)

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

  local nextSlow, near = 0, nil
  while true do
    local now, civ = System.GetTime(), CnR.state.role == "civ"
    local id, char = CnR.me()

    if civ and Game.IsCharShooting(char) then report("shooting") end
    -- flagę czyścimy zawsze, żeby nie przeszła ze zmianą roli
    if Game.HasPlayerDamagedAtLeastOnePed(id) then
      Game.ClearPlayerHasDamagedAtLeastOnePed(id)
      if civ then report("assault") end
    end

    if now >= nextSlow then
      nextSlow = now + 500
      Game.SetMaxWantedLevel(0) -- liczą się tylko nasze gwiazdki, bez policji z gry
      near = nearestPlace(drawDistance)
      if CnR.state.role ~= "cop" then forgetPoliceMarkers() end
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
