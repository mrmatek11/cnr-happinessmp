-- Pierwsze kroki, wyzwania dnia, bonus dnia, mnożnik nagród i nagroda za awans.
-- ponytail: stare wiersze daily zostają (najwyżej 5 na gracza dziennie); czyścić, gdyby baza urosła
Database.Execute([[CREATE TABLE IF NOT EXISTS daily (
  account_id INTEGER NOT NULL, day INTEGER NOT NULL, key TEXT NOT NULL,
  progress INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (account_id, day, key)
)]], {})

local greeted = setmetatable({}, { __mode = "k" }) -- gracz = jedno połączenie

-- numer dnia z samej daty kalendarzowej, więc zmiana czasu go nie przesuwa
local function dayNumber(t)
  local y = t.month > 2 and t.year or t.year - 1
  return 365 * y + y // 4 - y // 100 + y // 400 + (153 * ((t.month + 9) % 12) + 2) // 5 + t.day
end

CnR.dayNumber = dayNumber
function CnR.today() return dayNumber(os.date("*t")) end

-- true tylko za pierwszym razem na konto i dzień
function CnR.claimDaily(player, day, key)
  return Database.Execute("INSERT OR IGNORE INTO daily (account_id, day, key, progress) VALUES (?, ?, ?, ?)",
    { player.account, day, key, 1 }) == 1
end

