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
  stars INTEGER NOT NULL DEFAULT 0, bounty INTEGER NOT NULL DEFAULT 0,
  cash INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL, seen_at INTEGER NOT NULL
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS cars (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL,
  car_key TEXT NOT NULL,
  colour INTEGER NOT NULL DEFAULT 0,
  UNIQUE (account_id, car_key)
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS skins (
  account_id INTEGER NOT NULL, role TEXT NOT NULL, skin INTEGER NOT NULL,
  PRIMARY KEY (account_id, role)
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS looks (
  account_id INTEGER NOT NULL, skin INTEGER NOT NULL, parts TEXT NOT NULL,
  PRIMARY KEY (account_id, skin)
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS weapons (
  account_id INTEGER NOT NULL, weapon TEXT NOT NULL,
  PRIMARY KEY (account_id, weapon)
)]], {})
-- pieniądze z wyścigu należne kontu: wpisowe w puli albo nagroda, której nie dało się wypłacić
Database.Execute("CREATE TABLE IF NOT EXISTS owed (account_id INTEGER PRIMARY KEY, amount INTEGER NOT NULL)", {})
-- baza z pierwszej paczki nie miała koloru auta
if #Database.Select("SELECT name FROM pragma_table_info('cars') WHERE name = ?", { "colour" }) == 0 then
  Database.Execute("ALTER TABLE cars ADD COLUMN colour INTEGER NOT NULL DEFAULT 0", {})
end

local failures, newAccounts = {}, {} -- IP -> { count, since }
local accountCooldowns = {} -- id konta -> cooldowns, żeby ponowne wejście ich nie czyściło

-- licznik dla IP; po upływie `window` liczy od nowa
local function counter(list, ip, window)
  local now = System.GetTime()
  if not list[ip] or now - list[ip].since >= window then list[ip] = { count = 0, since = now } end
  return list[ip]
end

-- długość nowego hasła i próby z tego IP; nil = odmowa, gracz już wie czemu
local function attempts(player, password)
  local account = Config.account
  if #password < account.minPassword or #password > account.maxPassword then
    return CnR.say(player, "auth_length", account.minPassword, account.maxPassword)
  end
  local failed = counter(failures, Player.GetIP(player.id), account.lockTime)
  if failed.count >= account.tries then return CnR.say(player, "auth_locked") end
  return failed
end

local function fail(failed)
  failed.count, failed.since = failed.count + 1, System.GetTime()
end

function CnR.levelFor(xp)
  local level = 1
  while level < Config.maxLevel and xp >= CnR.xpFor(level + 1) do level = level + 1 end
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
  return not Config.base.disabled and CnR.near(player, Config.base, Config.baseRadius)
end

-- baza zastępuje każdy sklep
function CnR.atPlace(player, kind)
  if CnR.inBase(player) then return true end
  for _, place in ipairs(Config.places) do
    if not place.disabled and place.kind == kind and CnR.near(player, place, Config.robbery.radius) then return true end
  end
  return false
end

-- służba zaczyna się i przebiera w bazie, a policja także na komisariacie
local function atStation(player, role)
  if role == "med" then return CnR.inBase(player) end
  return CnR.atPlace(player, "police")
end

function CnR.addMoney(player, delta)
  delta = math.tointeger(delta)
  if not delta or not player.account then return false end
  local changed = Database.Execute("UPDATE accounts SET money = money + ? WHERE id = ? AND money + ? >= 0",
    { delta, player.account, delta })
  if changed ~= 1 then return false end
  player.money = player.money + delta
  if math.abs(delta) >= Config.moneyLog then
    Console.Log(("[cnr] konto=%s zmiana=%+d saldo=%d"):format(player.name:gsub("%c", ""), delta, player.money))
  end
  CnR.sendState(player)
  return true
end

-- tabela owed: kwota należna kontu z wyścigu; 0 kasuje
function CnR.setOwed(account, amount)
  if amount > 0 then
    Database.Execute("INSERT OR REPLACE INTO owed (account_id, amount) VALUES (?, ?)", { account, amount })
  else
    Database.Execute("DELETE FROM owed WHERE account_id = ?", { account })
  end
end

-- wypłaca należne; najpierw kasuje wiersz, więc tylko raz
function CnR.collect(player)
  local row = Database.Select("SELECT amount FROM owed WHERE account_id = ?", { player.account })[1]
  if not row then return end
  CnR.setOwed(player.account, 0)
  CnR.addMoney(player, row.amount)
