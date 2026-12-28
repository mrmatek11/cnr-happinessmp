-- Wyzwania dnia, bonus dnia, mnożnik nagród i nagroda za awans.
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

function CnR.claimHint(player, day)
  return Database.Execute("INSERT OR IGNORE INTO daily (account_id, day, key, progress) VALUES (?, ?, ?, ?)",
    { player.account, day, "market", 1 }) == 1
end

local function challenges(day)
  local list = {}
  for i, group in ipairs(Config.daily.groups) do list[i] = group[day % #group + 1] end
  return list
end

local function progressOf(player, day, key)
  local row = Database.Select("SELECT progress FROM daily WHERE account_id = ? AND day = ? AND key = ?",
    { player.account, day, key })[1]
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

local function sendDaily(player)
  local now = os.date("*t")
  local day = dayNumber(now)
  local tasks = {}
  for i, c in ipairs(challenges(day)) do
    tasks[i] = { key = c.key, goal = c.goal, money = c.money, xp = c.xp,
      progress = math.min(progressOf(player, day, c.key), c.goal) }
  end
  local before, done = streakBefore(player, day), progressOf(player, day, "all") > 0
  local money, xp = setReward(before)
  local bonus = Config.days[now.wday]
  local midnight = os.time({ year = now.year, month = now.month, day = now.day + 1, hour = 0 })
  CnR.sendUi(player, "daily", {
    day = { key = bonus.key, bonus = bonus.bonus }, left = midnight - os.time(now),
    streak = done and math.min(before + 1, Config.daily.maxStreak) or before,
    tasks = tasks, all = { money = money, xp = xp, done = done },
  })
end

local function finishSet(player, day)
  for _, c in ipairs(challenges(day)) do
    if progressOf(player, day, c.key) < c.goal then return end
  end
  -- wiersz "all" powstaje raz, więc i premia jest raz
  if Database.Execute("INSERT OR IGNORE INTO daily (account_id, day, key, progress) VALUES (?, ?, ?, ?)",
    { player.account, day, "all", 1 }) ~= 1 then return end
  local before = streakBefore(player, day)
  local money, xp = setReward(before)
  CnR.addMoney(player, money)
  CnR.addXp(player, xp, true)
  CnR.say(player, "daily_all", money, xp, math.min(before + 1, Config.daily.maxStreak))
end

function CnR.did(player, kind)
  if not player.account then return end
  CnR.recordAction(player, kind)
  local day = dayNumber(os.date("*t"))
  for _, c in ipairs(challenges(day)) do
    if c.key == kind then
      Database.Execute("INSERT OR IGNORE INTO daily (account_id, day, key) VALUES (?, ?, ?)",
        { player.account, day, kind })
      -- warunek w UPDATE: po osiągnięciu celu nic się nie zmienia, więc nagroda jest raz
      if Database.Execute("UPDATE daily SET progress = progress + 1 "
        .. "WHERE account_id = ? AND day = ? AND key = ? AND progress < ?",
        { player.account, day, kind, c.goal }) ~= 1 then return end
      if progressOf(player, day, kind) >= c.goal then
        CnR.addMoney(player, c.money)
        CnR.addXp(player, c.xp, true)
        CnR.say(player, "daily_done", CnR.t(player.lang, "daily_" .. kind, c.goal), c.money, c.xp)
        finishSet(player, day)
      end
      return sendDaily(player)
    end
  end
end

function CnR.bonus(player, kind)
  local day = Config.days[os.date("*t").wday]
  local today = (not day.kinds or day.kinds[kind]) and day.bonus or 1
  return today * (1 + Config.levelBonus * ((player.level or 1) - 1))
end

function CnR.levelUp(player, level)
  if not player.account then return end
  local reward = math.floor(Config.levelReward * level)
  CnR.addMoney(player, reward)
  CnR.send(player, "cnr:levelup", level, reward)
  CnR.say(player, "level_up", level)
  CnR.say(player, "level_reward", reward)
end

function CnR.enterProgress(player)
  if not player.account then return end
  sendDaily(player)
  if greeted[player] then return end
  greeted[player] = true
  local day = Config.days[os.date("*t").wday]
  CnR.say(player, "daily_hello", CnR.t(player.lang, "day_" .. day.key), math.floor((day.bonus - 1) * 100 + 0.5))
end

local shownDay = dayNumber(os.date("*t"))
CnR.every(1000, function()
  local day = dayNumber(os.date("*t"))
  if day == shownDay then return end
  shownDay = day
  for _, player in pairs(CnR.players) do
    if player.account then sendDaily(player) end
  end
end)
