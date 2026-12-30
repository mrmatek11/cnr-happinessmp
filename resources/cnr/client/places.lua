-- Działa też na publicznym serwerze; komendy tylko dla administratora, sprawdza to serwer.
local loading
CnR.hear("cnr:place:update", function(id, x, y, z, heading, disabled)
  local p = Config.places[id]
  if loading and loading.id == id then loading = nil end
  if p.x ~= x or p.y ~= y or p.z ~= z then p.room = nil end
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

-- Przenosi razem z autem, tylko po loadSpot z tym samym id.
local arrival
function CnR.moveTo(id, p)
  if not loading or loading.id ~= id then return end
  loading = nil
  if CnR.closeMenu then CnR.closeMenu() end
  local _, char = CnR.me()
  local car = Game.IsCharInAnyCar(char) and Game.GetCarCharIsUsing(char)
  local function freeze(on)
    if car then
      if Game.DoesVehicleExist(car) then Game.FreezeCarPosition(car, on) end
    else
      Game.FreezeCharPosition(char, on)
    end
  end
  local function put()
    if car then Game.SetCarCoordinates(car, p.x, p.y, p.z) else Game.SetCharCoordinates(char, p.x, p.y, p.z) end
  end
  if arrival then arrival() end -- poprzednie przeniesienie jeszcze trwa
  freeze(true)
  local function release()
    arrival = nil
    freeze(false)
  end
  arrival = release
  put()
  if p.heading then
    if car then Game.SetCarHeading(car, p.heading + 0.0) else Game.SetCharHeading(char, p.heading + 0.0) end
  end
  CnR.thread(function()
    local untilAt, ground = System.GetTime() + Config.placeEdit.loadTime, false
    repeat
      Game.RequestCollisionAtPosn(p.x, p.y, p.z)
      Thread.Pause(100)
      if arrival ~= release then return end
      ground = Game.GetGroundZFor3dCoord(p.x, p.y, p.z + 1.0)
    until ground or System.GetTime() >= untilAt
    if car and ground and Game.DoesVehicleExist(car) then Game.SetCarOnGroundProperly(car) end
    release()
    if not ground then CnR.show("places_timeout") end
  end)
end
CnR.onStop(function() if arrival then arrival() end end)

CnR.hear("cnr:place:load", function(id)
  CnR.loadSpot(id, Config.places[id], function() Events.CallRemote("cnr:place:ready", { id }) end)
end)

CnR.hear("cnr:place:go", function(id) CnR.moveTo(id, Config.places[id]) end)
