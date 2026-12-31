local wantedPlayers = {} -- serverID -> { name, stars, visible, x, y, z, at, bounty }
local painted = {}       -- serverID -> { stars, original = kolor nicku sprzed gwiazdek }
local alarms = {}        -- placeId albo "mission" .. numer strzelaniny -> true
local ticket            -- mam mandat do zapłaty
local reported = {}

-- najbliższe miejsce do obrabowania w promieniu; serwer i tak sprawdza sam
local function nearestPlace(radius)
  local me, best, bestDist = CnR.here(), nil, radius
  for id, place in ipairs(Config.places) do
    if not place.disabled and not place.atBase and Config.robbery.kinds[place.kind] then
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

-- Pozycja z mapy nie służy do rysowania nad nickiem. Liczy się tylko postać na tym kliencie.
local tag, labels = Config.wanted.tag, {}
local function tagPosition(target, self, me)
  local ok, id = pcall(Player.GetIDFromServerID, target)
  if not ok or not id or id < 0 or id == self or not Game.IsNetworkPlayerActive(id) then return end
  local ped = Game.GetPlayerChar(id)
  if not ped or ped <= 0 or not Game.DoesCharExist(ped) or Game.IsCharDead(ped) then return end
  local x, y, z = Game.GetCharCoordinates(ped)
  if CnR.distance(me, { x = x, y = y, z = z }) <= tag.distance then return id, x, y, z end
end