end

-- own = true: tylko dla niego, bez części dla ekipy
function CnR.addXp(player, amount, own)
  amount = math.tointeger(amount)
  if not amount or amount <= 0 or not player.account then return end
  Database.Execute("UPDATE accounts SET xp = xp + ? WHERE id = ?", { amount, player.account })
  player.xp = player.xp + amount
  local before = player.level
  player.level = CnR.levelFor(player.xp)
  CnR.sendState(player)
  for level = before + 1, player.level do CnR.levelUp(player, level) end
  if player.level > before then CnR.sendCars(player) end -- mogło dojść miejsce na auto
  if own then return end
  for _, mate in ipairs(CnR.mates(player)) do
    if not mate.dead and CnR.near(player, mate, Config.party.shareDistance) then
      CnR.addXp(mate, math.floor(amount * Config.party.share), true)
    end
  end
end

function CnR.carsOf(player)
  return Database.Select("SELECT car_key, colour FROM cars WHERE account_id = ? ORDER BY id", { player.account })
end

function CnR.addCar(player, key, colour)
  return Database.Execute("INSERT OR IGNORE INTO cars (account_id, car_key, colour) VALUES (?, ?, ?)",
    { player.account, key, colour }) == 1
end

function CnR.removeCar(player, key)
  return Database.Execute("DELETE FROM cars WHERE account_id = ? AND car_key = ?", { player.account, key }) == 1
end

function CnR.addWeapon(player, key)
  Database.Execute("INSERT OR IGNORE INTO weapons (account_id, weapon) VALUES (?, ?)", { player.account, key })
end

function CnR.carSlots(player)
  return Config.carSlots.base + player.level // Config.carSlots.every
end

function CnR.sendCars(player)
  local list = {}
  for i, car in ipairs(CnR.carsOf(player)) do list[i] = { key = car.car_key, colour = car.colour } end
  CnR.sendUi(player, "cars", { list = list, slots = CnR.carSlots(player) })
end

-- model i broń roli, w ostatnim stroju
local function dress(player)
  local row = Database.Select("SELECT skin FROM skins WHERE account_id = ? AND role = ?", { player.account, player.role })[1]
  local skins = Config.skins[player.role]
  player.skin = row and skins[row.skin] and row.skin or 1
  local look = player.role == "civ" and Database.Select("SELECT parts FROM looks WHERE account_id = ? AND skin = ?",
    { player.account, player.skin })[1]
  CnR.send(player, "cnr:role", player.role, skins[player.skin].model, look and look.parts or "")
  CnR.sendUi(player, "skin", { role = player.role, id = player.skin })
  if player.role ~= "civ" then return end
  for _, owned in ipairs(Database.Select("SELECT weapon FROM weapons WHERE account_id = ?", { player.account })) do
    local weapon = Config.weapons[owned.weapon] -- nil, gdy broń zniknęła z configu
    if weapon then CnR.send(player, "cnr:weapon:give", weapon.id, weapon.ammo) end
  end
end

local look = Config.look
CnR.on("cnr:look", { CnR.str(look.maxLength) }, { role = "civ", alive = true }, function(player, parts)
  local seen = {}
  for part in (parts .. ","):gmatch("(.-),") do
    local c, d, t = part:match("^(%d+):(%d+):(%d+)$")
    c, d, t = tonumber(c), tonumber(d), tonumber(t)
    if not c or c > look.lastPart or d > look.lastDrawable or t > look.lastTexture or seen[c] then return end
    if part ~= c .. ":" .. d .. ":" .. t then return end
    seen[c] = true
  end
  if player.stars > 0 then return CnR.say(player, "skin_wanted") end
  if not CnR.atPlace(player, "clothes") then return CnR.say(player, "skin_where") end
  if not CnR.addMoney(player, -look.price) then return CnR.say(player, "no_money") end
  Database.Execute("INSERT OR REPLACE INTO looks (account_id, skin, parts) VALUES (?, ?, ?)",
    { player.account, player.skin, parts })
  CnR.send(player, "cnr:look:saved", parts)
  CnR.say(player, "skin_done", look.price)
end)

