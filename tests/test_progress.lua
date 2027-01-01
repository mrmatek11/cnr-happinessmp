-- Wyzwania dnia, bonus dnia i nagroda za awans.
local realDate, now = os.date, nil
local function at(month, day, hour, min, year)
  now = realDate("*t", os.time({ year = year or 2026, month = month, day = day, hour = hour or 12, min = min or 0 }))
end
os.date = function(format)
  assert(format == "*t")
  local copy = {}
  for k, v in pairs(now) do copy[k] = v end
  return copy
end
at(3, 1)

Mock.load("shared/config", "shared/util", "shared/locale", "server/core", "shared/text_data",
  "shared/text_progress", "shared/text_freeroam", "shared/text_drift", "server/progress")

function CnR.recordAction() end -- osobno w test_achievements
local first = Config.daily.first
Config.daily.first = {} -- pierwsze kroki osobno na końcu
local money, xp = {}, {}
function CnR.addMoney(player, delta) assert(math.type(delta) == "integer"); money[#money + 1] = delta return true end
function CnR.addXp(player, amount, own) assert(math.type(amount) == "integer" and own == true); xp[#xp + 1] = amount end
CnR.claimReward = Mock.claimReward


local function daily() return Mock.ui(1, "daily") end
local function said(part)
  local n = 0
  for _, line in ipairs(Mock.chat) do
    if line.text:find(part, 1, true) then n = n + 1 end
  end
  return n
end
local function total(list)
  local sum = 0
  for _, v in ipairs(list) do sum = sum + v end
  return sum
end

-- teksty do wszystkiego z configu
for _, lang in ipairs({ "pl", "en" }) do
  for _, group in ipairs(Config.daily.groups) do
    for _, c in ipairs(group) do
      assert(CnR.t(lang, "daily_" .. c.key, c.goal):find(tostring(c.goal), 1, true), c.key)
    end
  end
  for _, day in ipairs(Config.days) do assert(CnR.t(lang, "day_" .. day.key) ~= "day_" .. day.key) end
end

-- Liczymy tylko odczyty tabeli z zadaniami, łącznie z odświeżeniem panelu.
local selectRows, reads = Database.Select, 0
Database.Select = function(sql, args)
  if sql:find("FROM daily", 1, true) then reads = reads + 1 end
  return selectRows(sql, args)
end
local p = Mock.join(1, "civ")
CnR.enterProgress(p)
assert(reads == 1, "jeden odczyt na otwarcie panelu")
CnR.enterProgress(p)
assert(said("Bonus dnia") == 1, "powitanie raz na połączenie")
assert(#daily().tasks == 3 and daily().streak == 0 and daily().all.done == false)
assert(daily().left == 12 * 3600)

-- cały komplet; zwraca wypłacone $
local function completeSet()
  local before = total(money)
  for _, task in ipairs(daily().tasks) do
    for _ = 1, task.goal + 3 do CnR.did(p, task.key) end
  end
  return total(money) - before
end
local function base()
  local sum = 0
  for _, task in ipairs(daily().tasks) do sum = sum + task.money end
  return sum
end

-- zły rodzaj i brak konta
local tasks = daily().tasks
CnR.did(p, "arrest")
CnR.did({ id = 2, cooldowns = {}, lang = "pl" }, tasks[1].key)
CnR.enterProgress({ id = 2, cooldowns = {}, lang = "pl" })
assert(#money == 0 and Mock.ui(2, "daily") == nil)
assert(#Database.Select("SELECT * FROM daily", {}) == 0)

-- postęp przeżywa ponowne wejście
reads = 0
CnR.did(p, tasks[1].key)
assert(reads == 1, "jeden odczyt na akcję wraz z panelem")
Database.Select = selectRows
Mock.builtin("playerDisconnect", 1)
p = Mock.join(1, "civ")
CnR.enterProgress(p)
assert(daily().tasks[1].progress == 1 and said("Bonus dnia") == 2)

-- nagroda za wyzwanie dokładnie raz
for _ = 1, tasks[1].goal + 5 do CnR.did(p, tasks[1].key) end
assert(#money == 1 and money[1] == tasks[1].money and #xp == 1 and xp[1] == tasks[1].xp)
assert(daily().tasks[1].progress == tasks[1].goal)

-- komplet raz (dzień 1: bez premii za serię)
assert(completeSet() == base() - tasks[1].money + Config.daily.allMoney)
assert(completeSet() == 0 and said("Komplet") == 1)
assert(daily().all.done and daily().streak == 1)

-- północ: nowe wyzwania, zero postępu, seria widoczna i premia rośnie
at(3, 1, 23, 59)
Mock.run(1100)
local sent = #Mock.sent
Mock.run(3000)
assert(#Mock.sent == sent, "bez zmiany dnia nic nie wysyłamy")
at(3, 2, 0, 0)
Mock.run(1100)
assert(#Mock.sent == sent + 1)
assert(daily().streak == 1 and not daily().all.done and daily().all.money == 1650)
for _, task in ipairs(daily().tasks) do assert(task.progress == 0) end

-- seria rośnie i staje na maxStreak
for day = 2, 10 do
  at(3, day)
  CnR.enterProgress(p)
  local streak = math.min(day, Config.daily.maxStreak)
  assert(completeSet() == base() + math.floor(Config.daily.allMoney * (1 + 0.1 * (streak - 1)) + 0.5), day)
  assert(daily().streak == streak)
end

-- opuszczony dzień zeruje serię
at(3, 12)
CnR.enterProgress(p)
assert(daily().streak == 0 and completeSet() == base() + Config.daily.allMoney and daily().streak == 1)

-- numer dnia rośnie o 1: zmiana czasu (także tuż po i przed północą), miesiąc, rok, luty przestępny
local function dayOf(month, day, hour, year)
  at(month, day, hour, 0, year)
  Database.Execute("DELETE FROM daily", {})
  CnR.enterProgress(p)
  CnR.did(p, daily().tasks[1].key)
  return Database.Select("SELECT day FROM daily", {})[1].day, daily().tasks
end
local function follows(a, b)
  local first, t1 = dayOf(table.unpack(a))
  local second, t2 = dayOf(table.unpack(b))
  assert(second == first + 1, ("%d.%d -> %d.%d"):format(a[2], a[1], b[2], b[1]))
  assert(t1[1].goal ~= t2[1].goal and t1[2].key ~= t2[2].key, "rotacja")
end
follows({ 3, 28, 23 }, { 3, 29, 0 })
follows({ 3, 29, 23 }, { 3, 30, 0 })
follows({ 10, 24, 23 }, { 10, 25, 0 })
follows({ 10, 25, 23 }, { 10, 26, 0 })
follows({ 4, 30 }, { 5, 1 })
follows({ 12, 31 }, { 1, 1, 12, 2027 })
follows({ 2, 28, 12, 2027 }, { 3, 1, 12, 2027 })
follows({ 2, 28, 12, 2028 }, { 2, 29, 12, 2028 })
follows({ 2, 29, 12, 2028 }, { 3, 1, 12, 2028 })

-- bonus: 1 marca 2026 to niedziela (wszystko), 2 marca transport
p.level = 1
at(3, 1)
assert(CnR.bonus(p, "rob") == 1.25)
at(3, 2)
assert(CnR.bonus(p, "truck") == 1.5 and CnR.bonus(p, "rob") == 1)
p.level = 11
assert(math.abs(CnR.bonus(p, "truck") - 1.5 * 1.1) < 1e-9 and math.abs(CnR.bonus(p, "rob") - 1.1) < 1e-9)

-- awans
money = {}
CnR.levelUp(p, 4)
assert(#money == 0, "powiadomienie nie płaci drugi raz")
local args = Mock.last(1, "cnr:levelup")
assert(args[1] == 4 and args[2] == 400)
CnR.levelUp({ id = 2, cooldowns = {} }, 4)
assert(#money == 0)

-- pierwsze kroki: raz na konto, niezależnie od dnia, z premią za wszystkie
Config.daily.first = first
at(3, 3)
Mock.builtin("playerDisconnect", 1)
p = Mock.join(1, "civ")
money, xp = {}, {}
CnR.enterProgress(p)
assert(said("trzy łatwe zadania") == 1 and #daily().first.tasks == #first)
local want = Config.daily.firstMoney
for i, c in ipairs(first) do
  assert(CnR.t("pl", "daily_" .. c.key, 1) ~= "daily_" .. c.key)
  want = want + c.money
  local before = total(money)
  CnR.did(p, c.key)
  assert(total(money) - before == c.money + (i == #first and Config.daily.firstMoney or 0), c.key)
end
assert(total(money) == want and daily().first == nil and said("Pierwsze kroki za Tobą") == 1)
at(3, 6)
CnR.did(p, "car")
assert(total(money) == want, "następnego dnia już nie")
os.date = realDate
