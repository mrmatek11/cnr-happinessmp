-- Baza, konto, role, kasa i XP na prawdziwym SQLite.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_progress", "server/core", "server/sha256")
-- baza z pierwszej paczki: bez koloru auta
Database.Execute([[CREATE TABLE cars (id INTEGER PRIMARY KEY, account_id INTEGER NOT NULL, car_key TEXT NOT NULL,
  UNIQUE (account_id, car_key))]], {})
Database.Execute("INSERT INTO cars (account_id, car_key) VALUES (999, 'blista')", {})
Mock.load("server/data", "server/role", "server/account")
assert(Database.Select("SELECT health FROM cars WHERE account_id = 999 AND car_key = 'blista'", {})[1].health == -1,
  "stara baza: kolumna stanu dodana, auto sprawne")
Database.Execute("DELETE FROM cars WHERE account_id = 999", {})

Config.levelReward = 0 -- saldo testujemy niezależnie od awansów
local mates, ups = {}, {}
CnR.mates = function() return mates end
CnR.levelUp = function(p, level) ups[#ups + 1] = p.id .. ":" .. level end
CnR.enterProgress = function(p) p.entered = (p.entered or 0) + 1 end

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
assert(CnR.levelFor(0) == 1 and CnR.levelFor(99) == 1 and CnR.levelFor(100) == 2 and CnR.levelFor(1000) == 5)
for level = 1, Config.maxLevel do assert(CnR.levelFor(CnR.xpFor(level)) == level) end
assert(CnR.levelFor(10 ^ 9 // 1) == Config.maxLevel)
assert(CnR.canBeCop(0, 1) and not CnR.canBeCop(1, 2) and not CnR.canBeCop(1, 5) and CnR.canBeCop(1, 6))

-- rejestracja
local a = join(1, "Ala")
auth(1, "register", "12345")
assert(not a.account and said(1, "auth_length", 6, 32))
auth(1, "register", ("x"):rep(33))
assert(not a.account)
auth(1, "register", "secret1")
assert(a.account and a.money == 500 and a.xp == 0 and a.level == 1 and a.stars == 0 and a.role == "civ")
assert(heard(1, "auth_created", "Ala") and heard(1, "role_hint") and said(1, "starter_hint"))
local state = Mock.last(1, "cnr:state")
assert(state[1] == "civ" and state[2] == 500 and state[7] == 0)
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
local threshold, name = Config.moneyLog, a.name
Config.moneyLog, a.name, Mock.log = 100, "Al\n\ra\0", nil
assert(CnR.addMoney(a, 99) and not Mock.log)
assert(CnR.addMoney(a, -99) and not Mock.log)
assert(CnR.addMoney(a, 100) and a.money == 600 and row("Ala").money == 600)
assert(Mock.log == "[cnr] konto=Ala zmiana=+100 saldo=600")
Mock.log = nil
assert(not CnR.addMoney(a, -601) and a.money == 600 and row("Ala").money == 600, "kasa poniżej zera")
assert(not CnR.addMoney(a, 1.5) and row("Ala").money == 600)
assert(not Mock.log)
assert(CnR.addMoney(a, -600) and a.money == 0 and row("Ala").money == 0)
assert(Mock.log == "[cnr] konto=Ala zmiana=-600 saldo=0")
Config.moneyLog, a.name = threshold, name
assert(not CnR.addMoney(b, 100), "bez konta")
assert(Mock.last(1, "cnr:state")[2] == 0)

CnR.addXp(a, 99)
assert(a.level == 1 and #ups == 0)
CnR.addXp(a, 401)
assert(a.level == 3 and row("Ala").xp == 500 and table.concat(ups, " ") == "1:2 1:3", "każdy poziom ma nagrodę")

-- ekipa: część XP tylko dla tych obok, bez dalszego podziału
b.account, b.xp, b.level, b.money, mates = 999, 0, 1, 0, { b }
Database.Execute([[INSERT INTO accounts (id, name, rockstar_id, salt, hash, money, created_at, seen_at)
  VALUES (999, 'kolega', '2', '', '', 0, 0, 0)]], {})
CnR.addXp(a, 100)
assert(b.xp == 0, "bez pozycji nic")
CnR.allowTeleport(a, 0, 0, 0); CnR.allowTeleport(b, Config.party.shareDistance - 1, 0, 0)
CnR.addXp(a, 100)
assert(b.xp == 100 * Config.party.share and a.xp == 700)
CnR.addXp(a, 100, true)
assert(b.xp == 100 * Config.party.share, "own nie dzieli")
b.dead = true; CnR.addXp(a, 100); b.dead = false
assert(b.xp == 100 * Config.party.share)
b.account, mates, a.pos, b.pos = nil, {}, nil, nil

assert(CnR.addCar(a, "futo", 5) and not CnR.addCar(a, "futo", 6) and CnR.addCar(a, "comet", 0))
local cars = CnR.carsOf(a)
assert(#cars == 2 and cars[1].car_key == "futo" and cars[1].colour == 5)
assert(CnR.removeCar(a, "comet") and not CnR.removeCar(a, "comet") and #CnR.carsOf(a) == 1)
CnR.sendCars(a)
assert(Mock.ui(1, "cars").list[1].key == "futo" and Mock.ui(1, "cars").slots == CnR.carSlots(a))

-- rola
local function pick(id, role) wait(); Mock.fire(id, "cnr:role:pick", role) end
pick(1, "cop")
assert(a.role == "civ" and said(1, "not_in_base"))
local s = Config.spawn
wait(); Mock.fire(1, "cnr:pos", s.x, s.y, s.z, true)
a.stars = 1; pick(1, "cop")
assert(a.role == "civ" and said(1, "role_wanted"))
a.stars, chase = 0, true; pick(1, "cop")
assert(a.role == "civ" and said(1, "role_chase"))
chase, a.job = false, {}; pick(1, "cop")
assert(a.role == "civ" and said(1, "role_job"))
a.job = nil
wait(); Mock.fire(1, "cnr:pos", s.x, s.y, s.z, true)
pick(1, "cop")
assert(a.role == "cop" and resets == 1 and Mock.last(1, "cnr:role")[1] == "cop" and Mock.last(1, "cnr:state")[1] == "cop")
assert(a.money == 0 and a.xp == 900, "zmiana roli nic nie daje")
assert(Mock.last(1, "cnr:role")[2] == Config.skins.cop[1].model)
pick(1, "cop")
assert(said(1, "role_same", "Policjant") and resets == 1)

-- poziom służby rośnie tylko z pracy, osobno dla każdej roli, i zostaje po zmianie roli
local xp, level = a.xp, a.level
CnR.addXp(a, 50, true)
assert(a.rankXp == 0 and CnR.rankOf(a) == 1, "premia nie podnosi poziomu służby")
CnR.addXp(a, 50)
assert(a.rankXp == 50 and CnR.rankOf(a) == 2 and said(1, "rank_up", 2) and a.xp == xp + 100)
local sent = Mock.last(1, "cnr:state")
assert(sent[7] == 2 and sent[8] == 50)
CnR.setRole(a, "med")
assert(CnR.rankOf(a) == 1 and a.rankXp == 0 and a.xp == xp + 100, "każda służba ma swój poziom, XP konta zostaje")
CnR.setRole(a, "civ")
assert(CnR.rankOf(a) == a.level and Mock.last(1, "cnr:state")[7] == 0)
CnR.setRole(a, "cop")
assert(CnR.rankOf(a) == 2, "powrót do policji oddaje poziom")
Database.Execute("DELETE FROM role_xp", {})
a.xp, a.level, a.rankXp, resets = xp, level, 0, 1
Database.Execute("UPDATE accounts SET xp = ? WHERE id = ?", { xp, a.account })

-- stroje: poziom, kasa, zapis osobno dla roli
local function skin(id) wait(); Mock.fire(1, "cnr:pos", s.x, s.y, s.z, true); Mock.fire(1, "cnr:skin", id) end
skin(#Config.skins.cop + 1); skin(4)
assert(a.skin == 1 and said(1, "low_rank", 8))
CnR.setXp(a, a.xp) -- zapisuje też poziom służby
Database.Execute("UPDATE role_xp SET xp = ?", { CnR.xpFor(2, Config.rankXp) }) CnR.loadRank(a)
skin(2)
assert(a.skin == 2 and Mock.last(1, "cnr:role")[2] == Config.skins.cop[2].model and Mock.ui(1, "skin").id == 2)
pick(1, "civ")
assert(a.skin == 1)
skin(3)
assert(a.skin == 1 and said(1, "no_money"))
CnR.addMoney(a, 100); a.stars = 1; skin(3)
assert(a.skin == 1 and a.money == 100 and said(1, "skin_wanted"))
a.stars = 0; skin(3); skin(3)
assert(a.skin == 3 and a.money == 0)
wait(); Mock.fire(1, "cnr:role:pick", "cop")
assert(a.role == "cop" and a.skin == 2, "służba pamięta swój strój")

-- komisariat: rola policjanta, mundur i broń służbowa bez wracania do bazy
local station
for _, place in ipairs(Config.places) do if place.kind == "police" then station = place end end
local function go(p) wait(600000); Mock.fire(1, "cnr:pos", p.x, p.y, p.z, true) end
go(station); Mock.sent = {}
Mock.fire(1, "cnr:gear")
assert(Mock.last(1, "cnr:role")[1] == "cop" and said(1, "gear_done"))
wait(); Mock.fire(1, "cnr:gear")
assert(said(1, "wait"), "broń nie co chwilę")
wait(); Mock.fire(1, "cnr:skin", 1)
assert(a.skin == 1)
wait(); Mock.fire(1, "cnr:skin", 2)
assert(a.skin == 2)
pick(1, "med")
assert(a.role == "cop" and said(1, "not_in_base"), "medykiem zostaje się w bazie")
pick(1, "civ")
assert(a.role == "civ")
Mock.sent = {}; wait(); Mock.fire(1, "cnr:gear")
assert(not Mock.last(1, "cnr:role") and said(1, "wrong_role"))
go(station) -- stara pozycja jest nieważna
pick(1, "cop")
assert(a.role == "cop" and a.skin == 2)
go({ x = station.x + 100, y = station.y, z = station.z })
wait(Config.police.gearCooldown); Mock.fire(1, "cnr:pos", station.x + 100, station.y, station.z, true)
Mock.fire(1, "cnr:gear")
assert(said(1, "not_in_base"))
go(s)

-- kupiona broń zostaje na koncie i działa tylko u cywila; policjant ma służbową według poziomu
CnR.addWeapon(a, "uzi", 30); CnR.addWeapon(a, "uzi", 30); CnR.addWeapon(a, "nie-ma", 1)
a.guns = nil -- wczytanie stanu z bazy
Mock.sent = {}
skin(1)
local function arms(rank)
  a.rankXp = CnR.xpFor(rank, Config.rankXp)
  assert(CnR.rankOf(a) == rank)
  Mock.sent = {}
  CnR.dress(a)
  local last = Mock.last(1, "cnr:weapon:give")
  return last and last[1]
end
assert(a.skin == 1 and not arms(1), "policjant nie dostaje broni cywila")
local vests = Config.police.vests
wait(Config.police.gearCooldown); Mock.fire(1, "cnr:pos", s.x, s.y, s.z, true)
Mock.fire(1, "cnr:gear")
assert(Mock.last(1, "cnr:vest")[1] == vests[1].armour, "kamizelka z bronią służbową")
Mock.sent = {}; CnR.dress(a)
assert(not Mock.last(1, "cnr:vest"), "przebranie nie odnawia kamizelki")
a.rankXp = CnR.xpFor(vests[2].rank, Config.rankXp)
wait(Config.police.gearCooldown); Mock.fire(1, "cnr:pos", s.x, s.y, s.z, true)
Mock.fire(1, "cnr:gear")
assert(Mock.last(1, "cnr:vest")[1] == vests[2].armour, "lepsza kamizelka z poziomem")
for _, arm in ipairs(Config.police.arms) do assert(arms(arm.rank) == Config.weapons[arm.key].id, arm.key) end
Mock.sent = {}
skin(2)
pick(1, "civ")
assert(Mock.last(1, "cnr:weapon:give")[1] == Config.weapons.uzi.id)
assert(Mock.last(1, "cnr:vest")[1] == 0, "cywil oddaje kamizelkę")
Mock.fire(1, "cnr:pos", s.x, s.y, s.z, true)
Mock.sent = {}
pick(1, "med")
assert(a.role == "med" and not Mock.last(1, "cnr:weapon:give"), "medyk bez broni")
pick(1, "mech")
assert(a.role == "mech" and a.skin == 1 and Mock.last(1, "cnr:role")[2] == Config.skins.mech[1].model)
assert(not Mock.last(1, "cnr:weapon:give"), "mechanik bez broni")
do -- w warsztacie poza bazą też zostaje się mechanikiem, ale nie medykiem
  local garage
  for _, place in ipairs(Config.places) do if place.kind == "garage" and not place.atBase then garage = place end end
  wait() CnR.allowTeleport(a, garage.x, garage.y, garage.z)
  Mock.fire(1, "cnr:pos", garage.x, garage.y, garage.z, true)
  pick(1, "med") assert(a.role == "mech")
  a.role = "civ" pick(1, "mech") assert(a.role == "mech")
  wait() CnR.allowTeleport(a, s.x, s.y, s.z)
  Mock.fire(1, "cnr:pos", s.x, s.y, s.z, true)
end
pick(1, "cop")
assert(#Config.roles.cop.weapons == 2, "za darmo tylko nóż i pistolet")

-- Ubrania cywila: cena z serwera, osobno dla każdego stroju.
local parts = "0:1:0,10:15:25"
local function buyLook(value, ...)
  wait()
  Mock.fire(1, "cnr:pos", s.x, s.y, s.z, true)
  Mock.fire(1, "cnr:look", value, ...)
end
CnR.addMoney(a, Config.look.price)
buyLook(parts)
assert(a.money == Config.look.price)
pick(1, "civ")
skin(2)
for _, value in ipairs({ "", "1:2", "1:2:3,", ",1:2:3", "1:2:3,,2:3:4", "1:2:3,1:0:0", "11:0:0", "1:16:0",
  "1:0:26", "1:-1:0", "1:01:0", "1:0:1.5", "1:0:0x", string.rep("0", Config.look.maxLength) .. ":0:0", false }) do
  buyLook(value)
end
buyLook(parts, 0)
a.dead = true; buyLook(parts); a.dead = false
a.stars = 1; buyLook(parts); a.stars = 0
a.pos = nil; wait(); Mock.fire(1, "cnr:look", parts)
assert(a.money == Config.look.price and not Mock.last(1, "cnr:look:saved"))
buyLook(parts)
assert(a.money == 0 and Mock.last(1, "cnr:look:saved")[1] == parts)
buyLook("0:0:0")
assert(said(1, "no_money"))
skin(1)
assert(Mock.last(1, "cnr:role")[3] == "")
skin(2)
assert(Mock.last(1, "cnr:role")[3] == parts)
pick(1, "cop")
assert(Mock.last(1, "cnr:role")[3] == "")

-- strona GUI pyta o stan
wait(); Mock.fire(1, "cnr:hello")
assert(Mock.ui(1, "account").exists and a.entered == 2)
local c = join(3, "Ola")
auth(3, "register", "secret3")
wait(); Mock.fire(3, "cnr:pos", s.x, s.y, s.z, true)
pick(3, "cop")
assert(c.role == "civ" and said(3, "role_cop_full"), "limit policji")

-- cooldowny i gwiazdki przetrwają ponowne wejście
a.cooldowns.robbery = Mock.now + 100000
a.stars, a.bounty, a.loot = 2, 1, 999
leave(1)
assert(row("Ala").stars == 2 and row("Ala").cash == 999)
auth(2, "login", "secret1") -- konto wolne po wyjściu
assert(b.account and b.stars == 2 and b.role == "civ" and b.lastCrimeAt == Mock.now and b.bounty == 1 and b.loot == 999)
local held = row("Ala")
assert(held.cash == 0 and held.stars == 0 and held.bounty == 0, "stan jest przy graczu, więc awaria go nie przywróci")
Mock.builtin("resourceStop", "inny")
assert(row("Ala").cash == 0)
Mock.builtin("resourceStop", "cnr")
held = row("Ala")
assert(held.cash == 999 and held.stars == 2 and held.bounty == 1, "przeładowanie trybu zapisuje stan")
assert(b.cooldowns.robbery and b.money == 0 and b.level == 4 and heard(2, "auth_welcome", "ALA") and heard(2, "starter_hint"), "stare konto też dostaje przypomnienie")
assert(Mock.last(2, "cnr:role")[1] == "civ")
assert(Mock.last(2, "cnr:role")[3] == parts)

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

-- Stary termin nie przywraca kary po zalogowaniu.
b.cooldowns.jail = Mock.now + 20000
leave(2)
join(2, "ALA")
auth(2, "login", "secret1")
assert(CnR.players[2].account and not Mock.last(2, "cnr:jailed"))
local hurt = CnR.players[2]
hurt.dead, hurt.loot, hurt.keptLoot = true, 300, 100
leave(2)
assert(row("Ala").cash == 100, "ranny zachowuje zapłatę za fale, jak w szpitalu")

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

-- Rozłączenie po rozliczeniu śmierci w strefie nie zabiera pozostałej gotówki.
d = join(4, "Ala")
auth(4, "login", "secret1")
d.loot, d.dead, d.zoneDeath = 400, true, Config.redzone.always[1]
leave(4)
assert(row("Ala").cash == 400, "druga strata po śmierci w strefie")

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
assert(cop.role == "cop" and next.role == "civ")
wait(Config.police.afk); Mock.fire(22, "cnr:pos", s.x, s.y, s.z, true)
pick(22, "cop")
assert(next.role == "cop")

-- Błąd bazy przy wyjściu, szybkim powrocie i zatrzymaniu trybu: nic nie ginie i nic się nie podwaja.
for id in pairs(CnR.players) do leave(id) end
Player.GetIP = function(id) return "10.8.0." .. id end
local execute = Database.Execute
local AMMO, STATE = "UPDATE weapons SET ammo = ?", "UPDATE accounts SET stars"
local function refuse(throw, ...)
  local needles = { ... }
  Database.Execute = function(sql, params)
    for _, needle in ipairs(needles) do
      if sql:find(needle, 1, true) then
        if throw then error("odmowa zapisu") end
        return 0
      end
    end
    return execute(sql, params)
  end
end
local function rich(id, name, action)
  local p = join(id, name)
  auth(id, action or "register", "secret9")
  assert(p.account, name)
  p.loot, p.stars, p.bounty = 4000, 3, 2
  return p
end
local function holds(name, cash, stars, bounty, money, label)
  local r = row(name)
  assert(r.cash == cash and r.stars == stars and r.bounty == bounty and r.money == money, label)
end
local function shells(p) return Database.Select("SELECT ammo FROM weapons WHERE account_id = ?", { p.account })[1].ammo end
for i, throw in ipairs({ true, false }) do
  local name = "Zapis" .. i
  local p = rich(40 + i, name)
  local start = p.money
  CnR.addWeapon(p, "pistol", 100)
  p.guns = { pistol = { ammo = 7, dirty = true } }

  -- sama amunicja nie przerywa zapisu konta, a powrót nie oddaje zużytych nabojów
  CnR.deferPay(p.account, 50)
  refuse(throw, AMMO)
  leave(40 + i)
  holds(name, 4000, 3, 2, start + 50, "błąd amunicji przerwał zapis konta")
  p = join(50 + i, name)
  auth(50 + i, "login", "secret9")
  assert(p.account and p.loot == 4000 and p.stars == 3 and p.bounty == 2 and p.money == start + 50, "powrót")
  assert(p.guns.pistol.ammo == 7 and shells(p) == 100, "naboje z pamięci, gdy baza ich nie przyjęła")
  Database.Execute = execute
  Mock.run(Config.ammo.save + 100)
  assert(shells(p) == 7)

  -- konto nie do zapisania: powrót czeka, potem oddaje wszystko dokładnie raz
  CnR.deferPay(p.account, 30)
  p.guns.pistol.ammo, p.guns.pistol.dirty = 3, true
  refuse(throw, AMMO, STATE)
  leave(50 + i)
  local q = join(40 + i, name)
  auth(40 + i, "login", "secret9")
  assert(not q.account and said(40 + i, "auth_unavailable"), "wejście przed zapisem starego stanu")
  Mock.run(11000)
  holds(name, 0, 0, 0, start + 80, "stan czeka, a zaległa wypłata idzie osobno")
  Database.Execute = execute
  auth(40 + i, "login", "secret9")
  assert(q.loot == 4000 and q.stars == 3 and q.bounty == 2 and q.money == start + 80 and q.guns.pistol.ammo == 3, "stan po odzyskaniu bazy")
  Mock.run(11000)
  holds(name, 0, 0, 0, start + 80, "ponowiony zapis nie może oddać gotówki drugi raz")

  -- bez powrotu zapis dochodzi sam, raz
  CnR.deferPay(q.account, 20)
  refuse(throw, STATE)
  leave(40 + i)
  Database.Execute = execute
  Mock.run(11000)
  holds(name, 4000, 3, 2, start + 100, "zapis po wyjściu")
end

-- zatrzymanie z kilkoma graczami: błąd amunicji u wszystkich i chwilowa odmowa konta jednego z nich
local one, two, gone = rich(61, "Zapis1", "login"), rich(62, "Zapis2", "login"), rich(63, "Zapis3")
for _, p in ipairs({ one, two }) do
  p.guns = { pistol = { ammo = 1, dirty = true } }
  CnR.deferPay(p.account, 10)
end
local before = { one.money, two.money, gone.money }
refuse(true, STATE)
leave(63)
local refused = false
Database.Execute = function(sql, params)
  if sql:find(AMMO, 1, true) then error("odmowa zapisu") end
  if sql:find(STATE, 1, true) and params[5] == one.account and not refused then
    refused = true
    error("odmowa zapisu")
  end
  return execute(sql, params)
end
Mock.builtin("resourceStop", "cnr")
Database.Execute = execute
holds("Zapis1", 4000, 3, 2, before[1] + 10, "ponowienie przy zatrzymaniu")
holds("Zapis2", 4000, 3, 2, before[2] + 10, "błąd jednego gracza nie przerywa następnym")
holds("Zapis3", 4000, 3, 2, before[3], "ten, kto wyszedł wcześniej")

-- XP bez zapisu nie daje awansu, więc premia za poziom nie wróci po ponownym wejściu
local xpBefore, awards = two.xp, #ups
refuse(false, "UPDATE accounts SET xp")
CnR.addXp(two, 100, true)
assert(two.xp == xpBefore and two.level == CnR.levelFor(xpBefore) and #ups == awards, "awans bez zapisu XP")
Database.Execute = execute
CnR.addXp(two, 100, true)
assert(two.xp == xpBefore + 100 and row("Zapis2").xp == two.xp and #ups == awards + 1)

-- Stan prywatnego auta zostaje po wyjściu i powrocie na serwer.
local hp = join(70, "Auta")
auth(70, "register", "secret9")
assert(hp.account and CnR.addCar(hp, "blista", 27))
CnR.damageTruck(hp, CnR.ownedCar(hp, "blista"), 420)
assert(CnR.ownedCar(hp, "blista").health == 420)
assert(Mock.ui(70, "cars").list[1].health == 42 and not Mock.ui(70, "cars").list[1].insurance)
leave(70)
local back = join(71, "Auta")
auth(71, "login", "secret9")
assert(back.account and CnR.ownedCar(back, "blista").health == 420, "stan auta po powrocie")
assert(Mock.ui(71, "cars").list[1].health == 42 and not Mock.ui(71, "cars").list[1].insurance)
CnR.damageTruck(back, CnR.ownedCar(back, "blista"), 0)
local fee = math.max(Config.carHealth.insuranceMin,
  math.min(Config.carHealth.insuranceMax, math.floor(Config.cars.blista.price * Config.carHealth.insuranceRate)))
assert(Mock.ui(71, "cars").list[1].health == 0 and Mock.ui(71, "cars").list[1].insurance == fee, "wrak w panelu")
