local cfg = Config.radio
local calls = {}

CnR.command("/radio", function(...)
  local text = table.concat({ ... }, " ")
  if text == "" then return CnR.show("radio_usage") end
  Events.CallRemote("cnr:radio", { text })
end)
CnR.command("/backup", function() Events.CallRemote("cnr:backup", {}) end)

CnR.hear("cnr:backup", function(id, x, y, z)
  local key = "backup" .. id
  calls[key] = System.GetTime() + cfg.duration
  CnR.marker(key, x, y, z, cfg.sprite, false, cfg.colour)
end)

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while true do
      for key, endsAt in pairs(calls) do
        if CnR.state.role ~= "cop" or System.GetTime() >= endsAt then
          CnR.unmark(key)
          calls[key] = nil
        end
      end
      Thread.Pause(cfg.tick)
    end
  end)
end)
