-- Panel testowy (zakładka Test, /test, /mark) działa wszędzie, ale tylko administratorowi: sprawdza to serwer.
-- Komendy na końcu pliku i zapis tego, co robi gra przy śmierci: tylko przy Config.dev, bo serwer ich nie pilnuje.
-- Komunikaty [TEST] są tylko dla autora serwera, dlatego nie ma ich w tekstach pl/en.
local function log(text, ...)
  text = "[TEST] " .. text:format(...)
  CnR.chat("{FFFF00}" .. text)
  Console.Log(text)
end

-- Akcja panelu testowego; serwer sprawdza, czy nadawca jest administratorem.
local function test(action, who, value)
  local _, char = CnR.me()
  Events.CallRemote("cnr:test", { action, who, value, Game.GetCharHeading(char) % 360 })
end

local function myId() return Player.GetServerID(Game.GetPlayerId()) end

-- Punkt z mapy gry nie ma wysokości, więc szukamy przy nim drogi.
local function toWaypoint()
  local blip = Game.GetFirstBlipInfoId(8)
  if not Game.DoesBlipExist(blip) then return CnR.show("test_no_waypoint") end
  local wx, wy = Game.GetBlipCoords(blip)
  CnR.thread(function()
    Game.LoadAllPathNodes(true)
    local untilAt = System.GetTime() + Config.modelTimeout
    local found, x, y, z
    repeat
      Thread.Pause(100)
      found, x, y, z = Game.GetClosestCarNodeWithHeading(wx, wy, CnR.here().z)
      found = found and (x - wx) ^ 2 + (y - wy) ^ 2 < 300 ^ 2
    until found or System.GetTime() >= untilAt
    Game.LoadAllPathNodes(false)
    if not found then return CnR.show("test_no_road") end
    test("coords", myId(), ("%.2f %.2f %.2f"):format(x, y, z + 1.0)) -- węzeł drogi leży pod asfaltem, tam gra nie znajduje gruntu
  end)
end

CnR.command("/test", function(action, value, id)
  if not action then return CnR.show("test_usage") end
  if action == "waypoint" then return toWaypoint() end
  test(action, math.tointeger(tonumber(id)) or myId(), value or "")
end)

local shown = {} -- id -> znacznik testowy na mapie
CnR.hear("cnr:ui", function(name, data)
  if name ~= "test" then return end
  local old = shown
  shown = {}
  for _, mark in pairs(data.marks) do
    shown[mark.id] = { x = mark.x + 0.0, y = mark.y + 0.0, z = mark.z + 0.0 }
    CnR.marker("test" .. mark.id, mark.x, mark.y, mark.z, 3, false)
  end
  for id in pairs(old) do
    if not shown[id] then CnR.unmark("test" .. id) end
  end
end)

if CnR.onPage then
  CnR.onPage("test", function(action, who, value)
    if action == "waypoint" then return toWaypoint() end
    test(action, who, value)
  end)
  CnR.onPage("testplaces", function()
    local list, here = {}, CnR.here()
    for id, p in ipairs(Config.places) do
      list[id] = { id = id, kind = p.kind, off = p.disabled == true, distance = math.floor(CnR.distance(here, p)) }
    end
    CnR.ui("testplaces", { list = list })
  end)
end

CnR.hear("cnr:test:load", function(x, y, z)
  CnR.loadSpot("test", { x = x + 0.0, y = y + 0.0, z = z + 0.0 }, function() Events.CallRemote("cnr:test:ready", {}) end)
end)

CnR.hear("cnr:test:go", function(x, y, z, heading)
  CnR.moveTo("test", { x = x + 0.0, y = y + 0.0, z = z + 0.0, heading = heading >= 0 and heading + 0.0 or nil })
end)

CnR.hear("cnr:test:do", function(what, on)
  local id, char = CnR.me()
  if what == "heal" then Game.SetCharHealth(char, Config.medic.health)
  elseif what == "kill" then Game.SetCharHealth(char, 99)
  elseif what == "god" then Game.SetPlayerInvincible(id, on)
  end
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while true do
      local near = false
      if CnR.spawned and next(shown) then
        local here = CnR.here()
        for _, mark in pairs(shown) do
          if CnR.distance(here, mark) < 60 then
            near = true
            Game.DrawCheckpoint(mark.x, mark.y, mark.z - 1.0, 1.0, 80, 200, 255)
          end
        end
      end
      Thread.Pause(near and 0 or 500)
    end
  end)
end)

-- Znacznik z opisem na serwerze, a w logu gry gotowa linia do Config.places.
CnR.command("/mark", function(kind, ...)
  local _, char = CnR.me()
  local x, y, z = Game.GetCharCoordinates(char)
  log('{ kind = "%s", x = %.1f, y = %.1f, z = %.1f },', kind or "point", x, y, z)
  local text = table.concat({ kind, ... }, " ")
  local cut = utf8.len(text) and utf8.offset(text, 61) -- 60 znaków, jak w panelu
  test("mark", myId(), cut and text:sub(1, cut - 1) or text)
end)

---------------------------------------------------------------- tylko Config.dev

if not Config.dev then return end

local deadSince, nextNote

