-- Środek tygodnia na przełomie roku i poniedziałek według daty serwera.
local now = { year = 2026, month = 12, day = 31, wday = 5 }
os.date = function(format) assert(format == "*t"); return now end
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_progress",
  "shared/text_achievements", "shared/text_freeroam", "shared/text_drift", "server/core", "server/progress")
-- Istniejące konta bez tabel postępu.
Database.Execute("CREATE TABLE accounts (id INTEGER PRIMARY KEY, name TEXT)", {})
for i = 1, 7 do Database.Execute("INSERT INTO accounts VALUES (?, ?)", { i, "nick" .. i }) end
Mock.load("server/achievements")
function CnR.addMoney(p, amount) p.money = p.money + amount return true end
function CnR.addXp(p, amount, own) assert(own); p.xp = p.xp + amount end
CnR.claimReward = Mock.claimReward


local event = "cnr:achievements"
local function read(id, ...)
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(id, event, ...)
  assert(not Mock.log, Mock.log)
  return Mock.ui(id, "achievements")
end
local function task(data, key)
  for _, a in ipairs(data.tasks) do if a.key == key then return a end end
  error(key)
end

Mock.fire(8, "cnr:join", "rs8", "pl")
assert(not read(8, "menu"))
CnR.did(CnR.players[8], "arrest")
local p = Mock.join(1, "cop")
assert(not read(1, "arrest") and not read(1, "menu", 100))
CnR.did(p, "fake")
assert(#Database.Select("SELECT * FROM achievements", {}) == 0)
assert(#Database.Select("SELECT * FROM weekly", {}) == 0)
local data = read(1, "menu")
assert(#data.tasks == 18 and #data.top == 4 and #data.top[1].rows == 0)
for _, a in ipairs(data.tasks) do
  for _, lang in ipairs({ "pl", "en" }) do assert(CnR.allTexts(lang)["ach_" .. a.key]) end
end
local sent = #Mock.sent
Mock.fire(1, event, "menu")
assert(#Mock.sent == sent and p.money == 0)

-- Inne ID po ponownym wejściu. Ostatni próg nie zatrzymuje rankingu.
local execute, writes = Database.Execute, 0
Database.Execute = function(sql, args)
  if sql:find("achievements", 1, true) and args[2] == "arrest" then writes = writes + 1 end
  return execute(sql, args)
end
CnR.did(p, "arrest")
Database.Execute = execute
assert(writes == 1, "pierwsza akcja zakłada licznik jednym zapisem")
Mock.builtin("playerDisconnect", 1)
p = Mock.join(9, "cop")
p.account = 1
assert(task(read(9, "menu"), "arrest").progress == 1)
local money, xp, count = 0, 0, 1
for i, tier in ipairs(Config.achievements.tiers) do
  while count < tier.goal do
    assert(p.money == money and p.xp == xp)
    CnR.did(p, "arrest")
    count = count + 1
  end
  money, xp = money + tier.money, xp + tier.xp
  assert(p.money == money and p.xp == xp)
  assert(Mock.chat[#Mock.chat].text == CnR.t("pl", "ach_unlock", CnR.t("pl", "ach_arrest"), i, tier.money, tier.xp))
end
now = { year = 2027, month = 1, day = 3, wday = 1 }
CnR.did(p, "arrest")
assert(p.money == money and p.xp == xp)
for id = 2, 7 do
  local q = Mock.join(id, "cop")
  CnR.did(q, "arrest")
  if id == 7 then CnR.did(q, "arrest") end
end
CnR.did(p, "revive")
data = read(9, "menu")
local rows = data.top[1].rows
assert(#rows == 5 and rows[1].score == count + 1 and rows[2].name == "nick7" and rows[5].name == "nick4")
assert(data.top[2].rows[1].score == 1 and task(data, "aid").progress == 1)
assert(task(read(2, "menu"), "arrest").progress == 1)
local lines = #Mock.chat
read(9, "achievements")
assert(#Mock.chat == lines + #data.tasks)
read(9, "top")
assert(#Mock.chat > lines + #data.tasks and p.money == money and p.xp == xp)

now = { year = 2027, month = 1, day = 4, wday = 2 }
data = read(9, "menu")
assert(#data.top[1].rows == 0 and task(data, "arrest").progress == count)
CnR.did(p, "arrest")
assert(read(9, "menu").top[1].rows[1].score == 1 and p.money == money)
