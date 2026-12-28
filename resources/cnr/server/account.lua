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
  if player.role then CnR.dress(player) end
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
      if CnR.byAccount(row.id) then return CnR.say(player, "auth_in_use") end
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
