local wanted, police, hunt = Config.wanted, Config.police, Config.hunt
local arrests = {}   -- policjant -> { target, endsAt }

-- gwiazdki --------------------------------------------------------------

-- Widok mapy jest niezależny od policyjnego GPS i nagród.
local function onMap(p)
  return p.account and p.role and not p.leaving
    and not (p.loadingPlace and System.GetTime() <= p.loadUntil)
end

local function mapColour(p, viewer)
  local colours = Config.playerColours
  if viewer.role == "med" and p.dead then return colours.wounded end
  if viewer.role == "mech" and p.wreck and p.wreck.called then return colours.repair end
  if p.stars > 0 then return wanted.levels[p.stars].colour end
  if CnR.sameParty and CnR.sameParty(p, viewer) then return colours.party end
  return colours[p.role]
end

local function showWanted(player)
  local pos = CnR.position(player) -- stara pozycja gubi trop, zamiast udawać aktualną
  for _, other in pairs(CnR.players) do
    local visible = pos ~= nil and player.stars > 0 and other ~= player
      and (other.role == "cop" or player.stars >= hunt.stars)
    local x, y, z = 0, 0, 0
    local colour = Config.playerMap and pos and other ~= player and onMap(player) and onMap(other)
      and mapColour(player, other) or false
    if visible or colour then x, y, z = pos.x, pos.y, pos.z end
    -- tyle dostanie ten, kto patrzy: policjant za areszt, reszta za zabicie
    local prize = 0
    if visible and other.role ~= "cop" then prize = player.bounty * hunt.bounty
    elseif visible and player.stars >= police.arrestStars then prize = player.bounty * police.bounty end
    CnR.send(other, "cnr:wanted", player.id, player.name, player.stars, visible, x, y, z, prize,
      visible and player.stars >= hunt.stars and player.bounty * hunt.bounty or 0, colour)
  end
end

local function endTicket(player)
  if not player.ticket then return end
  player.ticket = nil
  CnR.send(player, "cnr:ticket", 0)
end

function CnR.addCrime(player, crime, verified)
  if player.role ~= "civ" or player.noWanted then return end -- noWanted: przełącznik z panelu testowego
  local before = player.stars
  if before < crime.stars[2] then player.stars = math.max(crime.stars[1], before + 1) end
  if verified then player.bounty = player.bounty + player.stars - before end
  if player.stars >= 2 then player.hot = true end
  player.lastCrimeAt, player.crimeAt = System.GetTime(), player.pos
  if player.stars >= police.arrestStars then endTicket(player) end
  CnR.sendState(player)
  showWanted(player)
  if before < hunt.stars and player.stars >= hunt.stars then CnR.sayAll("police_hunted", player.name, player.bounty * hunt.bounty) end
end

-- Odliczanie do spadku gwiazdki. nil = widzi go policja, jest przy miejscu przestępstwa albo zajęty.
local function hide(player, since)
  if player.hideSince == since then return end
  player.hideSince = since
  CnR.send(player, "cnr:escape", since and wanted.decayTime or 0)
end

function CnR.clearStars(player, keepLoot)
  hide(player, nil)
  player.stars, player.bounty, player.hot = 0, 0, nil
  if not keepLoot then player.loot = 0 end
  endTicket(player)
  CnR.sendState(player)
  showWanted(player)
end

local function copNear(player)
  for _, other in pairs(CnR.players) do
    if other.role == "cop" and CnR.able(other) and CnR.near(player, other, police.chaseDistance) then return true end
  end
  return false
end

CnR.copNear = copNear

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
  if player.rob or player.dead or not CnR.near(player, player, 0) or copNear(player) -- "blisko siebie" = świeża pozycja
    or player.crimeAt and CnR.near(player, player.crimeAt, wanted.decayDistance) then return hide(player, nil) end
  -- nowe przestępstwo zaczyna liczenie od początku
  if not player.hideSince or player.lastCrimeAt > player.hideSince then return hide(player, now) end
  if now - player.hideSince < wanted.decayTime then return end
  if player.stars == 1 then
    if player.hot then CnR.did(player, "escape") end -- ucieczka z jedną gwiazdką się nie liczy
    CnR.clearStars(player, true)
    CnR.say(player, "police_got_away", player.loot)
    if player.loot > 0 and CnR.free(player) then CnR.send(player, "cnr:loot:route") end -- zadanie ma własną trasę
    return
  end
  hide(player, now)
  player.stars = player.stars - 1
  player.bounty = math.min(player.bounty, player.stars)
  CnR.sendState(player)
