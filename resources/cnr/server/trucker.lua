-- NIESPRAWDZONE w grze: klient rozpoznaje kierowcę i stan ciężarówki.
local cfg = Config.trucker
local base = cfg.spots[1]
local civ = { role = "civ", alive = true }
local issue, leases, queues = 0, {}, {}
-- Załadunek jest tam, gdzie auto się pojawia: środek stanowisk przy dyspozytorze. Bez dojazdu po towar.
local depots = {}
for id, spot in ipairs(cfg.spots) do
  local lane = cfg.sites[id].lane
  local x, y = 0, 0
  for _, bay in ipairs(lane) do x, y = x + bay[1] / #lane, y + bay[2] / #lane end
  depots[spot] = { id = id, x = x, y = y, z = spot.z }
end

-- dyspozytornia, przy której stoi gracz, albo nil
local function desk(p)
  for _, spot in ipairs(cfg.spots) do
    if not spot.disabled and CnR.near(p, spot, cfg.talk) then return spot end
  end
end

CnR.truckDesk = desk

-- Stanowisko trzyma jeden kurs: do odbioru przez cfg.wait (pierwszy kurs: cfg.firstWait), po wydaniu auta jeszcze cfg.lease.
-- Wpis sam wygasa, gdy kurs się skończył albo gracz wyszedł, więc wyjścia z kursu nie muszą nic zwalniać.
local function taken(bay, now)
  local l = leases[bay]
  if not l or now >= l.till then return false end
  local p = l.p -- nil: auto się tu nie zmieściło, stanowisko chwilę odpoczywa
  return not p or CnR.players[p.id] == p and p.job == l.j and l.j.bay == bay
end

-- wolne stanowiska dla czoła kolejki, reszta dostaje nowy numer (tylko gdy się zmienił)
local function pump(id, now)
  local q = queues[id]
  for i = #q, 1, -1 do
    local e = q[i]
    if CnR.players[e.p.id] ~= e.p or e.p.job ~= e.j or e.j.queued ~= e then table.remove(q, i) end
  end
  for slot, bay in ipairs(cfg.sites[id].lane) do
    if q[1] and not taken(bay, now) then
      local e = table.remove(q, 1)
      local j = e.j
      j.queued, j.bay, j.warned = nil, bay, nil
      j.waitUntil = j.waitUntil or now + (j.first and cfg.firstWait or cfg.wait)
      leases[bay] = { p = e.p, j = j, till = j.waitUntil }
      CnR.send(e.p, "cnr:trucker:bay", id, slot)
      CnR.say(e.p, "truck_bay", math.ceil((j.waitUntil - now) / 1000))
    end
  end
  for n, e in ipairs(q) do
    if e.n ~= n then e.n = n CnR.say(e.p, "truck_queue", n) end
  end
end

