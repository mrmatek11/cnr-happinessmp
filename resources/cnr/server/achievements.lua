-- Liczniki konta i tygodnia. Stare tygodnie zostają w bazie.
Database.Execute([[CREATE TABLE IF NOT EXISTS achievements (
  account_id INTEGER NOT NULL, key TEXT NOT NULL, progress INTEGER NOT NULL,
  PRIMARY KEY (account_id, key)
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS weekly (
  week INTEGER NOT NULL, key TEXT NOT NULL, account_id INTEGER NOT NULL, score INTEGER NOT NULL,
  PRIMARY KEY (week, key, account_id)
)]], {})

local cfg = Config.achievements
local function monday()
  local now = os.date("*t")
  return CnR.dayNumber(now) - (now.wday + 5) % 7 -- niedziela ma wday = 1
end

local function advance(player, key, field)
  local args = { player.account, CnR.progressKey(key) }
  Database.Execute("INSERT OR IGNORE INTO achievements (account_id, key, progress) VALUES (?, ?, 0)", args)
  -- Tylko udana zmiana licznika na wartość progu daje nagrodę.
  if Database.Execute([[UPDATE achievements SET progress = progress + 1
    WHERE account_id = ? AND key = ? AND progress < ?]],
    { player.account, CnR.progressKey(key), cfg.tiers[#cfg.tiers][field] }) ~= 1 then return end
  local progress = Database.Select("SELECT progress FROM achievements WHERE account_id = ? AND key = ?", args)[1].progress
  for i, tier in ipairs(cfg.tiers) do
    if progress == tier[field] then
      CnR.pay(player, tier.money)
      CnR.addXp(player, tier.xp, true)
      CnR.say(player, "ach_unlock", CnR.t(player.lang, "ach_" .. key), i, tier.money, tier.xp)
      return
    end
  end
end

local known, ranked = {}, {}
for _, key in ipairs(cfg.kinds) do known[key] = true end
for _, key in ipairs(cfg.weekly) do ranked[key] = true end

function CnR.recordAction(player, kind)
  if not known[kind] then return end
  if ranked[kind] then
    Database.Execute([[INSERT INTO weekly (week, key, account_id, score) VALUES (?, ?, ?, 1)
      ON CONFLICT (week, key, account_id) DO UPDATE SET score = score + 1]], { monday(), kind, player.account })
  end
  advance(player, kind, "goal")
  for _, group in ipairs(cfg.groups) do
    if group.kinds[kind] then advance(player, group.key, "groupGoal") end
  end
end

local function tasksOf(player)
  local counts, tasks = {}, {}
  for _, row in ipairs(Database.Select("SELECT key, progress FROM achievements WHERE account_id = ?", { player.account })) do
    counts[row.key] = row.progress
  end
  local function add(key, field)
    local progress = counts[CnR.progressKey(key)] or 0
    for i, tier in ipairs(cfg.tiers) do
      if progress < tier[field] or i == #cfg.tiers then
        tasks[#tasks + 1] = { key = key, tier = i, progress = progress, goal = tier[field], money = tier.money, xp = tier.xp }
        return
      end
    end
  end
  for _, key in ipairs(cfg.kinds) do add(key, "goal") end
  for _, group in ipairs(cfg.groups) do add(group.key, "groupGoal") end
  return tasks
end

local function leaders()
  local week, top = monday(), {}
  for i, key in ipairs(cfg.weekly) do
    top[i] = { key = key, rows = Database.Select([[SELECT a.name, w.score FROM weekly w
      JOIN accounts a ON a.id = w.account_id WHERE w.week = ? AND w.key = ?
      ORDER BY w.score DESC, w.account_id LIMIT ?]], { week, key, cfg.limit }) }
  end
  return top
end

CnR.on("cnr:achievements", { CnR.oneOf({ "menu", "achievements", "top" }) }, {}, function(player, mode)
  if mode == "menu" then
    CnR.sendUi(player, "achievements", { tasks = tasksOf(player), top = leaders() })
  elseif mode == "achievements" then
    for _, task in ipairs(tasksOf(player)) do
      CnR.say(player, "ach_line", CnR.t(player.lang, "ach_" .. task.key), task.tier, task.progress, task.goal, task.money, task.xp)
    end
  else
    CnR.say(player, "ach_week")
    for _, board in ipairs(leaders()) do
      CnR.say(player, "ach_" .. board.key)
      if #board.rows == 0 then CnR.say(player, "ach_empty") end
      for i, row in ipairs(board.rows) do CnR.say(player, "ach_rank", i, row.name, row.score) end
    end
  end
end)
