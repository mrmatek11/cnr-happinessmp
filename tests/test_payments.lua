Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data",
  "shared/text_work", "shared/text_ui", "server/core", "server/data", "server/shop")
local p = Mock.join(1, "civ", 0.0)
p.account = Database.Insert([[INSERT INTO accounts
  (name, rockstar_id, salt, hash, money, created_at, seen_at)
  VALUES ('Test', '1', '', '', 500, 0, 0)]], {})
p.money, p.loot, p.xp, p.level = 500, 250, 0, 1
CnR.allowTeleport(p, Config.base.x, Config.base.y, Config.base.z)
assert(CnR.addCar(p, "blista", 0))
local previousState = Mock.last(p.id, "cnr:state")
local saved = false
assert(CnR.addMoney(p, 0, function() saved = true; return true end))
assert(saved and Mock.last(p.id, "cnr:state") == previousState, "zapis bez zmiany salda nie odświeża HUD")
local execute = Database.Execute
local function fail(needle, throw)
  Database.Execute = function(sql, params)
    if sql:find(needle, 1, true) then
      if throw then error("odmowa zapisu") end
      return 0
    end
    return execute(sql, params)
  end
end
local function fire(name, ...)
  Mock.now = Mock.now + 600
  p.pos.at = Mock.now
  Mock.fire(1, name, ...)
