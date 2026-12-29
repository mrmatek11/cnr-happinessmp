-- NIESPRAWDZONE w grze: klient rozpoznaje kierowcę i stan ciężarówki.
local cfg = Config.trucker
local base = cfg.spots[1]
local civ = { role = "civ", alive = true }
local slot = 0

local function spawn(p)
  slot = slot % #cfg.lane + 1
  CnR.send(p, "cnr:trucker:spawn", slot, p.job.cargo.model)
end

local function route(p, j, kind, from, to)
  j.kind, j.x, j.y, j.z = kind, to.x, to.y, to.z
  j.startedAt, j.since, j.last = System.GetTime(), nil, nil
  j.minTime = CnR.distance(from, to) / cfg.speed * 1000
  CnR.send(p, "cnr:job", kind, to.x, to.y, to.z, j.limit)
end

function CnR.resumeTruck(p, j, pausedAt)
  if j.kind == "courier" then
    j.cargo, j.count, j.health, j.kind = cfg.cargo[1], 1, cfg.full, "truck"
    j.target, j.metres = j.target or { x = j.x, y = j.y, z = j.z }, math.floor(CnR.distance(base, j))
  end
  p.job, p.firstTruck = j, nil
  spawn(p)
  -- Po wypłacie powrót przez ostatni punkt, bez premii za samą teleportację.
  if j.limit then
    local left = j.limit - (pausedAt - j.startedAt)
    j.limit = math.max(left, math.ceil(CnR.distance(base, j.target) / j.cargo.speed) * 1000 + cfg.unload)
  end
  local minimum = j.minTime or 0
  route(p, j, (j.kind == "truck" or j.kind == "trucklost") and "truck" or "truckcheck", base, j.target)
  j.minTime = math.max(minimum, j.minTime)
  CnR.say(p, "job_resumed")
end

-- Auto rozbite albo kierowca zginął: ładunek czeka w bazie na nowe auto, a jego stan spada o połowę.
-- true = kurs trwa dalej.
function CnR.truckLost(p)
  local j = p.job
  if not j or not j.cargo then return false end
  if j.kind == "trucklost" then return true end
  if j.kind ~= "truck" then return false end
  j.health, j.kind, j.lostAt = j.health / 2, "trucklost", System.GetTime()
  j.x, j.y, j.z = base.x, base.y, base.z
  CnR.send(p, "cnr:job", "", 0, 0, 0) -- klient sprząta stare auto
  CnR.send(p, "cnr:job", j.kind, j.x, j.y, j.z)
  CnR.say(p, "truck_lost")
  return true
end

CnR.on("cnr:trucker:lost", {}, civ, function(p)
  if p.job and p.job.cargo and not CnR.truckLost(p) then
    CnR.endJob(p)
    CnR.say(p, "truck_lost_end")
  end
end)

function CnR.truckStopped(p, point)
  return p.onFoot == false and p.speed <= cfg.stop and CnR.near(p, point, cfg.radius)
end

