-- Konto: rejestracja, logowanie, hasło i wejście do gry.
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

-- Format ze starszych baz. Nowych kont w tym formacie używamy wyłącznie w lokalnym dev.
local function legacy(salt, password)
  local hash = salt .. password
  for _ = 1, Config.account.hashRounds do hash = CnR.sha256(hash) end
  return hash
end

local function newSalt()
  return Database.Select("SELECT lower(hex(randomblob(16))) AS value", {})[1].value
end

local keyFile = io.open("cnr-auth.key", "r")
local key = keyFile and keyFile:read("l")
if keyFile then keyFile:close() end
local localTest = Config.dev and not keyFile
if localTest then
  Console.Log("[cnr] Test lokalny bez Argon2id. Uzywaj tylko kont testowych.")
elseif not key or #key ~= 64 then
  Console.Log("[cnr] Brak cnr-auth.key. Uruchom tools/cnr_auth.py i przeladuj cnr.")
end

local function unavailable(player)
  CnR.say(player, "auth_unavailable")
end

-- Jedno żądanie na gracza. Po zmianie sesji lub przekroczeniu czasu stara odpowiedź przepada.
local function derive(player, salt, password, stored, done)
  if localTest and not stored then return done(legacy(salt, password)) end
  if not key or #key ~= 64 then return unavailable(player) end
  if player.authPending and System.GetTime() < player.authPending.untilAt then
    return CnR.say(player, "auth_busy")
  end
  local request = { untilAt = System.GetTime() + Config.account.timeout }
  player.authPending = request
  local body = CnR.sha256(salt .. password) .. (stored and " " .. stored or "")
  local function reply(status, result)
    if CnR.players[player.id] ~= player or player.authPending ~= request then return end
    player.authPending = nil
    if System.GetTime() >= request.untilAt or status ~= 200 or type(result) ~= "string" then return unavailable(player) end
    if stored and result == "wrong" then return done(false) end
    if stored and result == "ok" then return done(stored) end
    if not result:match("^%$argon2id%$v=%d+%$m=%d+,t=%d+,p=%d+%$[%w+/]+%$[%w+/]+$") then return unavailable(player) end
    done(result)
  end
  local ok = pcall(HTTP.RequestAsync, "http://127.0.0.1:19471/v1", "post", body, "text/plain",
    { ["X-CnR-Key"] = key }, reply)
  if not ok then reply(0); return end
  Thread.Create(function()
    Thread.Pause(Config.account.timeout)
    if player.authPending == request then reply(0) end
  end)
end

local function verify(player, row, password, done)
  if not row then return done(false) end
  if row.hash:find("^%$argon2id%$") then return derive(player, row.salt, password, row.hash, done) end
  if legacy(row.salt, password) ~= row.hash then return done(false) end
  if localTest then return done(row.hash) end
  derive(player, row.salt, password, nil, done)
end

local function setPassword(player, row, password, done)
  if localTest and row.hash:find("^%$argon2id%$") then return unavailable(player) end
  local salt = newSalt()
  derive(player, salt, password, nil, function(hash)
    if player.account ~= row.id and not CnR.isAdmin(player) then return end
    if Database.Execute("UPDATE accounts SET salt = ?, hash = ? WHERE id = ? AND hash = ?",
      { salt, hash, row.id, row.hash }) ~= 1 then return unavailable(player) end
    done()
  end)
end

local function findAccount(name)
  return Database.Select("SELECT id, name, rockstar_id, salt, hash, money, xp, stars, bounty, cash FROM accounts WHERE name = ?", { name })[1]
end

CnR.findAccount = findAccount

-- Hasło serwera do zakładania kont: pierwszy wiersz haslo-serwera.txt obok cnr.db, czytany za każdym razem.
-- Bez pliku albo z pustym wierszem serwer jest otwarty.
local function serverPassword()
  local file = io.open("haslo-serwera.txt", "r")
  if not file then return end
  local line = (file:read("l") or ""):gsub("^\239\187\191", ""):match("^%s*(.-)%s*$")
  file:close()
  return line ~= "" and line or nil
