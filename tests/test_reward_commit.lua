-- Odmowa zapisu na progu nie zużywa zadania ani osiągnięcia.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_progress",
  "shared/text_achievements", "server/core", "server/data", "server/progress", "server/achievements")
local p = Mock.join(1, "civ")
p.account = Database.Insert([[INSERT INTO accounts (name,rockstar_id,salt,hash,money,created_at,seen_at)
  VALUES ('Test','1','','',0,0,0)]], {})
Config.daily.first = {}
Config.daily.groups = { { { key = "car", goal = 1, money = 250, xp = 80 } } }
Config.daily.allMoney, Config.daily.allXp = 500, 20
local execute = Database.Execute
local function refused(kind, needle)
  Database.Execute = function(sql, args)
    if sql:find(needle, 1, true) then error("odmowa zapisu") end
    return execute(sql, args)
  end
  local messages = #Mock.chat
  CnR.did(p, kind)
  Database.Execute = execute
  assert(#Mock.chat == messages + 1 and Mock.chat[#Mock.chat].text == CnR.t("pl", "reward_retry"))
end
local function balance(money, xp)
  local row = Database.Select("SELECT money,xp FROM accounts WHERE id = ?", { p.account })[1]
  assert(row.money == money and p.money == money and row.xp == xp and p.xp == xp)
end
for _, step in ipairs({ "UPDATE accounts SET xp", "INSERT OR IGNORE INTO daily", "COMMIT" }) do
  refused("car", step)
  balance(0, 0)
  assert(#Database.Select("SELECT * FROM daily", {}) == 0)
end
CnR.did(p, "car")
CnR.did(p, "car")
local total = 750 + 2 * Config.levelReward
balance(total, 100)
CnR.did(p, "arrest")
CnR.did(p, "arrest")
refused("arrest", "COMMIT")
balance(total, 100)
assert(Database.Select("SELECT progress FROM achievements WHERE key = 'arrest'", {})[1].progress == 2)
CnR.did(p, "arrest")
CnR.did(p, "arrest")
balance(total + 300, 140)
