-- Podwójne uderzenie: dwóch z ekipy rabuje różne miejsca w tym samym czasie i obaj dostają premię od łupu.
-- police.lua zostawia w player.doubleRob tylko napad doprowadzony co najmniej do połowy.
local cfg = Config.doubleHit

-- Ładowany po police.lua: śmierć i areszt w czasie napadu najpierw go rozliczają, a tu wpis przepada.
CnR.onReset(function(player) player.doubleRob = nil end)

local function pay(player, rob)
  local bonus = math.floor(rob.given * cfg.bonus)
  player.loot = player.loot + bonus
  CnR.sendState(player)
  CnR.say(player, "double_hit", bonus)
end

-- W pętli, nie w endRob: areszt kończy napad przez reset, zanim widać, że gracz wpadł.
CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, a in pairs(CnR.players) do
    for _, b in ipairs(a.doubleRob and CnR.mates(a) or {}) do
      local x, y = a.doubleRob, b.doubleRob
      if x and y and x.placeId ~= y.placeId and x.from < y.to and y.from < x.to then
        a.doubleRob, b.doubleRob = nil, nil -- jedna premia na parę napadów, także gdy trwa przerwa
        if now >= (a.cooldowns.double or 0) and now >= (b.cooldowns.double or 0) then
          a.cooldowns.double, b.cooldowns.double = now + cfg.cooldown, now + cfg.cooldown
          pay(a, x)
          pay(b, y)
        end
      end
    end
  end
end)
