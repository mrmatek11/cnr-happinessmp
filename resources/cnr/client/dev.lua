-- Komendy testowe i zapis tego, co robi gra przy śmierci. Na publicznym serwerze Config.dev = false.
-- Komunikaty [TEST] są tylko dla autora serwera, dlatego nie ma ich w tekstach pl/en.
if not Config.dev then return end

local deadSince, nextNote

local function log(text, ...)
  text = "[TEST] " .. text:format(...)
  Chat.AddMessage("{FFFF00}" .. text)
  Console.Log(text)
end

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
  log("komendy testowe: /id /kill /self /spawn /mark TYP /colour N /tag N")
  Thread.Create(function()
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

CnR.command("/self", function()
  Events.CallRemote("cnr:dev:self", {})
end)

CnR.command("/spawn", function()
  Thread.Create(CnR.spawn)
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

-- Zapisuje w logu gry gotową linię do Config.places.
CnR.command("/mark", function(kind)
  local _, char = CnR.me()
  local x, y, z = Game.GetCharCoordinates(char)
  log('{ kind = "%s", x = %.1f, y = %.1f, z = %.1f },', kind or "point", x, y, z)
end)
