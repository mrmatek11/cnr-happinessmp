-- Król wzgórza: punkty za każdą sekundę samemu (albo tylko ze swoją ekipą) w kole. Liczy serwer.
local cfg = Config.hill
local hill -- {x, y, z, place, endsAt, sentAt, seen = {[konto] = {score, party}}}

local function announce(msLeft)
  CnR.sendEvent("hill", hill.x, hill.y, hill.z, msLeft, cfg.radius)
end

local function start(now)
  local places = {}
  for _, place in ipairs(Config.places) do
    if not place.disabled and not place.inside and place.kind ~= "base" then places[#places + 1] = place end
  end
  if #places == 0 then return false end
  local place = places[math.random(#places)]
  hill = { place = place, x = place.x, y = place.y, z = place.z, endsAt = now + cfg.duration, sentAt = now, seen = {} }
  announce(cfg.duration)
  CnR.sayAll("hill_start")
  return true
end

local function score()
  local here = {}
  for _, player in pairs(CnR.players) do
    if player.account and player.role == "civ" and not player.dead and not CnR.jailed(player)
        and CnR.near(player, hill, cfg.radius) then
      here[#here + 1] = player
    end
  end
  local alone = true
  for i = 2, #here do
    if not CnR.sameParty(here[1], here[i]) then alone = false end
  end
  for _, player in ipairs(here) do
    local entry = hill.seen[player.account] or { score = 0 }
    hill.seen[player.account] = entry
    entry.party = player.party
    if alone then entry.score = entry.score + 1 end
  end
end

-- bez obcego w kole nie ma nagrody: samemu albo z bezczynnym kolegą nie da się farmić
local function contested(seen, account)
  local party = seen[account].party
  for other, entry in pairs(seen) do
    if other ~= account and (not party or entry.party ~= party) then return true end
  end
  return false
end

local function pay(seen)
  local list = {}
  for _, player in pairs(CnR.players) do
    local entry = player.account and seen[player.account]
    if entry and player.role == "civ" and entry.score >= cfg.minScore and contested(seen, player.account) then
      list[#list + 1] = { player = player, score = entry.score }
    end
  end
  table.sort(list, function(a, b)
    return a.score > b.score or a.score == b.score and a.player.account < b.player.account
  end)
  for i = 1, math.min(#list, #cfg.cash) do
    local player = list[i].player
    local bonus = CnR.bonus(player, "hill") * CnR.crowd()
    local cash = math.floor(cfg.cash[i] * bonus)
    player.loot = player.loot + cash
    CnR.sendState(player)
    CnR.addXp(player, math.floor(cfg.xp[i] * bonus))
    CnR.say(player, "hill_reward", i, list[i].score, cash)
    if i == 1 then CnR.sayAll("hill_winner", player.name) end
  end
end

CnR.every(1000, function()
  if not hill then return end
  local now = System.GetTime()
  local moved = hill.place.disabled or hill.place.x ~= hill.x or hill.place.y ~= hill.y -- poprawka /place
  if moved or now >= hill.endsAt then
    local seen = hill.seen
    announce(0)
    hill = nil -- najpierw koniec: błąd przy wypłacie nie da drugiej nagrody
    if not moved then pay(seen) end
    return
  end
  score()
  if now - hill.sentAt >= 5000 then
    hill.sentAt = now
    announce(hill.endsAt - now)
  end
end)

CnR.addActivity("hill", function(online) return online.civ >= 2 and online.cop == 0 end, start,
  function() return hill ~= nil, hill and math.max(0, hill.endsAt - System.GetTime()) end)

CnR.on("cnr:hill", {}, {}, function(player)
  if not hill then return CnR.say(player, "hill_none") end
  local pos = CnR.position(player)
  if not pos then return CnR.say(player, "work_no_pos") end
  local entry = hill.seen[player.account]
  CnR.say(player, "hill_info", math.floor(CnR.distance(pos, hill)), entry and entry.score or 0,
    math.ceil((hill.endsAt - System.GetTime()) / Config.minute))
end)
