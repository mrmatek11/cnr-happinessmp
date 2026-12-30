-- Obława: cywil zgłasza się przez /manhunt i ucieka, reszta poluje. Atak na niego nie daje gwiazdek
-- (CnR.runner czyta playerDamage w police.lua).
local cfg = Config.manhunt
local offer -- {player, endsAt}
local hunt  -- {endsAt, sentAt, startedAt, baseAt, diedAt}; uciekający to CnR.runner

-- ekipa nie może być połową aktywnych albo więcej, bo nie miałby kto polować
local function free(player, online)
  local mates = #CnR.mates(player)
  return CnR.free(player) and player.role == "civ" and player.stars == 0 and online.total - 1 - mates > mates
end

local function announce(msLeft)
  local pos = CnR.runner.pos or { x = 0.0, y = 0.0, z = 0.0 }
  CnR.sendEvent("manhunt", pos.x, pos.y, pos.z, msLeft, 0)
end

local function start(now)
  local online, list = CnR.online(), {}
  for _, player in pairs(CnR.players) do
    if free(player, online) and CnR.near(player, player, 0) and now - player.movedAt < cfg.still
        and now >= (player.cooldowns.manhunt or 0) then
      list[#list + 1] = player
    end
  end
  if #list == 0 then return false end
  offer = { player = CnR.pick(list), endsAt = now + cfg.accept }
  CnR.say(offer.player, "manhunt_offer", cfg.accept // 1000, cfg.duration // Config.minute, cfg.prize)
  return true
end

local function decline()
  offer = nil
  CnR.skipActivity()
end

local function stop(key)
  local runner = CnR.runner
  announce(0)
  hunt, CnR.runner = nil, nil
  if not runner.leaving then CnR.send(runner, "cnr:manhunt:runner", false) end
  runner.hitBy = nil -- po obławie stare trafienie nie może dać gwiazdek za morderstwo
  if key then CnR.sayAll(key, runner.name) end
end

local function reward(player, money, xp)
  local bonus = CnR.bonus(player, "manhunt") * CnR.crowd()
  return math.floor(money * bonus), math.floor(xp * bonus)
end

local function survived()
  local runner = CnR.runner
  stop("manhunt_escaped")
  local cash, xp = reward(runner, cfg.prize, cfg.prizeXp)
  runner.loot = runner.loot + cash
  CnR.sendState(runner)
  CnR.addXp(runner, xp)
  CnR.say(runner, "manhunt_prize", cash)
end

-- Zabójstwo uciekającego to nie morderstwo: trafienie liczymy tak jak CnR.killed.
local killed = CnR.killed
function CnR.killed(target)
  if target ~= CnR.runner then return killed(target) end
  local hit, now = target.hitBy, System.GetTime()
  if target.botLevel then target.botDown = true end -- zabił patrol: strzał w leżącego nic nie da
  if target.botDown or not hit or hit.patrol or now - hit.at > Config.wanted.killWindow
    or CnR.players[hit.by.id] ~= hit.by then return end
  local killer = hit.by
  -- gwiazdki zdobyte po drodze rozliczają się po staremu, o ile to nie byłoby morderstwo
  if target.stars > 0 and (killer.role ~= "civ" or target.stars >= Config.hunt.stars) then killed(target) end
  stop("manhunt_caught")
  if CnR.sameParty(killer, target) or not CnR.pairReady("manhunt", killer, target) then return end
  local money, xp = reward(killer, cfg.reward, cfg.xp)
  CnR.pay(killer, money)
  CnR.addXp(killer, xp)
  CnR.say(killer, "manhunt_reward", target.name, money)
end

CnR.onReset(function(player)
  if offer and offer.player == player then return decline() end
  if player ~= CnR.runner then return end
  -- śmierć: playerDamage może przyjść chwilę po zgłoszeniu, więc jeszcze nie kończymy
  if player.dead and not player.leaving then
    hunt.diedAt = hunt.diedAt or System.GetTime()
  else
    stop("manhunt_forfeit")
  end
end)

CnR.every(Config.tick, function()
  local now = System.GetTime()
  if offer and now >= offer.endsAt then return decline() end
  if not hunt then return end
  local runner = CnR.runner
  if hunt.diedAt then
    if now - hunt.diedAt >= cfg.lateHit then stop("manhunt_over") end
    return
  end
  if not CnR.inBase(runner) then hunt.baseAt = nil else hunt.baseAt = hunt.baseAt or now end
  local mates = #CnR.mates(runner)
  if now - math.max(runner.movedAt, hunt.startedAt) >= cfg.still or hunt.baseAt and now - hunt.baseAt >= cfg.still
      or CnR.online().total - 1 - mates <= mates then
    stop("manhunt_forfeit")
  elseif now >= hunt.endsAt then
    survived()
  elseif now - hunt.sentAt >= cfg.update then
    hunt.sentAt = now
    announce(hunt.endsAt - now)
  end
end)

CnR.addActivity("manhunt", function(online) return online.total >= cfg.players and online.civ >= 1 end, start, function()
  local activity = offer or hunt
  return activity ~= nil, activity and math.max(0, activity.endsAt - System.GetTime())
end, function() -- bez nagrody za przetrwanie i bez przeskoku do następnego zdarzenia
  if offer then offer = nil else stop("manhunt_over") end
end)

CnR.on("cnr:manhunt", {}, {}, function(player)
  local now = System.GetTime()
  if offer and offer.player == player then
    if now >= offer.endsAt or not free(player, CnR.online()) then
      decline()
      return CnR.say(player, "manhunt_late")
    end
    offer = nil
    player.cooldowns.manhunt = now + cfg.cooldown
    CnR.runner = player
    CnR.send(player, "cnr:manhunt:runner", true)
    hunt = { startedAt = now, sentAt = now, endsAt = now + cfg.duration }
    announce(cfg.duration)
    CnR.sayAll("manhunt_start", player.name)
  elseif hunt then
    CnR.say(player, "manhunt_info", CnR.runner.name, CnR.minutesLeft(hunt.endsAt))
  else
    CnR.say(player, "manhunt_none")
  end
end)