end

-- Woła cnr:join, więc limit działa też, gdy strona GUI nigdy się nie wczyta.
function CnR.guestLimit(player)
  if not serverPassword() then return end
  Thread.Create(function()
    Thread.Pause(Config.account.guestTime)
    if CnR.players[player.id] == player and not player.account and serverPassword() then
      Player.Kick(player.id, CnR.t(player.lang, "access_kick"))
    end
  end)
end

-- hasło tymczasowe dla gracza, który zapomniał swojego
function CnR.resetPassword(admin, row, done)
  local password = newSalt():sub(1, 20)
  setPassword(admin, row, password, function()
    for _, other in pairs(CnR.players) do
      if not other.account and other.name:lower() == row.name:lower() then failures[Player.GetIP(other.id)] = nil end
    end
    done(password)
  end)
end

-- Zmiana soli (także reset) i unieważnienie kluczy w tym samym zapisie SQLite.
Database.Execute([[CREATE TABLE IF NOT EXISTS login_keys (
  id INTEGER PRIMARY KEY, account_id INTEGER NOT NULL, digest TEXT NOT NULL UNIQUE, expires INTEGER NOT NULL
)]], {})
Database.Execute("CREATE INDEX IF NOT EXISTS login_owner ON login_keys(account_id)", {})
Database.Execute([[CREATE TRIGGER IF NOT EXISTS revoke_password AFTER UPDATE OF salt ON accounts BEGIN
  DELETE FROM login_keys WHERE account_id = NEW.id;
END]], {})

local cfg = Config.account
local function administrator(player)
  return CnR.admins()[player.name:lower()] == true
end

-- Losowość systemowa z lokalnego procesu. Spóźniona odpowiedź nie może wznowić starej sesji.
local function randomKey(player, done)
  if not key or #key ~= 64 then return done() end
  local pending = true
  local function reply(status, value)
    if not pending or CnR.players[player.id] ~= player then return end
    pending = false
    if status == 200 and type(value) == "string" and #value == 64 and value:match("^[0-9a-f]+$") then
      done(value)
    else
      done()
    end
  end
  if not pcall(HTTP.RequestAsync, "http://127.0.0.1:19471/token", "post", "1", "text/plain",
    { ["X-CnR-Key"] = key }, reply) then return reply(0) end
  Thread.Create(function()
    Thread.Pause(cfg.timeout)
    reply(0)
  end)
end

local function digest(value, ip)
  return CnR.sha256(value .. "|" .. ip)
end

local function expiry()
  return os.time() + cfg.keyDays * 86400
end

local function deliver(player, hash, value)
  player.loginDigest = hash
  pcall(CnR.sendUi, player, "loginKey", { value = value })
end

local function remember(player, row)
  if administrator(player) then return CnR.say(player, "ui_admin_password") end
  local ip = Player.GetIP(player.id)
  if not ip or ip == "" then return end
  randomKey(player, function(value)
    if not value or player.forgotten or administrator(player) or CnR.banned(player) then return end
    local hash = digest(value, ip)
    Database.Execute("DELETE FROM login_keys WHERE expires <= ?", { os.time() })
    if Database.Execute([[INSERT INTO login_keys(account_id, digest, expires)
      SELECT id, ?, ? FROM accounts WHERE id = ? AND salt = ?]], { hash, expiry(), row.id, row.salt }) ~= 1 then return end
    Database.Execute([[DELETE FROM login_keys WHERE id IN (SELECT id FROM login_keys
      WHERE account_id = ? ORDER BY id DESC LIMIT -1 OFFSET ?)]], { row.id, cfg.keyLimit })
    deliver(player, hash, value)
  end)
end

CnR.on("cnr:forget", {}, {}, function(player)
  player.forgotten = true
  if player.loginDigest then
    Database.Execute("DELETE FROM login_keys WHERE account_id = ? AND digest = ?", { player.account, player.loginDigest })
  end
  deliver(player)
  CnR.say(player, "ui_forgotten")
end)

