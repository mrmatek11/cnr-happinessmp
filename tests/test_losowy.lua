-- Losowa rozgrywka na całym serwerze: prawdziwe logowanie, wszystkie zdarzenia, śmieci w argumentach i rozłączenia.
-- Nie zna zasad gry. Pilnuje tylko tego, co ma być prawdą zawsze: żadnych wyjątków, kasa zgodna z bazą, sensowne liczby.
local SEED, STEPS, PLAYERS = tonumber(os.getenv("CNR_SEED")) or 1, tonumber(os.getenv("CNR_STEPS")) or 2500, 8
local meta = assert(io.open(ROOT .. "/resources/cnr/meta.xml")):read("a")
local files = {}
for src in meta:gmatch('type="%a+" src="([^"]+)%.lua"') do
  if not src:find("^client/") and src ~= "server/backup" then files[#files + 1] = src end -- kopia pisze na dysk
end

local rnd = math.random
math.randomseed(SEED)
local last, step = "start", 0
local function fail(text) error(("ziarno %d, krok %d, po: %s\n%s"):format(SEED, step, last, text), 0) end
Console.Log = function(text)
  if text:find(".lua:", 1, true) or text:find("Błąd", 1, true) then fail(text) end
end

local junk = { -1, 0, 0.5, 1e18, 0 / 0, math.huge, "", "x", ("ą"):rep(300), "{FF0000}", "%s %d", "'; DROP", true, false, {} }
local words = { "-", "1", "info", "test", "Firma Test", "Gang", "TST", "nick2", "nick3", "0:0:0", "pistol", "mule", "burrito", "food" }
local gen = {} -- predykat -> funkcja losująca wartość, którą przyjmie
local events, ran = {}, {}

local function tagged(name, make)
  local real = CnR[name]
  CnR[name] = function(...)
    local check = real(...)
    gen[check] = make(...)
    return check
  end
end

for _, file in ipairs(files) do
  if file == "server/data" then
    Config.dev, Config.account.hashRounds = true, 1 -- konta testowe bez usługi Argon2id
    for _, items in ipairs({ Config.cars, Config.weapons, Config.goods }) do
      for key in pairs(items) do words[#words + 1] = key end
    end
    table.sort(words)
    tagged("num", function(a, b)
      a, b = math.max(a or -100, -3000), math.min(b or 100, 3000)
      return function() return a + rnd() * (b - a) end
    end)
    tagged("int", function(a, b)
      a = a or 0
      return function() return rnd(5) == 1 and b or rnd(a, math.max(a, math.min(b or a + 12, a + 60))) end
    end)
    tagged("str", function() return function() return words[rnd(#words)] end end)
    tagged("oneOf", function(list) return function() return list[rnd(#list)] end end)
    local on = CnR.on
    CnR.on = function(name, checks, opts, fn)
      events[#events + 1] = { name = name, checks = checks, role = opts.role }
      return on(name, checks, opts, function(...)
        ran[name] = (ran[name] or 0) + 1 -- doszło do środka, za strażnikami
        return fn(...)
      end)
    end
  end
  Mock.load(file)
end
assert(#events > 80, "test nie widzi zdarzeń")

local function sane(v, where)
  if type(v) == "table" then for k, x in pairs(v) do sane(x, where .. "." .. tostring(k)) end end
  if type(v) == "number" and (v ~= v or v == math.huge or v == -math.huge) then fail("zła liczba w " .. where) end
end
local send = Events.CallRemote
Events.CallRemote = function(name, id, args)
  sane(args, name)
  if name == "cnr:say" and (args[1] == "" or args[1]:find("nil", 1, true)) then fail("zły tekst: " .. args[1]) end
  send(name, id, args)
  if #Mock.sent > 5000 then Mock.sent = {} end
  if #Mock.chat > 5000 then Mock.chat = {} end
end

local function whole(p, key, min, max)
  local v = p[key]
  if math.type(v) ~= "integer" or v < min or max and v > max then fail(("%s: %s = %s"):format(p.name, key, tostring(v))) end
end
local function check()
  local seen = {}
  for id, p in pairs(CnR.players) do
    if p.account then
      if seen[p.account] then fail("dwa razy to samo konto") end
      seen[p.account] = true
      whole(p, "money", 0) whole(p, "loot", 0) whole(p, "xp", 0) whole(p, "bounty", 0)
      whole(p, "stars", 0, #Config.wanted.levels)
      local row = Database.Select("SELECT money, xp FROM accounts WHERE id = ?", { p.account })[1]
      if row.money ~= p.money or row.xp ~= p.xp then fail(("%s: baza %d/%d, gra %d/%d"):format(p.name, row.money, row.xp, p.money, p.xp)) end
      local j = p.job
      if j and j.cargo and (j.health < 0 or j.health > Config.trucker.full) then fail("stan ładunku " .. j.health) end
    end
  end
  if Database.Select("SELECT 1 AS n FROM companies WHERE bank < 0 UNION SELECT 1 FROM cars WHERE health < -1 OR health > ?",
    { Config.trucker.full })[1] then fail("ujemna kasa firmy albo zły stan auta") end
end

local spots = { Config.spawn, table.unpack(Config.places) }
for _, list in ipairs({ Config.trucker.spots, Config.missions.spots, Config.jump.spots, Config.bike.spots }) do
  for _, spot in ipairs(list) do spots[#spots + 1] = spot end
end

local function login(id)
  Mock.fire(id, "cnr:join", "rs" .. id, "pl")
  Mock.fire(id, "cnr:hello")
  local p = CnR.players[id]
  Mock.fire(id, "cnr:auth", CnR.findAccount(p.name) and "login" or "register", "haslo" .. id .. "123")
end

local roles = { "cop", "cop", "med", "mech" } -- reszta to cywile
local done = {}
local did = CnR.did
function CnR.did(p, what) done[what] = (done[what] or 0) + 1; return did(p, what) end
local function call(p)
  local e
  repeat e = events[rnd(#events)] until not e.role or e.role == p.role or rnd(20) == 1
  if p.role ~= "civ" and rnd(4) > 1 then
    while e.role ~= p.role do e = events[rnd(#events)] end -- służba działa tylko obok kogoś
    local q = CnR.players[rnd(PLAYERS)]
    for _, other in pairs(CnR.players) do if other.stars and (other.stars > 0 or other.dead or other.wreck) and rnd(2) == 1 then q = other end end
    if q and q ~= p and q.pos then
      CnR.allowTeleport(p, q.pos.x, q.pos.y, q.pos.z)
      p.onFoot, p.speed, q.speed = true, 0, 0
      if type(e.checks[1]) == "function" and #e.checks == 1 and rnd(10) > 1 then
        last = e.name .. " od " .. p.name
        return Mock.fire(p.id, e.name, e.name == "cnr:patrol" and "arrest" or q.id)
      end
    end
  end
  if e.name == "cnr:password" then return end -- dalej logujemy się starym
  local args = {}
  for i, valid in ipairs(e.checks) do
    if rnd(12) == 1 then args[i] = junk[rnd(#junk)]
    elseif gen[valid] then args[i] = gen[valid]()
    else args[i] = rnd(2) == 1 and words[rnd(#words)] or rnd(0, 20) end
  end
  if e.name:find("^cnr:car:") and rnd(3) > 1 then
    local own = CnR.carsOf(p)
    if #own > 0 then args[1] = own[rnd(#own)].car_key end
  end
  last = e.name .. " od " .. p.name
  Mock.fire(p.id, e.name, table.unpack(args, 1, #e.checks))
end

local function move(p, spot)
  CnR.allowTeleport(p, spot.x, spot.y, spot.z)
  p.onFoot, p.speed, p.movedAt = rnd(3) > 1, 0, Mock.now
end

-- pozycja od klienta przychodzi co sekundę, inaczej po kilku sekundach nikt nie ma świeżej
local function pass(ms)
  while ms > 0 do
    for _, q in pairs(CnR.players) do if q.pos then q.pos.at = Mock.now end end
    Mock.run(math.min(ms, 1000))
    ms = ms - 1000
  end
end

for i = 1, PLAYERS do login(i) end
for i = 1, STEPS do
  step = i
  local id = rnd(PLAYERS)
  local p, roll = CnR.players[id], rnd(100)
  if not p then login(id)
  elseif not p.account then last = "logowanie"; Mock.fire(id, "cnr:auth", "login", "haslo" .. id .. "123")
  elseif roll <= 2 then last = "wyjście"; Mock.builtin("playerDisconnect", id)
  elseif roll <= 4 then 
    last = "prezent"
    CnR.addMoney(p, 50000) CnR.addXp(p, 20000)
    for _, key in ipairs({ "mule", "packer", "burrito" }) do CnR.addCar(p, key, 1) end
  elseif roll <= 14 then
    last = "trafienie"
    Mock.source = id
    Mock.builtin("playerDamage", rnd(PLAYERS + 1))
    Mock.source = nil
  elseif roll <= 18 then last = "śmierć"; Mock.fire(id, "cnr:med:down")
  elseif roll <= 40 then last = "ruch"; move(p, rnd(3) == 1 and p.job or spots[rnd(#spots)])
  elseif roll <= 48 then last = "obok gracza"; local q = CnR.players[rnd(PLAYERS)]; if q and q.pos then move(p, q.pos) end
  elseif p.role ~= (roles[id] or "civ") and not p.dead then
    last = "rola"
    CnR.clearStars(p, true)
    CnR.setRole(p, roles[id] or "civ")
  elseif roll <= 60 and p.job and p.job.x then -- dojazd do celu we właściwym czasie
    last = "koniec zadania " .. p.job.kind
    move(p, p.job)
    p.job.startedAt = p.job.startedAt - math.ceil(p.job.minTime or 0)
    local cargo = p.job.cargo
    if cargo then
      p.onFoot = false
      for _ = 0, Config.trucker.unload // 1000 + 1 do
        if not p.job or not p.job.issue then break end
        p.pos = { x = p.job.x, y = p.job.y, z = p.job.z, at = Mock.now }
        Mock.fire(id, "cnr:trucker:state", true, rnd(2) == 1 and 1000 or rnd(1, 1000), p.job.issue)
        Mock.run(1000)
      end
    else Mock.fire(id, "cnr:job:reach") end
  else call(p) end
  if i % 150 == 0 then -- spokój: poszukiwani daleko od wszystkich, gwiazdki mają spadać
    last = "spokój"
    for n, q in pairs(CnR.players) do move(q, { x = 5000.0 + n * 1000, y = 5000.0, z = 5.0 }) end
    pass(Config.wanted.decayTime + 2000)
  end
  pass(rnd(20) == 1 and 15000 or rnd(1, 8) * 50)
  check()
end

local count, missed = 0, {}
for _, e in ipairs(events) do
  if ran[e.name] then count = count + 1 elseif e.name ~= "cnr:password" then missed[#missed + 1] = e.name end
end
if os.getenv("CNR_SEED") then
  local list = {}
  for k, n in pairs(done) do list[#list + 1] = k .. "=" .. n end
  table.sort(list)
  print(count .. "/" .. #events .. " bez: " .. table.concat(missed, " ") .. " | " .. table.concat(list, " "))
end
assert(count > #events * 0.8, "za mało zdarzeń doszło do środka: " .. count .. " z " .. #events)
