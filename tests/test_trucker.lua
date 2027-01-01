-- NIESPRAWDZONE w grze. Dwa konta, wspólne oferty i atrapy natywów.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_ui",
  "server/core", "server/data", "server/director", "server/work", "server/company", "server/trucker")
local cfg, p, q = Config.trucker, Mock.join(1, "civ"), Mock.join(2, "civ")
function CnR.bonus() return 1 end
function CnR.roleFree() return true end
function CnR.pay(a, n) a.money = a.money + n end
function CnR.addXp(a, n) a.xp = a.xp + n end
function CnR.did() end
local function at(a, point, foot)
  CnR.allowTeleport(a, point.x, point.y, point.z)
  a.onFoot, a.speed = foot or false, 0
end
-- podejście pieszo obok zarezerwowanego stanowiska; dopiero wtedy wyjeżdża auto
local function arrive(a)
  local id, slot = table.unpack(Mock.last(a.id, "cnr:trucker:bay"))
  local site = cfg.sites[id]
  at(a, { x = site.lane[slot][1], y = site.lane[slot][2] + cfg.halfWidth + 1, z = site.z + 1 }, true)
  Mock.run(Config.tick)
end
local function fire(a, name, ...)
  if (name == "state" or name == "lost") and a.job and a.job.bay and not a.job.issue then arrive(a) end
  Mock.now = Mock.now + 1000
  if name == "state" or name == "lost" then
    local args = { ... }
    args[#args + 1] = Mock.last(a.id, "cnr:trucker:spawn")[4]
    return Mock.fire(a.id, "cnr:trucker:" .. name, table.unpack(args))
  end
  Mock.fire(a.id, "cnr:trucker:" .. name, ...)
end
local function list(a)
  fire(a, "poll")
  return Mock.ui(a.id, "trucker").orders
end
local function report(health)
  at(p, p.job)
  fire(p, "state", true, health or cfg.full)
end
local base = cfg.spots[1]
local function loadUp(a)
  local j = a.job
  assert(j.kind == "truckload" and j.load and j.x == j.load.x and not j.limit)
  if not j.issue then arrive(a) end
  Mock.now = Mock.now + math.ceil(j.minTime)
  for _ = 0, cfg.unload / 1000 + 1 do
    at(a, j)
    fire(a, "state", true, cfg.full)
    if not j.load then break end
  end
  assert(a.job == j and j.kind == "truck" and not j.load and j.x == j.target.x and a.money == 0)
end
at(p, base, true)
local rows = list(p)
assert(#rows == cfg.orders and list(q)[1].id == rows[1].id)
fire(q, "load", rows[1].id)
assert(not q.job)
at(q, base, true)
fire(q, "load", rows[2].id)
assert(not q.job)
Mock.now = Mock.now + cfg.ttl + cfg.orders * cfg.stagger
at(p, base, true)
fire(p, "load", rows[1].id)
assert(not p.job)
rows = list(p)
fire(p, "load", rows[1].id)
at(q, base, true)
fire(q, "load", rows[1].id)
assert(not q.job and p.job.pay == rows[1].pay)
fire(p, "load", rows[5].id)
assert(p.job.pay == rows[1].pay)
assert(math.abs(p.job.metres - CnR.distance(base, p.job.target)) < 1)
for _, bay in ipairs(cfg.lane) do -- ładowanie rusza na każdym stanowisku, bez dojazdu
  assert(CnR.near({ pos = { x = bay[1], y = bay[2], z = cfg.z, at = Mock.now } }, p.job.load, cfg.radius))
end
assert(p.job.minTime < 1000)
loadUp(p)
Mock.fire(1, "cnr:job:reach")
report(500)
assert(not p.job.since and p.money == 0)
local saved, total, metres, best = p.job, 0, 0, 0
p.leaving = true
CnR.reset(p)
p.leaving = nil
assert(not p.job and CnR.pausedRole(p) == "civ")
CnR.resumeJob(p)
assert(p.job == saved and p.job.health == 500)
arrive(p)
local runs = cfg.streak + 2 -- o jeden dalej niż rośnie premia
for count = 1, runs do
  local j = p.job
  assert(j.count == count and j.kind == "truck")
  local expected = count == 1 and j.pay or math.floor((cfg.base + cfg.perKm * CnR.distance(saved.target, j) / 1000)
    * (100 + math.min(count - 1, cfg.streak) * cfg.chain) / 100 * (100 - cfg.rental) / 100)
  assert(j.pay == expected)
  saved = j
  Mock.now = Mock.now + math.ceil(j.minTime)
  report(99999)
  assert(j.health == 500, "zawyżony stan nie naprawia ładunku")
  report()
  assert(j.since)
  p.speed = cfg.stop + 1
  Mock.run(Config.tick)
  assert(not j.since)
  for i = 1, cfg.unload / 1000 do report() end
  assert(p.money == total)
  if count == 1 then
    Database.Execute([[CREATE TRIGGER skip_stats BEFORE INSERT ON truck_stats BEGIN SELECT RAISE(IGNORE); END]], {})
    local xp = p.xp
    report()
    assert(p.money > total and p.xp == xp and j.kind == "truck" and CnR.truckStats(p).runs == 0)
    Database.Execute("DROP TRIGGER skip_stats", {})
  end
  report()
  local paid = math.floor(expected * (1 - cfg.cargo[1].loss / 2))
  total, metres, best = total + paid, metres + j.metres, math.max(best, paid)
  assert(p.money == total and j.kind == "truckback")
  assert(Mock.ui(1, "trucker").open and Mock.ui(1, "trucker").ready, "menu wyskakuje po każdej dostawie")
  local nextRows = list(p)
  assert(#nextRows > 0)
  if count < runs then fire(p, "load", nextRows[1].id) end
end
local stats = CnR.truckStats(p)
assert(stats.runs == runs and stats.metres == metres and stats.earned == total and stats.best == best)
Mock.now = Mock.now + math.ceil(p.job.minTime)
report()
assert(not p.job and p.money == total + cfg.back)
at(q, base, true)
fire(q, "load", list(q)[1].id)
assert(q.job)
Mock.fire(2, "cnr:job:quit")
fire(q, "load", list(q)[1].id)
assert(not q.job and q.money == 0 and CnR.truckStats(q).runs == 0)
-- strata auta: kurs czeka w bazie, stan spada o połowę, nowe auto tylko pieszo u dyspozytora
Mock.now = Mock.now + Config.job.cooldown
at(q, base, true)
fire(q, "load", list(q)[1].id)
local lost = q.job
fire(q, "lost", true)
at(q, base, true)
fire(q, "start", 1)
assert(lost.kind == "truckload" and lost.health == cfg.full, "puste auto bez kary")
loadUp(q)
at(q, lost)
fire(q, "lost", true)
assert(q.job == lost and lost.kind == "trucklost" and lost.health == cfg.full / 2)
fire(q, "lost", true)
fire(q, "state", true, cfg.full)
fire(q, "start", 1)
assert(lost.health == cfg.full / 2 and lost.kind == "trucklost" and q.money == 0)
at(q, base, true)
fire(q, "start", 1)
assert(q.job == lost and lost.kind == "truck" and lost.x == lost.target.x)
fire(q, "lost", false)
assert(lost.kind == "trucklost" and lost.health == cfg.full / 2, "auto, które samo zniknęło, nie psuje ładunku")
Mock.now = Mock.now + cfg.replace
at(q, base, true)
fire(q, "start", 1)
assert(lost.kind == "truck" and lost.health == cfg.full / 2)
Mock.now = Mock.now + cfg.replace
-- auto utknęło, ale jest całe: pieszo u dyspozytora też jest nowe
lost.health = cfg.full
fire(q, "state", false, cfg.full)
Mock.now = Mock.now + cfg.replace
at(q, base)
fire(q, "start", 1)
assert(lost.health == cfg.full, "z auta nie ma wymiany")
at(q, base, true)
fire(q, "start", 1)
assert(q.job == lost and lost.kind == "truck" and lost.health == cfg.full / 2)
arrive(q)
local current = lost.issue
fire(q, "state", false, cfg.full)
at(q, base, true)
fire(q, "start", 1)
assert(lost.issue == current and lost.health == cfg.full / 2, "limit wymiany")
-- śmierć zostawia kurs, areszt i zmiana roli go kończą
q.dead = true
CnR.reset(q)
assert(q.job == lost and lost.kind == "trucklost" and lost.health == cfg.full / 4)
q.dead = false
CnR.reset(q)
assert(not q.job)
-- seria: tylko ładunki na to samo auto
Mock.now = Mock.now + Config.job.cooldown
at(q, base, true)
fire(q, "load", list(q)[1].id)
q.job.kind, q.job.driver = "truckback", Mock.now
for _, row in ipairs(list(q)) do assert(row.van, "bus bierze tylko małe paczki") end
Mock.fire(2, "cnr:job:quit")

-- kontrola: legalny towar jedzie dalej, kontrabanda przepada raz i tylko gdy auto stoi
local crimes = {}
function CnR.addCrime(a, crime) crimes[#crimes + 1] = { a, crime } end
function CnR.sameParty() return false end
function CnR.pairReady() return true end
local cop = Mock.join(3, "cop")
local function carry(key)
  Mock.now = Mock.now + Config.job.cooldown
  at(q, base, true)
  q.level = 10
  for _, row in ipairs(list(q)) do if row.cargo == key and not q.job then fire(q, "load", row.id) end end
  assert(q.job.cargo.key == key)
  q.job.load, q.job.kind = nil, "truck"
  fire(q, "state", true, cfg.full)
end
local function inspect()
  local speed = q.speed
  at(q, q.pos) -- świeże zgłoszenie kierowcy
  fire(q, "state", true, cfg.full)
  q.speed = speed
  at(cop, q.pos, true)
  fire(cop, "inspect")
end
carry("produce")
inspect()
assert(q.job and #crimes == 0 and cop.money == 0)
Mock.fire(2, "cnr:job:quit")
q.inspectedUntil = nil
carry("contraband")
q.speed = cfg.stop + 5
inspect()
assert(q.job, "jadącego nie kontroluje")
q.speed = 0
fire(q, "inspect")
assert(q.job, "cywil nie kontroluje")
inspect()
assert(not q.job and #crimes == 1 and crimes[1][1] == q and cop.money == cfg.inspect.reward)
inspect()
assert(#crimes == 1 and cop.money == cfg.inspect.reward)
assert(crimes[1][2] == Config.crimes.smuggling)
-- donos przy załadunku kontrabandy, ładunek zostaje
carry("contraband")
q.job.load, q.job.kind = { x = q.job.x, y = q.job.y, z = q.job.z }, "truckload"
q.inspectedUntil = nil
inspect() -- przed załadunkiem nie ma czego sprawdzać i kontrola się nie zużywa
assert(q.job.kind == "truckload" and Mock.chat[#Mock.chat].text == CnR.t("pl", "inspect_none"))
local tip = cfg.inspect.tip
cfg.inspect.tip = 1
loadUp(q)
cfg.inspect.tip = tip
assert(#crimes == 2 and q.job.kind == "truck")
inspect()
assert(not q.job and #crimes == 3, "wczesna kontrola chroni załadowaną kontrabandę")
Mock.fire(2, "cnr:job:quit")

Mock.now = Mock.now + Config.job.cooldown
at(q, base, true)
q.level = cfg.cargo[3].level
fire(q, "load", list(q)[3].id)
loadUp(q)
Mock.now = Mock.now + q.job.limit
at(q, q.job)
fire(q, "state", true, 0)
assert(not q.job and q.money == 0)

-- plac w Acter: własne zlecenia, auto z podjazdu placu i zwrot tamże; rozładunek na placu zwraca auto do bazy
local yard = cfg.spots[2]
assert(yard.kind == "yard" and Config.npc.models.yard, "E działa u postaci, przy której staje teleport")
for _, one in ipairs(Config.scenery.yard.people) do assert(one.model ~= Config.npc.models.yard[1], "jeden dyspozytor na placu") end
Mock.now = Mock.now + Config.job.cooldown + 1000
at(q, yard, true)
fire(q, "load", list(q)[1].id)
arrive(q)
assert(q.job and q.job.base == yard and Mock.last(2, "cnr:trucker:spawn")[3] == 2)
for _, bay in ipairs(cfg.yard.lane) do
  assert(CnR.near({ pos = { x = bay[1], y = bay[2], z = cfg.yard.z, at = Mock.now } }, q.job.load, cfg.radius))
end
fire(q, "lost", true)
assert(q.job.kind == "trucklost" and q.job.x == yard.x)
at(q, yard, true)
fire(q, "start", 2)
arrive(q)
assert(q.job.kind == "truckload" and Mock.last(2, "cnr:trucker:spawn")[3] == 2)
-- powrót do gry w głównej bazie: towar czeka tam, a nie na placu
at(q, base, true)
CnR.resumeTruck(q, q.job, Mock.now)
assert(q.job.kind == "truckload" and CnR.distance(base, q.job.load) < cfg.radius)
Mock.fire(2, "cnr:job:quit")
for _, lane in ipairs(cfg.yard.lane) do
  assert(CnR.distance(yard, { x = lane[1], y = lane[2], z = yard.z }) < 20)
end

-- Każda dyspozytornia: E i /trucker u tej samej postaci, załadunek na stanowisku, kursy co najmniej cfg.distance.
assert(#cfg.spots == 5 and #cfg.sites == 5)
for id, spot in ipairs(cfg.spots) do
  local lane = cfg.sites[id].lane
  assert(#lane >= 2 and (id == 1 or spot == Config.places[cfg.sites[id].place] and spot.kind == "yard"))
  Mock.now = Mock.now + Config.job.cooldown + cfg.lease
  at(q, spot, true)
  assert(CnR.truckDesk(q) == spot)
  local rows = list(q)
  for _, row in ipairs(rows) do
    assert(row.metres >= cfg.distance and row.from == (cfg.sites[id].place or 0), "kurs z " .. id)
    assert(row.to ~= cfg.sites[id].place and CnR.t("en", "depot_" .. row.to) ~= "depot_" .. row.to)
  end
  fire(q, "load", rows[1].id)
  local sent = #Mock.sent
  assert(q.job.base == spot and q.job.bay and not q.job.issue)
  arrive(q)
  assert(q.job.issue and Mock.last(2, "cnr:trucker:spawn")[3] == id and #Mock.sent > sent, "wydanie " .. id)
  for _, bay in ipairs(lane) do
    assert(CnR.distance({ x = bay[1], y = bay[2], z = spot.z }, q.job.load) < cfg.radius)
    assert(CnR.distance({ x = bay[1], y = bay[2], z = spot.z }, spot) < cfg.startRadius, "kolejka przy dyspozytorze " .. id)
  end
  Mock.fire(2, "cnr:job:quit")
end

-- Stanowiska: rezerwacja, czas na dojście, pełne stanowiska i kolejka po numerach. Acter ma dwa.
Mock.now = Mock.now + Config.job.cooldown
local drivers = { p, q, Mock.join(4, "civ"), Mock.join(5, "civ"), Mock.join(6, "civ") }
local r, t, u = drivers[3], drivers[4], drivers[5]
for _, a in ipairs(drivers) do a.level, a.job, a.dead = 10, nil, false end
local function said(a, key) -- ile razy, i ostatni tekst
  local start, n, last = CnR.t("pl", key, 0):match("^[^%d]+"), 0, nil
  for _, m in ipairs(Mock.chat) do
    if m.id == a.id and m.text:sub(1, #start) == start then n, last = n + 1, m.text end
  end
  return n, last
end
local function queued(a, number)
  local text = select(2, said(a, "truck_queue"))
  return a.job.queued and a.job.queued.n == number and not a.job.bay and text == CnR.t("pl", "truck_queue", number)
end
local function spawns(a)
  local n = 0
  for _, m in ipairs(Mock.sent) do if m.id == a.id and m.name == "cnr:trucker:spawn" then n = n + 1 end end
  return n
end
local function tick(ms)
  for _, a in ipairs(drivers) do if a.job and a.job.queued then at(a, yard, true) end end
  Mock.run(ms or Config.tick)
end
local function order(a)
  a.cooldowns.job = nil -- przerwa między zleceniami ma własne sprawdzenie wyżej
  at(a, yard, true)
  fire(a, "load", list(a)[1].id)
  assert(a.job, "zlecenie przyjęte")
end
for _, a in ipairs(drivers) do order(a) end
assert(p.job.bay and q.job.bay and p.job.bay ~= q.job.bay, "każdy ma własne stanowisko")
assert(queued(r, 1) and queued(t, 2) and queued(u, 3))
local told = said(t, "truck_queue")
tick(2000)
assert(said(t, "truck_queue") == told, "numer tylko przy zmianie")
assert(spawns(r) == 0)
at(r, yard, true)
fire(r, "start", 2)
assert(queued(r, 1) and r.job.health == cfg.full, "wymiana nie gubi miejsca w kolejce")
-- auto dopiero po podejściu pieszo i nie na gracza
local before = spawns(p)
local bay = p.job.bay
at(p, { x = bay[1], y = bay[2] + cfg.halfWidth + 1, z = yard.z }, false)
Mock.run(Config.tick)
assert(spawns(p) == before, "z auta nie")
at(p, { x = bay[1], y = bay[2], z = yard.z }, true)
Mock.run(Config.tick)
assert(spawns(p) == before and said(p, "truck_step") == 1, "nie na stojącego")
arrive(p)
arrive(p)
Mock.run(2000)
assert(spawns(p) == before + 1 and p.job.issue, "jedno auto na rezerwację")
-- wyjście z gry zwalnia stanowisko, pierwszy w kolejce je dostaje, reszta się przesuwa
arrive(q)
local freed = q.job.bay
q.leaving = true
CnR.reset(q)
q.leaving = nil
tick()
assert(r.job.bay == freed and not r.job.queued and said(r, "truck_bay") > 0)
assert(queued(t, 1) and queued(u, 2))
-- rezygnacja w kolejce zwalnia miejsce
Mock.fire(t.id, "cnr:job:quit")
tick()
assert(not t.job and queued(u, 1))
-- po wydaniu auta stanowisko jest jeszcze cfg.lease zajęte, potem bierze je następny
tick(cfg.lease)
assert(u.job.bay == p.job.bay and not u.job.queued)
order(t)
assert(queued(t, 1))
-- nie przyszedł w 30 s: stanowisko wolne, zlecenie czeka u dyspozytora bez kary
local late = r.job
tick(late.waitUntil - Mock.now - 500)
assert(late.kind == "truckload" and late.bay and queued(t, 1))
tick(1000)
assert(r.job == late and late.kind == "trucklost" and late.health == cfg.full and not late.bay and r.money == 0)
tick()
assert(t.job.bay == freed)
arrive(u)
-- zastawione stanowisko: blocked odkłada je i szuka innego, czas płynie dalej
Mock.fire(p.id, "cnr:job:quit")
Mock.fire(t.id, "cnr:job:quit")
local deadline, first = u.job.waitUntil, u.job.bay
fire(u, "blocked", Mock.last(u.id, "cnr:trucker:spawn")[4])
assert(u.job.bay and u.job.bay ~= first and u.job.waitUntil == deadline and not u.job.issue)
arrive(u)
assert(u.job.issue)
-- śmierć, zmiana roli i odejście z kolejki
order(p)
order(t)
assert(p.job.bay == first or p.job.queued)
tick(cfg.lease)
order(q)
assert(queued(q, 1) or q.job.bay)
for _, a in ipairs(drivers) do if a.job then Mock.fire(a.id, "cnr:job:quit") end end
for _, a in ipairs({ p, q, r }) do order(a) end
assert(queued(r, 1))
at(r, { x = yard.x + cfg.startRadius + 5, y = yard.y, z = yard.z }, true)
Mock.run(Config.tick)
assert(r.job.kind == "trucklost" and not r.job.queued, "odszedł z kolejki")
local dying = p.job
p.dead = true
CnR.reset(p)
p.dead = false
assert(p.job == dying and dying.kind == "trucklost" and not dying.bay and dying.health == cfg.full)
CnR.reset(q) -- tak zaczyna zmiana roli (CnR.setRole)
assert(not q.job)
order(u)
order(t)
assert(u.job.bay and t.job.bay and u.job.bay ~= t.job.bay, "oba stanowiska znowu wolne")
-- podwójna wypłata: jeden kurs, jedna zapłata
arrive(u)
u.job.load, u.job.kind, u.job.target = nil, "truck", { x = u.job.x, y = u.job.y, z = u.job.z }
u.job.x, u.job.y, u.job.z, u.job.minTime = u.job.target.x, u.job.target.y, u.job.target.z, 0
for _ = 1, cfg.unload / 1000 + 4 do
  at(u, u.job)
  fire(u, "state", true, cfg.full)
end
assert(u.job.kind == "truckback" and u.money > 0)
local paid = u.money
for _ = 1, cfg.unload / 1000 + 2 do
  at(u, { x = u.job.x + cfg.radius * 2, y = u.job.y, z = u.job.z })
  fire(u, "state", true, cfg.full)
end
assert(u.money == paid)
for _, a in ipairs(drivers) do if a.job then Mock.fire(a.id, "cnr:job:quit") end end

if not DEFS then return end
-- seria po dostawie na plac w Acter: towar czeka na miejscu, bez ponownego załadunku
local s = Mock.join(9, "civ")
at(s, base, true)
fire(s, "load", list(s)[1].id)
arrive(s)
s.job.kind, s.job.target, s.job.load = "truckback", yard, nil
at(s, yard)
fire(s, "state", true, cfg.full)
fire(s, "load", list(s)[1].id)
assert(s.job.count == 2 and s.job.kind == "truck" and not s.job.load)

dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work",
  "client/main", "client/ui", "client/work")
local action
local offer
function CnR.addAction(fn) if action then offer = fn else action = fn end end -- wejście do auta, potem propozycja kursu
Mock.load("client/trucker")
function CnR.npcAt() end
local n, driver = Client.natives, 0
n.IsAreaOccupied = function(x) return x == cfg.lane[1][1] - cfg.halfLength end
local deleted, passengers = {}, 0
n.GetModelDimensions = function() return -1.5, -5.5, -1.0, 1.5, 5.0, 3.0 end
n.GetGroundZFor3dCoord = function(_, _, z) return true, z - Config.scenery.probe end
n.SetCarOnGroundProperly = function() return true end
n.GetNumberOfPassengers = function() return passengers end
n.DoesVehicleExist = function(h) return not deleted[h] end
n.DeleteCar = function(h) assert(passengers == 0 and driver == 0) deleted[h] = true end
n.WarpCharIntoCar = function(char) driver = char end
n.IsCharInCar = function(char) return char == driver end
n.GetDriverOfCar = function() return driver end
n.WarpCharFromCarToCoord = function() driver = 0 end
Mock.builtin("scriptInit")
CnR.spawned = true
do -- jedna własna ikona na bazę, a przy dyspozytorze koła na wszystkich stanowiskach, tylko dla cywila
  local drawn, xyz, old, role = {}, n.GetCharCoordinates, n.DrawCheckpoint, CnR.state.role
  n.DrawCheckpoint = function(x, y) drawn[x .. " " .. y] = true end
  for id, site in ipairs(cfg.sites) do
    local at = cfg.spots[id]
    n.GetCharCoordinates = function() return at.x + 0.0, at.y + 0.0, at.z + 0.0 end
    local function bays(want)
      drawn = {}
      Mock.run(1500)
      for _, bay in ipairs(site.lane) do
        assert((drawn[(bay[1] + 0.0) .. " " .. (bay[2] + 0.0)] or false) == want, "stanowisko w bazie " .. id)
      end
    end
    CnR.state.role = "civ"; bays(true)
    CnR.state.role = "cop"; bays(false)
  end
  local icons = 0
  for _, c in ipairs(Client.calls) do if c.name == "Game.ChangeBlipSprite" and c.args[2] == cfg.sprite then icons = icons + 1 end end
  assert(icons == #cfg.spots, "ikony baz")
  do -- zarezerwowane stanowisko jest zielone, a koniec kursu je czyści
    local green = {}
    n.GetCharCoordinates = function() return base.x + 0.0, base.y + 0.0, base.z + 0.0 end
    n.DrawCheckpoint = function(x, y, _, _, red) green[x .. " " .. y] = red == 0 end
    local mine = (cfg.lane[2][1] + 0.0) .. " " .. (cfg.lane[2][2] + 0.0)
    CnR.state.role = "civ"
    Mock.fire(0, "cnr:trucker:bay", 1, 2)
    Mock.run(1500)
    assert(green[mine])
    Mock.fire(0, "cnr:job", "", 0, 0, 0)
    Mock.run(1500)
    assert(green[mine] == false)
  end
  n.GetCharCoordinates, n.DrawCheckpoint, CnR.state.role = xyz, old, role
end
Mock.fire(0, "cnr:trucker:spawn", 1, "BURRITO", 1, 1)
Mock.run(500)
assert(Client.count(Client.sent, "cnr:trucker:blocked") == 1 and Client.count(Client.calls, "Game.CreateCar") == 0)
Mock.fire(0, "cnr:trucker:spawn", 2, "BURRITO", 1, 2)
Mock.run(1500)
assert(Client.count(Client.calls, "Game.LockCarDoors") == 1)
local created, call = Client.count(Client.calls, "Game.CreateCar")
assert(created == 1 and call.args[2] == cfg.lane[2][1] and call.args[5] == true and driver ~= 0)
assert(Client.count(Client.sent, "cnr:trucker:state") > 0)
driver = 0
action().run()
assert(driver == 1, "właściciel wraca przez E")
do
  local xyz, role, char = n.GetCharCoordinates, CnR.state.role, n.IsCharInAnyCar
  local base = cfg.spots[1]
  n.GetCharCoordinates = function() return base.x + 0.0, base.y + 0.0, base.z + 0.0 end
  n.IsCharInAnyCar = function() return false end
  CnR.state.role = "civ"
  assert(not offer(), "bez propozycji")
  Mock.fire(0, "cnr:trucker:first", 60000, 300)
  offer().run()
  assert(Client.count(Client.sent, "cnr:trucker:first") == 1)
  Mock.now = Mock.now + 60000
  assert(not offer(), "propozycja znika sama")
  n.GetCharCoordinates, n.IsCharInAnyCar, CnR.state.role = xyz, char, role
end
driver = 9
Mock.run(Config.pos.interval + 500)
assert(not select(2, Client.count(Client.sent, "cnr:trucker:state")).args[1])
assert(select(2, Client.count(Client.calls, "Game.FreezeCarPosition")).args[2])
driver = 1
Mock.fire(0, "cnr:job", "", 0, 0, 0)
assert(driver == 0 and Client.count(Client.calls, "Game.DeleteCar") == 1)
Mock.fire(0, "cnr:trucker:spawn", 2, "MULE", 1, 3)
Mock.run(500)
n.IsCarDead = function() return true end
Mock.run(Config.pos.interval + 500)
assert(Client.count(Client.sent, "cnr:trucker:lost") == 1 and Client.count(Client.sent, "cnr:job:quit") == 0)
assert(select(2, Client.count(Client.sent, "cnr:trucker:lost")).args[1] == true)
n.IsCarDead = function() return false end
Mock.fire(0, "cnr:trucker:spawn", 1, "MULE", 2, 4, Config.company.colours[1])
Mock.run(500)
assert(select(2, Client.count(Client.calls, "Game.ChangeCarColour")).args[2] == Config.company.colours[1])
assert(select(2, Client.count(Client.calls, "Game.CreateCar")).args[2] == cfg.yard.lane[1][1])
passengers = 1
Mock.fire(0, "cnr:trucker:spawn", 2, "MULE", 2, 5)
Mock.run(500)
assert(Client.count(Client.calls, "Game.CreateCar") == 3)
passengers = 0
Mock.run(Config.pos.interval + 500)
n.IsCarInWater = function() return true end
Mock.fire(0, "cnr:trucker:spawn", 2, "MULE", 2, 6)
Mock.run(1500)
assert(Client.count(Client.sent, "cnr:trucker:lost") == 2)
n.IsCarInWater = function() return false end
n.GetCarRoll = function() return 180.0 end
Mock.fire(0, "cnr:trucker:spawn", 2, "MULE", 2, 7)
Mock.run(cfg.overturned + 2000)
assert(Client.count(Client.sent, "cnr:trucker:lost") == 3)
n.GetModelDimensions = function() return -1, -cfg.halfLength, -1, 1, 5, 3 end
Mock.fire(0, "cnr:trucker:spawn", 2, "MULE", 2, 8)
Mock.run(500)
assert(Client.count(Client.calls, "Game.CreateCar") == 6, "długie auto też wyjeżdża")
n.GetModelDimensions = function() return -1, -3, -1, 1, 3, 3 end
n.IsCarModel = function() return true end
Mock.fire(0, "cnr:trucker:spawn", 2, "MULE", 2, 9, 27, "mule", 640, 32, -1, -1, -1)
Mock.run(500)
local health = select(2, Client.count(Client.calls, "Game.SetCarHealth"))
assert(health.args[2] == 640 and CnR.privateKey(health.args[1]) == "mule")
assert(select(2, Client.count(Client.calls, "Game.ChangeCarColour")).args[3] == 32)
Mock.fire(0, "cnr:trucker:spawn", 2, "MULE", 2, 9)
Mock.run(500)
assert(Client.count(Client.calls, "Game.CreateCar") == 7)
deleted[health.args[1]] = true
Mock.run(Config.pos.interval + 500)
assert(select(2, Client.count(Client.sent, "cnr:trucker:lost")).args[1] == false, "zniknięcie to nie wrak")
Mock.builtin("resourceStop", "cnr")
Mock.run(500)
assert(Client.count(Client.calls, "Game.DeleteCar") == 6)
