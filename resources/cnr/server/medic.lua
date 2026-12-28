-- Śmierć, wezwania, podnoszenie, szpital.
local RESEND = 3000          -- co ile medycy dostają otwarte wezwania (ruch znacznika, nowi medycy)
local ANNOUNCE = 3000        -- nie częściej ogłaszamy tego samego rannego na czacie
local ORDER_VALID = 10000    -- tyle po rozkazie przyjmujemy "wstałem"

-- medyk, który zaraz może pomóc
local function medicNear(player)
  for _, p in pairs(CnR.players) do
    if p.role == "med" and p ~= player and not p.dead and not CnR.jailed(p)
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
    if player.zoneDeath then player.protectUntil = System.GetTime() + Config.redzone.protect end
    player.zoneDeath, player.zoneKilled = nil, nil
    if player.botDown then player.botDown, player.hitBy = nil, nil end
    return call(player, false)
  end

  player.deadAt = System.GetTime()
  player.zoneDeath = CnR.redzoneDeath and CnR.redzoneDeath(player) -- przed killed, póki gwiazdki są prawdziwe
  CnR.killed(player)
  CnR.reset(player)
end

local function wait(player, medic)
  player.waiting = true
  local left = math.max(1, player.deadAt + Config.medic.respawnAfter - System.GetTime())
  CnR.send(player, "cnr:med:wait", left, medic.name)
  CnR.say(player, "med_called", medic.name, math.ceil(left / 1000))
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
  -- areszt sam stawia rannego na nogi; zgłoszenie wysłane tuż przed tym położyłoby go na serwerze z powrotem
  if CnR.jailed(player) then return end
  CnR.setDead(player, true)
end)

CnR.on("cnr:med:up", {}, {}, function(player)
  if not player.orderedAt or System.GetTime() - player.orderedAt > ORDER_VALID then return end
  local reviver = player.reviver
  CnR.setDead(player, false)

  if not reviver or not reviver.earns then return end
  local medic = reviver.medic
  if CnR.players[medic.id] ~= medic or not CnR.pairReady("revive", medic, player) then return end
  local bonus = CnR.bonus(medic, "revive")
  local money, xp = math.floor(Config.medic.reward * bonus), math.floor(Config.medic.xp * bonus)
  CnR.addMoney(medic, money)
  CnR.addXp(medic, xp)
  CnR.say(medic, "med_reward", money, xp)
  CnR.did(medic, "revive")
end)

CnR.on("cnr:med:revive", { CnR.int(0) }, { role = "med", alive = true }, function(player, id)
  local target = CnR.players[id]
  if not target or target == player then return CnR.say(player, "no_target") end
  if not target.dead then return CnR.say(player, "med_not_down") end
  if not CnR.near(player, target, Config.medic.reviveDistance) then return CnR.say(player, "too_far") end

  CnR.revive(target)
  -- wypłata dopiero po potwierdzeniu od rannego (cnr:med:up)
  target.reviver = { medic = player, earns = System.GetTime() - target.deadAt >= Config.medic.minDown }
end)

local function toHospital(player)
  -- jeden rachunek na śmierć: gdy wstanie się nie uda, ponowne /respawn jest darmowe
  if not player.billed and not player.zoneDeath then
    player.billed = true
    local fee = math.min(Config.medic.hospitalFee, player.money)
    if fee > 0 then CnR.addMoney(player, -fee) end
    player.loot = math.min(player.loot, player.keptLoot or 0) -- zapłata za fale zostaje
    CnR.sendState(player)
    CnR.say(player, "med_hospital", fee)
  end

  -- /respawn nie może być ucieczką z więzienia
  local h = CnR.jailed(player) and Config.jail
    or player.zoneDeath and CnR.redzoneSpot(player.zoneDeath) or Config.hospital
  CnR.allowTeleport(player, h.x, h.y, h.z)
  order(player, "cnr:med:hospital", h.x, h.y, h.z, h.heading or 0.0)
end

CnR.on("cnr:med:respawn", {}, {}, function(player)
  if not player.dead then return CnR.say(player, "med_you_not_down") end
  if CnR.arrested(player) then return CnR.say(player, "not_now") end
  local left = player.deadAt + Config.medic.respawnAfter - System.GetTime()
  if left > 0 then return CnR.say(player, "med_respawn_wait", math.ceil(left / 1000)) end
  toHospital(player)
end)

-- Od razu do szpitala, chyba że medyk jest obok albo właśnie trwa areszt.
CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    local delay = player.zoneDeath and Config.redzone.respawn or Config.medic.respawnDelay
    if player.dead and now - player.deadAt >= delay
      and now - (player.orderedAt or -ORDER_VALID) >= ORDER_VALID and not CnR.arrested(player) then
      local medic = not player.zoneDeath and medicNear(player) -- w redzone nie czeka na medyka
      if not medic then toHospital(player) elseif not player.waiting then wait(player, medic) end
    end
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
