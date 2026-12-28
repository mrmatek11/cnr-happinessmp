local wanted, robbery, police, hunt = Config.wanted, Config.robbery, Config.police, Config.hunt
local placeFree = {} -- placeId -> od kiedy znów można rabować
local arrests = {}   -- policjant -> { target, endsAt }

-- gwiazdki --------------------------------------------------------------

-- Liczbę gwiazdek (kolor nicku) znają wszyscy, pozycję tylko policja, a od hunt.stars każdy.
local function showWanted(player)
  for _, other in pairs(CnR.players) do
    local visible = player.pos ~= nil and player.stars > 0 and other ~= player
      and (other.role == "cop" or player.stars >= hunt.stars)
    local x, y, z = 0, 0, 0
    if visible then x, y, z = player.pos.x, player.pos.y, player.pos.z end
    CnR.send(other, "cnr:wanted", player.id, player.name, player.stars, visible, x, y, z)
  end
end

local function endTicket(player)
  if not player.ticket then return end
  player.ticket = nil
  CnR.send(player, "cnr:ticket", 0)
end

function CnR.addCrime(player, crime, verified)
  if player.role ~= "civ" then return end
  local before = player.stars
  if before < crime.stars[2] then player.stars = math.max(crime.stars[1], before + 1) end
  if verified then player.bounty = player.bounty + player.stars - before end
  if player.stars >= 2 then player.hot = true end
  player.lastCrimeAt, player.crimeAt = System.GetTime(), player.pos
  if player.stars >= police.arrestStars then endTicket(player) end
  CnR.sendState(player)
  showWanted(player)
  if before < hunt.stars and player.stars >= hunt.stars then CnR.sayAll("police_hunted", player.name) end
end

function CnR.clearStars(player, keepLoot)
  player.stars, player.bounty, player.hot = 0, 0, nil
  if not keepLoot then player.loot = 0 end
  endTicket(player)
  CnR.sendState(player)
  showWanted(player)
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

local function decay(player, now)
  if now - player.lastCrimeAt < wanted.decayTime or player.rob or player.dead then return end
  if not CnR.near(player, player, 0) or copNear(player) then return end -- "blisko siebie" = świeża pozycja
  if player.crimeAt and CnR.near(player, player.crimeAt, wanted.decayDistance) then return end
  player.lastCrimeAt = now
  if player.stars == 1 then
    if player.hot then CnR.did(player, "escape") end -- ucieczka z jedną gwiazdką się nie liczy
    CnR.clearStars(player, true)
    return CnR.say(player, "police_got_away", player.loot)
  end
  player.stars = player.stars - 1
  player.bounty = math.min(player.bounty, player.stars)
  CnR.sendState(player)
end

-- napad -----------------------------------------------------------------

local nextRobId = 0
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
  for _, other in pairs(CnR.players) do
    if other.role == "cop" then CnR.say(other, "police_alarm", player.name) end
  end
end

local function startRob(player, placeId, force)
  local place, now = Config.places[placeId], System.GetTime()
  local kind = robbery.kinds[place.kind]
  if place.disabled or not kind then return CnR.say(player, "police_rob_nothing") end
  if kind.eventOnly and not CnR.bankOpen then return CnR.say(player, "police_rob_closed") end
  if not CnR.near(player, place, robbery.radius) then return CnR.say(player, "too_far") end
  if player.rob or player.job then return CnR.say(player, "police_busy") end
  local _, clerk = robbersAt(placeId)
  if not CnR.robPlaceFree(placeId, robbery.robbers) then
    return CnR.say(player, "police_rob_empty")
  end
  if not CnR.ready(player, "rob", robbery.playerCooldown) then return CnR.say(player, "wait") end

  if not clerk then
    nextRobId = nextRobId + 1
    local spec = Config.clerk.kinds[place.kind]
    local armed = spec and (force or math.random() < spec.chance)
    clerk = { id = nextRobId, drawAt = armed and now + Config.clerk.delay, dead = false }
  end
  local bonus = CnR.bonus(player, "rob")
  local crowd = kind.eventOnly and CnR.crowd and CnR.crowd() or 1 -- bank ze zdarzenia
  player.rob = { clerk = clerk, placeId = placeId, kind = kind, startedAt = now, paidAt = now, shownAt = now, bonus = bonus,
    total = math.random(kind.min, kind.max) * bonus * crowd, cash = 0, given = 0 }
  CnR.addCrime(player, kind, true)
  local delay = clerk.drawAt and math.max(0, clerk.drawAt - now) or -1
  CnR.send(player, "cnr:rob", placeId, kind.time, clerk.id, delay, clerk.dead)
  CnR.say(player, "police_rob_start")
  CnR.robAlarm(player, placeId)
  for _, other in pairs(CnR.players) do
    if other ~= player and other.rob and other.rob.placeId == placeId then CnR.say(other, "police_partner", player.name) end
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

