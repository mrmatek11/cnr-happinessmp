-- Wyścig u klienta: tylko /race, znacznik z trasą i licznik. Punkty sprawdza serwer.
local target

CnR.command("/race", function(arg)
  Events.CallRemote(arg and arg:lower() == "quit" and "cnr:race:quit" or "cnr:race", {})
end)

CnR.hear("cnr:race", function(kind, x, y, z, msLeft)
  CnR.unmark("race")
  CnR.timer("race", msLeft)
  target = nil
  if kind == "" then return end
  target = { x = x + 0.0, y = y + 0.0, z = z + 0.0 }
  CnR.marker("race", x, y, z, 0, true)
  if kind ~= "cp" then CnR.show("race_to_" .. kind) end
end)

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while true do
      local drawing = CnR.spawned and target and CnR.distance(CnR.here(), target) < 100
      if drawing then Game.DrawCheckpoint(target.x, target.y, target.z - 1.0, 5.0, 255, 200, 0) end
      Thread.Pause(drawing and 0 or 500)
    end
  end)
end)
