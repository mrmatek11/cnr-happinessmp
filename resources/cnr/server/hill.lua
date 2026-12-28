-- Król wzgórza i bitwa o sklep: punkty za każdą sekundę samemu (albo tylko ze swoją ekipą) w kole. Liczy serwer.
local kinds = {
  hill = { cfg = Config.hill, fits = function(p) return p.kind ~= "base" end },
  battle = { cfg = Config.battle, fits = function(p) return p.kind ~= "bank" and Config.robbery.kinds[p.kind] ~= nil end },
}
local hill -- {kind, cfg, x, y, z, place, endsAt, sentAt, seen = {[konto] = {score, friends, contested}}}
local owners = {} -- miejsce -> {account, endsAt, paid, friends} po wygranej bitwie

local function announce(msLeft)
  CnR.sendEvent(hill.kind, hill.x, hill.y, hill.z, msLeft, hill.cfg.radius)
end

local function start(kind, now)
  local cfg = kinds[kind].cfg
  local place = CnR.pick(CnR.placesWhere(kinds[kind].fits))
  if not place then return false end
  hill = { kind = kind, cfg = cfg, place = place, x = place.x, y = place.y, z = place.z,
    endsAt = now + cfg.duration, sentAt = now, seen = {} }
  announce(cfg.duration)
  return true
end

-- cywil w kole: trafienia między takimi nie dają gwiazdek (police.lua)
function CnR.inHill(player)
  return hill ~= nil and player.role == "civ" and CnR.near(player, hill, hill.cfg.radius)
end

local function score()
  local here = {}
  for _, player in pairs(CnR.players) do
    if player.account and player.role == "civ" and not player.dead and not CnR.jailed(player)
        and CnR.near(player, hill, hill.cfg.radius) then
      here[#here + 1] = player
    end
  end
  local alone = true
  for i = 2, #here do
    if not CnR.sameParty(here[1], here[i]) then alone = false end
  end
  for _, player in ipairs(here) do
    local entry = hill.seen[player.account] or { score = 0, friends = {} }
    hill.seen[player.account] = entry
    if alone then entry.score = entry.score + 1 end
    -- nagroda wymaga obcego w kole; kolega z ekipy nie staje się obcym, gdy z niej wyjdzie
    for _, other in ipairs(here) do
      if CnR.sameParty(player, other) then
        entry.friends[other.account] = true
      elseif other ~= player and not entry.friends[other.account] then
        entry.contested = true
      end
    end
  end
end

local function pay(done)
  local cfg, seen, list = done.cfg, done.seen, {}
  for _, player in pairs(CnR.players) do
    local entry = player.account and seen[player.account]
    if entry and player.role == "civ" and entry.score >= cfg.minScore and entry.contested then
      list[#list + 1] = { player = player, score = entry.score }
    end
  end
  table.sort(list, function(a, b)
    return a.score > b.score or a.score == b.score and a.player.account < b.player.account
  end)
  if done.kind == "battle" and not list[1] then return CnR.sayAll("battle_nobody") end
  for i = 1, math.min(#list, #cfg.cash) do
    local player = list[i].player
    local bonus = CnR.bonus(player, "hill") * CnR.crowd()
    local cash = math.floor(cfg.cash[i] * bonus)
    player.loot = player.loot + cash
    CnR.sendState(player)
    CnR.addXp(player, math.floor(cfg.xp[i] * bonus))
    if done.kind == "hill" then
      CnR.say(player, "hill_reward", i, list[i].score, cash)
      if i == 1 then CnR.sayAll("hill_winner", player.name) end
    else
      local friends = seen[player.account].friends
      for _, mate in ipairs(CnR.mates(player)) do friends[mate.account or 0] = true end
      owners[done.place] = { account = player.account, endsAt = System.GetTime() + cfg.own, paid = 0, friends = friends }
      CnR.say(player, "battle_reward", cash, cfg.own // Config.minute, math.floor(cfg.cut * 100 + 0.5))
      CnR.sayAll("battle_winner", player.name)
    end
  end
end

-- udział właściciela to dodatkowe pieniądze, rabuś dostaje swoje w całości
function CnR.battleCut(robber, placeId, cash)
  local own = owners[Config.places[placeId]]
  if not own or System.GetTime() >= own.endsAt then return end
  local owner
  for _, player in pairs(CnR.players) do
    if player.account == own.account then owner = player end
  end
  if not owner or owner.role ~= "civ" or robber.account == own.account or own.friends[robber.account]
    or CnR.sameParty(owner, robber) or Player.GetIP(owner.id) == Player.GetIP(robber.id) then return end
  local cut = math.min(math.floor(cash * Config.battle.cut), Config.battle.cap - own.paid)
  if cut <= 0 or not CnR.pairReady("battle", owner, robber) then return end
  own.paid, owner.loot = own.paid + cut, owner.loot + cut
  CnR.sendState(owner)
  CnR.say(owner, "battle_cut", cut)
end

CnR.every(1000, function()
  if not hill then return end
  local now = System.GetTime()
  local moved = hill.place.disabled or hill.place.x ~= hill.x or hill.place.y ~= hill.y -- poprawka /place
  if moved or now >= hill.endsAt then
    local done = hill
    announce(0)
    hill = nil -- najpierw koniec: błąd przy wypłacie nie da drugiej nagrody
    if not moved then pay(done) elseif done.kind == "battle" then CnR.sayAll("battle_nobody") end
    return
  end
  score()
  if now - hill.sentAt >= 5000 then
    hill.sentAt = now
    announce(hill.endsAt - now)
  end
end)

local function running(kind)
  return function()
    if not hill or hill.kind ~= kind then return false end
    return true, math.max(0, hill.endsAt - System.GetTime())
  end
end

CnR.addActivity("hill", function(online) return online.civ >= 2 and online.cop == 0 end,
  function(now) return start("hill", now) end, running("hill"))
CnR.addActivity("battle", function(online) return online.civ >= Config.battle.civs and online.cop == 0 end,
  function(now) return start("battle", now) end, running("battle"))

CnR.on("cnr:hill", {}, {}, function(player)
  if not hill then return CnR.say(player, "hill_none") end
  local pos = CnR.position(player)
  if not pos then return CnR.say(player, "work_no_pos") end
  local entry = hill.seen[player.account]
  CnR.say(player, hill.kind .. "_info", math.floor(CnR.distance(pos, hill)), entry and entry.score or 0,
    math.ceil((hill.endsAt - System.GetTime()) / Config.minute))
end)
