-- Prawdziwy SQLite, dwa punkty odbioru i ponowne ładowanie skryptów nad tymi samymi tabelami.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_ui", "server/core", "server/data")
local cfg, truck = Config.company, Config.trucker
local function login(i)
  local p = Mock.join(i, "civ")
  p.level = cfg.level
  p.money = Database.Select("SELECT money FROM accounts WHERE id = ?", { i })[1].money
  return p
end
local function send(a, action, arg)
  Mock.now = Mock.now + 1000
  Mock.fire(a.id, "cnr:company", action, tostring(arg or "-"))
end
local function total()
  return Database.Select("SELECT SUM(money) + COALESCE((SELECT SUM(bank) FROM companies),0) AS n FROM accounts", {})[1].n
end

local name = "Łódź & Syn"
if Database.Select("SELECT id FROM accounts WHERE id = ?", { 2 })[1] then
  Mock.load("server/company")
  local q = login(2)
  assert(CnR.ownedCar(q, "flatbed").health == 740 and CnR.ownedCar(q, "packer").health == 0)
  assert(CnR.truckStats(q).runs == #truck.spots)
  local d = CnR.companyPanel(q, CnR.company(q))
  assert(d.boss and d.share == cfg.max and d.level == 4 and d.top[1].name == name)
  assert(#d.members == 3 and #d.log == #truck.spots + 2 and d.log[1].kind == "order")
  local earned = 200
  for i = 1, #truck.spots do earned = earned + d.log[i].amount end
  assert(d.bank == earned)
  local money, sum = q.money, total()
  send(q, "close", name)
  send(q, "close", name)
  assert(total() == sum and q.money == money + d.bank and not CnR.company(q))
  assert(not CnR.company(login(4)))
  return
end

for i = 1, 6 do
  Database.Execute("INSERT INTO accounts (name,rockstar_id,salt,hash,money,created_at,seen_at) VALUES (?,?,'','',?,0,0)",
    { "nick" .. i, "rs" .. i, cfg.cost * 2 })
end
Mock.load("server/company", "server/director", "server/work", "server/trucker")
function CnR.bonus() return 1 end
function CnR.did() end
function CnR.addXp() end
local p, q, r = login(1), login(2), login(3)
local before = total()
p.level = cfg.level - 1
send(p, "create", name)
p.level = cfg.level
for _, bad in ipairs({ "ab", ("a"):rep(21), "{ABC}Firma", "<img>", "a\u{202e}bc", "\xffxyz", "!!!" }) do
  send(p, "create", bad)
end
assert(not CnR.company(p) and total() == before)
p.cooldowns.mute = Mock.now + 2000
send(p, "create", name)
assert(not CnR.company(p))
send(p, "create", "   Łódź   & Syn ")
send(p, "create", "Inna")
send(q, "create", "łÓDŹ & SYN")
assert(CnR.company(p).name == name and not CnR.company(q) and total() == before - cfg.cost)
assert(p.money == cfg.cost and CnR.company(p).bank == 0)
send(p, "invite", q.id)
Mock.now = Mock.now + Config.gang.inviteTime
send(q, "accept")
assert(not CnR.company(q))
send(p, "invite", q.id)
send(q, "accept")
send(q, "deposit", 300)
send(q, "withdraw", 50)
send(q, "share", cfg.max)
send(q, "close", name)
send(p, "withdraw", 301)
send(p, "deposit", "-1")
send(p, "share", cfg.max + 1)
assert(CnR.company(p).bank == 300 and CnR.company(q).share == cfg.share)
send(p, "withdraw", 100)
send(p, "share", cfg.max)
assert(CnR.company(p).bank == 200 and total() == before - cfg.cost)
Database.Execute([[CREATE TRIGGER reject_log BEFORE INSERT ON company_log BEGIN SELECT RAISE(ABORT,'test'); END]], {})
send(q, "deposit", 50)
Database.Execute("DROP TRIGGER reject_log", {})
assert(q.money == cfg.cost * 2 - 300 and CnR.company(q).bank == 200 and total() == before - cfg.cost)
send(p, "invite", r.id)
send(p, "boss", q.name)
send(r, "accept")
send(p, "leave")
assert(not CnR.company(p) and not CnR.company(r) and CnR.company(q).boss and total() == before - cfg.cost)
for i = 3, 6 do
  local a = i == 3 and r or login(i)
  send(q, "invite", i)
  send(a, "accept")
end
assert(not CnR.company(CnR.players[6]))
send(q, "kick", r.name)
assert(not CnR.company(r))
local function fire(a, action, ...)
  Mock.now = Mock.now + 1000
  local args = { ... }
  if action == "state" or action == "lost" then args[#args + 1] = Mock.last(a.id, "cnr:trucker:spawn")[4] end
  Mock.fire(a.id, "cnr:trucker:" .. action, table.unpack(args))
end
local function at(a, spot, foot)
  CnR.allowTeleport(a, spot.x, spot.y, spot.z)
  a.onFoot, a.speed = foot, 0
end
-- auto wyjeżdża dopiero, gdy kierowca podejdzie pieszo obok swojego stanowiska
local function arrive(a)
  local id, slot = table.unpack(Mock.last(a.id, "cnr:trucker:bay"))
  local bay = truck.sites[id].lane[slot]
  at(a, { x = bay[1], y = bay[2] + truck.halfWidth + 1, z = truck.sites[id].z + 1 }, true)
  Mock.run(Config.tick)
end
local function board(a, spot)
  at(a, spot, true)
  fire(a, "poll")
  return Mock.ui(a.id, "trucker").orders
end
assert(#board(q, truck.spots[1]) == truck.orders)
Database.Execute("UPDATE companies SET xp = ?", { cfg.levels[4].xp })
for i, spot in ipairs(truck.spots) do
  Mock.now = Mock.now + Config.job.cooldown
  local rows = board(q, spot)
  local kind = (i - 1) % #cfg.cargo + 1
  local row = rows[truck.orders + kind]
  assert(row.model == cfg.cargo[kind].model and #board(r, spot) == truck.orders)
  fire(r, "load", row.id)
  assert(not r.job)
  fire(q, "load", row.id, 999999)
  assert(not q.job)
  fire(q, "load", row.id)
  local j = q.job
  arrive(q)
  local spawn = Mock.last(q.id, "cnr:trucker:spawn")
  assert(spawn[2] == row.model and spawn[3] == i and spawn[5] == cfg.colours[1])
  local distance = CnR.distance(spot, j.target)
  local gross = math.floor((truck.base + truck.perKm * (distance / 1000)) * (100 + j.cargo.premium) / 100
    * (i == 1 and 100 or 100 - truck.rental) / 100 * 115 / 100)
  assert(j.pay == gross)
  local bank, xp, money = CnR.company(q).bank, CnR.company(q).xp, q.money
  if i == 1 then send(q, "share", cfg.min) end
  for stage = 1, 2 do
    Mock.now = Mock.now + math.ceil(j.minTime)
    for _ = 0, truck.unload / 1000 do
      at(q, j, false)
      fire(q, "state", true, truck.full)
    end
  end
  assert(j.kind == "truckback" and CnR.company(q).xp == xp + j.xp)
  local cut = gross * cfg.max // 100
  assert(q.money == money + gross - cut and CnR.company(q).bank == bank + cut)
  send(q, "share", cfg.max)
  CnR.endJob(q)
end

-- Zakup, wydanie, uszkodzenia i wznowienie nad tą samą bazą co firma.
Mock.load("server/shop")
function CnR.inChase() return false end
local function car(action, ...)
  Mock.now = Mock.now + 1000
  Mock.fire(q.id, "cnr:car:" .. action, ...)
end
local colour = Config.carColours[2][1]
assert(CnR.addMoney(q, 100000))
local start = q.money
for i, cargo in ipairs(cfg.cargo) do
  local spot, key = truck.spots[i], cargo.model:lower()
  local spec = Config.cars[key]
  assert(spec.recovery > 0 and spec.recovery < spec.price)
  Mock.now = Mock.now + Config.job.cooldown + truck.lease
  local row = board(q, spot)[truck.orders + i]
  assert(row.ownPay > row.pay)
  fire(q, "own", row.id)
  assert(not q.job)
  q.level = spec.level - 1
  car("buy", key, colour)
  assert(not CnR.ownedCar(q, key))
  q.level = spec.level
  at(q, spot, true)
  car("buy", key, colour)
  car("buy", key, colour)
  start = start - spec.price
  assert(q.money == start and CnR.ownedCar(q, key))
  at(q, spot, true)
  row = board(q, spot)[truck.orders + i] -- przez zakupy poprzednie zlecenie mogło wygasnąć
  fire(q, "own", row.id)
  local j = assert(q.job)
  arrive(q)
  local spawn = Mock.last(q.id, "cnr:trucker:spawn")
  assert(j.own == key and j.pay == row.ownPay and spawn[3] == i and spawn[5] == colour and spawn[6] == key)
  car("call", key)
  assert(not Mock.last(q.id, "cnr:car:spawn"))
  car("sell", key)
  assert(q.money == start)
  fire(q, "state", false, 740)
  fire(q, "state", false, truck.full)
  assert(CnR.ownedCar(q, key).health == 740)
  CnR.fixTruck(q, 0)
  assert(CnR.ownedCar(q, key).health == 740, "naprawa innego auta nie rusza ciężarówki z kursu")
  CnR.fixTruck(q, j.issue)
  assert(CnR.ownedCar(q, key).health == truck.full)
  fire(q, "state", false, 740)
  assert(CnR.ownedCar(q, key).health == 740)
  q.leaving = true
  CnR.endJob(q)
  q.leaving = nil
  Mock.now = Mock.now + truck.lease
  at(q, spot, true)
  CnR.resumeJob(q)
  arrive(q)
  assert(Mock.last(q.id, "cnr:trucker:spawn")[7] == 740 and q.money == start)
  if i == 2 then
    fire(q, "lost", false)
    assert(j.kind == "trucklost" and CnR.ownedCar(q, key).health == 740, "zniknięcie to nie wrak")
    Mock.now = Mock.now + truck.lease + truck.replace
    at(q, spot, true)
    fire(q, "start", i)
    arrive(q)
    fire(q, "lost", true)
    assert(j.kind == "trucklost" and CnR.ownedCar(q, key).health == 0)
    q.leaving = true
    CnR.endJob(q)
    q.leaving = nil
    local used, away = Mock.now - j.startedAt, Config.job.resume // 2
    Mock.now = Mock.now + away
    at(q, spot, true)
    CnR.resumeJob(q)
    assert(q.job == j and Mock.now - j.startedAt == used, "rozłączenie nie zjada czasu kursu")
    arrive(q)
    local id = Mock.last(q.id, "cnr:trucker:spawn")[4]
    fire(q, "start", i)
    assert(Mock.last(q.id, "cnr:trucker:spawn")[4] == id)
    at(q, Config.hospital, true)
    fire(q, "recover", key)
    assert(q.money == start)
    at(q, spot, true)
    local garage = Mock.ui(q.id, "cars")
    local execute = Database.Execute
    Database.Execute = function(sql, args)
      if sql == "COMMIT" then error("brak miejsca") end
      return execute(sql, args)
    end
    fire(q, "recover", key)
    Database.Execute = execute
    assert(q.money == start and CnR.ownedCar(q, key).health == 0)
    assert(Mock.ui(q.id, "cars") == garage, "wycofana naprawa nie zmienia widoku garażu")
    fire(q, "recover", key)
    assert(Mock.ui(q.id, "cars") ~= garage, "zatwierdzona naprawa odświeża garaż")
    fire(q, "recover", key)
    start = start - spec.recovery
    assert(q.money == start and CnR.ownedCar(q, key).health == truck.full)
    Mock.now = Mock.now + truck.lease + truck.replace
    at(q, spot, true)
    fire(q, "start", i)
    arrive(q)
    assert(j.kind == "truckload" and j.issue ~= id)
    fire(q, "lost", true)
  end
  CnR.endJob(q)
  assert(q.money == start)
end
car("call", "packer")
assert(not Mock.last(q.id, "cnr:car:spawn"))
car("call", "flatbed")
Mock.waitCar(q)
local issued = Mock.last(q.id, "cnr:car:spawn")
assert(issued[8] == 740)
car("health", issued[9] + 1, 0)
assert(CnR.ownedCar(q, "flatbed").health == 740)
-- klient odmówił wymiany: stara ciężarówka dalej zgłasza szkody
local before = q.garageTruck
q.garageTruck, q.carUndo = nil, { id = 9999, role = q.role, truck = before, issue = issued[9] }
car("failed", 9998, "garage_busy")
assert(not q.garageTruck)
car("failed", 9999, "cancelled")
assert(q.garageTruck == before and before.issue == issued[9])
-- na służbie prywatna ciężarówka dalej stoi: szkody się zapisują, a odmowa wymiany jej nie gubi
q.role = "med"
q.garageTruck, q.carUndo = nil, { id = 9999, truck = before, issue = issued[9] }
car("failed", 9999, "cancelled")
assert(q.garageTruck == before, "zmiana roli w trakcie ładowania nie gubi starej ciężarówki")
car("health", issued[9], 730)
assert(CnR.ownedCar(q, "flatbed").health == 730, "szkody na służbie")
q.role = "civ"
-- naprawa cofa szkody, ale nie podnosi wraka
CnR.fixTruck(q, issued[9])
assert(CnR.ownedCar(q, "flatbed").health == truck.full)
car("health", issued[9], 740)
assert(CnR.ownedCar(q, "flatbed").health == 740)
-- jedna opłata naprawia jedno auto: to, którego numer potwierdzi klient
local garage
for _, place in ipairs(Config.places) do
  if Config.goods.repair.places[place.kind] and not place.disabled then garage = place end
end
local function pay()
  Mock.now = Mock.now + 1000
  at(q, garage, false)
  local money = q.money
  Mock.fire(q.id, "cnr:goods:buy", "repair")
  assert(q.money == money - Config.goods.repair.price and Mock.last(q.id, "cnr:goods:give")[1] == "repair")
  assert(CnR.ownedCar(q, "flatbed").health == 740, "sama opłata nie rusza zapisu")
end
car("repaired", issued[9])
assert(CnR.ownedCar(q, "flatbed").health == 740, "bez opłaty")
pay()
car("repaired", 0)
car("repaired", issued[9])
assert(CnR.ownedCar(q, "flatbed").health == 740, "opłata poszła na inne auto")
pay()
car("repaired", issued[9])
assert(CnR.ownedCar(q, "flatbed").health == truck.full)
car("health", issued[9], 740)
car("repaired", issued[9])
assert(CnR.ownedCar(q, "flatbed").health == 740, "druga naprawa za tę samą opłatę")
q.garageTruck = CnR.ownedCar(q, "packer")
q.garageTruck.issue = issued[9]
CnR.fixTruck(q, issued[9])
assert(q.garageTruck.health == 0 and CnR.ownedCar(q, "packer").health == 0)