end
local function check(money, cash, cars, owed)
  local account = Database.Select("SELECT money FROM accounts WHERE id = ?", { p.account })[1]
  assert(p.money == money and account.money == money and p.loot == cash, "saldo lub gotówka")
  assert(#CnR.carsOf(p) == cars, "auta")
  local due = Database.Select("SELECT amount FROM owed WHERE account_id = ?", { p.account })[1]
  assert((due and due.amount or 0) == owed, "należność")
end
local function failed()
  assert(Mock.chat[#Mock.chat].text == CnR.t("pl", "payment_failed"), "brak komunikatu o odmowie")
end

Database.Execute("UPDATE accounts SET cash = ? WHERE id = ?", { p.loot, p.account })
assert(CnR.setOwed(p.account, 150))
for _, throw in ipairs({ false, true }) do
  fail("UPDATE accounts SET money", throw)
  fire("cnr:bank"); failed()
  assert(Database.Select("SELECT cash FROM accounts WHERE id = ?", { p.account })[1].cash == 250)
  fire("cnr:car:sell", "blista"); failed()
  assert(not CnR.collect(p)); failed()
  check(500, 250, 1, 150)
  fail("DELETE FROM cars", throw)
  fire("cnr:car:sell", "blista"); failed()
  fail("DELETE FROM owed", throw)
  assert(not CnR.collect(p)); failed()
  check(500, 250, 1, 150)
end
fail("COMMIT", true)
fire("cnr:car:sell", "blista"); failed()
check(500, 250, 1, 150)
assert(not Mock.last(1, "cnr:car:sold") and not Mock.last(1, "cnr:state"))
Database.Execute = execute
fire("cnr:bank"); fire("cnr:bank")
check(750, 0, 1, 150)
assert(Database.Select("SELECT cash FROM accounts WHERE id = ?", { p.account })[1].cash == 0, "wpłata zapisana również w portfelu")
assert(Mock.last(1, "cnr:state")[6] == 0)
assert(CnR.collect(p) and CnR.collect(p))
check(900, 0, 1, 0)
fire("cnr:car:sell", "blista"); fire("cnr:car:sell", "blista")
assert(Mock.last(1, "cnr:car:sold")[1] == "blista")
check(2150, 0, 0, 0)
fire("cnr:car:starter", "futo")
check(2150, 0, 0, 0)
for _, query in ipairs({ "INSERT OR IGNORE INTO starter_cars", "INSERT OR IGNORE INTO cars", "COMMIT" }) do
  fail(query, true)
  fire("cnr:car:starter", "chavos"); failed()
  assert(not CnR.starterKey(p))
  check(2150, 0, 0, 0)
  Database.Execute = execute
end
fail("INSERT OR IGNORE INTO cars", true)
fire("cnr:car:buy", "faggio", Config.carColours[1][1]); failed()
check(2150, 0, 0, 0)
Database.Execute = execute
local selectRows, reads = Database.Select, 0
Database.Select = function(sql, args)
  if sql:find("FROM cars", 1, true) then reads = reads + 1 end
  return selectRows(sql, args)
end
fire("cnr:car:buy", "faggio", Config.carColours[1][1])
Database.Select = selectRows
local menu = Mock.ui(1, "cars").list
assert(#menu == 1 and menu[1].key == "faggio" and menu[1].colour == Config.carColours[1][1])
assert(reads == 1, "jeden odczyt garażu na zakup z odświeżeniem menu")
fire("cnr:car:starter", "chavos")
assert(not CnR.starterKey(p))
check(1350, 0, 1, 0)
-- Nieudany zwrot przed startem solo nie może zniknąć przy dopisaniu nagrody.
assert(CnR.setOwed(p.account, 200))
assert(CnR.settleRace({ [p.account] = 150 }, {}))
check(1350, 0, 1, 350)

-- Kamizelki: do ekwipunku, z limitem; bez zapisu nie ma opłaty, a założenie zdejmuje jedną sztukę.
do
  local level, base = p.level, p.base
  p.level, p.base, p.money = 50, true, 5000
  execute("UPDATE accounts SET money = 5000 WHERE id = ?", { p.account })
  fail("INSERT INTO vests", true)
  fire("cnr:goods:buy", "light"); failed()
  Database.Execute = execute
  assert(p.money == 5000 and select(2, CnR.vestsOf(p)) == 0)
  for _ = 1, Config.vestLimit + 1 do fire("cnr:goods:buy", "light") end
  local vests, total = CnR.vestsOf(p)
  assert(vests.light == Config.vestLimit and total == Config.vestLimit and p.money == 5000 - Config.vestLimit * Config.goods.light.price)
  assert(not Mock.last(1, "cnr:goods:give"), "zakup nie zakłada")
  fire("cnr:vest:wear", "heavy"); fire("cnr:vest:wear", "snack")
  assert(not Mock.last(1, "cnr:goods:give"), "nie ma takiej")
  Mock.now = Mock.now + 2000
  fire("cnr:vest:wear", "light"); fire("cnr:vest:wear", "light")
  assert(Mock.last(1, "cnr:goods:give")[1] == "light" and CnR.vestsOf(p).light == Config.vestLimit - 1, "jedna na kliknięcie")
  p.level, p.base = level, base
end

-- Broń, strój i wygląd: bez zapisu nie ma opłaty.
Mock.load("shared/text_service", "shared/text_police", "server/role")
function CnR.atMarket() return false end
local function rows(sql) return #Database.Select(sql, {}) end
local function stock() return rows("SELECT * FROM weapons") + rows("SELECT * FROM skins") + rows("SELECT * FROM looks") end
p.money, p.level, p.skin = 200000, 50, 1
execute("UPDATE accounts SET money = 200000 WHERE id = ?", { p.account })
local paidSkin
for i, skin in ipairs(Config.skins.civ) do if skin.price > 0 then paidSkin = paidSkin or i end end
local buys = {
  { "INTO weapons", "cnr:weapon:buy", Config.weapons.shotgun.price, "shotgun" },
  { "INTO skins", "cnr:skin", Config.skins.civ[paidSkin].price, paidSkin },
  { "INTO looks", "cnr:look", Config.look.price, "1:0:0" },
}
for i, buy in ipairs(buys) do
  local before = p.money
  for _, throw in ipairs({ false, true }) do
    fail(buy[1], throw)
    fire(buy[2], buy[4]); failed()
    assert(p.money == before and stock() == i - 1, buy[2])
  end
  Database.Execute = execute
  fire(buy[2], buy[4])
  assert(p.money == before - buy[3] and stock() == i, buy[2])
end
local before = p.money
fire("cnr:weapon:buy", "shotgun")
assert(p.money == before - math.floor(Config.weapons.shotgun.price * Config.ammo.price), "ponowny zakup to amunicja")

-- Nagroda po błędzie zapisu dochodzi sama, dokładnie raz, także przy wyjściu.
local function bank() return Database.Select("SELECT money FROM accounts WHERE id = ?", { p.account })[1].money end
before = p.money
fail("UPDATE accounts SET money", true)
CnR.pay(p, 300); CnR.pay(p, 50.5)
assert(Mock.chat[#Mock.chat].text == CnR.t("pl", "payment_late"))
Mock.run(11000)
assert(p.money == before and Database.Select("SELECT amount FROM pending_pay WHERE account_id = ?", { p.account })[1].amount == 350)
Database.Execute = execute
Mock.run(11000)
assert(p.money == before + 350 and bank() == before + 350 and #Database.Select("SELECT amount FROM pending_pay", {}) == 0)
fail("UPDATE accounts SET money", true)
CnR.pay(p, 40)
Database.Execute = execute
Mock.builtin("playerDisconnect", 1, "nick1", 2)
assert(bank() == before + 390, "zaległa wypłata przy wyjściu")

-- Awaria do chwili wyjścia. Po powrocie wypłata dochodzi raz także przy innym ID.
local q = Mock.join(2, "civ", 0.0)
q.account, q.money = p.account, bank()
before = bank()
fail("UPDATE accounts SET", true)
CnR.pay(q, 100)
Mock.builtin("playerDisconnect", 2)
assert(bank() == before)
assert(Database.Select("SELECT amount FROM pending_pay WHERE account_id = ?", { p.account })[1].amount == 100)
fail("DELETE FROM pending_pay", false)
Mock.run(6000)
assert(bank() == before, "błąd usuwania zaległości wycofuje wypłatę")
Database.Execute = execute
local back = Mock.join(3, "civ", 0.0)
back.account, back.money = p.account, bank()
Mock.run(16000)
assert(bank() == before + 100 and back.money == bank())
assert(#Database.Select("SELECT * FROM pending_pay", {}) == 0)

-- Awaria XP nie wypłaca premii. Błąd rangi wycofuje całą zmianę.
Mock.load("shared/text_progress", "server/progress")
local function balance()
  local row = Database.Select("SELECT xp,money FROM accounts WHERE id = ?", { back.account })[1]
  assert(row.xp == back.xp and row.money == back.money)
end
before = bank()
for _, throws in ipairs({ false, true }) do
  fail("UPDATE accounts SET xp", throws)
  CnR.addXp(back, 30, true)
  CnR.addXp(back, 100, true)
  assert(back.xp == 0 and bank() == before)
  balance()
end
back.role, back.rankXp = "cop", 0
fail("INTO role_xp", false)
CnR.addXp(back, 400)
assert(back.xp == 0 and back.rankXp == 0 and bank() == before)
balance()
Database.Execute = execute
CnR.addXp(back, 400, true)
assert(back.level == 3 and bank() == before + 5 * Config.levelReward)
balance()

-- Naprawa: bez zapisu opłaty nie ma naprawy, a stan zmienia dopiero potwierdzenie klienta.
back.role = "civ"
CnR.allowTeleport(back, Config.base.x, Config.base.y, Config.base.z)
assert(CnR.addCar(back, "burrito", 27))
back.garageTruck = CnR.ownedCar(back, "burrito")
back.garageTruck.issue = 9001
CnR.damageTruck(back, back.garageTruck, 400)
local function repair()
  Mock.sent = {}
  Mock.now = Mock.now + Config.defaultCooldown
  back.pos.at = Mock.now
  Mock.fire(back.id, "cnr:goods:buy", "repair")
end
before = bank()
for _, throws in ipairs({ false, true }) do
  fail("UPDATE accounts SET money", throws)
  repair()
  assert(bank() == before and back.money == before, "opłata mimo odmowy zapisu")
  assert(CnR.ownedCar(back, "burrito").health == 400 and back.garageTruck.health == 400)
  assert(not Mock.last(back.id, "cnr:goods:give"))
end
Database.Execute = execute
repair()
assert(bank() == before - Config.goods.repair.price and back.money == bank())
Mock.fire(back.id, "cnr:car:repaired", 9001)
assert(CnR.ownedCar(back, "burrito").health == Config.trucker.full)
assert(back.garageTruck.health == Config.trucker.full and Mock.last(back.id, "cnr:goods:give"))