local function join(p, j, front)
  local id = depots[j.base].id
  local q = queues[id] or {}
  queues[id], j.queued = q, { p = p, j = j }
  table.insert(q, front and 1 or #q + 1, j.queued)
  pump(id, System.GetTime())
end

-- Auto dopiero, gdy kierowca podejdzie pieszo pod swoje stanowisko, ale nie stoi na nim.
local function arrive(p, j, now)
  local id, bay = depots[j.base].id, j.bay
  local site = cfg.sites[id]
  if not bay or j.issue or not p.onFoot
    or not CnR.near(p, { x = bay[1], y = bay[2], z = site.z + 1 }, cfg.arrive) then return end
  if math.abs(p.pos.x - bay[1]) < cfg.halfLength and math.abs(p.pos.y - bay[2]) < cfg.halfWidth then
    if not j.warned then CnR.say(p, "truck_step") j.warned = true end
    return
  end
  local slot = 1
  while site.lane[slot] ~= bay do slot = slot + 1 end
  issue = issue + 1
  j.issue, j.waitUntil = issue, math.max(j.waitUntil, now + cfg.lease)
  leases[bay].till = now + cfg.lease
  if j.own then
    local car = CnR.ownedCar(p, j.own)
    if not car or car.health == 0 then return CnR.endJob(p) end
    j.vehicle = car
    return CnR.send(p, "cnr:trucker:spawn", slot, j.cargo.model, id, issue,
      car.colour, j.own, car.health, car.colour2, car.gloss, car.livery, car.extras)
  end
  CnR.send(p, "cnr:trucker:spawn", slot, j.cargo.model, id, issue, j.colour)
end

CnR.every(Config.tick, function()
  for id in pairs(queues) do pump(id, System.GetTime()) end
end)

local function spawn(p)
  local j = p.job
  p.garageTruck = nil
  j.bay, j.queued, j.waitUntil, j.issue, j.driver, j.absent = nil, nil, nil, nil, nil, nil
  join(p, j)
end

CnR.on("cnr:trucker:blocked", { CnR.int(1) }, civ, function(p, id)
  local j = p.job
  if not j or j.issue ~= id or not j.waitUntil then return end
  leases[j.bay] = { till = System.GetTime() + cfg.lease }
  j.issue, j.bay = nil, nil
  join(p, j, true) -- inne wolne stanowisko albo czoło kolejki; czas na odbiór płynie dalej
end)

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
  j.base = desk(p) or base -- po powrocie do gry gracz stoi w głównej bazie
  if j.own then
    local car = CnR.ownedCar(p, j.own)
    if not car then return CnR.endJob(p) end
    if car.health == 0 then
      local now = System.GetTime()
      j.startedAt, j.lostAt = j.startedAt + now - pausedAt, now -- czas rozłączenia nie liczy się do kursu
      CnR.send(p, "cnr:job", "trucklost", j.base.x, j.base.y, j.base.z)
      return CnR.say(p, "truck_wreck", j.own, Config.cars[j.own].recovery)
    end
  end
  spawn(p)
  -- Po wypłacie powrót przez ostatni punkt, bez premii za samą teleportację.
  local function fastest() return math.ceil(CnR.distance(j.base, j.target) / j.cargo.speed) * 1000 + cfg.unload end
  if j.load then -- towar czeka przy dyspozytorze, u którego auto wraca
    j.load = depots[j.base]
    if j.due then j.due = math.max(j.due, fastest()) end
  end
  if j.limit then
    local left = j.limit - (pausedAt - j.startedAt)
    j.limit = math.max(left, fastest())
  end
  local minimum = j.minTime or 0
  route(p, j, j.load and "truckload" or (j.kind == "truck" or j.kind == "trucklost") and "truck" or "truckcheck",
    j.base, j.load or j.target)
  j.minTime = math.max(minimum, j.minTime)
  CnR.say(p, "job_resumed")
end

-- Auto rozbite albo kierowca zginął: ładunek czeka w bazie na nowe auto, a jego stan spada o połowę.
-- true = kurs trwa dalej.
function CnR.truckLost(p, unissued)
  local j = p.job
  if not j or not j.cargo then return false end
  if j.kind == "trucklost" then return true end
  if j.kind ~= "truck" and j.kind ~= "truckload" then return false end
  -- puste auto nie psuje ładunku, a niewydane (kolejka, rezerwacja) nie ma czego popsuć
  if j.issue and not unissued and not j.load then j.health = j.health / 2 end
  j.bay, j.queued, j.issue, j.waitUntil, j.driver, j.absent = nil, nil, nil, nil, nil, nil
  j.kind, j.lostAt = "trucklost", System.GetTime()
  j.x, j.y, j.z = j.base.x, j.base.y, j.base.z
  CnR.send(p, "cnr:job", "", 0, 0, 0) -- klient sprząta stare auto
  CnR.send(p, "cnr:job", j.kind, j.x, j.y, j.z)
  CnR.say(p, unissued and "truck_failed" or "truck_lost")
  return true
end

local function lost(p, unissued, destroyed)
  local j = p.job
  if destroyed and j.own then
    CnR.damageTruck(p, j.vehicle, 0)
    CnR.say(p, "truck_wreck", j.own, Config.cars[j.own].recovery)
  end
  if not CnR.truckLost(p, unissued) then
    CnR.endJob(p)
    CnR.say(p, "truck_lost_end")
  end
end

-- wrecked = false: auto znikło z gry. To nie wrak, więc bez opłaty i bez strat w ładunku.
CnR.on("cnr:trucker:lost", { CnR.oneOf({ true, false }), CnR.int(1) }, civ, function(p, wrecked, id)
  if p.job and p.job.issue == id then lost(p, not wrecked, wrecked) end
end)

function CnR.tickTruck(p, j, now)
  if j.waitUntil and now >= j.waitUntil
    or j.queued and CnR.position(p) and not CnR.near(p, j.base, cfg.startRadius) then
    lost(p, true)
  elseif j.waitUntil then
    arrive(p, j, now)
  elseif j.absent and now >= j.absent then
    lost(p)
  end
end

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
  for i = 1, cfg.orders + #Config.company.cargo do
    local row = rows[i]
    if not row or row.expires <= now or row.target.disabled or row.target.inside or CnR.distance(from, row.target) ~= row.distance then
      local index = #available > 0 and table.remove(available, math.random(#available)) or CnR.pick(choices)
      rows[i] = nil
      if index then
        local target = Config.places[index]
        serial = serial + 1
        rows[i] = { id = serial, index = index, target = target, distance = CnR.distance(from, target),
          cargo = Config.company.cargo[i - cfg.orders] or cfg.cargo[(i - 1) % #cfg.cargo + 1], expires = now + cfg.ttl + i * cfg.stagger }
      end
    end
  end
  return rows
end

local function eligible(c, row)
  return not row.cargo.tier or c and c.level >= row.cargo.tier
end

-- premia za serię w procentach; kursów w serii może być dowolnie dużo
local function streak(count) return math.min(count - 1, cfg.streak) * cfg.chain end

local function quote(p, row, count, c, first)
  local km, cargo = row.distance / 1000, row.cargo
  local bonus = CnR.bonus(p, "truck")
  local pay = (cfg.base + cfg.perKm * km) * (100 + cargo.premium + streak(count)) / 100
  local function rate(amount)
    if c then amount = amount * (100 + Config.company.levels[c.level].bonus) / 100 end
    return math.floor(amount * bonus)
  end
  return rate(first and pay or pay * (100 - cfg.rental) / 100), rate(pay), math.floor((Config.job.xpBase + Config.job.xpPerKm * km) * bonus),
    cargo.speed and math.ceil(row.distance / cargo.speed) * 1000 + cfg.unload
end

local function origin(p)
  local j = p.job
  if not j then
    local at = desk(p)
    return at or base, p.onFoot and CnR.free(p) and at ~= nil
  end
  if j.kind == "truckback" then
    return j.target, CnR.truckStopped(p, j.target) and j.driver and System.GetTime() - j.driver <= Config.pos.maxAge
  end
end

-- W serii auto zostaje to samo, więc pasują tylko ładunki na nie.
local function fits(j, row) return row.cargo.model == j.cargo.model end

local function panel(p, open)
  local j, now = p.job, System.GetTime()
  local from, ready = origin(p)
  local data = { open = open, orders = {}, stats = CnR.truckStats(p), ready = ready and p.stars == 0 or false, back = cfg.back }
  local c = CnR.company(p)
  data.fleet, data.desk = {}, desk(p) ~= nil
  local owned = {}
  for _, car in ipairs(CnR.carsOf(p)) do owned[car.car_key] = car end
  for key, car in pairs(Config.cars) do
    if car.group == "trucks" then
      data.fleet[key] = { price = car.price, level = car.level, recovery = car.recovery,
        owned = owned[key] ~= nil, wreck = owned[key] and owned[key].health == 0 }
    end
  end
  data.company = CnR.companyPanel(p, c)
  if j and j.cargo then
    data.run = { own = j.own, kind = j.kind, cargo = j.cargo.key, van = j.cargo.van, count = j.count, extra = streak(j.count),
      health = math.floor(j.health * 100 / cfg.full), metres = CnR.position(p) and math.ceil(CnR.distance(p.pos, j)),
      left = j.limit and math.ceil((j.startedAt + j.limit - now) / 1000), pay = j.pay }
  end
  if from then
    local home = depots[from] and cfg.sites[depots[from].id].place or 0
    for _, row in ipairs(board(from)) do
      if eligible(c, row) and (not j or fits(j, row)) then
      local pay, ownPay, _, limit = quote(p, row, j and j.count + 1 or 1, c, data.stats.runs == 0)
      data.orders[#data.orders + 1] = { id = row.id, key = row.cargo.model:lower(), ownPay = ownPay, from = j and j.index or home, to = row.index,
        cargo = row.cargo.key, model = row.cargo.tier and row.cargo.model, level = row.cargo.level, metres = math.ceil(row.distance), pay = pay,
        left = math.ceil((row.expires - now) / 1000), limit = limit and limit / 1000, van = row.cargo.van }
      end
    end
  end
  CnR.sendUi(p, "trucker", data)
end

function CnR.openTrucker(p)
  if p.role ~= "civ" then return CnR.say(p, "job_wrong_role") end
  if not p.job and not desk(p) then CnR.startRoute(p, "trucker", cfg.spots) end
  panel(p, true)
end

CnR.on("cnr:trucker", {}, civ, CnR.openTrucker)
CnR.on("cnr:trucker:poll", {}, civ, function(p) panel(p, false) end)
CnR.on("cnr:trucker:recover", { CnR.str(16) }, civ, function(p, key)
  local car = Config.cars[key]
  if not car or car.group ~= "trucks" or not desk(p) or not p.onFoot then return end
  local owned = CnR.ownedCar(p, key)
  if not owned or owned.health ~= 0 then return end
  local fee = car.recovery
  if fee <= 0 or fee >= car.price then return end
  if p.money < fee then return CnR.say(p, "no_money") end
  if not CnR.addMoney(p, -fee, function() return CnR.restoreTruck(p, key) end) then
    return CnR.say(p, "payment_failed")
  end
  if p.garageTruck and p.garageTruck.car_key == key then p.garageTruck = nil end
  CnR.say(p, "truck_restored", key, fee)
  panel(p, false)
end)

CnR.on("cnr:trucker:start", { CnR.int(1, #cfg.spots) }, civ, function(p)
  if not desk(p) then return end
  local j = p.job
  if not j or j.kind ~= "trucklost" and j.kind ~= "truck" and j.kind ~= "truckload" then return panel(p, true) end
  if p.stars > 0 then return CnR.say(p, "job_wanted") end
  if not p.onFoot then return end
  if j.queued then return CnR.say(p, "truck_queue", j.queued.n) end
  if j.own then
    local car = CnR.ownedCar(p, j.own)
    if not car or car.health == 0 then return panel(p, true) end
  end
  if j.waitUntil or not CnR.ready(p, "truckReplace", cfg.replace) then return CnR.say(p, "wait") end
  if CnR.truckLost(p) then CnR.resumeTruck(p, j, j.lostAt) end
end)

local function take(p, rows, i, own)
  local old, row = p.job, rows[i]
  local cargo, target = row.cargo, row.target
  local c = CnR.company(p)
  if not eligible(c, row) then return CnR.say(p, "co_fail") end
  if old and not fits(old, row) then return CnR.say(p, "truck_other") end
  if old and own and not old.own then return CnR.say(p, "truck_other") end
  local key = old and old.own or own and cargo.model:lower() or nil
  if key then
    local spec, car = Config.cars[key], CnR.ownedCar(p, key)
    if not spec or spec.group ~= "trucks" or spec.model ~= cargo.model or not car then return CnR.say(p, "car_not_owned") end
    if car.health == 0 then return CnR.say(p, "truck_wreck", key, spec.recovery) end
  end
  if p.level < cargo.level then return CnR.say(p, "ui_need_level", cargo.level) end
  if not old and not CnR.ready(p, "job", Config.job.cooldown) then return CnR.say(p, "wait") end
  local count = old and old.count + 1 or 1
  local rent, full, xp, limit = quote(p, row, count, c, CnR.truckStats(p).runs == 0)
  local pay = key and full or rent
  rows[i] = nil
  local from = old and old.base or desk(p) or base
  local load = not old and depots[from] or nil -- w serii towar czeka na miejscu
  local j = { own = key, vehicle = old and old.vehicle, base = from, target = target, index = row.index, cargo = cargo, count = count, health = old and old.health or cfg.full,
    pay = pay, xp = xp, load = load, due = limit, limit = not load and limit or nil, metres = math.floor(row.distance) }
  if c then
    j.company, j.share = c.id, c.share
    if Config.company.levels[c.level].paint then
      local colours = Config.company.colours
      j.colour = colours[(c.id - 1) % #colours + 1]
    end
  end
  j.first = p.firstTruck
  p.job, p.firstTruck = j, nil
  if not old then spawn(p) else j.issue, j.absent = old.issue, old.absent end
  if j.load then route(p, j, "truckload", from, j.load) else route(p, j, "truck", old.target, target) end
  if j.limit then CnR.say(p, "truck_time", limit / 1000) end
  CnR.say(p, "truck_load", CnR.t(p.lang, "cargo_" .. cargo.key), count, streak(count), j.pay)
end

-- Pierwszy kurs tylko za zgodą gracza: najpierw propozycja, kurs po "cnr:trucker:first".
function CnR.firstTruck(p, agreed)
  if p.onFoot and CnR.near(p, base, cfg.startRadius) then
    local rows, best = board(base)
    for i, row in ipairs(rows) do
      if row.cargo == cfg.cargo[1] and (not best or row.distance < rows[best].distance) then best = i end
    end
    if not best then return end
    if agreed then return take(p, rows, best) end
    local rent, _, xp = quote(p, rows[best], 1, nil, true)
    p.firstOffer = System.GetTime() + cfg.firstWait
    CnR.send(p, "cnr:trucker:first", cfg.firstWait, rent)
    CnR.say(p, "first_truck_offer", rent, xp, Config.keys.use.name)
  end
end

CnR.on("cnr:trucker:first", {}, civ, function(p)
  if not p.firstTruck or System.GetTime() >= (p.firstOffer or 0) or p.stars > 0 or not CnR.free(p) then return end
  CnR.firstTruck(p, true)
  if p.job then CnR.say(p, "first_truck_chat", p.job.pay, p.job.xp) end
end)

local function accept(p, id, own)
  local from, ready = origin(p)
  if p.stars > 0 then return CnR.say(p, "job_wanted") end
  if not ready then return CnR.say(p, "not_now") end
  local rows = board(from)
  for i, row in ipairs(rows) do
    if row.id == id then return take(p, rows, i, own) end
  end
  CnR.say(p, "truck_gone")
end

CnR.on("cnr:trucker:load", { CnR.int(1) }, civ, accept)
CnR.on("cnr:trucker:own", { CnR.int(1) }, civ, function(p, id) accept(p, id, true) end)

-- Kontrola: policjant pieszo przy stojącym aucie z ładunkiem. Serwer sam szuka najbliższego kierowcy.
CnR.on("cnr:trucker:inspect", {}, { role = "cop", alive = true }, function(cop)
  local now, check = System.GetTime(), cfg.inspect
  local target, best = nil, check.distance
  for _, p in pairs(CnR.players) do
    local j = p.job
    if p ~= cop and j and j.cargo and j.kind == "truck" and j.driver and now - j.driver <= Config.pos.maxAge and CnR.position(p)
      and CnR.near(cop, p, best) then
      target, best = p, CnR.distance(cop.pos, p.pos)
    end
  end
  if not cop.onFoot or not target then return CnR.say(cop, "inspect_none") end
  if target.speed > cfg.stop then return CnR.say(cop, "inspect_moving", target.name) end
  if now < (target.inspectedUntil or 0) then return CnR.say(cop, "inspect_again", target.name) end
  target.inspectedUntil = now + check.cooldown
  local j = target.job
  if not j.cargo.illegal then
    CnR.say(target, "inspect_ok", cop.name)
    return CnR.say(cop, "inspect_clean", target.name)
  end
  CnR.endJob(target)
  CnR.addCrime(target, Config.crimes.smuggling, true)
  CnR.say(target, "inspect_seized", cop.name)
  CnR.say(cop, "inspect_found", target.name)
  if not CnR.sameParty(cop, target) and CnR.pairReady("inspect", cop, target) then
    CnR.pay(cop, check.reward)
    CnR.addXp(cop, check.xp)
    CnR.say(cop, "inspect_reward", check.reward, check.xp)
  end
end)

local function offer(p, j)
  j.limit = nil
  -- rozładunek na placu: zwrot do głównej bazy, inaczej kurs kończyłby się od razu
  route(p, j, "truckback", j.target, CnR.distance(j.target, j.base) < cfg.distance and base or j.base)
  panel(p, true)
  CnR.say(p, "truck_more_chat", cfg.back)
end

CnR.on("cnr:trucker:state", { CnR.oneOf({ true, false }), CnR.num(), CnR.int(1) }, civ, function(p, driver, health, id)
  local j, now = p.job, System.GetTime()
  if not j or j.issue ~= id then return end
  if now - j.startedAt >= (j.limit or Config.job.timeout) then return CnR.endJob(p) end
  if health < 1 then return lost(p, false, true) end
  if j.own then CnR.damageTruck(p, j.vehicle, health) end
  j.waitUntil = nil
  driver = driver and p.onFoot == false and CnR.position(p) ~= nil
  if driver or not j.absent then j.absent = now + cfg.abandon end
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
    return CnR.say(p, j.load and "truck_wait_load" or "truck_wait", cfg.unload / 1000)
  end
  if now - j.since < cfg.unload or p.pos.at - j.firstPos < cfg.unload then return end
  if j.load then
    local from = j.load
    j.load, j.limit, j.health = nil, j.due, cfg.full -- szkody sprzed załadunku nie dotyczą towaru
    route(p, j, "truck", from, j.target)
    if j.limit then CnR.say(p, "truck_time", j.limit / 1000) end
    if j.cargo.illegal and math.random() < cfg.inspect.tip then -- ryzyko także bez policjantów na serwerze
      CnR.addCrime(p, Config.crimes.smuggling, false)
      return CnR.say(p, "truck_tip_off")
    end
    return CnR.say(p, "truck_loaded")
  end
  local pay = math.floor(j.pay * math.max(0, 1 - (1 - j.health / cfg.full) * j.cargo.loss))
  -- Po udanej wypłacie błąd statystyk nie może otworzyć drugiej wypłaty.
  if not j.settled then j.settled = CnR.companyPay(p, j, pay) end
  pay = j.settled
  if not pay then return end
  CnR.recordTruck(p, j.metres, pay)
  offer(p, j)
  CnR.addXp(p, j.xp)
  CnR.did(p, "car")
  CnR.did(p, "truck")
  CnR.say(p, "job_done", pay, j.xp)
end)
