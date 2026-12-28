local wanted, robbery, police = Config.wanted, Config.robbery, Config.police
local placeFree = {} -- placeId -> od kiedy znów można rabować
local arrests = {}   -- policjant -> { target, endsAt }

local function tellCops(player, stars, pos)
  CnR.sendRole("cop", "cnr:wanted", player.id, player.name, stars, pos.x, pos.y, pos.z)
end

local nowhere = { x = 0.0, y = 0.0, z = 0.0 }

function CnR.addStars(player, n, verified)
  if player.role ~= "civ" then return end
  player.stars = math.min(player.stars + n, wanted.max)
  if verified then player.bounty = math.min(player.bounty + n, wanted.max) end
  player.lastCrimeAt = System.GetTime()
  CnR.sendState(player)
end

function CnR.clearStars(player, keepLoot)
  local loot = player.loot
  player.stars, player.bounty, player.loot = 0, 0, 0
  if keepLoot and loot > 0 then CnR.addMoney(player, loot) end
  tellCops(player, 0, nowhere)
  CnR.sendState(player)
end

local function copNear(player)
  for _, other in pairs(CnR.players) do
    if other.role == "cop" and CnR.near(player, other, police.chaseDistance) then return true end
  end
  return false
end

function CnR.inChase(player)
  if player.role == "civ" then return player.stars > 0 end
  if player.role == "cop" then
    for _, other in pairs(CnR.players) do
      if other.stars > 0 and CnR.near(player, other, police.chaseDistance) then return true end
    end
  end
  return false
end

-- napad ---------------------------------------------------------------

local function endRob(player)
  local placeId = player.rob.placeId
  player.rob = nil
  CnR.send(player, "cnr:rob", placeId, 0)
  CnR.sendRole("cop", "cnr:alarm", placeId, false)
end

local function finishRob(player)
  local kind = robbery.kinds[Config.places[player.rob.placeId].kind]
  local loot = math.random(kind.min, kind.max)
  endRob(player)
  player.loot = player.loot + loot
  player.lastCrimeAt = System.GetTime()
  CnR.addXp(player, kind.xp)
  CnR.sendState(player)
  CnR.say(player, "police_rob_done", loot)
end