CnR.on("cnr:skin", { CnR.int(1) }, { alive = true }, function(player, id)
  local skin = player.role and Config.skins[player.role][id]
  if not skin or id == player.skin then return end
  if player.role == "civ" and not CnR.atPlace(player, "clothes") then return CnR.say(player, "skin_where") end
  if player.role ~= "civ" and not atStation(player, player.role) then return CnR.say(player, "not_in_base") end
  if player.stars > 0 then return CnR.say(player, "skin_wanted") end
  if player.level < skin.level then return CnR.say(player, "low_level", skin.level) end
  if skin.price > 0 and not CnR.addMoney(player, -skin.price) then return CnR.say(player, "no_money") end
  Database.Execute("INSERT OR REPLACE INTO skins (account_id, role, skin) VALUES (?, ?, ?)",
    { player.account, player.role, id })
  dress(player)
  CnR.say(player, "skin_done", skin.price)
end)

local function hashPassword(salt, password)
  local hash = salt .. password
  for _ = 1, Config.account.hashRounds do hash = CnR.sha256(hash) end
  return hash
end

-- sól ma być tylko niepowtarzalna, nie tajna
local function newSalt() return ("%016x%016x"):format(math.random(0), math.random(0)) end

local function setPassword(id, password)
  local salt = newSalt()
  Database.Execute("UPDATE accounts SET salt = ?, hash = ? WHERE id = ?", { salt, hashPassword(salt, password), id })
end

local function findAccount(name)
  return Database.Select("SELECT id, name, rockstar_id, salt, hash, money, xp, stars, bounty, cash FROM accounts WHERE name = ?", { name })[1]
end

CnR.findAccount = findAccount

