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

-- Jeden odczyt na akcję lub otwarcie panelu. Bez pamięci podręcznej między zdarzeniami.
local function readDaily(player, day)
  local first, today, complete = {}, {}, {}
  local rows = Database.Select([[SELECT day, key, progress FROM daily
    WHERE account_id = ? AND day IN (0, ?)
    UNION ALL SELECT day, key, progress FROM daily
    WHERE account_id = ? AND day BETWEEN ? AND ? AND key = 'all' AND progress > 0]],
    { player.account, day, player.account, day - Config.daily.maxStreak, day - 1 })
  for _, row in ipairs(rows) do
    if row.day == 0 then first[row.key] = row.progress
    elseif row.day == day then today[row.key] = row.progress
    else complete[row.day] = true end
  end
  local before = 0
  while complete[day - before - 1] do before = before + 1 end
  return { first = first, today = today, before = before }
end

local function progressOf(counts, key)
  return counts[CnR.progressKey(key)] or 0
end

-- nagroda za komplet po `before` poprzednich dniach z kompletem
local function setReward(before)
  local factor = 1 + Config.daily.streakBonus * (math.min(before + 1, Config.daily.maxStreak) - 1)
  return math.floor(Config.daily.allMoney * factor + 0.5), math.floor(Config.daily.allXp * factor + 0.5)
end

local function tasksOf(counts, list)
  local tasks = {}
  for i, c in ipairs(list) do
    tasks[i] = { key = c.key, goal = c.goal, money = c.money, xp = c.xp,
      progress = math.min(progressOf(counts, c.key), c.goal) }
  end
  return tasks
end

local function sendDaily(player, state, now)
  now = now or os.date("*t")
  local day = dayNumber(now)
  state = state or readDaily(player, day)
  local first = #Config.daily.first > 0 and progressOf(state.first, "all") == 0
  local before, done = state.before, progressOf(state.today, "all") > 0
  local money, xp = setReward(before)
  local bonus = Config.days[now.wday]
  local midnight = os.time({ year = now.year, month = now.month, day = now.day + 1, hour = 0 })
  CnR.sendUi(player, "daily", {
    day = { key = bonus.key, bonus = bonus.bonus }, left = midnight - os.time(now),
    streak = done and math.min(before + 1, Config.daily.maxStreak) or before,
    tasks = tasksOf(state.today, challenges(day)), all = { money = money, xp = xp, done = done },
    first = first and { tasks = tasksOf(state.first, Config.daily.first),
      money = Config.daily.firstMoney, xp = Config.daily.firstXp } or nil,
  })
  return first and state.first
end

local function findTask(list, kind)
  for _, task in ipairs(list) do
    if task.key == kind then return task end
  end
end

local function completesSet(counts, list, task)
  if counts.all then return false end
  for _, other in ipairs(list) do
    if other ~= task and progressOf(counts, other.key) < other.goal then return false end
  end
  return true
end

local function advance(player, day, counts, list, task, streak)
  if not task then return false end
  local key = CnR.progressKey(task.key)
  local progress = counts[key] or 0
  if progress >= task.goal then return false end
  local function increment()
    return Database.Execute([[INSERT INTO daily (account_id, day, key, progress) VALUES (?, ?, ?, 1)
      ON CONFLICT(account_id, day, key) DO UPDATE SET progress = progress + 1 WHERE progress = ?]],
      { player.account, day, key, progress }) == 1
  end

  if progress + 1 < task.goal then
    if not increment() then return false end
    counts[key] = progress + 1
    return true
  end

  local complete = completesSet(counts, list, task)
  local money, xp = 0, 0
  if complete then
    if day == 0 then money, xp = Config.daily.firstMoney, Config.daily.firstXp
    else money, xp = setReward(streak) end
  end
  if not CnR.claimReward(player, task.money + money, task.xp + xp, function()
    return increment() and (not complete or CnR.claimDaily(player, day, "all"))
  end) then return false end
  CnR.say(player, "daily_done", CnR.t(player.lang, "daily_" .. task.key, task.goal), task.money, task.xp)
  if complete then
    counts.all = 1
    if day == 0 then CnR.say(player, "first_all", money, xp)
    else CnR.say(player, "daily_all", money, xp, math.min(streak + 1, Config.daily.maxStreak)) end
  end
  counts[key] = progress + 1
  return true
end

function CnR.did(player, kind)
  if not player.account then return end
  CnR.recordAction(player, kind)
  local cfg, now = Config.daily, os.date("*t")
  local day = dayNumber(now)
  local list = challenges(day)
  local intro, daily = findTask(cfg.first, kind), findTask(list, kind)
  if not intro and not daily then return end
  local state = readDaily(player, day)
  local first = advance(player, 0, state.first, cfg.first, intro)
  local today = advance(player, day, state.today, list, daily, state.before)
  if first or today then sendDaily(player, state, now) end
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
  local first = sendDaily(player)
  if greeted[player] then return end
  greeted[player] = true
  if first then
    player.firstTruck = progressOf(first, "truck") == 0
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
        CnR.pay(player, money)
        CnR.addXp(player, xp, true)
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