local function enter(player, row, message, save)
  -- Najpierw zaległy zapis z poprzedniego wyjścia, więc konto czytamy od nowa.
  local saved, guns = CnR.settleSave(row.id)
  row = saved and findAccount(player.name)
  if not row then return unavailable(player) end
  -- Dopiero po udanym zapisie przenosimy stan z bazy do pamięci.
  if Database.Execute("UPDATE accounts SET seen_at = ?, cash = 0, stars = 0, bounty = 0 WHERE id = ?",
    { os.time(), row.id }) ~= 1 then return unavailable(player) end
  player.account, player.money, player.xp, player.stars = row.id, row.money, row.xp, row.stars
  player.level, player.bounty, player.loot = CnR.levelFor(row.xp), row.bounty, row.cash
  player.guns = guns
  local kept = accountCooldowns[row.id]
  -- wyciszenie nałożone jeszcze na gościa przechodzi na konto; zostaje dłuższe
  if kept then kept.mute = math.max(kept.mute or 0, player.cooldowns.mute or 0) end
  accountCooldowns[row.id] = kept or player.cooldowns
  player.cooldowns = accountCooldowns[row.id]
  -- od razu do gry, bez wyboru; inną rolę bierze się w bazie albo wraca z przerwanym zadaniem
  player.role = CnR.pausedRole and CnR.pausedRole(player) or "civ"
  CnR.loadRank(player)
  if player.stars > 0 then player.lastCrimeAt = System.GetTime() end -- poszukiwany po powrocie nadal jest poszukiwany
  CnR.sendState(player) -- przed strojem: broń służbowa zależy od poziomu
  if CnR.collectRace then CnR.collectRace(player) end -- wpisowe albo nagroda z wyścigu
  CnR.dress(player)
  if player.role == "cop" then CnR.giveVest(player) end -- wraca do przerwanego zadania
  CnR.sendCars(player)
  CnR.sendVests(player)
  CnR.sendKits(player)
  CnR.enterProgress(player)
  if CnR.muted(player) then CnR.send(player, "cnr:mute", player.cooldowns.mute - System.GetTime()) end
  CnR.say(player, message, player.name)
  CnR.say(player, "role_hint")
  if not CnR.starterKey(player) then CnR.say(player, "starter_hint") end -- także stare konta, aż ktoś odbierze
  if CnR.resumeJob then CnR.resumeJob(player) end
  if save then remember(player, row) end
end

CnR.on("cnr:key", { CnR.str(64) }, { guest = true }, function(player, value)
  if player.account or player.keyTried then return end
  player.keyTried = true
  local ip = Player.GetIP(player.id)
  if not ip or ip == "" then return deliver(player) end
  local failed = counter(failures, ip, cfg.lockTime)
  if failed.count >= cfg.tries then return deliver(player) end
  local row, old = findAccount(player.name), digest(value, ip)
  Database.Execute("DELETE FROM login_keys WHERE expires <= ?", { os.time() })
  if not row or not Database.Select("SELECT id FROM login_keys WHERE account_id = ? AND digest = ?", { row.id, old })[1] then
    fail(failed)
    return deliver(player)
  end
  if administrator(player) then
    Database.Execute("DELETE FROM login_keys WHERE account_id = ?", { row.id })
    deliver(player)
    return CnR.sendUi(player, "adminPassword", {})
  end
  if CnR.byAccount(row.id) or CnR.banned(player) then return deliver(player) end
  randomKey(player, function(nextKey)
    if player.account then return end
    local current = findAccount(player.name)
    if not nextKey or not current or current.id ~= row.id or administrator(player) or CnR.banned(player)
      or CnR.byAccount(row.id) or Player.GetIP(player.id) ~= ip or failed.count >= cfg.tries then return deliver(player) end
    local hash = digest(nextKey, ip)
    if Database.Execute([[UPDATE login_keys SET digest = ?, expires = ?
      WHERE account_id = ? AND digest = ? AND expires > ?]], { hash, expiry(), row.id, old, os.time() }) ~= 1 then
      fail(failed)
      return deliver(player)
    end
    deliver(player, hash, nextKey)
    enter(player, current, "auth_welcome")
  end)
end)