local function drawTag(stars, x, y, z, log, bounty)
  local hunted = stars >= Config.hunt.stars
  local prize = hunted and bounty or 0
  local key = "CNRW" .. CnR.lang .. stars .. "_" .. prize
  local label = labels[key]
  if not label then
    local text = prize > 0 and "police_tag_prize" or hunted and "police_tag_hunt" or "police_tag"
    Text.AddEntry(key, CnR.t(CnR.lang, text, stars, #Config.wanted.levels, prize))
    local r, g, b = Config.wanted.levels[stars].chat:match("(%x%x)(%x%x)(%x%x)")
    label = { tonumber("0x" .. r), tonumber("0x" .. g), tonumber("0x" .. b) }
    labels[key] = label
  end
  CnR.worldText(key, x, y, z + tag.height, label, tag.alpha, tag.scale, tag.offset, log)
end

CnR.loop(function()
  local near, nextScan = {}, 0
  while true do
    if CnR.spawned and next(wantedPlayers) then
      local now, self, me = System.GetTime(), Game.GetPlayerId(), CnR.here()
      -- Pełna lista tylko co jakiś czas, co klatkę tylko pobliscy.
      local scan = now >= nextScan
      if scan then near, nextScan = {}, now + tag.scan end
      for target in pairs(scan and wantedPlayers or near) do
        local w = wantedPlayers[target]
        if w then
          local id, x, y, z = tagPosition(target, self, me)
          near[target] = id
          if id and Game.IsNetworkPlayerVisible(id) then drawTag(w.stars, x, y, z, nil, w.huntPrize) end
        else
          near[target] = nil
        end
      end
    else
      near = {}
    end
    local test = CnR.spawned and CnR.testTag
    if test then
      local me = CnR.here()
      drawTag(test.stars, me.x, me.y, me.z, test.log, test.stars * Config.hunt.bounty)
      test.log = nil
    end
    Thread.Pause((test or next(near)) and 0 or tag.scan)
  end
end)

-- Trasa używa tego samego znacznika co mapa i wygasa wraz z widocznością.
local tracked
local function track(target)
  if tracked then CnR.routeTo("wanted:" .. tracked, false) end
  tracked = target
  if target then CnR.routeTo("wanted:" .. target, true) end
end

CnR.onPage("track", function(id)
  local w = wantedPlayers[id]
  if CnR.state.role ~= "cop" or not w or not w.visible then return end
  if tracked == id then track(nil) else track(id) end
end)

CnR.playerMap = Config.playerMap
local mapped = {}
local function forget(target)
  if tracked == target then track(nil) end
  mapped[target], wantedPlayers[target] = nil, nil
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

local function rob(event)
  local placeId = nearestPlace(Config.robbery.radius)
  if not placeId then return CnR.show("police_rob_none") end
  Events.CallRemote(event, { placeId })
end

CnR.command("/rob", function() rob("cnr:rob:start") end)
CnR.onPage("rob", function()
  CnR.closeMenu()
  rob("cnr:rob:start")
end)
if Config.dev then CnR.command("/testclerk", function() rob("cnr:dev:clerk") end) end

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
CnR.sends("/pay", "cnr:ticket:pay")
CnR.sends("/inspect", "cnr:trucker:inspect")

-- NIESPRAWDZONE w grze: ktoś obok siedzi w aucie dostawczym; co wiezie, wie tylko serwer.
local function freightNear()
  local me, self = CnR.here(), Game.GetPlayerId()
  for id = 0, 31 do
    if id ~= self and Game.IsNetworkPlayerActive(id) then
      local char = Game.GetPlayerChar(id)
      local there = char and char > 0 and Game.DoesCharExist(char) -- wchodzący i wychodzący nie ma postaci
      local x, y, z = 0, 0, 0
      if there then x, y, z = Game.GetCharCoordinates(char) end
      if there and CnR.distance(me, { x = x, y = y, z = z }) <= Config.trucker.inspect.distance then
        for _, cargo in ipairs(Config.trucker.cargo) do
          if Game.IsCharInModel(char, Game.GetHashKey(cargo.model)) then return true end
        end
      end
    end
  end
end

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

CnR.hear("cnr:wanted", function(target, name, stars, visible, x, y, z, bounty, huntPrize, colour)
  local now = System.GetTime()
  if stars == 0 then
    wantedPlayers[target] = nil
    paint(target, 0)
  else
    wantedPlayers[target] = { name = name, stars = stars, visible = visible, x = x, y = y, z = z, bounty = bounty or 0, huntPrize = huntPrize or bounty or 0, at = now }
    paint(target, stars)
  end
  if tracked == target and not visible then track(nil) end
  if not Config.playerMap or colour == nil then colour = visible and stars > 0 and Config.wanted.levels[stars].colour end
  if colour and CnR.spawned then
    mapped[target] = now
    CnR.marker("wanted:" .. target, x, y, z, 6, false, colour, true)
  else
    mapped[target] = nil
    CnR.unmark("wanted:" .. target)
  end
end)

local function alarm(id, place, active)
  alarms[id] = active or nil
  if not active then return CnR.unmark("alarm:" .. id) end
  CnR.marker("alarm:" .. id, place.x, place.y, place.z, 3)
end
CnR.hear("cnr:alarm", function(id, active) alarm(id, Config.places[id], active) end)
CnR.hear("cnr:mission:alarm", function(id, active) alarm("mission" .. id, Config.missions.spots[id], active) end)

CnR.hear("cnr:rob", function(_, msLeft) CnR.timer("rob", msLeft) end)
CnR.hear("cnr:arrest", function(_, msLeft) CnR.timer("arrest", msLeft) end)
CnR.hear("cnr:escape", function(msLeft) CnR.timer("escape", msLeft) end)
CnR.hear("cnr:ticket", function(msLeft)
  ticket = msLeft > 0
  CnR.timer("ticket", msLeft)
end)

-- mandat dla mnie, a u policjanta: areszt albo mandat dla poszukiwanego obok
CnR.addAction(function()
  if ticket then
    return { text = CnR.t(CnR.lang, "police_action_pay", Config.police.fine), run = function() Events.CallRemote("cnr:ticket:pay", {}) end }
  end
  local _, char = CnR.me()
  if CnR.state.role ~= "cop" or Game.IsCharInAnyCar(char) then return end
  local target = nearestWanted(function() return true end)
  local w = target and wantedPlayers[target]
  -- pozycja celu przychodzi co kilka sekund, więc podpowiedź działa z zapasem; odległość sprawdza serwer
  if not w or CnR.distance(CnR.here(), w) > 3 * Config.police.arrestDistance then
    return freightNear() and { text = CnR.t(CnR.lang, "inspect_action"),
      run = function() Events.CallRemote("cnr:trucker:inspect", {}) end } or nil
  end
  local arrest = w.stars >= Config.police.arrestStars
  return { text = CnR.t(CnR.lang, arrest and "police_action_arrest" or "police_action_ticket", w.name),
    run = function() Events.CallRemote(arrest and "cnr:arrest:start" or "cnr:ticket:give", { target }) end }
end)

local sentence, jailed = 0, false -- numer odsiadki: stary wątek nie może oddać sterowania w trakcie nowej
CnR.hear("cnr:jailed", function(x, y, z, heading, ms)
  sentence = sentence + 1
  jailed = true
  local mine, endsAt = sentence, System.GetTime() + ms
  CnR.closeMenu()
  CnR.timer("jail", ms)
  CnR.thread(function()
    while not CnR.spawned do Thread.Pause(0) end -- spawn przenosi na start i oddaje sterowanie
    if mine ~= sentence then return end
    if System.GetTime() >= endsAt then
      jailed = false
      return
    end
    Game.RequestCollisionAtPosn(x + 0.0, y + 0.0, z + 0.0)
    CnR.raise(x, y, z, heading)
    local id = Game.GetPlayerId()
    Game.SetPlayerControlForNetwork(id, false, false)
    Thread.Pause(math.max(0, endsAt - System.GetTime()))
    if mine == sentence then
      jailed = false
      Game.SetPlayerControlForNetwork(id, true, false)
    end
  end)
end)

CnR.onStop(function()
  for target in pairs(painted) do paint(target, 0) end -- inaczej po przeładowaniu kolor gwiazdek uznamy za własny
  if jailed then
    jailed = false
    Game.SetPlayerControlForNetwork(Game.GetPlayerId(), true, false)
  end
end)

CnR.loop(function()
  while not CnR.spawned do Thread.Pause(500) end

  Game.ClearPlayerHasDamagedAtLeastOnePed(Game.GetPlayerId())
  Game.UsePlayerColourInsteadOfTeamColour(true) -- inaczej nick nie pokaże koloru gwiazdek

  local nextSlow, listed = 0, false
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
      if not CnR.nativeCops then Game.SetMaxWantedLevel(0) end -- liczą się tylko nasze gwiazdki (client/bots.lua)
      if CnR.state.role ~= "cop" then forgetAlarms(); track(nil) end
      for target, at in pairs(mapped) do
        if not CnR.spawned or now - at > 3 * Config.wanted.broadcast then forget(target) end
      end
      for target, w in pairs(wantedPlayers) do -- serwer powtarza co wanted.broadcast; cisza = już go nie ma
        if now - w.at > 3 * Config.wanted.broadcast then forget(target) end
      end
      local list = {}
      local pos = CnR.state.role == "cop" and next(wantedPlayers) and CnR.here()
      for id, w in pairs(wantedPlayers) do
        list[#list + 1] = { id = id, name = w.name, stars = w.stars, colour = Config.wanted.levels[w.stars].chat,
          distance = pos and w.visible and math.floor(CnR.distance(pos, w)) or nil,
          bounty = pos and w.visible and w.bounty or nil, huntPrize = w.stars >= Config.hunt.stars and w.huntPrize or nil, tracked = id == tracked,
          text = CnR.t(CnR.lang, reaction(w.stars)) }
      end
      table.sort(list, function(a, b) return a.stars > b.stars or a.stars == b.stars and a.id < b.id end)
      if #list > 0 or listed then CnR.ui("wanted", list) end
      listed = #list > 0
    end
    Thread.Pause(civ and 0 or 500) -- co klatkę, żeby złapać krótki strzał
  end
end)
