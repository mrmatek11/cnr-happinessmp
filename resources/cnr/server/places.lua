-- ID to zawsze indeks w Config.places. Wyłączenie zachowuje ostatnią pozycję.
Database.Execute([[CREATE TABLE IF NOT EXISTS place_fixes (
  id INTEGER PRIMARY KEY, x REAL NOT NULL, y REAL NOT NULL, z REAL NOT NULL,
  heading REAL NOT NULL, disabled INTEGER NOT NULL
)]], {})

local places, fixed = Config.places, {}
local edit = Config.placeEdit

local function apply(id, x, y, z, heading, disabled)
  local p = places[id]
  p.x, p.y, p.z = x, y, z
  p.heading, p.disabled = heading >= 0 and heading or nil, disabled
  fixed[id] = true
end

for _, row in ipairs(Database.Select("SELECT * FROM place_fixes", {})) do
  if places[row.id] then apply(row.id, row.x, row.y, row.z, row.heading, row.disabled == 1) end
end

local function send(player, id)
  local p = places[id]
  CnR.send(player, "cnr:place:update", id, p.x, p.y, p.z, p.heading or -1, p.disabled)
end

function CnR.syncPlaces(player)
  for id in pairs(fixed) do send(player, id) end
end

local function list(player)
  if not next(fixed) then return CnR.say(player, "places_empty") end
  for id, p in ipairs(places) do
    if fixed[id] then
      local heading = p.heading and ", heading = " .. p.heading or ""
      local off = p.disabled and ", disabled = true" or ""
      CnR.send(player, "cnr:place:line",
        ('Config.places[%d] = { kind = "%s", x = %s, y = %s, z = %s%s%s }'):format(
          id, p.kind, p.x, p.y, p.z, heading, off))
    end
  end
end

local function describe(player, id)
  local p = places[id]
  CnR.say(player, p.disabled and "places_off" or "places_info", id, p.kind, p.x, p.y, p.z)
end

local function save(player, off, heading)
  local id = player.placeId
  if not id or (not off and player.loadingPlace and System.GetTime() <= player.loadUntil) then return CnR.say(player, "places_usage") end
  local p = places[id]
  local pos = off and p or CnR.position(player)
  if not pos or pos == player.placeArrival then return CnR.say(player, "work_no_pos") end
  if off then heading = p.heading or -1 end
  local changed = Database.Execute("INSERT OR REPLACE INTO place_fixes (id,x,y,z,heading,disabled) VALUES (?,?,?,?,?,?)",
    { id, pos.x, pos.y, pos.z, heading, off and 1 or 0 })
  if changed ~= 1 then return CnR.say(player, "places_error") end
  apply(id, pos.x, pos.y, pos.z, heading, off)
  CnR.stopPlaceRob(id)
  CnR.stopPlaceWork(p)
  for _, other in pairs(CnR.players) do
    if other.loadingPlace == id then other.loadingPlace = nil end
    send(other, id)
  end
  describe(player, id)
  if CnR.pushTest then CnR.pushTest() end
end

local function allowed(player)
  if not CnR.isAdmin(player) then return CnR.say(player, "admin_no") end
  return true
end

local actions = CnR.oneOf({ "go", "next", "prev", "set", "off", "list" })
CnR.on("cnr:place", { actions, CnR.int(0, #places), CnR.num(0, edit.headingMax) }, { alive = true },
  function(player, action, id, heading)
    if not allowed(player) then return end
    if action == "list" then return list(player) end
    if action == "set" or action == "off" then return save(player, action == "off", heading) end
    local current = player.placeId
    if action == "next" then id = (current or 0) % #places + 1 end
    if action == "prev" then id = ((current or 1) - 2) % #places + 1 end
    if not places[id] then return CnR.say(player, "places_usage") end
    player.placeId, player.loadingPlace = id, id
    player.loadUntil = System.GetTime() + edit.loadTime
    describe(player, id)
    CnR.send(player, "cnr:place:load", id)
    if CnR.pushTest then CnR.pushTest() end
  end)

CnR.on("cnr:place:ready", { CnR.int(1, #places) }, { alive = true }, function(player, id)
  if not allowed(player) or player.loadingPlace ~= id then return end
  player.loadingPlace = nil
  if System.GetTime() > player.loadUntil then return CnR.say(player, "places_timeout") end
  local p = places[id]
  CnR.allowTeleport(player, p.x, p.y, p.z)
  player.placeArrival = player.pos -- /set dopiero po przyjęciu pozycji z gry
  CnR.send(player, "cnr:place:go", id)
end)

CnR.onReset(function(player) player.loadingPlace = nil end)

local station = Config.station
local home -- komisariat, w którego budynku jest hol
for id, place in ipairs(places) do
  if place.kind == "police" and (not home or CnR.distance(place, station) < CnR.distance(places[home], station)) then home = id end
end

function CnR.clearStation(p)
  if not p.station then return end
  p.station = nil
  CnR.send(p, "cnr:station:clear")
end

CnR.on("cnr:station", { CnR.int(0, #places) }, { alive = true }, function(p, id)
  local entering = id ~= 0
  local busy = not CnR.free(p) or p.stars > 0 or p.waves or p.jump or p.drift or p == CnR.runner or CnR.inChase(p)
  -- Wyjść wolno zawsze, inaczej gracz utknąłby w holu. Zajęty wychodzi tuż obok, żeby hol nie skracał drogi.
  if not entering then id = not busy and p.station or home end
  local place = places[id]
  if not place or place.kind ~= "police" or not p.onFoot or CnR.arrested(p) or CnR.arresting(p)
    or entering and (p.station or busy or place.disabled or not CnR.near(p, place, Config.npc.talk))
    or not entering and not CnR.near(p, station.door, station.radius) then
    return CnR.say(p, "station_denied")
  end
  if not CnR.ready(p, "station", station.cooldown) then return CnR.say(p, "wait") end
  local to = entering and station or place
  p.station, p.speed = nil, 0
  CnR.allowTeleport(p, to.x, to.y, to.z)
  if entering then p.station, p.stationAt = id, System.GetTime() end
  CnR.send(p, "cnr:station:go", id, entering)
end)