-- strona GUI jest gotowa (także po przeładowaniu)
CnR.on("cnr:hello", {}, { guest = true }, function(player)
  CnR.sendUi(player, "account", { name = player.name, exists = findAccount(player.name) ~= nil,
    access = serverPassword() ~= nil, tryKey = not player.account and not player.keyTried })
  if not player.account then return end
  CnR.sendState(player)
  CnR.sendCars(player)
  CnR.sendVests(player)
  CnR.sendKits(player)
  CnR.enterProgress(player)
end)

-- hasło serwera; idzie tuż przed rejestracją
CnR.on("cnr:access", { CnR.str(64) }, { guest = true }, function(player, password)
  if player.account then return end
  local failed = counter(failures, Player.GetIP(player.id), Config.account.lockTime)
  if failed.count >= Config.account.tries then return end -- powie to rejestracja
  player.access = password == serverPassword()
  if not player.access then
    fail(failed)
    CnR.say(player, "access_wrong")
  end
end)

CnR.on("cnr:auth", { CnR.oneOf({ "login", "register", "loginSave", "registerSave" }), CnR.str(256) }, { guest = true },
  function(player, action, password)
    if player.account then return CnR.say(player, "auth_already") end
    local account, failed = Config.account, attempts(player, password)
    if not failed then return end
    local row = findAccount(player.name)

    local save = action:sub(-4) == "Save"
    if action == "register" or action == "registerSave" then
      if row then return CnR.say(player, "auth_exists") end
      if serverPassword() and not player.access then
        return player.access == nil and CnR.say(player, "access_needed") or nil
      end
      local new = counter(newAccounts, Player.GetIP(player.id), account.newWindow)
      if new.count >= account.newPerIp then return CnR.say(player, "auth_too_many") end
      local salt = newSalt()
      return derive(player, salt, password, nil, function(hash)
        if player.account then return end
        if new.count >= account.newPerIp then return CnR.say(player, "auth_too_many") end
        local created = os.time()
        if Database.Execute("INSERT OR IGNORE INTO accounts (name, rockstar_id, salt, hash, money, created_at, seen_at) "
          .. "VALUES (?, ?, ?, ?, ?, ?, ?)",
          { player.name, player.rockstarId, salt, hash, account.startMoney, created, created }) ~= 1 then
          return CnR.say(player, "auth_exists")
        end
        new.count = new.count + 1
        enter(player, findAccount(player.name), "auth_created", save)
      end)
    end
    verify(player, row, password, function(hash)
      if not hash then
        fail(failed)
        return CnR.say(player, "auth_wrong")
      end
      if player.account or CnR.byAccount(row.id) then return CnR.say(player, "auth_in_use") end
      local current = findAccount(player.name)
      if not current or current.id ~= row.id or current.hash ~= row.hash then return unavailable(player) end
      if hash ~= row.hash and Database.Execute("UPDATE accounts SET hash = ? WHERE id = ? AND hash = ?",
        { hash, row.id, row.hash }) ~= 1 then return unavailable(player) end
      enter(player, current, "auth_welcome", save)
    end)
  end)

CnR.on("cnr:password", { CnR.str(256), CnR.str(256) }, {}, function(player, old, new)
  local failed = attempts(player, new)
  if not failed then return end
  local row = findAccount(player.name)
  verify(player, row, old, function(hash)
    if not hash then
      fail(failed)
      return CnR.say(player, "password_wrong")
    end
    setPassword(player, row, new, function() deliver(player); CnR.say(player, "password_done") end)
  end)
end)

-- Błędy skryptu od graczy, żeby było je widać w logu serwera.
CnR.on("cnr:error", { CnR.str(Config.errors.length) }, { guest = true, cooldown = 50 }, function(player, text)
  player.errors = (player.errors or 0) + 1
  if player.errors > Config.errors.max then return end
  Console.Log(("[cnr] BLAD U GRACZA %s: %s"):format(player.name or player.id, (text:gsub("[{}]", ""))))
end)
