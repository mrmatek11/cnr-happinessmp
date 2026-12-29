-- Działa też na publicznym serwerze; komendy tylko dla administratora, sprawdza to serwer.
local loading
CnR.hear("cnr:place:update", function(id, x, y, z, heading, disabled)
  local p = Config.places[id]
  if loading and loading.id == id then loading = nil end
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
  Chat.AddMessage(line)
end)

-- Wczytuje teren w punkcie i dopiero wtedy woła done. Nowe żądanie przerywa poprzednie.
function CnR.loadSpot(id, p, done)
  local request = { id = id }
  loading = request
  Thread.Create(function()
    if loading ~= request then return end
    local untilAt = System.GetTime() + Config.placeEdit.loadTime
    Game.RequestCollisionAtPosn(p.x, p.y, p.z)
    Game.StartLoadScene(p.x, p.y, p.z)
    local loaded = false
    while loading == request do
      if System.GetTime() >= untilAt then
        loading = nil
        return CnR.show("places_timeout")
      end
      loaded = loaded or Game.UpdateLoadScene()
      if loaded and Game.GetGroundZFor3dCoord(p.x, p.y, p.z) then
        return done()
      end
      Thread.Pause(0)
    end
  end)
end

-- Przenosi razem z autem, tylko po loadSpot z tym samym id.
function CnR.moveTo(id, p)
  if not loading or loading.id ~= id then return end
  loading = nil
  if CnR.closeMenu then CnR.closeMenu() end
  local _, char = CnR.me()
  if Game.IsCharInAnyCar(char) then
    local car = Game.GetCarCharIsUsing(char)
    Game.SetCarCoordinates(car, p.x, p.y, p.z)
    if p.heading then Game.SetCarHeading(car, p.heading + 0.0) end
    Game.SetCarOnGroundProperly(car)
  else
    Game.SetCharCoordinates(char, p.x, p.y, p.z)
    if p.heading then Game.SetCharHeading(char, p.heading + 0.0) end
  end
end

CnR.hear("cnr:place:load", function(id)
  CnR.loadSpot(id, Config.places[id], function() Events.CallRemote("cnr:place:ready", { id }) end)
end)

CnR.hear("cnr:place:go", function(id) CnR.moveTo(id, Config.places[id]) end)
