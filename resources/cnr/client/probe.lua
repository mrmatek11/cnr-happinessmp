-- Próba ryzyka (etap 2). Usunąć w etapie 5, gdy powstanie medic.lua.
-- Komunikaty [TEST] są tylko dla autora serwera, dlatego nie ma ich w locale.lua.

local deadSince, reviveAt, nextNote -- czasy w ms; nil = nie dotyczy
local reviveOrdered = false
local cause -- co postawiło gracza na nogi; nil = nie zrobił tego nasz skrypt

local function log(text, ...)
  text = "[TEST] " .. text:format(...)
  Chat.AddMessage("{FFFF00}" .. text)
  Console.Log(text)
end

local function step()
  local id = Game.GetPlayerId()
  local char = Game.GetPlayerChar(id)
  local dead = Game.IsPlayerDead(id)
  local now = System.GetTime()

  if dead and not deadSince then
    deadSince, reviveAt, nextNote = now, nil, now + 15000
    reviveOrdered, cause = false, nil
    Events.CallRemote("cnr:med:down", {})
    log("smierc wykryta: IsCharDead=%s, zdrowie=%d, licznik gry=%d ms",
      tostring(Game.IsCharDead(char)), Game.GetCharHealth(char), Game.HowLongHasNetworkPlayerBeenDeadFor(id))
  elseif not dead and deadSince then
    log("%s po %.1f s, zdrowie=%d", cause or "UWAGA: gra odrodzila sama",
      (now - deadSince) / 1000, Game.GetCharHealth(char))
    deadSince = nil
    Events.CallRemote("cnr:med:up", {})
  elseif dead then
    if reviveOrdered then
      reviveOrdered, reviveAt, cause = false, now, "OK: podniesiony"
      local x, y, z = Game.GetCharCoordinates(char)
      CnR.raise(x, y, z, Game.GetCharHeading(char))
    elseif reviveAt and now - reviveAt > 3000 then
      reviveAt, cause = nil, nil
      log("BLAD: 3 s po ResurrectNetworkPlayer gracz nadal lezy")
    elseif now >= nextNote then
      nextNote = now + 15000
      log("nadal lezy, %.0f s, gra nie odradza sama", (now - deadSince) / 1000)
    end
  end
end

Events.Subscribe("scriptInit", function()
  log("komendy: /pos /id /kill /revive ID /self /spawn")
  Game.PrintStringWithLiteralStringNow("STRING", "Test: zażółć gęślą jaźń", 8000, 1)
  Thread.Create(function()
    while true do
      if CnR.spawned then step() end
      Thread.Pause(100)
    end
  end)
end)

Events.Subscribe("cnr:med:revived", function()
  reviveOrdered = true
end, true)

Events.Subscribe("chatCommand", function(text)
  local command, arg = text:match("^(%S+)%s*(.-)%s*$")
  if command == "/revive" then
    local target = math.tointeger(tonumber(arg))
    if target then Events.CallRemote("cnr:med:revive", { target }) else log("uzycie: /revive ID") end
  elseif command == "/id" then
    log("ID %d, RockstarID %s", Player.GetServerID(Game.GetPlayerId()), tostring(Player.GetRockstarID()))
  elseif command == "/kill" then
    Game.SetCharHealth(Game.GetPlayerChar(Game.GetPlayerId()), 99)
  elseif command == "/self" then
    Events.CallRemote("cnr:probe:self", {})
  elseif command == "/spawn" then
    cause = "wstal przez /spawn"
    Thread.Create(CnR.spawn)
  end
end)