-- mandat, areszt, więzienie ---------------------------------------------

CnR.on("cnr:ticket:give", { CnR.int(0) }, { role = "cop", alive = true }, function(cop, targetId)
  local target = CnR.players[targetId]
  if not target or target.stars == 0 then return CnR.say(cop, "police_not_wanted") end
  if target.stars >= police.arrestStars then return CnR.say(cop, "police_use_arrest") end
  if target.dead or target.ticket then return CnR.say(cop, "police_busy") end
  if not CnR.near(cop, target, police.arrestDistance) then return CnR.say(cop, "too_far") end
  target.ticket = { cop = cop, endsAt = System.GetTime() + police.ticketTime }
  CnR.send(target, "cnr:ticket", police.ticketTime)
  CnR.say(target, "police_ticket_you", cop.name, police.fine, police.ticketTime // 1000)
  CnR.say(cop, "police_ticket_sent", target.name)
end)

CnR.on("cnr:ticket:pay", {}, { alive = true }, function(player)
  if not player.ticket then return CnR.say(player, "police_no_ticket") end
  local cop, fine = player.ticket.cop, math.min(police.fine, player.money)
  CnR.addMoney(player, -fine)
  local cash = math.min(police.fine - fine, player.loot) -- czego brakuje w banku, idzie z ręki
  player.loot, fine = player.loot - cash, fine + cash
  CnR.clearStars(player, true)
  CnR.say(player, "police_ticket_paid", fine)
  if CnR.players[cop.id] ~= cop then return end
  CnR.say(cop, "police_ticket_done", player.name)
  -- tylko XP: grzywna dla policjanta byłaby przelewem między kontami
  if not CnR.sameParty(cop, player) and CnR.pairReady("ticket", cop, player) then CnR.addXp(cop, police.ticketXp) end
end)

-- powód odmowy (klucz tekstu) albo nil
local function refusal(cop, target)
  if CnR.players[target.id] ~= target or not target.account then return "no_target" end
  if target == cop or target.stars == 0 then return "police_not_wanted" end
  if target.stars < police.arrestStars then return "police_ticket_only" end
  -- rannego wolno aresztować: "jestem ranny" zgłasza jego klient, więc nie może to chronić
  if cop.dead or CnR.jailed(target) then return "police_cant_arrest" end
  if not cop.onFoot then return "police_on_foot" end
  if not CnR.near(cop, target, police.arrestDistance) then return "too_far" end
  -- onFoot to tylko słowo celu, więc wolne lub stojące auto nie chroni
  if not target.onFoot and target.speed > police.footSpeed then return "police_too_fast" end
end

function CnR.arrested(player)
  for _, arrest in pairs(arrests) do
    if arrest.target == player then return true end
  end
  return false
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

function CnR.jail(player, ms)
  local jail = Config.jail
  player.cooldowns.jail, player.inJail = System.GetTime() + ms, true
  CnR.allowTeleport(player, jail.x, jail.y, jail.z)
  CnR.send(player, "cnr:jailed", jail.x, jail.y, jail.z, jail.heading, ms)
  CnR.say(player, "police_jailed", math.ceil(ms / 1000))
end

local function finishArrest(cop, target)
  endArrest(cop)
  local bounty = target.bounty
  if bounty > 0 and not CnR.sameParty(cop, target) and CnR.pairReady("bounty", cop, target) then
    local bonus = CnR.bonus(cop, "arrest")
    local money = math.floor(bounty * police.bounty * bonus)
    CnR.addMoney(cop, money)
    CnR.addXp(cop, math.floor(bounty * police.bountyXp * bonus))
    CnR.say(cop, "police_reward", target.name, money)
    CnR.did(cop, "arrest")
  else
    CnR.say(cop, "police_no_reward", target.name)
  end
  CnR.reset(target)
  CnR.clearStars(target, false)
  CnR.setDead(target, false) -- więzienie samo stawia na nogi
  CnR.jail(target, police.jailTime)
end

-- Kilku policjantów może aresztować naraz, wygrywa pierwszy. Blokada "już aresztowany" pozwalałaby
-- wspólnikowi w mundurze chronić złodzieja.
CnR.on("cnr:arrest:start", { CnR.int(0) }, { role = "cop", alive = true }, function(cop, targetId)
  local target = CnR.players[targetId]
  if not target then return CnR.say(cop, "no_target") end
  local key = refusal(cop, target)
  if key then return CnR.say(cop, key) end
  if arrests[cop] then return CnR.say(cop, "police_busy") end

  arrests[cop] = { target = target, endsAt = System.GetTime() + police.arrestTime }
  CnR.send(cop, "cnr:arrest", target.id, police.arrestTime)
  CnR.send(target, "cnr:arrest", cop.id, police.arrestTime)
  CnR.say(target, "police_arrest_you", cop.name)
end)

-- walka między graczami --------------------------------------------------

local reported = {}
for kind, crime in pairs(Config.crimes) do
  if crime.report then reported[#reported + 1] = kind end
end

-- zgłasza klient, więc nigdy nagroda ani bounty
-- cooldown 0: strzał i pobicie przychodzą naraz, a spam hamuje CnR.ready
CnR.on("cnr:crime:report", { CnR.oneOf(reported) }, { role = "civ", alive = true, cooldown = 0 }, function(player, kind)
  local crime = Config.crimes[kind]
  if CnR.wavesSafe and CnR.wavesSafe(player, kind) then return end
  -- w redzone strzały i bicie nie są przestępstwem; kradzież auta nadal jest
  if kind ~= "theft" and CnR.inRedzone and CnR.inRedzone(player) then return end
  if CnR.ready(player, "crime:" .. kind, crime.cooldown) then CnR.addCrime(player, crime, false) end
end)

-- wbudowane zdarzenie: bez `true`
Events.Subscribe("playerDamage", function(targetID)
  local attacker, target = CnR.players[Events.GetSource()], CnR.players[targetID]
  if not attacker or not target then return Events.Cancel() end -- klient, który pominął cnr:join
  if attacker == target then return end
  local hunted, civ = target.stars >= hunt.stars or target == CnR.runner, attacker.role == "civ"
  local allowed = civ or hunted or attacker.role == "cop" and target.stars >= police.lethalStars
  if not (attacker.account and target.account) or CnR.sameParty(attacker, target) or CnR.jailed(attacker) or CnR.jailed(target) or not allowed then
    return Events.Cancel()
  end

  if CnR.redzoneShield and CnR.redzoneShield(attacker, target) then return Events.Cancel() end

  local now, hit = System.GetTime(), attacker.hitBy
  local crime = civ and not hunted
  -- oboje cywile w redzone w chwili trafienia: bez gwiazdek, także przy oddawaniu
  if CnR.inRedzone and CnR.inRedzone(attacker) and CnR.inRedzone(target) then
    target.hitBy = { by = attacker, at = now, zone = true }
    if target.dead then CnR.killed(target) end
    return
  end
  -- oddanie napastnikowi to obrona, ale nie wobec policjanta; walka w redzone nie daje jej na zewnątrz
  if crime and hit and not hit.zone and hit.by == target and now - hit.at <= wanted.hitMemory and target.role ~= "cop" then return end
  target.hitBy = { by = attacker, at = now }
  -- już "ranny" poszukiwany: inaczej zgłoszenie śmierci przed strzałem odbierałoby nagrodę
  if target.dead and not crime then CnR.killed(target) end
  if crime and CnR.ready(attacker, "damage", wanted.damageCooldown) then
    CnR.addCrime(attacker, target.role == "cop" and Config.crimes.attackCop or Config.crimes.attack, true)
  end
end)

-- Wołane przy śmierci gracza (medic.lua). Zabójcą jest ten, czyje trafienie serwer widział ostatnio.
function CnR.killed(target)
  local hit, now = target.hitBy, System.GetTime()
  target.hitBy = nil
  -- Lokalny patrol mógł zadać ostatni cios. Także spóźnione playerDamage nie daje nagrody.
  if target.botLevel then target.botDown = true end
  if target.botDown or (hit and hit.patrol) then return end
  if not hit or now - hit.at > wanted.killWindow or CnR.players[hit.by.id] ~= hit.by then return end
  local killer, hunted = hit.by, target.stars >= hunt.stars
  if killer.role == "civ" and not hunted then
    if hit.zone then return CnR.redzoneKill(killer, target) end
    return CnR.addCrime(killer, Config.crimes.murder, true)
  end
  if target.stars == 0 then return end

  local money = target.bounty * (hunted and hunt.bounty or police.killBounty)
  if money > 0 and not CnR.sameParty(killer, target) and CnR.pairReady("bounty", killer, target) then
    CnR.addMoney(killer, money)
    CnR.addXp(killer, target.bounty * (hunted and hunt.xp or police.killXp))
    CnR.say(killer, "police_kill_reward", target.name, money)
  end
  CnR.clearStars(target, false)
  CnR.say(target, "police_killed", killer.name)
end

-- wspólne ----------------------------------------------------------------

-- wyjście z gry nie ratuje przed aresztem ani mandatem
local function caughtLeaving(player)
  player.leaving = nil -- finishArrest znowu woła CnR.reset
  for cop, arrest in pairs(arrests) do
    if arrest.target == player and not refusal(cop, player) then return finishArrest(cop, player) end
  end
  if player.ticket then
    endTicket(player)
    CnR.addCrime(player, Config.crimes.resist, true)
  end
end

CnR.onReset(function(player)
  if player.leaving then caughtLeaving(player) end
  if player.rob then endRob(player) end
  if not player.dead then endTicket(player) end -- "jestem ranny" nie anuluje mandatu
  for cop, arrest in pairs(arrests) do
    if cop == player or arrest.target == player and not player.dead then endArrest(cop, "police_arrest_broken") end
  end
end)

CnR.onLeave(function(player)
  if player.stars == 0 then return end
  for _, other in pairs(CnR.players) do
    CnR.send(other, "cnr:wanted", player.id, player.name, 0, false, 0, 0, 0)
  end
end)

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    if player.inJail and not CnR.jailed(player) then
      player.inJail = nil
      CnR.say(player, "police_free")
    end
    if player.ticket and now >= player.ticket.endsAt then
      endTicket(player)
      CnR.addCrime(player, Config.crimes.resist, true)
      CnR.say(player, "police_ticket_ignored")
    end
    if player.rob then
      if CnR.near(player, Config.places[player.rob.placeId], robbery.radius) then
        growRob(player, now)
        if now >= player.rob.startedAt + player.rob.kind.time then endRob(player) end
      else
        endRob(player)
      end
    end
    if player.stars > 0 then decay(player, now) end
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
    if player.stars > 0 then
      if now - (player.pos and player.pos.at or player.lastCrimeAt) >= wanted.silentKick then
        Player.Kick(player.id, CnR.t(player.lang, "police_silent_kick"))
      else
        showWanted(player)
      end
    end
  end
end)
