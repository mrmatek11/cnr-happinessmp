local cfg, bank = Config.heist, Config.robbery.kinds.bank
local bankId, vault, docks
for id, place in ipairs(Config.places) do
  if place.kind == "bank" then bankId, vault = id, place end
  if place.kind == "docks" then docks = place end
end

local crew, nextAt = {}, 0

local function stopAlarm()
  CnR.vaultId = nil
  CnR.sendRole("cop", "cnr:alarm", bankId, false)
end

local function finish(player)
  crew[player], player.job = nil, nil
  if CnR.vaultId and not next(crew) then stopAlarm() end
  CnR.send(player, "cnr:job", "", 0, 0, 0)
end

function CnR.quitHeist(player)
  local share = player.job.share or 0
  finish(player)
  player.loot = math.max(0, player.loot - share)
  CnR.sendState(player)
  CnR.say(player, "heist_failed")
end

local function refusal(player, now)
  if not player.account or player.role ~= "civ" or player.dead or CnR.jailed(player)
      or player.job or player.rob then return "police_busy" end
  if not CnR.near(player, vault, Config.robbery.radius) then return "too_far" end
  if now < (player.cooldowns.heist or 0) or now < (player.cooldowns.rob or 0) then return "wait" end
end

CnR.on("cnr:heist", {}, { role = "civ", alive = true }, function(player)
  local now = System.GetTime()
  local key = refusal(player, now)
  if key then return CnR.say(player, key) end
  if next(crew) or now < nextAt then return CnR.say(player, "wait") end
  if not CnR.robPlaceFree(bankId, 1) then return CnR.say(player, "police_rob_empty") end

  local members = { player }
  for _, mate in ipairs(CnR.mates(player)) do
    if not refusal(mate, now) then members[#members + 1] = mate end
  end
  if #members < cfg.members then return CnR.say(player, "heist_party") end

  nextAt, CnR.vaultId = now + cfg.cooldown, bankId
  for _, p in ipairs(members) do
    crew[p] = true
    p.cooldowns.heist = now + cfg.playerCooldown
    p.cooldowns.rob = now + Config.robbery.playerCooldown
    p.job = { heist = true, kind = "vault", startedAt = now }
    CnR.addCrime(p, bank, true)
    CnR.send(p, "cnr:job", "vault", vault.x, vault.y, vault.z, bank.time)
  end
  CnR.robAlarm(player, bankId)
end)

local function openVault(now, count)
  stopAlarm()
  local share = math.random(bank.min, bank.max) // count
  for p in pairs(crew) do
    p.job = { heist = true, kind = "delivery", startedAt = now, share = share,
      minTime = CnR.distance(p.pos, docks) / Config.job.maxSpeed * 1000 }
    p.loot = p.loot + share
    p.lastCrimeAt = now
    CnR.sendState(p)
    CnR.send(p, "cnr:job", "delivery", docks.x, docks.y, docks.z, cfg.delivery)
  end
end

CnR.every(Config.tick, function()
  if not next(crew) then return end
  local now, count, startedAt = System.GetTime(), 0, nil
  for p in pairs(crew) do
    local job = p.job
    local elapsed = now - job.startedAt
    if p.dead or CnR.jailed(p) or p.role ~= "civ" then
      CnR.quitHeist(p)
    elseif job.kind == "vault" then
      if CnR.near(p, vault, Config.robbery.radius) then
        count, startedAt = count + 1, job.startedAt
      else
        CnR.quitHeist(p)
      end
    elseif elapsed >= cfg.delivery then
      finish(p)
      CnR.say(p, "heist_late")
    elseif elapsed >= job.minTime and CnR.near(p, docks, Config.job.radius) then
      finish(p)
      p.loot = p.loot + cfg.bonus
      CnR.sendState(p)
      CnR.addXp(p, bank.xp, true)
      CnR.did(p, "rob")
      CnR.say(p, "heist_done", cfg.bonus, bank.xp)
    end
  end
  -- Najpierw sprawdzamy wszystkich, także w ostatnim takcie przed podziałem.
  if count > 0 and now - startedAt >= bank.time then openVault(now, count) end
end)
