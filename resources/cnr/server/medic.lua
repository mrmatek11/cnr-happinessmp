-- Śmierć, wezwania, podnoszenie, szpital.
local RESEND = 3000          -- co ile medycy dostają otwarte wezwania (ruch znacznika, nowi medycy)
local ANNOUNCE = 3000        -- nie częściej ogłaszamy tego samego rannego na czacie
local ORDER_VALID = 10000    -- tyle po rozkazie przyjmujemy "wstałem"
local drops = {}             -- konto -> { x, y, z, cash, ends, shownTo }: gotówka leżąca w miejscu śmierci, do restartu serwera
local function hideDrop(player) CnR.send(player, "cnr:drop", 0, 0, 0, false, 0, 0) end

-- medyk, który zaraz może pomóc
local function medicNear(player)
  for _, p in pairs(CnR.players) do
    if p.role == "med" and p ~= player and CnR.able(p)
      and CnR.near(player, p, Config.medic.nearDistance) then return p end
  end
end

local function medics(except)
  local list = {}
  for _, p in pairs(CnR.players) do
    if p.role == "med" and p ~= except then list[#list + 1] = p end
  end
  return list
end

local function call(target, active)
  local pos = target.pos
  if active and not pos then return end
  pos = pos or { x = 0, y = 0, z = 0 }
  for _, medic in ipairs(medics(target)) do
    CnR.send(medic, "cnr:med:call", target.id, target.name, pos.x, pos.y, pos.z, active)
  end
end

function CnR.setDead(player, dead)
  if player.dead == dead then return end
  player.dead, player.orderedAt, player.reviver, player.billed, player.waiting = dead, nil, nil, false, false
  player.keptLoot = nil
  if not dead then
    player.deathCop, player.arrestPaid = nil, nil
    if player.zoneDeath then player.protectUntil = System.GetTime() + Config.redzone.protect end
    player.zoneDeath, player.zoneKilled = nil, nil
    if player.botDown then player.botDown, player.hitBy = nil, nil end
    return call(player, false)
  end

  player.deadAt, player.scored = System.GetTime(), nil
  CnR.recordFight(player, 0, 1)
  local pos = player.pos
  player.fellAt = pos and { x = pos.x, y = pos.y, z = pos.z }
  player.zoneDeath = CnR.redzoneDeath and CnR.redzoneDeath(player) -- przed killed, póki gwiazdki są prawdziwe
  player.deathCop = CnR.deathCop and CnR.deathCop(player)
  CnR.killed(player)
  CnR.reset(player)
  -- po reset: fale już odłożyły keptLoot; zabity za gwiazdki ma tu 0 (komunikat w CnR.killed)
  local atRisk = player.loot - (player.keptLoot or 0)
  if player.role == "civ" and not player.zoneDeath and atRisk > 0 then CnR.say(player, "med_drop_risk", atRisk) end
end

local function wait(player, medic)
  player.waiting = true
  local left = math.max(1, player.deadAt + Config.medic.respawnAfter - System.GetTime())
  CnR.send(player, "cnr:med:wait", left, medic.name)
  call(player, true)
  if CnR.ready(player, "med_announce", ANNOUNCE) then
    for _, p in ipairs(medics(player)) do CnR.say(p, "med_call", player.name, player.id, player.id) end
  end
end

-- Jedyne miejsce, w którym serwer każe wstać: tylko po tym przyjmie cnr:med:up.
local function order(player, event, ...)
  player.orderedAt, player.reviver = System.GetTime(), nil
  CnR.send(player, event, ...)
end

function CnR.revive(player)
  order(player, "cnr:med:revived")
end

CnR.on("cnr:med:down", {}, {}, function(player)
  CnR.setDead(player, true)
end)

CnR.on("cnr:med:up", {}, {}, function(player)
  if not player.orderedAt or System.GetTime() - player.orderedAt > ORDER_VALID then return end
  local reviver = player.reviver
  if player.deathCop and not CnR.arrested(player) then CnR.settleDeath(player) end
  CnR.setDead(player, false)

  if not reviver or not reviver.earns then return end
  local medic = reviver.medic
  if CnR.players[medic.id] ~= medic or medic.role ~= "med" or not CnR.able(medic)
    or not CnR.pairReady("revive", medic, player) then return end
  local bonus = CnR.bonus(medic, "revive")
  local money, xp = math.floor(Config.medic.reward * bonus), math.floor(Config.medic.xp * bonus)
  CnR.pay(medic, money)
  CnR.addXp(medic, xp)
  CnR.say(medic, "med_reward", money, xp)
  CnR.did(medic, "revive")
end)

CnR.on("cnr:med:revive", { CnR.int(0) }, { role = "med", alive = true }, function(player, id)
  local target = CnR.players[id]
  if not target or target == player then return CnR.say(player, "no_target") end
  if not target.dead then return CnR.say(player, "med_not_down") end
  if not CnR.near(player, target, Config.medic.reviveDistance) then return CnR.say(player, "too_far") end

  -- Do potwierdzenia albo wygaśnięcia rozkazu nie zmieniamy medyka ani miejsca odrodzenia.
  if target.orderedAt and System.GetTime() - target.orderedAt < ORDER_VALID then return end
  CnR.revive(target)
  -- wypłata dopiero po potwierdzeniu od rannego (cnr:med:up)
  target.reviver = { medic = player, earns = System.GetTime() - target.deadAt >= Config.medic.minDown }
end)

-- policjant wstaje na komisariacie najbliższym miejsca śmierci
local function station(player)
  local from, best, bestAt = player.fellAt or player.pos, nil, math.huge
  if player.role ~= "cop" or not from then return end
  for _, place in ipairs(Config.places) do
    local d = place.kind == "police" and not place.disabled and CnR.distance(from, place)
    if d and d < bestAt then best, bestAt = place, d end
  end
  -- krok obok, bo w samym punkcie stoi postać z komisariatu. NIESPRAWDZONE w grze.
  return best and { x = best.x + 1.5, y = best.y, z = best.z, heading = best.heading }
end

local function toHospital(player)
  if player.deathCop then CnR.settleDeath(player) end
  if player.stars > 0 then CnR.clearStars(player, true) end
  -- jeden rachunek na śmierć: gdy wstanie się nie uda, ponowne /respawn jest darmowe
  if not player.billed and not player.zoneDeath then
    player.billed = true
    local kept = math.min(player.loot, player.keptLoot or 0)
    local lost, wealth = player.loot - kept, player.money + kept
    local fee = math.min(Config.medic.hospitalCap, wealth, math.floor(wealth * Config.medic.hospitalRate))
    local bank = math.min(player.money, fee)
    if bank > 0 and not CnR.addMoney(player, -bank) then fee, bank = 0, 0 end
    player.loot = kept - (fee - bank)
    CnR.sendState(player)
    CnR.say(player, "med_hospital", fee)
    if lost > 0 and player.fellAt and player.account then -- nowa kupka zastępuje starą
      local at, old = player.fellAt, drops[player.account]
      if old then CnR.say(player, "med_drop_replaced", old.cash) end
      drops[player.account] = { x = at.x, y = at.y, z = at.z, cash = lost, ends = System.GetTime() + Config.medic.dropTime }
      CnR.say(player, "med_drop", lost, Config.medic.dropTime // Config.minute)
    end
  end

  local h = player.zoneDeath and CnR.redzoneSpot(player.zoneDeath) or station(player) or Config.hospital
  CnR.allowTeleport(player, h.x, h.y, h.z)
  order(player, "cnr:med:hospital", h.x, h.y, h.z, h.heading or 0.0)
end

CnR.on("cnr:med:respawn", {}, {}, function(player)
  if CnR.arrested(player) then return CnR.say(player, "not_now") end
  if not player.dead then -- zdrowy, np. utknął: gra go kładzie, dalej zwykła droga do szpitala z rachunkiem i stratą gotówki
    if player.stars > 0 then return CnR.say(player, "med_respawn_wanted") end -- nie ucieczka przed policją
    if not CnR.able(player) then return CnR.say(player, "not_now") end
    return CnR.send(player, "cnr:med:fall")
  end
  local left = player.deadAt + Config.medic.respawnAfter - System.GetTime()
  if left > 0 then return CnR.say(player, "med_respawn_wait", math.ceil(left / 1000)) end
  if player.reviver and System.GetTime() - player.orderedAt < ORDER_VALID then return end
  toHospital(player)
end)

-- Od razu do szpitala, chyba że medyk jest obok albo właśnie trwa areszt.
CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    local delay = player.zoneDeath and Config.redzone.respawn or Config.medic.respawnDelay
    if player.dead and now - player.deadAt >= delay
      and now - (player.orderedAt or -ORDER_VALID) >= ORDER_VALID and not CnR.arrested(player) then
      if player.deathCop then CnR.settleDeath(player) end
      local medic = not player.zoneDeath and medicNear(player)
      if not medic then toHospital(player) elseif not player.waiting then wait(player, medic) end
    end
  end
end)

-- Kupka czeka także na gracza, którego rozłączyło: znacznik dostaje po zalogowaniu.
CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    local drop = player.account and drops[player.account]
    if drop and now >= drop.ends then
      drops[player.account] = nil
      hideDrop(player)
      CnR.say(player, "med_drop_gone", drop.cash)
    elseif drop then
      if drop.shownTo ~= player then -- w każdej roli: licznik i trasa, także po powrocie do gry
        drop.shownTo = player
        CnR.send(player, "cnr:drop", drop.x, drop.y, drop.z, true, drop.cash, drop.ends - now)
      end
      if not drop.warned and drop.ends - now <= Config.medic.dropWarn then
        drop.warned = true
        CnR.say(player, "med_drop_soon", math.ceil((drop.ends - now) / 1000), drop.cash)
      end
      local near = CnR.able(player) and CnR.near(player, drop, Config.medic.dropRadius)
      if near and player.role == "civ" then
        drops[player.account] = nil
        player.loot = player.loot + drop.cash
        CnR.sendState(player)
        hideDrop(player)
        CnR.say(player, "med_drop_taken", drop.cash)
      else
        if near and not drop.told then CnR.say(player, "med_drop_role") end -- raz na podejście
        drop.told = near
      end
    end
  end
  -- Właściciel mógł nie wrócić przed końcem czasu.
  for account, drop in pairs(drops) do
    if now >= drop.ends then drops[account] = nil end
  end
end)

CnR.onLeave(function(player)
  if player.dead then call(player, false) end
end)

CnR.every(RESEND, function()
  for _, player in pairs(CnR.players) do
    if player.waiting then call(player, true) end
  end
end)
