-- Napady na miejsca: łup rośnie z czasem, wspólnicy, sprzedawca z bronią.
local robbery = Config.robbery
local placeFree = {} -- placeId -> od kiedy znów można rabować
local nextRobId = 0
local chain = robbery.chain

function CnR.endChain(player)
  if not player.chain then return end
  player.chain = nil
  CnR.sendUi(player, "timer", { key = "chain", ms = 0 })
end

local function chainBonus(player, now)
  local c = player.chain
  return c and now < c.endsAt and chain.step * math.min(c.n, chain.max) or 0
end

local function growChain(player, now)
  local c = player.chain
  player.chain = { n = (c and now < c.endsAt and c.n or 0) + 1, endsAt = now + chain.window }
  CnR.sendUi(player, "timer", { key = "chain", ms = chain.window })
  CnR.say(player, "rob_chain", player.chain.n, chain.window // Config.minute, math.floor(chainBonus(player, now) * 100 + 0.5))
end

local function robbersAt(placeId)
  local n, clerk = 0, nil
  for _, player in pairs(CnR.players) do
    if player.rob and player.rob.placeId == placeId then n, clerk = n + 1, player.rob.clerk end
  end
  return n, clerk
end

-- Łup rośnie cały czas i od razu jest w ręku, więc gracz sam wybiera, kiedy uciec.
local function growRob(player, now)
  local rob = player.rob
  local passed = math.min(now, rob.startedAt + rob.kind.time) - rob.paidAt
  local bonus = robbersAt(rob.placeId) > 1 and robbery.partnerBonus or 0
  rob.paidAt = rob.paidAt + passed
  rob.cash = rob.cash + rob.total * passed / rob.kind.time * (1 + bonus)
  local cash = math.floor(rob.cash + 0.5)
  player.loot, rob.given = player.loot + cash - rob.given, cash
  if now >= rob.shownAt + 1000 then
    rob.shownAt = now
    CnR.sendState(player)
    CnR.sendUi(player, "rob", { cash = rob.given })
  end
end

local function endRob(player)
  local rob = player.rob
  local share = (rob.paidAt - rob.startedAt) / rob.kind.time
  player.rob = nil
  -- Zabicie za gwiazdki mogło już wyzerować łup przed resetem.
  local extra = CnR.hotBonus(rob.placeId, math.min(player.loot, rob.given))
  player.loot, rob.given = player.loot + extra, rob.given + extra
  -- max: wspólnik, który był chwilę, nie skraca przerwy po całym napadzie
  placeFree[rob.placeId] = math.max(placeFree[rob.placeId] or 0,
    System.GetTime() + math.floor(robbery.placeCooldown * share))
  player.lastCrimeAt = System.GetTime()
  CnR.send(player, "cnr:rob", rob.placeId, 0)
  CnR.sendUi(player, "rob", {})
  if robbersAt(rob.placeId) == 0 then CnR.sendRole("cop", "cnr:alarm", rob.placeId, false) end
  CnR.sendState(player)
  CnR.say(player, "police_rob_done", rob.given)
  CnR.addXp(player, math.floor(rob.kind.xp * share * rob.bonus))
  if share >= 0.5 then
    CnR.did(player, "rob")
    growChain(player, System.GetTime())
    if CnR.battleCut and not player.leaving then CnR.battleCut(player, rob.placeId, rob.given) end
    player.doubleRob = { placeId = rob.placeId, from = rob.startedAt, to = rob.paidAt, given = rob.given }
  end
end

function CnR.stopPlaceRob(id)
  for _, player in pairs(CnR.players) do
    if player.rob and player.rob.placeId == id then endRob(player) end
  end
end

function CnR.robPlaceFree(placeId, limit)
  return not Config.places[placeId].disabled and CnR.vaultId ~= placeId and System.GetTime() >= (placeFree[placeId] or 0) and robbersAt(placeId) < limit
end

function CnR.robAlarm(player, placeId)
  CnR.sendRole("cop", "cnr:alarm", placeId, true)
  CnR.sayRole("cop", "police_alarm", player.name)
end

local function startRob(player, placeId, force)
  local place, now = Config.places[placeId], System.GetTime()
  local kind = not place.atBase and robbery.kinds[place.kind]
  if place.disabled or not kind then return CnR.say(player, "police_rob_nothing") end
  if kind.eventOnly and not CnR.bankOpen then return CnR.say(player, "police_rob_closed") end
  if not CnR.near(player, place, robbery.radius) then return CnR.say(player, "too_far") end
  if player.job then return CnR.say(player, "job_busy") end -- mówi, jak porzucić zadanie
  if player.rob then return CnR.say(player, "police_busy") end
  local count, clerk = robbersAt(placeId)
  local first = count == 0
  if not CnR.robPlaceFree(placeId, robbery.robbers) then
    return CnR.say(player, "police_rob_empty")
  end
  if not CnR.ready(player, "rob", robbery.playerCooldown) then return CnR.say(player, "wait") end

  if not clerk then
    nextRobId = nextRobId + 1
    local spec = Config.clerk.kinds[place.kind]
    local armed = spec and (force or Config.clerk.on and math.random() < spec.chance)
    clerk = { id = nextRobId, drawAt = armed and now + Config.clerk.delay, dead = false }
  end
  local bonus = CnR.bonus(player, "rob") * (1 + chainBonus(player, now))
  local crowd = kind.eventOnly and CnR.crowd and CnR.crowd() or 1 -- bank ze zdarzenia
  player.rob = { clerk = clerk, placeId = placeId, kind = kind, startedAt = now, paidAt = now, shownAt = now, bonus = bonus,
    total = math.random(kind.min, kind.max) * bonus * crowd, cash = 0, given = 0 }
  CnR.addCrime(player, kind, true)
  local delay = clerk.drawAt and math.max(0, clerk.drawAt - now) or -1
  CnR.send(player, "cnr:rob", placeId, kind.time, clerk.id, delay, clerk.dead)
  CnR.say(player, "police_rob_start")
  CnR.robAlarm(player, placeId)
  for _, other in pairs(CnR.players) do
    if other ~= player and other.rob and other.rob.placeId == placeId then CnR.say(other, "police_partner", player.name)
    elseif first and other ~= player and other.role == "civ" and CnR.free(other) and CnR.near(other, place, robbery.invite) then
      CnR.say(other, "police_rob_join", player.name, math.floor(robbery.partnerBonus * 100))
    end
  end
end

local robChecks, robOpts = { CnR.int(1, #Config.places) }, { role = "civ", alive = true }
CnR.on("cnr:rob:start", robChecks, robOpts, function(player, placeId) startRob(player, placeId, false) end)
if Config.dev then
  CnR.on("cnr:dev:clerk", robChecks, robOpts, function(player, placeId) startRob(player, placeId, true) end)
end

CnR.on("cnr:clerk:dead", { CnR.int(1) }, robOpts, function(player, id)
  local rob, now = player.rob, System.GetTime()
  if not rob or now >= rob.startedAt + rob.kind.time then return end
  local clerk = rob.clerk
  if clerk.id ~= id or clerk.dead or not clerk.drawAt or now < clerk.drawAt
    or not CnR.near(player, Config.places[rob.placeId], robbery.radius) then return end
  clerk.dead = true
  CnR.addCrime(player, Config.clerk.crime, false)
  for _, other in pairs(CnR.players) do
    if other.rob and other.rob.clerk == clerk then CnR.send(other, "cnr:clerk:down", id) end
  end
end)

CnR.onReset(function(player)
  if player.rob then endRob(player) end
  CnR.endChain(player)
end)

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    local rob = player.rob
    if rob then
      local near = CnR.near(player, Config.places[rob.placeId], robbery.radius)
      if near then growRob(player, now) end
      if not near or now >= rob.startedAt + rob.kind.time then endRob(player) end
    end
  end
end)