CnR.on("cnr:rob:start", { CnR.int(1, #Config.places) }, { role = "civ", alive = true }, function(player, placeId)
  local place, now = Config.places[placeId], System.GetTime()
  local kind = robbery.kinds[place.kind]
  if not kind then return CnR.say(player, "police_rob_nothing") end
  if kind.eventOnly and not CnR.bankOpen then return CnR.say(player, "police_rob_closed") end
  if not CnR.near(player, place, robbery.radius) then return CnR.say(player, "too_far") end
  if player.rob or player.job then return CnR.say(player, "police_busy") end
  if now < (placeFree[placeId] or 0) then return CnR.say(player, "police_rob_empty") end
  if not CnR.ready(player, "rob", robbery.playerCooldown) then return CnR.say(player, "wait") end

  placeFree[placeId] = now + robbery.placeCooldown
  player.rob = { placeId = placeId, endsAt = now + kind.time }
  CnR.addStars(player, kind.stars, true)
  CnR.send(player, "cnr:rob", placeId, kind.time)
  CnR.say(player, "police_rob_start")
  CnR.sendRole("cop", "cnr:alarm", placeId, true)
  for _, other in pairs(CnR.players) do
    if other.role == "cop" then CnR.say(other, "police_alarm", player.name) end
  end
end)

-- areszt --------------------------------------------------------------

-- powód odmowy (klucz tekstu) albo nil
local function refusal(cop, target)
  if target == cop or target.stars == 0 then return "police_not_wanted" end
  if cop.dead or target.dead or CnR.jailed(target) then return "police_cant_arrest" end
  if not cop.onFoot then return "police_on_foot" end
  if not CnR.near(cop, target, police.arrestDistance) then return "too_far" end
  -- onFoot to tylko słowo celu, więc wolne lub stojące auto nie chroni
  if not target.onFoot and target.speed > police.footSpeed then return "police_too_fast" end
end

local function endArrest(cop, key)
  local target = arrests[cop].target
  arrests[cop] = nil
  CnR.send(cop, "cnr:arrest", target.id, 0)
  CnR.send(target, "cnr:arrest", cop.id, 0)
  if key then
    CnR.say(cop, key)
    CnR.say(target, key)
  end
end

local function finishArrest(cop, target)
  endArrest(cop)
  local bounty = target.bounty
  if bounty > 0 and CnR.pairReady("arrest", cop, target) then
    CnR.addMoney(cop, bounty * police.bounty)
    CnR.addXp(cop, bounty * police.bountyXp)
    CnR.say(cop, "police_reward", target.name, bounty * police.bounty)
  else
    CnR.say(cop, "police_no_reward", target.name)
  end

  CnR.reset(target)
  CnR.clearStars(target, false)
  target.jailedUntil = System.GetTime() + police.jailTime
  local jail = Config.jail
  CnR.allowTeleport(target, jail.x, jail.y, jail.z)
  CnR.send(target, "cnr:jailed", jail.x, jail.y, jail.z, jail.heading, police.jailTime)
  CnR.say(target, "police_jailed", police.jailTime // 1000)
end

CnR.on("cnr:arrest:start", { CnR.int(0) }, { role = "cop", alive = true }, function(cop, targetId)
  local target = CnR.players[targetId]
  if not target or not target.account then return CnR.say(cop, "no_target") end
  local key = refusal(cop, target)
  if key then return CnR.say(cop, key) end
  if arrests[cop] then return CnR.say(cop, "police_busy") end
  for _, arrest in pairs(arrests) do
    if arrest.target == target then return CnR.say(cop, "police_busy") end
  end

  arrests[cop] = { target = target, endsAt = System.GetTime() + police.arrestTime }
  CnR.send(cop, "cnr:arrest", target.id, police.arrestTime)
  CnR.send(target, "cnr:arrest", cop.id, police.arrestTime)
  CnR.say(target, "police_arrest_you", cop.name)
end)

-- wspólne -------------------------------------------------------------

CnR.onReset(function(player)
  if player.rob then
    endRob(player)
    CnR.say(player, "police_rob_broken")
  end
  for cop, arrest in pairs(arrests) do
    if cop == player or arrest.target == player then endArrest(cop, "police_arrest_broken") end
  end
end)

CnR.onLeave(function(player)
  if player.stars > 0 then tellCops(player, 0, nowhere) end
end)

-- zgłasza klient, więc nigdy nagroda ani bounty
local crimes = {}
for kind in pairs(Config.crimes) do crimes[#crimes + 1] = kind end

-- cooldown 0: strzał i pobicie przychodzą naraz, a spam hamuje CnR.ready
CnR.on("cnr:crime:report", { CnR.oneOf(crimes) }, { role = "civ", alive = true, cooldown = 0 }, function(player, kind)
  local crime = Config.crimes[kind]
  if CnR.ready(player, "crime:" .. kind, crime.cooldown) then CnR.addStars(player, crime.stars, false) end
end)

-- wbudowane zdarzenie: bez `true`
Events.Subscribe("playerDamage", function(targetID)
  local attacker, target = CnR.players[Events.GetSource()], CnR.players[targetID]
  if not (attacker and attacker.account and target and target.account) then return end
  if CnR.jailed(target) or (attacker.role == "cop" and target.stars == 0) then return Events.Cancel() end
  if attacker.role == "civ" and attacker ~= target and target.stars == 0
    and CnR.ready(attacker, "damage", wanted.damageCooldown) then
    CnR.addStars(attacker, 1, true)
  end
end)

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    if player.jailedUntil and now >= player.jailedUntil then
      player.jailedUntil = nil
      CnR.say(player, "police_free")
    end

    if player.rob then
      if player.dead or not CnR.near(player, Config.places[player.rob.placeId], robbery.radius) then
        endRob(player)
        CnR.say(player, "police_rob_broken")
      elseif now >= player.rob.endsAt then
        finishRob(player)
      end
    end

    if player.stars > 0 then
      if now - player.lastCrimeAt >= wanted.decayTime and not player.rob and not player.dead
        and player.pos and now - player.pos.at <= Config.pos.maxAge and not copNear(player) then
        player.lastCrimeAt = now
        if player.stars > 1 then
          player.stars = player.stars - 1
          player.bounty = math.min(player.bounty, player.stars)
          CnR.sendState(player)
        else
          local loot = player.loot
          CnR.clearStars(player, true)
          if loot > 0 then CnR.say(player, "police_got_away", loot) end
        end
      end
    end
  end

  for cop, arrest in pairs(arrests) do
    local key = refusal(cop, arrest.target)
    if key then
      endArrest(cop, "police_arrest_broken")
    elseif now >= arrest.endsAt then
      finishArrest(cop, arrest.target)
    end
  end
end)

CnR.every(wanted.broadcast, function()
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    if player.stars > 0 and player.pos then
      if now - player.pos.at >= wanted.silentKick then
        Player.Kick(player.id, CnR.t(player.lang, "police_silent_kick"))
      else
        tellCops(player, player.stars, player.pos)
      end
    end
  end
end)
