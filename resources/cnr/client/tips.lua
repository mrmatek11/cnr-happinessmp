-- "Czy wiesz, że": co kilka minut jedna podpowiedź na czacie, bez powtórek, dopóki nie wyjdą wszystkie. /tips wyłącza.
local cfg = Config.tips
local on, queue, nextAt = true, {}, nil

local function refill()
  for _, tip in ipairs(cfg.list) do table.insert(queue, math.random(#queue + 1), tip) end
end

-- następna, która pasuje do roli; reszta czeka na swoją kolej
local function pick()
  if #queue == 0 then refill() end
  for _ = 1, 2 do
    for i, tip in ipairs(queue) do
      if not tip.role or tip.role == CnR.state.role then return table.remove(queue, i).key end
    end
    queue = {}
    refill()
  end
end

CnR.command("/tips", function()
  on = not on
  CnR.show(on and "tip_on_chat" or "tip_off_chat")
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while true do
      local now = System.GetTime()
      if CnR.spawned and CnR.logged then
        nextAt = nextAt or now + cfg.first
        if now >= nextAt then
          nextAt = now + cfg.every
          if on then CnR.show("tip_" .. pick() .. "_chat") end
        end
      end
      Thread.Pause(1000)
    end
  end)
end)