-- Jedna pula na punkt załadunku. Wygasłe wpisy wymieniamy przed odczytem i przyjęciem.
local boards, serial = {}, 0
local function board(from)
  local now, rows = System.GetTime(), boards[from] or {}
  boards[from] = rows
  local choices = {}
  for _, index in ipairs(cfg.stops) do
    local place = Config.places[index]
    if not place.disabled and not place.inside and CnR.distance(from, place) >= cfg.distance then
      choices[#choices + 1] = index
    end
  end
  local available = { table.unpack(choices) }
  for i = 1, cfg.orders do
    local row = rows[i]
    if not row or row.expires <= now or row.target.disabled or row.target.inside or CnR.distance(from, row.target) ~= row.distance then
      local index = #available > 0 and table.remove(available, math.random(#available)) or CnR.pick(choices)
      rows[i] = nil
      if index then
        local target = Config.places[index]
        serial = serial + 1
        rows[i] = { id = serial, index = index, target = target, distance = CnR.distance(from, target),
          cargo = cfg.cargo[(i - 1) % #cfg.cargo + 1], expires = now + cfg.ttl + i * cfg.stagger }
      end
    end
  end
  return rows
end

local function quote(p, row, count)
  local km, cargo = row.distance / 1000, row.cargo
  local bonus = CnR.bonus(p, "truck")
  local pay = (cfg.base + cfg.perKm * km) * (100 + cargo.premium + (count - 1) * cfg.chain) / 100
  return math.floor(pay * bonus), math.floor((Config.job.xpBase + Config.job.xpPerKm * km) * bonus),
    cargo.speed and math.ceil(row.distance / cargo.speed) * 1000 + cfg.unload
end

local function origin(p)
  local j = p.job
  if not j then return base, p.onFoot and CnR.free(p) and CnR.near(p, base, cfg.talk) end
  if j.kind == "truckback" and j.count < cfg.limit then
    return j.target, CnR.truckStopped(p, j.target) and j.driver and System.GetTime() - j.driver <= Config.pos.maxAge
  end
end

-- W serii auto zostaje to samo, więc pasują tylko ładunki na nie.
local function fits(j, row) return row.cargo.model == j.cargo.model end

local function panel(p, open)
  local j, now = p.job, System.GetTime()
  local from, ready = origin(p)
  local data = { open = open, orders = {}, stats = CnR.truckStats(p), ready = ready and p.stars == 0 or false, back = cfg.back }
  if j and j.cargo then
    data.run = { kind = j.kind, cargo = j.cargo.key, van = j.cargo.van, count = j.count, extra = (j.count - 1) * cfg.chain,
      health = math.floor(j.health * 100 / cfg.full), metres = CnR.position(p) and math.ceil(CnR.distance(p.pos, j)),
      left = j.limit and math.ceil((j.startedAt + j.limit - now) / 1000), pay = j.pay }
  end
  if from then
    for _, row in ipairs(board(from)) do
      if not j or fits(j, row) then
      local pay, _, limit = quote(p, row, j and j.count + 1 or 1)
      data.orders[#data.orders + 1] = { id = row.id, from = j and j.index or 0, to = row.index,
        cargo = row.cargo.key, level = row.cargo.level, metres = math.ceil(row.distance), pay = pay,
        left = math.ceil((row.expires - now) / 1000), limit = limit and limit / 1000, van = row.cargo.van }
      end
    end
  end
  CnR.sendUi(p, "trucker", data)
end

function CnR.openTrucker(p)
  if p.role ~= "civ" then return CnR.say(p, "job_wrong_role") end
  if not p.job and not CnR.near(p, base, cfg.talk) then CnR.startRoute(p, "trucker", cfg.spots) end
  panel(p, true)
end

CnR.on("cnr:trucker", {}, civ, CnR.openTrucker)
CnR.on("cnr:trucker:poll", {}, civ, function(p) panel(p, false) end)
CnR.on("cnr:trucker:start", { CnR.int(1, #cfg.spots) }, civ, function(p)
  if not CnR.near(p, base, cfg.talk) then return end
  local j = p.job
  if not j or j.kind ~= "trucklost" and j.kind ~= "truck" then return panel(p, true) end
  if p.stars > 0 then return CnR.say(p, "job_wanted") end
  if p.onFoot and CnR.truckLost(p) then CnR.resumeTruck(p, j, j.lostAt) end
end)

local function take(p, rows, i)
  local old, row = p.job, rows[i]
  local cargo, target = row.cargo, row.target
  if old and not fits(old, row) then return CnR.say(p, "truck_other") end
  if p.level < cargo.level then return CnR.say(p, "ui_need_level", cargo.level) end
  if not old and not CnR.ready(p, "job", Config.job.cooldown) then return CnR.say(p, "wait") end
  local count = old and old.count + 1 or 1
  local pay, xp, limit = quote(p, row, count)
  rows[i] = nil
  local j = { target = target, index = row.index, cargo = cargo, count = count, health = old and old.health or cfg.full,
    pay = pay, xp = xp, limit = limit, metres = math.floor(row.distance) }
  p.job, p.firstTruck = j, nil
  if not old then spawn(p) end
  route(p, j, "truck", old and old.target or base, target)
  if limit then CnR.say(p, "truck_time", limit / 1000) end
  CnR.say(p, "truck_load", CnR.t(p.lang, "cargo_" .. cargo.key), count, (count - 1) * cfg.chain, j.pay)
end

function CnR.firstTruck(p)
  if p.onFoot and CnR.near(p, base, cfg.startRadius) then
    local rows, best = board(base)
    for i, row in ipairs(rows) do
      if row.cargo == cfg.cargo[1] and (not best or row.distance < rows[best].distance) then best = i end
    end
    if best then take(p, rows, best) end
  end
end

CnR.on("cnr:trucker:load", { CnR.int(1) }, civ, function(p, id)
  local from, ready = origin(p)
  if p.stars > 0 then return CnR.say(p, "job_wanted") end
  if not ready then return CnR.say(p, "not_now") end
  local rows = board(from)
  for i, row in ipairs(rows) do
    if row.id == id then return take(p, rows, i) end
  end
  CnR.say(p, "truck_gone")
end)

local function offer(p, j)
  j.limit = nil
  route(p, j, "truckback", j.target, base)
  local more = j.count < cfg.limit
  panel(p, true)
  CnR.say(p, more and "truck_more_chat" or "truck_end_chat", cfg.back)
end

CnR.on("cnr:trucker:state", { CnR.oneOf({ true, false }), CnR.num() }, civ, function(p, driver, health)
  local j, now = p.job, System.GetTime()
  if not j or not j.cargo or j.kind == "trucklost" then return end
  if now - j.startedAt >= (j.limit or Config.job.timeout) then return CnR.endJob(p) end
  j.health = math.max(0, math.min(j.health, health))
  j.driver = driver and now or nil
  if not driver or not CnR.truckStopped(p, j) or now < j.startedAt + j.minTime then
    j.since = nil
    return
  end
  if j.kind == "truckback" then
    CnR.endJob(p)
    CnR.pay(p, cfg.back)
    return CnR.say(p, "truck_returned", cfg.back)
  end
  if j.kind == "truckcheck" then return offer(p, j) end
  if not j.last or now - j.last > Config.pos.maxAge then j.since = nil end
  j.last = now
  if not j.since then
    j.since, j.firstPos = now, p.pos.at
    return CnR.say(p, "truck_wait", cfg.unload / 1000)
  end
  if now - j.since < cfg.unload or p.pos.at - j.firstPos < cfg.unload then return end
  local pay = math.floor(j.pay * math.max(0, 1 - (1 - j.health / cfg.full) * j.cargo.loss))
  CnR.recordTruck(p, j.metres, pay)
  offer(p, j)
  CnR.pay(p, pay)
  CnR.addXp(p, j.xp)
  CnR.did(p, "car")
  CnR.did(p, "truck")
  CnR.say(p, "job_done", pay, j.xp)
end)