end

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
  if not CnR.addMoney(player, -fine) then return CnR.say(player, "payment_failed") end
  local cash = math.min(police.fine - fine, player.loot) -- czego brakuje w banku, idzie z ręki
  player.loot, fine = player.loot - cash, fine + cash
  CnR.clearStars(player, true)
  CnR.say(player, "police_ticket_paid", fine)
  if CnR.players[cop.id] ~= cop or cop.role ~= "cop" then return end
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
    CnR.pay(cop, money)
    CnR.addXp(cop, math.floor(bounty * police.bountyXp * bonus))
    CnR.say(cop, "police_reward", target.name, money)
    CnR.did(cop, "arrest")
  else
    CnR.say(cop, "police_no_reward", target.name)
  end
  CnR.reset(target)
  local cash = target.loot
  CnR.clearStars(target, false)
  CnR.setDead(target, false) -- więzienie samo stawia na nogi
  if CnR.endJob then CnR.endJob(target) end -- reset rannego zostawia kurs ciężarówką, areszt go kończy
  CnR.jail(target, police.jailTime)
  if cash > 0 then CnR.say(target, "police_jailed_cash", cash) end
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
-- cooldown 0: strzał i pobicie przychodzą naraz, a wspólna przerwa w CnR.ready liczy je jako jedno przestępstwo
CnR.on("cnr:crime:report", { CnR.oneOf(reported) }, { role = "civ", alive = true, cooldown = 0 }, function(player, kind)
  local crime = Config.crimes[kind]
  if CnR.wavesSafe and CnR.wavesSafe(player, kind) then return end
  if CnR.missionSafe and CnR.missionSafe(player, kind) then return end
  -- w redzone, w kole bitwy i na spornym terenie gangów strzały i bicie nie są przestępstwem; kradzież auta nadal jest
  if kind ~= "theft" and (CnR.inRedzone and CnR.inRedzone(player) or CnR.inHill and CnR.inHill(player)
    or CnR.turfFight and CnR.turfFight(player)) then return end
  if CnR.ready(player, "crime:report", crime.cooldown) then CnR.addCrime(player, crime, false) end
end)

-- wbudowane zdarzenie: bez `true`
Events.Subscribe("playerDamage", function(targetID)
  local attacker, target = CnR.players[Events.GetSource()], CnR.players[targetID]
  if not attacker or not target then return Events.Cancel() end -- klient, który pominął cnr:join
  if attacker == target then return end
  local hunted, civ = target.stars >= hunt.stars or target == CnR.runner, attacker.role == "civ"
  local allowed = civ or hunted or attacker.role == "cop" and target.stars >= police.lethalStars
  if not (attacker.account and target.account) or CnR.allies(attacker, target) or CnR.jailed(attacker) or CnR.jailed(target) or not allowed then
    return Events.Cancel()
  end

  if CnR.redzoneShield and CnR.redzoneShield(attacker, target) then return Events.Cancel() end
  attacker.lastShotAt = System.GetTime() -- przed strefą: kto z niej strzela, traci ochronę na armed ms, choć trafienie przepada
  if CnR.safeShield and CnR.safeShield(attacker, target) then return Events.Cancel() end

  if attacker.role == "cop" then hide(target, nil) end -- trafiony z daleka też nie uciekł
  local now, hit = System.GetTime(), attacker.hitBy
  local crime = civ and not hunted
  -- oboje cywile w redzone, w kole bitwy albo na terenie gangów w chwili trafienia: bez gwiazdek, także przy oddawaniu
  local zone = CnR.inRedzone and CnR.inRedzone(attacker) and CnR.inRedzone(target) and "redzone"
    or CnR.inHill and CnR.inHill(attacker) and CnR.inHill(target) and "hill"
    or CnR.turfFight and CnR.turfFight(attacker, target) and "hill" -- różne gangi na jednym terenie: te same zasady
  if zone then
    target.hitBy = { by = attacker, at = now, zone = zone }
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
  if not target.scored then -- strzały do leżącego nie dodają następnych zabójstw
    target.scored = true
    CnR.recordFight(killer, 1, 0)
  end
  if killer.role == "civ" and not hunted then
    if hit.zone == "hill" then return end -- koło bitwy: ani morderstwo, ani nagroda redzone
    if hit.zone then return CnR.redzoneKill(killer, target) end
    return CnR.addCrime(killer, Config.crimes.murder, true)
  end
  if target.stars == 0 then return end

  local money = target.bounty * (hunted and hunt.bounty or police.killBounty)
  if money > 0 and not CnR.sameParty(killer, target) and CnR.pairReady("bounty", killer, target) then
    CnR.pay(killer, money)
    CnR.addXp(killer, target.bounty * (hunted and hunt.xp or police.killXp))
    CnR.say(killer, "police_kill_reward", target.name, money)
  end
  local cash = target.loot
  CnR.clearStars(target, false)
  CnR.say(target, "police_killed", killer.name)
  if cash > 0 then CnR.say(target, "police_killed_cash", cash) end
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
  if player.leaving then
    caughtLeaving(player)
    player.leaving = true -- dalsze moduły też mają wiedzieć, że wychodzi
  end
  if not player.dead then endTicket(player) end -- "jestem ranny" nie anuluje mandatu
  for cop, arrest in pairs(arrests) do
    if cop == player or arrest.target == player and not player.dead then endArrest(cop, "police_arrest_broken") end
  end
end)

CnR.onLeave(function(player)
  if player.stars == 0 and not Config.playerMap then return end
  for _, other in pairs(CnR.players) do
    CnR.send(other, "cnr:wanted", player.id, player.name, 0, false, 0, 0, 0, 0)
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
  if Config.playerMap then
    for _, player in pairs(CnR.players) do
      if player.stars == 0 and player.account and player.role then showWanted(player) end
    end
  end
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
