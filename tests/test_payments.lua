Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data",
  "shared/text_work", "shared/text_ui", "server/core", "server/data", "server/shop")
local p = Mock.join(1, "civ", 0.0)
p.account = Database.Insert([[INSERT INTO accounts
  (name, rockstar_id, salt, hash, money, created_at, seen_at)
  VALUES ('Test', '1', '', '', 500, 0, 0)]], {})
p.money, p.loot, p.xp, p.level = 500, 250, 0, 1
CnR.allowTeleport(p, Config.base.x, Config.base.y, Config.base.z)
assert(CnR.addCar(p, "blista", 0))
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

assert(CnR.setOwed(p.account, 150))
for _, throw in ipairs({ false, true }) do
  fail("UPDATE accounts SET money", throw)
  fire("cnr:bank"); failed()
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
assert(Mock.last(1, "cnr:state")[6] == 0)
assert(CnR.collect(p) and CnR.collect(p))
check(900, 0, 1, 0)
fire("cnr:car:sell", "blista"); fire("cnr:car:sell", "blista")
assert(Mock.last(1, "cnr:car:sold")[1] == "blista")
check(2150, 0, 0, 0)
fail("INSERT OR IGNORE INTO cars", true)
fire("cnr:car:buy", "faggio", Config.carColours[1][1]); failed()
check(2150, 0, 0, 0)
Database.Execute = execute
fire("cnr:car:buy", "faggio", Config.carColours[1][1])
check(1350, 0, 1, 0)
-- Nieudany zwrot przed startem solo nie może zniknąć przy dopisaniu nagrody.
assert(CnR.setOwed(p.account, 200))
assert(CnR.settleRace({ [p.account] = 150 }, {}))
check(1350, 0, 1, 350)
