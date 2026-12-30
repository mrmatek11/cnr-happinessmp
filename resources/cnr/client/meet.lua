-- NIESPRAWDZONE w grze. Ten sam znacznik i akcja co przy innych startach.
local cfg = Config.meet
local draw, action = CnR.starts("meet", { spots = Config.scenery.meet.people, sprite = cfg.sprite, talk = cfg.talk })

CnR.command("/enter", function(key)
  if key then Events.CallRemote("cnr:meet:enter", { key:lower() })
  else CnR.chat(CnR.t(CnR.lang, "help_meet")) end
end)
CnR.command("/vote", function(id)
  if tonumber(id) then Events.CallRemote("cnr:meet:vote", { tonumber(id) })
  else CnR.chat(CnR.t(CnR.lang, "help_meet")) end
end)
CnR.addAction(function()
  local _, char = CnR.me()
  return action(char)
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while true do
      Thread.Pause(CnR.spawned and draw() and 0 or Config.tick)
    end
  end)
end)
