-- Przemyt na czas: odbiór towaru, potem dostawa daleko przed terminem. Zadanie w player.job jak skok:
-- etapy i czas sprawdza serwer, klient nic nie zgłasza. Areszt, śmierć i /quit czyści onReset z work.lua.
local cfg = Config.smuggle

-- losowy punkt nie bliżej niż min, w miarę możliwości nie dalej niż max
local function pick(from, min, max)
  local fitting, far = {}, {}
  for _, place in ipairs(Config.places) do
    local d = CnR.distance(from, place)
    if place.kind == "point" and not place.disabled and d >= min then
      far[#far + 1] = place
      if d <= max then fitting[#fitting + 1] = place end
    end
  end
  local list = #fitting > 0 and fitting or far
  if #list > 0 then return list[math.random(#list)] end
end

local function leg(player, kind, target, now, time)
  player.job = { smuggle = true, kind = kind, target = target, x = target.x, y = target.y, z = target.z,
    startedAt = now, deadline = time }
  CnR.send(player, "cnr:job", kind, target.x, target.y, target.z, time)
end

local function stop(player)
  player.job = nil
  CnR.send(player, "cnr:job", "", 0, 0, 0)
end

CnR.on("cnr:smuggle", {}, { role = "civ", alive = true }, function(player)
  if player.stars > 0 then return CnR.say(player, "job_wanted") end
  if player.job then return CnR.say(player, "job_busy") end
  if player.rob then return CnR.say(player, "job_rob") end
  if not CnR.near(player, player, 0) then return CnR.say(player, "work_no_pos") end
  local target = pick(player.pos, Config.job.minDistance, Config.job.maxDistance)
  if not target then return CnR.say(player, "not_now") end
  if not CnR.ready(player, "smuggle", cfg.cooldown) then return CnR.say(player, "wait") end
  leg(player, "pickup", target, System.GetTime(), cfg.pickup)
end)

local function load(player, now)
  local drop = pick(player.pos, cfg.minDistance, math.huge)
  if not drop then
    stop(player)
    return CnR.say(player, "not_now")
  end
  local d = CnR.distance(player.pos, drop)
  leg(player, "smuggle", drop, now, math.floor(cfg.time + d / cfg.speed * 1000))
  player.job.minTime, player.job.km = d / Config.job.maxSpeed * 1000, d / 1000
  CnR.addCrime(player, Config.crimes.smuggling, true)
end

local function deliver(player, job, elapsed)
  stop(player) -- najpierw kasujemy, potem płacimy: wypłata tylko raz
  -- kto był u celu przed najkrótszym możliwym czasem, nie dostaje premii za szybkość
  local spare = job.rushed and 0 or math.min(1, (job.deadline - elapsed) / (job.deadline - job.minTime))
  local bonus = CnR.bonus(player, "smuggle")
  local pay = math.floor((cfg.base + cfg.perKm * job.km + cfg.fast * spare) * bonus)
  local xp = math.floor((cfg.xpBase + cfg.xpPerKm * job.km) * bonus)
  player.loot = player.loot + pay
  CnR.sendState(player)
  CnR.addXp(player, xp)
  CnR.say(player, "smuggle_done", pay, xp)
end

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    local job = player.job
    if job and job.smuggle then
      local elapsed = now - job.startedAt
      if elapsed >= job.deadline then
        stop(player)
        CnR.say(player, "smuggle_late")
      elseif not player.dead and not CnR.jailed(player) and CnR.near(player, job, Config.job.radius) then
        if job.kind == "pickup" then
          load(player, now)
        elseif elapsed >= job.minTime then
          deliver(player, job, elapsed)
        else
          job.rushed = true
        end
      end
    end
  end
end)