local function watchDeath()
  local id, char = CnR.me()
  local dead, now = Game.IsPlayerDead(id), System.GetTime()
  if dead and not deadSince then
    deadSince, nextNote = now, now + 15000
    log("smierc wykryta: IsCharDead=%s, zdrowie=%d, licznik gry=%d ms",
      tostring(Game.IsCharDead(char)), Game.GetCharHealth(char), Game.HowLongHasNetworkPlayerBeenDeadFor(id))
  elseif dead and now >= nextNote then
    nextNote = now + 15000
    if (CnR.raisedAt or 0) > deadSince then
      log("BLAD: ResurrectNetworkPlayer wywolane, a gracz nadal lezy")
    else
      log("nadal lezy, %.0f s, gra nie odradza sama", (now - deadSince) / 1000)
    end
  elseif not dead and deadSince then
    log("%s po %.1f s, zdrowie=%d", (CnR.raisedAt or 0) >= deadSince and "OK: podniesiony przez skrypt"
      or "UWAGA: gra odrodzila sama", (now - deadSince) / 1000, Game.GetCharHealth(char))
    deadSince = nil
  end
end

Events.Subscribe("scriptInit", function()
  log("panel: M > Test (nick w admins.txt). Komendy: /id /kill /self /spawn /mark OPIS /test AKCJA WARTOSC ID /colour N /tag N /traction N /obj MODEL")
  CnR.loop(function()
    while true do
      if CnR.spawned then watchDeath() end
      Thread.Pause(100)
    end
  end)
end)

CnR.command("/id", function()
  log("ID %d, RockstarID %s", Player.GetServerID(Game.GetPlayerId()), tostring(Player.GetRockstarID()))
end)

CnR.command("/kill", function()
  local _, char = CnR.me()
  Game.SetCharHealth(char, 99)
end)

CnR.sends("/self", "cnr:dev:self")

CnR.command("/spawn", function()
  CnR.thread(CnR.spawn)
end)

CnR.command("/tag", function(word)
  local n = math.tointeger(tonumber(word))
  if not n or n < 0 or n > #Config.wanted.levels then return end
  CnR.testTag = n > 0 and { stars = n, log = log } or nil
end)

-- Do wybrania numerów w Config.wanted.levels: maluje znacznik obok gracza i jego nick.
CnR.command("/colour", function(word)
  local n = math.tointeger(tonumber(word)) or 0
  local pos = CnR.here()
  CnR.marker("colour", pos.x + 20, pos.y, pos.z, 6, false, n)
  Game.SetPlayerColour(Game.GetPlayerId(), n)
  log("kolor %d: znacznik na mapie i nick (nick widzi drugi klient tylko po swojej komendzie)", n)
end)

-- Tablica kolorów pól na dużej mapie: numery 0-72 po 9 w wierszu, od lewego górnego rogu.
-- Lewa tablica: kolor z ChangeBlipColour, prawa: tylko z argumentu pola. Drugie /palette sprząta.
local palette
CnR.command("/palette", function()
  if palette then
    for _, id in ipairs(palette) do Game.RemoveBlip(id) end
    palette = nil
    return
  end
  palette = {}
  for n = 0, 72 do
    local x, y = n % 9 * 130.0, 1500.0 - n // 9 * 130.0
    local left = Game.AddBlipForGangTerritory(x - 3550.0, y, 110.0, 110.0, n)
    Game.ChangeBlipColour(left, n)
    palette[#palette + 1] = left
    palette[#palette + 1] = Game.AddBlipForGangTerritory(x + 3000.0, y, 110.0, 110.0, n)
  end
  log("%s", "tablica kolorów jest na dużej mapie, /palette jeszcze raz ją usuwa")
end)

-- Strojenie Config.drift.traction: działa od razu na auto, w którym siedzisz, i na własny driftowóz do wyjścia z gry.
-- Jeden obiekt przed graczem i gotowa linia do Config.scenery.objects. Samo /obj go usuwa.
local sample
CnR.command("/obj", function(model)
  if sample then CnR.dropObject(sample) end
  sample = nil
  if not model then return end
  local _, char = CnR.me()
  local x, y, z = Game.GetOffsetFromCharInWorldCoords(char, 0.0, 3.0, -1.0)
  local spot = { model = model, x = x, y = y, z = z, heading = Game.GetCharHeading(char) }
  CnR.thread(function()
    CnR.dropObject(sample) -- poprzednia próbka zajmuje obrys
    sample = nil
    local object, why = CnR.putObject(spot)
    if not object then return log("%s", CnR.t(CnR.lang, "obj_" .. why, model)) end
    sample = object
    log('{ model = "%s", x = %.1f, y = %.1f, z = %.1f, heading = %.0f },', model, x, y, z, spot.heading)
  end)
end)
CnR.onStop(function() if sample then CnR.dropObject(sample) end end)

CnR.command("/traction", function(word)
  local n, _, char = tonumber(word), CnR.me()
  if not n or not Game.IsCharInAnyCar(char) then return end
  Config.drift.traction = n
  Game.SetCarTraction(Game.GetCarCharIsUsing(char), n + 0.0)
  log("przyczepnosc %.2f", n)
end)