-- { klucz = true } odebranych dziś rzeczy, których klucz zaczyna się od prefix
function CnR.claimedDaily(player, day, prefix)
  local keys = {}
  for _, row in ipairs(Database.Select("SELECT key FROM daily WHERE account_id = ? AND day = ?", { player.account, day })) do
    if row.key:sub(1, #prefix) == prefix then keys[row.key] = true end
  end
  return keys
end

local function challenges(day)
  local list = {}
  for i, group in ipairs(Config.daily.groups) do list[i] = group[day % #group + 1] end
  return list
end

local function progressOf(player, day, key)
  local row = Database.Select("SELECT progress FROM daily WHERE account_id = ? AND day = ? AND key = ?",
    { player.account, day, CnR.progressKey(key) })[1]
  return row and row.progress or 0
end

-- ile dni z rzędu przed `day` miało komplet (liczone najwyżej do maxStreak)
local function streakBefore(player, day)
  local count = 0
  while count < Config.daily.maxStreak and progressOf(player, day - count - 1, "all") > 0 do count = count + 1 end
  return count
end

-- nagroda za komplet po `before` poprzednich dniach z kompletem
local function setReward(before)
  local factor = 1 + Config.daily.streakBonus * (math.min(before + 1, Config.daily.maxStreak) - 1)
  return math.floor(Config.daily.allMoney * factor + 0.5), math.floor(Config.daily.allXp * factor + 0.5)
end

-- pierwsze kroki leżą w tej samej tabeli pod dniem 0
local function firstLeft(player)
  return #Config.daily.first > 0 and progressOf(player, 0, "all") == 0
end

local function tasksOf(player, day, list)
  local tasks = {}
  for i, c in ipairs(list) do
    tasks[i] = { key = c.key, goal = c.goal, money = c.money, xp = c.xp,
      progress = math.min(progressOf(player, day, c.key), c.goal) }
  end
  return tasks
end

local function sendDaily(player)
  local now = os.date("*t")
  local day = dayNumber(now)
  local before, done = streakBefore(player, day), progressOf(player, day, "all") > 0
  local money, xp = setReward(before)
  local bonus = Config.days[now.wday]
  local midnight = os.time({ year = now.year, month = now.month, day = now.day + 1, hour = 0 })
  CnR.sendUi(player, "daily", {
    day = { key = bonus.key, bonus = bonus.bonus }, left = midnight - os.time(now),
    streak = done and math.min(before + 1, Config.daily.maxStreak) or before,
    tasks = tasksOf(player, day, challenges(day)), all = { money = money, xp = xp, done = done },
    first = firstLeft(player) and { tasks = tasksOf(player, 0, Config.daily.first),
      money = Config.daily.firstMoney, xp = Config.daily.firstXp } or nil,
  })
end

-- czy właśnie domknięty: wiersz "all" powstaje raz, więc i premia jest raz
local function setDone(player, day, list)
  for _, c in ipairs(list) do
    if progressOf(player, day, c.key) < c.goal then return false end
  end
  return Database.Execute("INSERT OR IGNORE INTO daily (account_id, day, key, progress) VALUES (?, ?, ?, ?)",
    { player.account, day, "all", 1 }) == 1
end

local function reward(player, money, xp)
  CnR.pay(player, money)
  CnR.addXp(player, xp, true)
end

-- postęp w zadaniu z listy; false, gdy go tam nie ma albo jest już skończone
local function advance(player, day, list, kind)
  for _, c in ipairs(list) do
    if c.key == kind then
      Database.Execute("INSERT OR IGNORE INTO daily (account_id, day, key) VALUES (?, ?, ?)",
        { player.account, day, CnR.progressKey(kind) })
      -- warunek w UPDATE: po osiągnięciu celu nic się nie zmienia, więc nagroda jest raz
      if Database.Execute("UPDATE daily SET progress = progress + 1 "
        .. "WHERE account_id = ? AND day = ? AND key = ? AND progress < ?",
        { player.account, day, CnR.progressKey(kind), c.goal }) ~= 1 then return false end
      if progressOf(player, day, kind) >= c.goal then
        reward(player, c.money, c.xp)
        CnR.say(player, "daily_done", CnR.t(player.lang, "daily_" .. kind, c.goal), c.money, c.xp)
      end
      return true
    end
  end
  return false
end

function CnR.did(player, kind)
  if not player.account then return end
  CnR.recordAction(player, kind)
  local cfg, day = Config.daily, CnR.today()
  local first = advance(player, 0, cfg.first, kind)
  if first and setDone(player, 0, cfg.first) then
    reward(player, cfg.firstMoney, cfg.firstXp)
    CnR.say(player, "first_all", cfg.firstMoney, cfg.firstXp)
  end
  local today = advance(player, day, challenges(day), kind)
  if today and setDone(player, day, challenges(day)) then
    local before = streakBefore(player, day)
    local money, xp = setReward(before)
    reward(player, money, xp)
    CnR.say(player, "daily_all", money, xp, math.min(before + 1, cfg.maxStreak))
  end
  if first or today then sendDaily(player) end
end

function CnR.bonus(player, kind)
  local day = Config.days[os.date("*t").wday]
  local today = (not day.kinds or day.kinds[kind]) and day.bonus or 1
  return today * (1 + Config.levelBonus * ((player.level or 1) - 1))
end

-- Premia jest już zapisana razem z XP.
function CnR.levelUp(player, level)
  if not player.account then return end
  local reward = math.floor(Config.levelReward * level)
  CnR.send(player, "cnr:levelup", level, reward)
end

function CnR.enterProgress(player)
  if not player.account then return end
  sendDaily(player)
  if greeted[player] then return end
  greeted[player] = true
  if firstLeft(player) then
    player.firstTruck = progressOf(player, 0, "truck") == 0
    return CnR.say(player, "first_hello")
  end
  local day = Config.days[os.date("*t").wday]
  CnR.say(player, "daily_hello", CnR.t(player.lang, "day_" .. day.key), math.floor((day.bonus - 1) * 100 + 0.5))
end

-- Wypłata za aktywną grę: liczą się tylko minuty, w których gracz się ruszał.
CnR.every(Config.minute, function()
  local cfg = Config.playPay
  for _, player in pairs(CnR.players) do
    if CnR.able(player) and System.GetTime() - player.movedAt < Config.minute then
      player.played = (player.played or 0) + 1
      if player.played >= cfg.minutes then
        player.played = 0
        local factor = CnR.bonus(player, "play") * (player.role == "civ" and 1 or cfg.service)
        local money, xp = math.floor(cfg.money * factor), math.floor(cfg.xp * factor)
        reward(player, money, xp)
        CnR.say(player, "play_pay", cfg.minutes, money, xp)
      end
    end
  end
end)

local shownDay = dayNumber(os.date("*t"))
CnR.every(1000, function()
  local day = dayNumber(os.date("*t"))
  if day == shownDay then return end
  shownDay = day
  for _, player in pairs(CnR.players) do
    if player.account then sendDaily(player) end
  end
end)
