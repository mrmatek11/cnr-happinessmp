-- Działa też na publicznym serwerze; komendy tylko dla administratora, sprawdza to serwer.
local loading
CnR.hear("cnr:place:update", function(id, x, y, z, heading, disabled)
  local p = Config.places[id]
  if loading and loading.id == id then loading = nil end
  p.npc = nil -- poprawka administratora ma pierwszeństwo
  p.x, p.y, p.z = x + 0.0, y + 0.0, z + 0.0
  p.heading, p.disabled = heading >= 0 and heading + 0.0 or nil, disabled
  CnR.refreshPlace(id)
end)

local function place(word, extra)
  local id = word and word:match("^%d+$") and math.tointeger(word)
  if extra or not (id and Config.places[id] or word == "next" or word == "prev"
      or word == "set" or word == "off" or word == "list") then return CnR.show("places_usage") end
  local _, char = CnR.me()
  Events.CallRemote("cnr:place", { id and "go" or word, id or 0, word == "set" and Game.GetCharHeading(char) or 0 })
end
CnR.command("/place", place)
if CnR.onPage then CnR.onPage("place", place) end

CnR.hear("cnr:place:line", function(line)
  Console.Log(line)
  CnR.chat(line)
end)

-- Gra nie wczytuje gruntu daleko od postaci (sprawdzone 29.12.2026: czekanie na niego zawsze kończyło się po 10 s).
-- Dlatego najpierw zgoda serwera, potem przeniesienie z zatrzymaniem w miejscu i puszczenie dopiero na gruncie.
function CnR.loadSpot(id, _, done)
  loading = { id = id }
  done()
end

local arrival
local function move(p, entering)
  local station = entering ~= nil
  if CnR.closeMenu then CnR.closeMenu() end
  local player, char = CnR.me()
  local car = not station and Game.IsCharInAnyCar(char) and Game.GetCarCharIsUsing(char)
  local function freeze(on)
    if car then
      if Game.DoesVehicleExist(car) then Game.FreezeCarPosition(car, on) end
    else
      Game.FreezeCharPosition(char, on)
    end
  end
  -- Przy powrocie po limicie nie odmrażaj postaci między dwoma celami.
  if arrival then arrival(char, car) end
  freeze(true)
  local function release(nextChar, nextCar)
    arrival = nil
    if nextChar ~= char or nextCar ~= car then freeze(false) end
  end
  arrival = release
  if car then
    Game.SetCarCoordinates(car, p.x + 0.0, p.y + 0.0, p.z + 0.0)
    if p.heading then Game.SetCarHeading(car, p.heading + 0.0) end
  end
  local untilAt = System.GetTime() + Config.placeEdit.loadTime
  local function cancelled()
    if arrival ~= release then return true end
    if entering and (not CnR.inStation or Game.IsPlayerDead(player)) then
      release()
      return true
    end
    return false
  end
  CnR.thread(function()
    if cancelled() then return end
    if not car and not CnR.placeChar(p, entering and "Coplobby", cancelled) then return end
    local ground
    repeat
      Game.RequestCollisionAtPosn(p.x + 0.0, p.y + 0.0, p.z + 0.0)
      Thread.Pause(100)
      if cancelled() then return end
      local ok, z = Game.GetGroundZFor3dCoord(p.x + 0.0, p.y + 0.0, p.z + 1.0)
      -- Pod holem jest też ulica. Jej wysokość nie potwierdza wczytania podłogi.
      ground = ok and (not entering or math.abs(z - p.floor) <= p.tolerance)
      if not ground and System.GetTime() >= untilAt then
        if not entering then break end -- na ulicy nie trzymamy gracza w nieskończoność
        CnR.show("places_timeout")
        Events.CallRemote("cnr:station", { 0 })
        untilAt = System.GetTime() + Config.placeEdit.loadTime
      end
    until ground
    if car and ground and Game.DoesVehicleExist(car) then Game.SetCarOnGroundProperly(car) end
    release()
    if not ground then CnR.show("places_timeout") end
  end)
end
local function cancel()
  if arrival then arrival() end
  if CnR.inStation then
    CnR.inStation = nil
    Game.ClearRoomForChar(select(2, CnR.me()))
  end
end
CnR.onStop(cancel)
CnR.hear("cnr:station:clear", cancel)
CnR.hear("cnr:station:go", function(id, entering)
  CnR.inStation = entering
  move(entering and Config.station or Config.places[id], entering)
end)

-- Przenosi razem z autem, tylko po loadSpot z tym samym id.
function CnR.moveTo(id, p)
  if not loading or loading.id ~= id then return end
  loading = nil
  move(p)
end

CnR.hear("cnr:place:load", function(id)
  CnR.loadSpot(id, Config.places[id], function() Events.CallRemote("cnr:place:ready", { id }) end)
end)

CnR.hear("cnr:place:go", function(id) CnR.moveTo(id, Config.places[id]) end)
