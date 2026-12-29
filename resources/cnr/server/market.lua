-- Data serwera wybiera punkt także po restarcie.
local spots = Config.market.spots
local function spot(day) return spots[day % #spots + 1] end

function CnR.atMarket(player)
  local place = Config.places[spot(CnR.today()).id]
  return not place.disabled and CnR.near(player, place, Config.npc.talk)
end

CnR.on("cnr:blackmarket", {}, {}, function(player)
  local day = CnR.today()
  if not CnR.claimDaily(player, day, "market") then return CnR.say(player, "market_used") end
  CnR.say(player, spot(day).hint)
end)

-- Nie rozsyłamy położenia handlarza całemu miastu.
local visible = {}
CnR.onLeave(function(player) visible[player] = nil end)
CnR.every(Config.tick, function()
  local id = spot(CnR.today()).id
  local place = Config.places[id]
  for _, player in pairs(CnR.players) do
    local here = player.account and not place.disabled and CnR.near(player, place, Config.npc.distance) and id or nil
    if visible[player] ~= here then
      visible[player] = here
      CnR.send(player, "cnr:market", here or 0)
    end
  end
end)
