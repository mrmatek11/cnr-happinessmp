-- Baza, konto, role, kasa i XP na prawdziwym SQLite.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "server/core", "server/sha256", "server/data")

local function sha(text, hex) assert(CnR.sha256(text) == hex, "sha256 dla " .. #text .. " bajtów") end
sha("", "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
sha("abc", "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
sha("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq",
  "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1")
sha(("abcdefghij"):rep(100), "c49bba59ccc72847b869b364a909a52606e91412eccdc570032df23b181fdfa9") -- policzone hashlib

local chase = false
CnR.inChase = function() return chase end
local resets = 0
CnR.onReset(function() resets = resets + 1 end)

local names = {}
Player.GetName = function(id) return names[id] or ("nick" .. id) end

local function wait(ms) Mock.now = Mock.now + (ms or 1000) end
local function join(id, name)
  names[id] = name
  Mock.fire(id, "cnr:join", "rs" .. id, "pl")
  return CnR.players[id]
end
local function auth(id, action, password)
  wait()
  Mock.fire(id, "cnr:auth", action, password)
end
local function said(id, key, ...)
  local text = CnR.t("pl", key, ...)
  for i = #Mock.chat, 1, -1 do
    local m = Mock.chat[i]
    if m.id == id then return m.text == text end
  end
  return false
end
local function heard(id, key, ...)
  local text = CnR.t("pl", key, ...)
  for _, m in ipairs(Mock.chat) do
    if m.id == id and m.text == text then return true end
  end
  return false
end
local function leave(id) Mock.builtin("playerDisconnect", id, "x", 0) end
local function row(name) return Database.Select("SELECT * FROM accounts WHERE name = ?", { name })[1] end

-- poziomy i limit policji
assert(CnR.levelFor(0) == 1 and CnR.levelFor(499) == 1 and CnR.levelFor(500) == 2 and CnR.levelFor(1500) == 3)
assert(CnR.levelFor(10 ^ 9 // 1) == Config.maxLevel)
assert(CnR.canBeCop(0, 1) and not CnR.canBeCop(1, 2) and not CnR.canBeCop(1, 5) and CnR.canBeCop(1, 6))

-- rejestracja
local a = join(1, "Ala")
auth(1, "register", "12345")
assert(not a.account and said(1, "auth_length", 6, 32))
auth(1, "register", ("x"):rep(33))
assert(not a.account)
auth(1, "register", "secret1")
assert(a.account and a.money == 500 and a.xp == 0 and a.level == 1 and a.stars == 0 and a.role == nil)
assert(heard(1, "auth_created", "Ala") and said(1, "role_hint"))
local state = Mock.last(1, "cnr:state")
assert(state[1] == "" and state[2] == 500)
local r = row("ala")
assert(r.name == "Ala" and r.hash ~= "secret1" and #r.hash == 64 and #r.salt == 32)
auth(1, "login", "secret1")
assert(said(1, "auth_already"))

-- ta sama nazwa: inne wielkości liter, konto w użyciu
local b = join(2, "ALA")
auth(2, "register", "other12")
assert(not b.account and said(2, "auth_exists"))
auth(2, "login", "secret1")
assert(not b.account and said(2, "auth_in_use"), "jedno konto, jedna sesja")

-- kasa
assert(CnR.addMoney(a, 100) and a.money == 600 and row("Ala").money == 600)
assert(not CnR.addMoney(a, -601) and a.money == 600 and row("Ala").money == 600, "kasa poniżej zera")
assert(not CnR.addMoney(a, 1.5) and row("Ala").money == 600)
assert(CnR.addMoney(a, -600) and a.money == 0 and row("Ala").money == 0)
assert(not CnR.addMoney(b, 100), "bez konta")
assert(Mock.last(1, "cnr:state")[2] == 0)

CnR.addXp(a, 499)
assert(a.level == 1)
CnR.addXp(a, 1)
assert(a.level == 2 and row("Ala").xp == 500 and said(1, "level_up", 2))

assert(CnR.addCar(a, "futo") and not CnR.addCar(a, "futo") and CnR.addCar(a, "comet"))
local cars = CnR.carsOf(a)
assert(#cars == 2 and cars[1].car_key == "futo" and cars[2].id)

-- rola
local function pick(id, role) wait(); Mock.fire(id, "cnr:role:pick", role) end
pick(1, "civ")
assert(a.role == nil and said(1, "not_in_base"))
local s = Config.spawn
wait(); Mock.fire(1, "cnr:pos", s.x, s.y, s.z, true)
a.stars = 1; pick(1, "civ")
assert(a.role == nil and said(1, "role_wanted"))
a.stars, chase = 0, true; pick(1, "civ")
assert(a.role == nil and said(1, "role_chase"))
chase, a.job = false, {}; pick(1, "civ")
assert(a.role == nil and said(1, "role_job"))
a.job = nil
wait(); Mock.fire(1, "cnr:pos", s.x, s.y, s.z, true)
pick(1, "cop")
assert(a.role == "cop" and resets == 1 and Mock.last(1, "cnr:role")[1] == "cop" and Mock.last(1, "cnr:state")[1] == "cop")
assert(a.money == 0 and a.xp == 500, "zmiana roli nic nie daje")
pick(1, "cop")
assert(said(1, "role_same", "Policjant") and resets == 1)
local c = join(3, "Ola")
auth(3, "register", "secret3")
wait(); Mock.fire(3, "cnr:pos", s.x, s.y, s.z, true)
pick(3, "cop")
assert(c.role == nil and said(3, "role_cop_full"), "limit policji")

-- cooldowny i gwiazdki przetrwają ponowne wejście
a.cooldowns.robbery = Mock.now + 100000
a.stars, a.bounty, a.loot = 2, 1, 999
leave(1)
assert(row("Ala").stars == 2 and row("Ala").cash == 999)
auth(2, "login", "secret1") -- konto wolne po wyjściu
assert(b.account and b.stars == 2 and b.role == "civ" and b.lastCrimeAt == Mock.now and b.bounty == 1 and b.loot == 999)
assert(row("Ala").cash == 0, "gotówka jest w ręku, więc awaria jej nie podwoi")
assert(b.cooldowns.robbery and b.money == 0 and b.level == 2 and heard(2, "auth_welcome", "ALA"))
assert(Mock.last(2, "cnr:role")[1] == "civ")

-- bank: tylko na miejscu i bez gwiazdek, wpłata raz
local function bank() wait(); Mock.fire(2, "cnr:bank") end
bank()
assert(said(2, "bank_where") and b.loot == 999)
wait(); Mock.fire(2, "cnr:pos", s.x, s.y, s.z, true)
bank()
assert(said(2, "bank_wanted") and b.loot == 999)
b.stars, b.bounty = 0, 0
bank(); bank()
assert(b.loot == 0 and b.money == 999 and row("Ala").money == 999 and said(2, "bank_empty"))

-- więzienie trwa także po ponownym wejściu
local jailed
CnR.jail = function(player, ms) jailed = ms end
b.cooldowns.jail = Mock.now + 20000
leave(2)
join(2, "ALA")
auth(2, "login", "secret1")
assert(jailed == 19000)
leave(2)

-- blokada IP po złych hasłach; ten sam komunikat dla braku konta
local d = join(4, "nobody")
auth(4, "login", "secret1")
assert(said(4, "auth_wrong"))
leave(4)
d = join(4, "Ala")
for _ = 2, Config.account.tries do
  auth(4, "login", "badpass")
  assert(said(4, "auth_wrong"))
end
auth(4, "login", "secret1")
assert(not d.account and said(4, "auth_locked"), "blokada po błędach")
leave(4)
d = join(4, "Ala")
auth(4, "login", "secret1")
assert(not d.account, "ponowne wejście nie zdejmuje blokady")
wait(Config.account.lockTime)
auth(4, "login", "secret1")
assert(d.account, "po czasie wolno")

-- wyjście rannego: gotówka z ręki przepada jak w szpitalu
d.loot, d.dead = 400, true
leave(4)
assert(row("Ala").cash == 0)

-- nowe konta z jednego IP: najwyżej newPerIp
Player.GetIP = function() return "10.9.9.9" end
for i = 1, Config.account.newPerIp + 1 do
  local fresh = join(20 + i, "fresh" .. i)
  auth(20 + i, "register", "secret9")
  assert((fresh.account ~= nil) == (i <= Config.account.newPerIp), "konto " .. i)
end
wait(Config.account.newWindow)
auth(20 + Config.account.newPerIp + 1, "register", "secret9")
assert(CnR.players[20 + Config.account.newPerIp + 1].account)

-- stojący policjant zwalnia miejsce w limicie; z 3 graczami wolno mieć jednego
for id in pairs(CnR.players) do if id < 20 then leave(id) end end
local cop, next = CnR.players[21], CnR.players[22]
CnR.players[24], chase = nil, false
wait(10000); Mock.fire(21, "cnr:pos", s.x, s.y, s.z, true); Mock.fire(22, "cnr:pos", s.x, s.y, s.z, true)
pick(21, "cop"); cop.movedAt = Mock.now
pick(22, "cop")
assert(cop.role == "cop" and not next.role)
wait(Config.police.afk); Mock.fire(22, "cnr:pos", s.x, s.y, s.z, true)
pick(22, "cop")
assert(next.role == "cop")
