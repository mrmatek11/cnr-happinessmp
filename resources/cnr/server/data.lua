-- Baza, konto, role, kasa i XP. Cały SQL projektu jest tutaj.
-- ponytail: zapytania synchroniczne, każdy zapis blokuje serwer; przejść na wersje Async, gdy tiki zwolnią
Database.Connect(1, "cnr.db")
Database.Execute([[CREATE TABLE IF NOT EXISTS accounts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE COLLATE NOCASE,
  rockstar_id TEXT NOT NULL,
  salt TEXT NOT NULL, hash TEXT NOT NULL,
  money INTEGER NOT NULL CHECK (money >= 0),
  xp INTEGER NOT NULL DEFAULT 0,
  stars INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL, seen_at INTEGER NOT NULL
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS cars (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL,
  car_key TEXT NOT NULL,
  UNIQUE (account_id, car_key)
)]], {})

local failures = {}         -- IP -> { count, since }
local accountCooldowns = {} -- id konta -> cooldowns, żeby ponowne wejście ich nie czyściło

function CnR.levelFor(xp)
  local level = 1
  while level < Config.maxLevel and xp >= Config.levelXp * (level + 1) * level do level = level + 1 end
  return level
end

function CnR.canBeCop(copsNow, total)
  local cops = copsNow + 1
  return cops <= math.max(1, (total - cops) // Config.police.othersPerCop)
end

function CnR.sendState(player)
  CnR.send(player, "cnr:state", player.role or "", player.money, player.xp, player.level, player.stars, player.loot)
end

function CnR.inBase(player)
  return CnR.near(player, Config.spawn, Config.baseRadius)
end

function CnR.addMoney(player, delta)
  delta = math.tointeger(delta)
  if not delta or not player.account then return false end
  local changed = Database.Execute("UPDATE accounts SET money = money + ? WHERE id = ? AND money + ? >= 0",
    { delta, player.account, delta })
  if changed ~= 1 then return false end
  player.money = player.money + delta
  CnR.sendState(player)
  return true
end

function CnR.addXp(player, amount)
  amount = math.tointeger(amount)
  if not amount or amount <= 0 or not player.account then return end
  Database.Execute("UPDATE accounts SET xp = xp + ? WHERE id = ?", { amount, player.account })
  player.xp = player.xp + amount
  local level = CnR.levelFor(player.xp)
  if level > player.level then CnR.say(player, "level_up", level) end
  player.level = level
  CnR.sendState(player)
end

function CnR.carsOf(player)
  return Database.Select("SELECT id, car_key FROM cars WHERE account_id = ? ORDER BY id", { player.account })
end

function CnR.addCar(player, key)
  return Database.Execute("INSERT OR IGNORE INTO cars (account_id, car_key) VALUES (?, ?)",
    { player.account, key }) == 1
end

local function hashPassword(salt, password)
  local hash = salt .. password
  for _ = 1, Config.account.hashRounds do hash = CnR.sha256(hash) end
  return hash
end

local function findAccount(name)
  return Database.Select("SELECT id, salt, hash, money, xp, stars FROM accounts WHERE name = ?", { name })[1]
end

local function inUse(id)
  for _, other in pairs(CnR.players) do
    if other.account == id then return true end
  end
end

local function enter(player, row)
  player.account, player.money, player.xp, player.stars = row.id, row.money, row.xp, row.stars
  player.level, player.bounty = CnR.levelFor(row.xp), 0
  accountCooldowns[row.id] = accountCooldowns[row.id] or player.cooldowns
  player.cooldowns = accountCooldowns[row.id]
  Database.Execute("UPDATE accounts SET seen_at = ? WHERE id = ?", { os.time(), row.id })
  if player.stars > 0 then -- poszukiwany po powrocie nadal jest poszukiwany
    player.lastCrimeAt, player.role = System.GetTime(), "civ"
    CnR.send(player, "cnr:role", "civ")
  end
  CnR.sendState(player)
end

CnR.on("cnr:auth", { CnR.oneOf({ "login", "register" }), CnR.str(256) }, { guest = true },
  function(player, action, password)
    if player.account then return CnR.say(player, "auth_already") end
    local account = Config.account
    if #password < account.minPassword or #password > account.maxPassword then
      return CnR.say(player, "auth_length", account.minPassword, account.maxPassword)
    end
    local ip = Player.GetIP(player.id)
    local now = System.GetTime()
    local failed = failures[ip]
    if not failed or now - failed.since >= account.lockTime then failed = { count = 0, since = now } end
    if failed.count >= account.tries then return CnR.say(player, "auth_locked") end
    local row = findAccount(player.name)

    if action == "register" then
      if row then return CnR.say(player, "auth_exists") end
      -- sól ma być tylko niepowtarzalna, nie tajna
      local salt = ("%016x%016x"):format(math.random(0), math.random(0))
      local created = os.time()
      Database.Insert("INSERT INTO accounts (name, rockstar_id, salt, hash, money, created_at, seen_at) "
        .. "VALUES (?, ?, ?, ?, ?, ?, ?)",
        { player.name, player.rockstarId, salt, hashPassword(salt, password), account.startMoney, created, created })
      enter(player, findAccount(player.name))
      CnR.say(player, "auth_created", player.name)
    else
      if not row or hashPassword(row.salt, password) ~= row.hash then
        -- udane logowanie nie zeruje licznika: własnym kontem dałoby się go czyścić między próbami
        failed.count, failed.since = failed.count + 1, now
        failures[ip] = failed
        return CnR.say(player, "auth_wrong")
      end
      if inUse(row.id) then return CnR.say(player, "auth_in_use") end
      enter(player, row)
      CnR.say(player, "auth_welcome", player.name)
    end
    CnR.say(player, "role_hint")
  end)

CnR.on("cnr:role:pick", { CnR.oneOf({ "civ", "cop", "med" }) }, { alive = true }, function(player, role)
  local name = CnR.t(player.lang, "role_" .. role)
  if player.role == role then return CnR.say(player, "role_same", name) end
  if not CnR.inBase(player) then return CnR.say(player, "not_in_base") end
  if player.stars > 0 then return CnR.say(player, "role_wanted") end
  if CnR.inChase(player) then return CnR.say(player, "role_chase") end
  if player.job then return CnR.say(player, "role_job") end
  if role == "cop" then
    local cops, total = 0, 0
    for _, other in pairs(CnR.players) do
      if other.account then
        total = total + 1
        if other.role == "cop" then cops = cops + 1 end
      end
    end
    if not CnR.canBeCop(cops, total) then return CnR.say(player, "role_cop_full") end
  end
  CnR.reset(player)
  player.role = role
  CnR.send(player, "cnr:role", role)
  CnR.sendState(player)
  CnR.say(player, "role_now", name)
end)

CnR.onLeave(function(player)
  if not player.account then return end
  Database.Execute("UPDATE accounts SET stars = ?, seen_at = ? WHERE id = ?",
    { player.stars, os.time(), player.account })
end)
