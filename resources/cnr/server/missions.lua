-- Strzelaniny dla jednego lub dwóch. Przeciwników prowadzi klient otwierającego, więc serwer nie wierzy w sam meldunek
-- "wybici": pilnuje najkrótszego czasu, terenu i drogi przebytej pieszo.
local cfg = Config.missions
local running = {} -- numer misji -> { id, members, startedAt, moved = gracz -> metry, last = gracz -> pozycja, cleared,
                   --   told = policjant -> true, warned, caught }

CnR.on("cnr:mission", {}, {}, function(p) CnR.startRoute(p, "mission", cfg.spots) end)

local function free(p)
  return p.role == "civ" and p.onFoot and p.stars == 0 and CnR.free(p) and not p.waves and not p.jump
end

local function finish(run, key, wait)
  local now, spot = System.GetTime(), cfg.spots[run.id]
  running[run.id] = nil
  CnR.sendRole("cop", "cnr:mission:alarm", run.id, false)
  for _, p in ipairs(run.members) do
    p.mission = nil
    p.cooldowns.mission = now + (wait or cfg.retry)
    -- z wnętrza wracamy na ulicę, bo drzwi mogą być zamknięte
    local out = spot.inside ~= nil and not p.dead and CnR.near(p, spot, spot.radius)
    if out then CnR.allowTeleport(p, spot.x, spot.y, spot.z) end
    CnR.send(p, "cnr:mission:end", run.id, out)
    if key then CnR.say(p, key) end
  end
end

CnR.on("cnr:mission:start", { CnR.int(1, #cfg.spots) }, { role = "civ", alive = true }, function(p, id)
  local spot, now = cfg.spots[id], System.GetTime()
  if not p.onFoot or not CnR.near(p, spot, cfg.talk + 2) then return end
  if not free(p) then return CnR.say(p, "mission_no") end
  if running[id] then return CnR.say(p, "mission_taken") end
  local wait = (p.cooldowns.mission or 0) - now
  if wait > 0 then return CnR.say(p, "mission_wait", math.ceil(wait / Config.minute)) end
  local run = { id = id, members = { p }, startedAt = now, moved = {}, last = {}, told = {} }
  for _, mate in ipairs(CnR.mates(p)) do
    if #run.members < cfg.size and free(mate) and CnR.near(mate, spot, cfg.gather) and now >= (mate.cooldowns.mission or 0) then
      run.members[#run.members + 1] = mate
    end
  end
  running[id] = run
  for i, member in ipairs(run.members) do
    local mate = run.members[3 - i]
    member.mission = run
    local at = spot.inside and spot.inside[i]
    if at then CnR.allowTeleport(member, at.x, at.y, at.z + 1) end
    run.moved[member], run.last[member] = 0, member.pos
    CnR.send(member, "cnr:mission:go", id, i, mate and mate.id or 0, cfg.time)
    if mate then CnR.say(member, "mission_duo", #spot.enemies, mate.name)
    else CnR.say(member, "mission_solo", #spot.enemies) end
  end
end)

local function leads(p) return p.mission and p.mission.members[1] == p end

CnR.on("cnr:mission:clear", {}, { role = "civ", alive = true }, function(p)
  if leads(p) then p.mission.cleared = true end
end)

-- numery sieciowe przeciwników dla partnera: tylko do kropek na mapie
CnR.on("cnr:mission:peds", { CnR.str(cfg.ids) }, { role = "civ", alive = true }, function(p, ids)
  local mate = leads(p) and p.mission.members[2]
  if mate and ids:match("^[%d,]+$") then CnR.send(mate, "cnr:mission:peds", ids) end
end)

-- police.lua: strzały i pobicia na terenie misji to walka z jej przeciwnikami
function CnR.missionSafe(p, kind)
  if not p.mission or kind ~= "shooting" and kind ~= "assault" then return false end
  local spot = cfg.spots[p.mission.id]
  return CnR.near(p, spot, spot.radius)
end

local function win(run)
  local members, count = run.members, #cfg.spots[run.id].enemies
  finish(run, nil, cfg.cooldown)
  for _, p in ipairs(members) do
    if run.moved[p] < cfg.move then
      CnR.say(p, "mission_idle")
    else
      local pay = math.floor(cfg.pay * count * CnR.bonus(p, "mission"))
      p.loot = p.loot + pay
      CnR.sendState(p)
      CnR.addXp(p, cfg.xp * count)
      CnR.say(p, "mission_done", pay, cfg.xp * count)
    end
  end
end

-- Zgłoszenie dostaje też policjant, który zaczął służbę w trakcie. Gwiazdki daje dopiero jego przyjazd.
local function police(run)
  for _, cop in pairs(CnR.players) do
    if cop.role ~= "cop" then
      run.told[cop] = nil
    elseif CnR.able(cop) and CnR.position(cop) then
      if not run.told[cop] then
        run.told[cop] = true
        CnR.send(cop, "cnr:mission:alarm", run.id, true)
        CnR.say(cop, "mission_alarm", math.floor(CnR.distance(cop.pos, cfg.spots[run.id])))
        if not run.warned then
          run.warned = true
          for _, p in ipairs(run.members) do CnR.say(p, "mission_alarm_you") end
        end
      end
      for _, p in ipairs(run.members) do
        if not run.caught and CnR.near(cop, p, cfg.police) then
          run.caught = true
          for _, member in ipairs(run.members) do
            CnR.addCrime(member, Config.crimes.shootout, true)
            CnR.say(member, "mission_police")
          end
        end
      end
    end
  end
end

local function update(run, now)
  local spot, elapsed = cfg.spots[run.id], now - run.startedAt
  if elapsed >= cfg.time then return finish(run, "mission_late") end
  for _, p in ipairs(run.members) do
    if not CnR.near(p, spot, spot.radius) then return finish(run, "mission_left") end
    if p.pos ~= run.last[p] then
      if p.onFoot then run.moved[p] = run.moved[p] + CnR.distance(run.last[p], p.pos) end
      run.last[p] = p.pos
    end
  end
  police(run)
  if run.cleared and elapsed >= #spot.enemies * cfg.perEnemy then win(run) end
end

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for id = 1, #cfg.spots do
    if running[id] then update(running[id], now) end
  end
end)

CnR.onReset(function(p)
  if p.mission then finish(p.mission, "mission_failed") end
end)