-- hasło tymczasowe dla gracza, który zapomniał swojego
function CnR.resetPassword(row)
  local letters, password = "abcdefghjkmnpqrstuvwxyz23456789", "" -- bez znaków, które się mylą
  for _ = 1, 10 do
    local i = math.random(#letters)
    password = password .. letters:sub(i, i)
  end
  setPassword(row.id, password)
  for _, other in pairs(CnR.players) do -- zgadywał hasło, więc jego IP może być zablokowane
    if not other.account and other.name:lower() == row.name:lower() then failures[Player.GetIP(other.id)] = nil end
  end
  return password
end

local function inUse(id)
  for _, other in pairs(CnR.players) do
    if other.account == id then return true end
  end
end

local function enter(player, row)
  player.account, player.money, player.xp, player.stars = row.id, row.money, row.xp, row.stars
  player.level, player.bounty, player.loot = CnR.levelFor(row.xp), row.bounty, row.cash
  accountCooldowns[row.id] = accountCooldowns[row.id] or player.cooldowns
  player.cooldowns = accountCooldowns[row.id]
  -- gotówka i gwiazdki są teraz przy graczu; zostawione w bazie wróciłyby drugi raz po awarii serwera
  Database.Execute("UPDATE accounts SET seen_at = ?, cash = 0, stars = 0, bounty = 0 WHERE id = ?", { os.time(), row.id })
  if player.stars > 0 then -- poszukiwany po powrocie nadal jest poszukiwany
    player.lastCrimeAt, player.role = System.GetTime(), "civ"
  end
  CnR.sendState(player) -- przed strojem: broń służbowa zależy od poziomu
  if CnR.collectRace then CnR.collectRace(player) end -- wpisowe albo nagroda z wyścigu
  if player.role then dress(player) end
  CnR.sendCars(player)
  CnR.enterProgress(player)
  if CnR.jailed(player) then CnR.jail(player, player.cooldowns.jail - System.GetTime()) end
  if CnR.muted(player) then CnR.send(player, "cnr:mute", player.cooldowns.mute - System.GetTime()) end
end

-- strona GUI jest gotowa (także po przeładowaniu)
CnR.on("cnr:hello", {}, { guest = true }, function(player)
  CnR.sendUi(player, "account", { name = player.name, exists = findAccount(player.name) ~= nil })
  if not player.account then return end
  CnR.sendState(player)
  CnR.sendCars(player)
  CnR.enterProgress(player)
end)

CnR.on("cnr:auth", { CnR.oneOf({ "login", "register" }), CnR.str(256) }, { guest = true },
  function(player, action, password)
    if player.account then return CnR.say(player, "auth_already") end
    local account, failed = Config.account, attempts(player, password)
    if not failed then return end
    local row = findAccount(player.name)

    if action == "register" then
      if row then return CnR.say(player, "auth_exists") end
      local new = counter(newAccounts, Player.GetIP(player.id), account.newWindow)
      if new.count >= account.newPerIp then return CnR.say(player, "auth_too_many") end
      new.count = new.count + 1
      local salt, created = newSalt(), os.time()
      Database.Insert("INSERT INTO accounts (name, rockstar_id, salt, hash, money, created_at, seen_at) "
        .. "VALUES (?, ?, ?, ?, ?, ?, ?)",
        { player.name, player.rockstarId, salt, hashPassword(salt, password), account.startMoney, created, created })
      enter(player, findAccount(player.name))
      CnR.say(player, "auth_created", player.name)
    else
      if not row or hashPassword(row.salt, password) ~= row.hash then
        -- udane logowanie nie zeruje licznika: własnym kontem dałoby się go czyścić między próbami
        fail(failed)
        return CnR.say(player, "auth_wrong")
      end
      if inUse(row.id) then return CnR.say(player, "auth_in_use") end
      enter(player, row)
      CnR.say(player, "auth_welcome", player.name)
    end
    CnR.say(player, "role_hint")
  end)

CnR.on("cnr:password", { CnR.str(256), CnR.str(256) }, {}, function(player, old, new)
  local failed = attempts(player, new)
  if not failed then return end
  local row = findAccount(player.name)
  if hashPassword(row.salt, old) ~= row.hash then
    fail(failed)
    return CnR.say(player, "password_wrong")
  end
  setPassword(row.id, new)
  CnR.say(player, "password_done")
end)

CnR.on("cnr:role:pick", { CnR.oneOf({ "civ", "cop", "med" }) }, { alive = true }, function(player, role)
  local name = CnR.t(player.lang, "role_" .. role)
  if player.role == role then return CnR.say(player, "role_same", name) end
  if not atStation(player, role) then return CnR.say(player, "not_in_base") end
  if player.stars > 0 then return CnR.say(player, "role_wanted") end
  if CnR.inChase(player) then return CnR.say(player, "role_chase") end
  if player.job then return CnR.say(player, "role_job") end
  if role == "cop" then
    local cops, total = 0, 0
    for _, other in pairs(CnR.players) do
      if other.account then
        total = total + 1
        if other.role == "cop" and System.GetTime() - other.movedAt < Config.police.afk then cops = cops + 1 end
      end
    end
    if not CnR.canBeCop(cops, total) then return CnR.say(player, "role_cop_full") end
  end
  CnR.reset(player)
  player.role = role
  dress(player)
  CnR.sendState(player)
  CnR.say(player, "role_now", name)
end)

-- broń służbowa i amunicja od nowa
CnR.on("cnr:gear", {}, { role = "cop", alive = true }, function(player)
  if not atStation(player, "cop") then return CnR.say(player, "not_in_base") end
  if not CnR.ready(player, "gear", Config.police.gearCooldown) then return CnR.say(player, "wait") end
  dress(player)
  CnR.say(player, "gear_done")
end)

-- gotówkę z ręki można stracić, w banku jest bezpieczna
CnR.on("cnr:bank", {}, { alive = true }, function(player)
  if not CnR.atPlace(player, "bank") then return CnR.say(player, "bank_where") end
  if player.stars > 0 then return CnR.say(player, "bank_wanted") end
  local cash = player.loot
  if cash == 0 then return CnR.say(player, "bank_empty") end
  player.loot = 0 -- najpierw zero: błąd bazy nie może podwoić kasy
  CnR.addMoney(player, cash)
  CnR.say(player, "bank_done", cash)
end)

local function save(player)
  if not player.account then return end
  -- wyjście rannego kosztuje tyle, co szpital
  if player.dead then player.loot = math.min(player.loot, player.keptLoot or 0) end
  Database.Execute("UPDATE accounts SET stars = ?, bounty = ?, cash = ?, seen_at = ? WHERE id = ?",
    { player.stars, player.bounty, player.loot, os.time(), player.account })
end
CnR.onLeave(save)
-- przeładowanie trybu: nikt nie wychodzi, a stan graczy jest tylko w pamięci
Events.Subscribe("resourceStop", function(name)
  if name ~= "cnr" then return end
  for _, player in pairs(CnR.players) do save(player) end
end)
