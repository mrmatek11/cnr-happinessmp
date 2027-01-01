-- Stara tabela, drugi start i zachowanie zera.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_data", "server/core")
Database.Execute("CREATE TABLE weapons (account_id INTEGER, weapon TEXT, PRIMARY KEY(account_id, weapon))", {})
Database.Execute("INSERT INTO weapons VALUES (1, 'uzi'), (1, 'mp5')", {})
Mock.load("server/data")
Database.Execute("UPDATE weapons SET ammo = 0 WHERE weapon = 'mp5'", {})
Mock.load("server/core", "server/data", "server/role", "server/shop")
local market = false
function CnR.atPlace() return true end
function CnR.atMarket() return market end
Database.Execute([[INSERT INTO accounts (name, rockstar_id, salt, hash, money, created_at, seen_at)
  VALUES ('Test', '1', '', '', 10000, 0, 0)]], {})
local p = Mock.join(1, "civ")
p.money, p.level = 10000, 50
CnR.dress(p)
assert(p.guns.uzi.ammo == 300 and p.guns.mp5.ammo == 0)
local function buy(key, cost)
  Mock.now = Mock.now + Config.defaultCooldown
  local before = p.money
  Mock.fire(1, "cnr:weapon:buy", key)
  assert(p.money == before - cost, Mock.log or key)
end
local function report(key, issue, ammo) Mock.fire(1, "cnr:weapon:ammo", key, issue, ammo) end
local function saved() return Database.Select("SELECT ammo FROM weapons WHERE weapon = 'pistol'", {})[1].ammo end
buy("pistol", 600)
local first = p.guns.pistol.issue
assert(saved() == 120)
for _, value in ipairs({ 121, -1, 0.5, "1" }) do report("pistol", first, value) end
report("brak", first, 0)
report("uzi", first, 0)
assert(p.guns.pistol.ammo == 120 and p.guns.uzi.ammo == 300)
buy("pistol", 60)
report("pistol", first, 0)
assert(p.guns.pistol.ammo == 240 and saved() == 240)
buy("pistol", 0)
local issue = p.guns.pistol.issue
report("pistol", issue, 180)
assert(saved() == 240 and p.guns.pistol.ammo == 180)
local money = p.money
p.money = 0
buy("pistol", 0)
p.money = money
local execute = Database.Execute
Database.Execute = function(sql, args)
  if sql:find("INTO weapons") then return 0 end
  return execute(sql, args)
end
buy("pistol", 0)
Database.Execute = execute
assert(p.guns.pistol.ammo == 180 and saved() == 240)
assert(Database.Select("SELECT money FROM accounts", {})[1].money == money)
buy("pistol", 30)
assert(saved() == 240)
buy("knife", 150)
buy("knife", 0)
for _, key in ipairs({ "molotov", "pipebomb" }) do
  local count, price = CnR.weaponOffer(Config.weapons[key], 0)
  assert(count == 5 and price == Config.weapons[key].price // 10)
end
market = true
report("pistol", p.guns.pistol.issue, 0)
buy("pistol", 45)
assert(saved() == 120)
issue = p.guns.pistol.issue
report("pistol", issue, 17)
p.dead = true
report("pistol", issue, 0)
p.dead = false
CnR.dress(p)
assert(p.guns.pistol.ammo == 17)
issue = p.guns.pistol.issue
CnR.setRole(p, "cop")
report("pistol", issue, 0)
CnR.setRole(p, "civ")
report("pistol", issue, 0)
assert(p.guns.pistol.ammo == 17)
Mock.run(Config.ammo.save + 100)
assert(saved() == 17)
report("mp5", p.guns.mp5.issue, 1) -- nie można podnieść zera
report("uzi", p.guns.uzi.issue, 299) -- dwa sloty w tej samej chwili
report("pistol", p.guns.pistol.issue, 0)
Mock.builtin("playerDisconnect", 1)
assert(saved() == 0 and p.guns.mp5.ammo == 0)
p = Mock.join(1, "civ")
CnR.dress(p)
assert(p.guns.pistol.ammo == 0 and p.guns.uzi.ammo == 299)
assert(select(2, CnR.weaponOffer(Config.weapons.pistol, Config.weapons.pistol.ammo * Config.ammo.packs - 1)) == 1) -- nic za darmo

-- Awaria pierwszego zapisu nie zatrzymuje pozostałych. Kolejny cykl ponawia zaległość.
p.guns.pistol.dirty, p.guns.uzi.dirty = true, true
local execute, failedKey, savedKey = Database.Execute
Database.Execute = function(sql, args)
  if sql:find("UPDATE weapons SET ammo", 1, true) then
    failedKey = failedKey or args[3]
    if args[3] == failedKey then error("odmowa zapisu") end
    savedKey = args[3]
  end
  return execute(sql, args)
end
Mock.run(Config.ammo.save + 100)
assert(savedKey and p.guns[failedKey].dirty and not p.guns[savedKey].dirty)
Database.Execute = execute
Mock.run(Config.ammo.save + 100)
assert(not p.guns[failedKey].dirty)
