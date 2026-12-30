-- Panel testowy: tylko administrator, działanie akcji, znaczniki w bazie. Tylko nick1 jest w admins.txt.
local admin, realOpen = "nick1", io.open
io.open = function(name, ...)
  if name ~= "admins.txt" then return realOpen(name, ...) end
  return { lines = function() return string.gmatch(admin, "%S+") end, close = function() end }
end
local logs = {}
Console.Log = function(text) logs[#logs + 1] = text end

local function start(dev)
  Mock.subs, Mock.threads = {}, {}
  local files = {}
  local meta = assert(realOpen(ROOT .. "/resources/cnr/meta.xml")):read("a")
  for side, file in meta:gmatch('type="(%a+)" src="([%w_/]+)%.lua"') do
    if side ~= "client" then files[#files + 1] = file end
  end
  local backup = { ["server/backup"] = true }
  for _, file in ipairs(files) do
    if not backup[file] then Mock.load(file) end
    if file == "shared/config" then Config.dev = dev end
  end
end

start(false)
assert(not Mock.subs["cnr:dev:self"], "bez dev nikt nie podnosi się sam") -- panel sprawdza nick, więc działa i bez dev
local function join(id)
  Database.Execute("INSERT INTO accounts (id, name, rockstar_id, salt, hash, money, created_at, seen_at) VALUES (?, ?, '', '', '', 0, 0, 0)",
    { id, "nick" .. id })
  return Mock.join(id, "civ", 0.0)
end
local a, b = join(1), join(2)
local function test(from, action, who, value, heading)
  Mock.now = Mock.now + 200
  Mock.fire(from.id, "cnr:test", action, who.id, tostring(value or ""), heading or 0)
  return Mock.chat[#Mock.chat].text
end
local DONE, FAILED = CnR.t("pl", "test_done"), CnR.t("pl", "test_failed")
local function db(p, column) return Database.Select("SELECT " .. column .. " AS v FROM accounts WHERE id = ?", { p.account })[1].v end

-- zwykły gracz niczego nie zrobi i nie dostaje danych panelu
for _, action in ipairs({ "money", "mark", "god", "event", "level" }) do
  assert(test(b, action, b, 5) == CnR.t("pl", "admin_no"))
end
Mock.run(6000)
assert(b.money == 0 and b.level == 1 and not b.god and not Mock.ui(2, "test") and #Mock.ui(1, "test").marks == 0)
assert(#Mock.ui(1, "test").players == 2 and Mock.ui(1, "test").me == 1 and #Mock.ui(1, "test").events >= 8)

-- kasa, poziom, gwiazdki, rola: na sobie i na innym
assert(test(a, "money", b, 1000) == DONE and b.money == 1000 and db(b, "money") == 1000 and a.money == 0)
assert(test(a, "money", b, 0) == DONE and b.money == 0 and db(b, "money") == 0)
assert(test(a, "money", b, "1.5") == FAILED and test(a, "money", b, "x") == FAILED and b.money == 0)
assert(test(a, "cash", a, 500) == DONE and a.loot == 500)
assert(test(a, "level", a, 10) == DONE and a.level == 10 and db(a, "xp") == CnR.xpFor(10) and a.money == 0)
assert(test(a, "level", a, 1) == DONE and a.level == 1 and test(a, "level", a, Config.maxLevel + 1) == FAILED)
assert(test(a, "stars", a, 4) == DONE and a.stars == 4 and a.bounty == 4)
assert(test(a, "stars", a, 2) == DONE and a.stars == 2 and test(a, "stars", a, 9) == FAILED)
assert(test(a, "role", a, "cop") == DONE and a.role == "cop" and a.stars == 0 and test(a, "stars", a, 1) == FAILED)
assert(test(a, "role", a, "boss") == FAILED and test(a, "role", a, "civ") == DONE)

-- bez gwiazdek: czyści, blokuje nowe, drugi raz włącza z powrotem
test(a, "stars", a, 3)
a.loot = 70
assert(test(a, "nowanted", a) == DONE and a.stars == 0 and a.bounty == 0 and a.loot == 70)
CnR.addCrime(a, Config.crimes.murder, true)
assert(a.stars == 0 and test(a, "stars", a, 2) == FAILED)
assert(test(a, "nowanted", a) == DONE and test(a, "stars", a, 2) == DONE and a.stars == 2)

-- więzienie i przerwy; wyciszenie zostaje
CnR.jail(b, 30000)
b.cooldowns.mute = Mock.now + 90000
assert(test(a, "kill", b) == FAILED and not Mock.last(2, "cnr:test:do"))
assert(test(a, "bring", b) == FAILED, "z więzienia najpierw wypuścić")
assert(test(a, "reset", b) == DONE and not CnR.jailed(b) and CnR.muted(b))

-- stan i rzeczy idą do klienta wybranego gracza
assert(test(a, "god", b) == DONE and b.god and Mock.last(2, "cnr:test:do")[1] == "god")
CnR.setDead(b, true)
test(a, "heal", b)
assert(Mock.last(2, "cnr:med:revived"))
Mock.fire(2, "cnr:med:up")
assert(not b.dead)
assert(test(b, "car", b, "adder") == CnR.t("pl", "admin_no") and not Mock.last(2, "cnr:car:spawn"))
for key, car in pairs(Config.cars) do
  assert(test(a, "car", a, key) == DONE)
  local spawn = Mock.last(1, "cnr:car:spawn")
  assert(spawn[1] == car.model and spawn[2] == -2 and spawn[3] == "", key)
end
assert(test(a, "car", a, "czolg") == FAILED and test(a, "weapon", a, "all") == DONE and test(a, "weapon", a, "x") == FAILED)

-- znacznik: baza, log z gotową linią, dane panelu
Mock.now = Mock.now + 1000
Mock.fire(1, "cnr:pos", 10.0, 20.0, 5.0, true)
logs = {}
assert(test(a, "mark", a, 'dziura "A" {FF0000}', 90) == DONE)
local line = assert(logs[1]:match("^%[TEST%] znacznik 1: (.*)$"), logs[1])
local mark = assert(load("return {" .. line .. "}", "mark", "t", {}))()[1]
assert(mark.kind == 'dziura "A" FF0000' and mark.x == 10.0 and mark.heading == 90.0)
assert(Mock.ui(1, "test").marks[1].y == 20.0)

-- teleport: dopiero po zgłoszeniu klienta, raz
Mock.now = Mock.now + 60000
Mock.fire(1, "cnr:pos", 300.0, 20.0, 5.0, true)
Mock.sent = {}
assert(test(a, "tomark", a, 1) == DONE and a.pos.x == 300.0 and Mock.last(1, "cnr:test:load")[1] == 10.0)
Mock.now = Mock.now + 1000
Mock.fire(2, "cnr:test:ready")
assert(not Mock.last(1, "cnr:test:go") and not Mock.last(2, "cnr:test:go"))
Mock.fire(1, "cnr:test:ready")
assert(a.pos.x == 10.0 and Mock.last(1, "cnr:test:go")[4] == 90)
Mock.sent, Mock.now = {}, Mock.now + 1000
Mock.fire(1, "cnr:test:ready")
assert(not Mock.last(1, "cnr:test:go"))
assert(test(a, "coords", a, "1 2 3") == DONE and test(a, "coords", a, "1 2") == FAILED and test(a, "coords", a, "1 2 nan") == FAILED
  and test(a, "coords", a, "1 2 99999") == FAILED and test(a, "goto", a) == FAILED)
Mock.fire(1, "cnr:pos", 10.0, 20.0, 5.0, true)
assert(test(a, "bring", b) == DONE and Mock.last(2, "cnr:test:load")[1] == 10.0)

-- długi polski opis wchodzi w całości
assert(test(a, "mark", a, ("ż"):rep(60)) == DONE and #Mock.ui(1, "test").marks == 2 and test(a, "unmark", a, 2) == DONE)
assert(test(a, "mark", a, ("x"):rep(241)) ~= DONE or #Mock.ui(1, "test").marks == 1)

-- obława zakończona z panelu: bez nagrody dla uciekającego i bez kolejnego zdarzenia zaraz po niej
local function manhunt()
  CnR.stopActivity() Mock.run(1100)
  a.stars, a.dead, a.cooldowns.manhunt, b.role = 0, false, nil, "cop"
  for id = 1, 2 do Mock.fire(id, "cnr:pos", 10.0, 20.0, 5.0, true) end
  a.movedAt = Mock.now
  assert(test(a, "event", a, "manhunt") == DONE)
end
manhunt()
assert(test(a, "stop", a) == DONE)
Mock.run(2500)
assert(not select(2, CnR.activityKinds()), "po odwołanej ofercie nic od razu nie rusza")
manhunt()
Mock.fire(1, "cnr:manhunt")
assert(CnR.runner == a)
local loot, xp = a.loot, a.xp
assert(test(a, "stop", a) == DONE)
Mock.run(1100)
assert(not CnR.runner and a.loot == loot and a.xp == xp)
b.role = "civ"

-- każde zdarzenie, które ruszy, da się zakończyć przed czasem
local started = 0
for _, kind in ipairs((CnR.activityKinds())) do
  Mock.now = Mock.now + 100
  for id = 1, 2 do Mock.fire(id, "cnr:pos", 10.0, 20.0, 5.0, true) end
  a.movedAt, b.movedAt = Mock.now, Mock.now
  if test(a, "event", a, kind) == DONE then
    started = started + 1
    assert(select(2, CnR.activityKinds()) == kind and test(a, "event", a, "bank") == FAILED, kind)
    assert(test(a, "stop", a) == DONE)
    Mock.run(1100)
    assert(select(2, CnR.activityKinds()) ~= kind, "nie skończyło się: " .. kind)
    CnR.stopActivity() Mock.run(1100)
  else print("nie ruszyło w teście: " .. kind) end
end
assert(started >= 6, started)

-- po restarcie znaczniki zostają; usunięcie jest trwałe
start(true)
a = Mock.join(1, "civ", 0.0)
Mock.run(6000)
assert(#Mock.ui(1, "test").marks == 1)
assert(test(a, "unmark", a, 7) == FAILED and test(a, "unmark", a, 1) == DONE)
assert(#Database.Select("SELECT * FROM test_marks", {}) == 0 and #Mock.ui(1, "test").marks == 0)
