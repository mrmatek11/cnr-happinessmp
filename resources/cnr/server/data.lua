-- Baza: tabele, kasa, XP, auta, broń i zapis gracza przy wyjściu.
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
Database.Execute([[CREATE TABLE IF NOT EXISTS starter_cars (
  account_id INTEGER PRIMARY KEY,
  car_key TEXT NOT NULL
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS skins (
  account_id INTEGER NOT NULL, role TEXT NOT NULL, skin INTEGER NOT NULL,
  PRIMARY KEY (account_id, role)
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS vests (
  account_id INTEGER NOT NULL, vest TEXT NOT NULL, count INTEGER NOT NULL,
  PRIMARY KEY (account_id, vest)
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS kits (
  account_id INTEGER NOT NULL, kit TEXT NOT NULL, count INTEGER NOT NULL,
  PRIMARY KEY (account_id, kit)
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS looks (
  account_id INTEGER NOT NULL, skin INTEGER NOT NULL, parts TEXT NOT NULL,
  PRIMARY KEY (account_id, skin)
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS weapons (
  account_id INTEGER NOT NULL, weapon TEXT NOT NULL,
  PRIMARY KEY (account_id, weapon)
)]], {})
-- NULL oznacza broń sprzed 0.7.10. Zera nie uzupełniamy przy restarcie.
if #Database.Select("SELECT name FROM pragma_table_info('weapons') WHERE name = ?", { "ammo" }) == 0 then
  Database.Execute("ALTER TABLE weapons ADD COLUMN ammo INTEGER", {})
end
for key, weapon in pairs(Config.weapons) do
  Database.Execute("UPDATE weapons SET ammo = ? WHERE weapon = ? AND ammo IS NULL", { weapon.ammo, key })
end
-- XP zdobyte pracą w policji, u medyka i mechanika; liczy się osobno, obok XP konta
Database.Execute([[CREATE TABLE IF NOT EXISTS role_xp (
  account_id INTEGER NOT NULL, role TEXT NOT NULL, xp INTEGER NOT NULL,
  PRIMARY KEY (account_id, role)
)]], {})
-- pieniądze z wyścigu należne kontu: wpisowe w puli albo nagroda, której nie dało się wypłacić
Database.Execute("CREATE TABLE IF NOT EXISTS owed (account_id INTEGER PRIMARY KEY, amount INTEGER NOT NULL)", {})
-- rekordy tras wyścigów; track = numery miejsc i długość, więc przesunięte miejsce to nowa trasa
Database.Execute("CREATE TABLE IF NOT EXISTS race_records (track TEXT PRIMARY KEY, account_id INTEGER NOT NULL, ms INTEGER NOT NULL)", {})
-- baza z pierwszej paczki nie miała koloru auta
if #Database.Select("SELECT name FROM pragma_table_info('cars') WHERE name = ?", { "colour" }) == 0 then
  Database.Execute("ALTER TABLE cars ADD COLUMN colour INTEGER NOT NULL DEFAULT 0", {})
end
-- wygląd z warsztatu; -1 = jak z fabryki, a drugi kolor wtedy taki jak pierwszy
for _, name in ipairs({ "colour2", "gloss", "livery", "extras", "health" }) do
  if #Database.Select("SELECT name FROM pragma_table_info('cars') WHERE name = ?", { name }) == 0 then
    Database.Execute("ALTER TABLE cars ADD COLUMN " .. name .. " INTEGER NOT NULL DEFAULT -1", {})
  end
end

function CnR.levelFor(xp, step)
  local level = 1
  while level < Config.maxLevel and xp >= CnR.xpFor(level + 1, step) do level = level + 1 end
  return level
end

local function serving(player) return player.role and player.role ~= "civ" end

function CnR.loadRank(player)
  local row = Database.Select("SELECT xp FROM role_xp WHERE account_id = ? AND role = ?", { player.account, player.role })[1]
  player.rankXp = row and row.xp or 0
end

local function saveRank(player, xp)
  return Database.Execute("INSERT OR REPLACE INTO role_xp (account_id, role, xp) VALUES (?, ?, ?)", { player.account, player.role, xp }) == 1
end

-- poziom, który odblokowuje mundury i auta służbowe; u cywila poziom konta
function CnR.rankOf(player)
  return serving(player) and CnR.levelFor(player.rankXp or 0, Config.rankXp) or player.level
end

function CnR.canBeCop(copsNow, total)
  local cops = copsNow + 1
  return cops <= math.max(1, (total - cops) // Config.police.othersPerCop)
end

function CnR.sendState(player)
  CnR.send(player, "cnr:state", player.role or "", player.money, player.xp, player.level, player.stars, player.loot,
    serving(player) and CnR.rankOf(player) or 0, player.rankXp or 0)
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

-- Tylko synchroniczne zapisy SQLite. Żadnych zdarzeń ani zmian gracza przed COMMIT.
local function transaction(write)
  local started = false
  local ok, err = pcall(function()
    assert(Database.Execute("BEGIN IMMEDIATE", {}) >= 0)
    started = true
    assert(write(), "nie zapisano wszystkich zmian")
    assert(Database.Execute("COMMIT", {}) >= 0)
  end)
  if not ok then
    if started then
      local rolled = pcall(Database.Execute, "ROLLBACK", {})
      if not rolled then Console.Log("[cnr] Błąd ROLLBACK, sprawdź bazę") end
    end
    Console.Log("[cnr] Błąd transakcji: " .. tostring(err))
  end
  return ok
end

local function changeMoney(player, delta, write, deposit)
  delta = math.tointeger(delta)
  if not delta or not player.account or player.money + delta < 0 then return false end
  local function update()
    if deposit then
      return Database.Execute("UPDATE accounts SET money = money + ?, cash = 0 WHERE id = ?", { delta, player.account }) == 1
    end
    return Database.Execute("UPDATE accounts SET money = money + ? WHERE id = ? AND money + ? >= 0",
      { delta, player.account, delta }) == 1
  end
  if write then
    if not transaction(function() return update() and write() end) then return false end
  else
    local ok, changed = pcall(update)
    if not ok then Console.Log("[cnr] Błąd zapisu salda: " .. tostring(changed)) end
    if not ok or not changed then return false end
  end
  player.money = player.money + delta
  if deposit then player.loot = 0 end
  if math.abs(delta) >= Config.moneyLog then
    Console.Log(("[cnr] konto=%s zmiana=%+d saldo=%d"):format(player.name:gsub("%c", ""), delta, player.money))
  end
  if delta ~= 0 or deposit then CnR.sendState(player) end
  return true
end

function CnR.addMoney(player, delta, write)
  return changeMoney(player, delta, write, false)
end

-- Wpisowe pozostaje do zwrotu aż do zatwierdzenia podziału całej puli.
function CnR.setOwed(account, amount)
  if amount > 0 then
    return Database.Execute("INSERT OR REPLACE INTO owed (account_id, amount) VALUES (?, ?)", { account, amount }) == 1
  end
  return Database.Execute("DELETE FROM owed WHERE account_id = ?", { account }) == 1
end

function CnR.settleRace(owed, stakes)
  return transaction(function()
    for account, amount in pairs(owed) do
      if stakes[account] then
        if not CnR.setOwed(account, amount) then return false end
      elseif amount > 0 then
        -- Niewypłacony zwrot z próby solo pozostaje należny obok nagrody.
        if Database.Execute("INSERT INTO owed (account_id, amount) VALUES (?, ?) "
          .. "ON CONFLICT(account_id) DO UPDATE SET amount = amount + excluded.amount", { account, amount }) ~= 1 then
          return false
        end
      end
    end
    return true
  end)
end

function CnR.raceRecord(track)
  return Database.Select("SELECT a.name, r.ms FROM race_records r JOIN accounts a ON a.id = r.account_id WHERE r.track = ?", { track })[1]
end

function CnR.setRaceRecord(track, player, ms)
  Database.Execute("INSERT OR REPLACE INTO race_records (track, account_id, ms) VALUES (?, ?, ?)", { track, player.account, ms })
end

-- Zmiana salda i usunięcie tej konkretnej należności są niepodzielne.
function CnR.collect(player)
  local row = Database.Select("SELECT amount FROM owed WHERE account_id = ?", { player.account })[1]
  if not row then return true end
  local paid = CnR.addMoney(player, row.amount, function()
    return Database.Execute("DELETE FROM owed WHERE account_id = ? AND amount = ?", { player.account, row.amount }) == 1
  end)
  if not paid then CnR.say(player, "payment_failed") end
  return paid
end

-- Stan gracza zmieniamy dopiero po zapisie XP, premii i ewentualnej rangi.
local function writeXp(player, xp, rankXp, bonus, claim)
  local function write()
    if claim and not claim() then return false end
    return Database.Execute("UPDATE accounts SET xp = ?, money = money + ? WHERE id = ?",
      { xp, bonus, player.account }) == 1 and (not rankXp or saveRank(player, rankXp))
  end
  if rankXp or claim then
    if not transaction(write) then return false end
    if rankXp then player.rankXp = rankXp end
  else
    local ok, saved = pcall(write)
    if not ok or not saved then
      Console.Log("[cnr] Błąd zapisu XP konta " .. player.account)
      return false
    end
  end
  player.xp, player.level = xp, CnR.levelFor(xp)
  player.money = player.money + bonus
  return true
end

-- tylko panel testowy: ustawia XP w obie strony, bez nagród za awans
function CnR.setXp(player, xp)
  local rankXp = serving(player) and xp * Config.rankXp // Config.levelXp
  if not writeXp(player, xp, rankXp, 0) then return false end
  CnR.sendState(player)
  CnR.sendCars(player)
  return true
end

-- Wypłata za próg i zapis postępu mają wspólny COMMIT.
local function award(player, amount, own, bonus, claim)
  local before, rank = player.level, CnR.rankOf(player)
  local xp = player.xp + amount
  local level = CnR.levelFor(xp)
  local rankXp = not own and serving(player) and (player.rankXp or 0) + amount
  for n = before + 1, level do bonus = bonus + math.floor(Config.levelReward * n) end
  if not writeXp(player, xp, rankXp, bonus, claim) then return false end
  if rankXp and CnR.rankOf(player) > rank then CnR.say(player, "rank_up", CnR.rankOf(player)) end
  CnR.sendState(player)
  for level = before + 1, player.level do CnR.levelUp(player, level) end
  if player.level > before then CnR.sendCars(player) end -- mogło dojść miejsce na auto
  return true
end

function CnR.claimReward(player, money, xp, claim)
  if award(player, xp, true, money, claim) then return true end
  CnR.say(player, "reward_retry")
  return false
end

-- Premie osobiste nie zwiększają rangi i nie dzielą XP z ekipą.
function CnR.addXp(player, amount, own)
  amount = math.tointeger(amount)
  if not amount or amount <= 0 or not player.account then return end
  if not award(player, amount, own, 0) then return false end
  if own then return end
  for _, mate in ipairs(CnR.mates(player)) do
    if not mate.dead and CnR.near(player, mate, Config.party.shareDistance) then
      CnR.addXp(mate, math.floor(amount * Config.party.share), true)
    end
  end
end

local carQuery = "SELECT car_key, colour, colour2, gloss, livery, extras, health FROM cars WHERE account_id = ?"

function CnR.carsOf(player)
  return Database.Select(carQuery .. " ORDER BY id", { player.account })
end

function CnR.ownedCar(player, key)
  return Database.Select(carQuery .. " AND car_key = ?", { player.account, key })[1]
end

local function fullHealth(key)
  local spec = Config.cars[key]
  return spec and spec.group == "trucks" and Config.trucker.full or Config.carHealth.full
end

function CnR.carFull(key)
  return fullHealth(key)
end

-- -1 = auto sprzed zapisu stanu, czyli pełne. 0 = wrak. Poniżej progu z configu też jest zniszczone.
function CnR.carWrecked(health)
  return type(health) == "number" and health >= 0 and health < Config.carHealth.wreckBelow
end

-- Zwykłe auta płacą ubezpieczenie; ciężarówki zostają przy swoim recovery.
function CnR.insuranceFee(key)
  local car = Config.cars[key]
  if not car or car.group == "trucks" then return end
  local cfg = Config.carHealth
  return math.max(cfg.insuranceMin, math.min(cfg.insuranceMax, math.floor(car.price * cfg.insuranceRate)))
end

function CnR.damageTruck(p, car, value)
  local health = math.max(0, math.floor(value))
  local full = fullHealth(car.car_key)
  if health >= (car.health < 0 and full or car.health) then return end
  if Database.Execute([[UPDATE cars SET health = ? WHERE account_id = ? AND car_key = ?
    AND (health < 0 OR health > ?)]], { health, p.account, car.car_key, health }) == 1 then
    car.health = health
    CnR.sendCars(p)
  end
end

-- Naprawa w warsztacie albo u mechanika cofa zapisane szkody. Wrak ciężarówki wraca tylko przez /recover, a zwykłe auto, które dojechało rozbite, też da się naprawić.
-- issue = numer wydania naprawionego auta; inne auto (0) niczego nie zmienia.
function CnR.fixTruck(p, issue)
  local car, j = p.garageTruck, p.job
  if not car or car.issue ~= issue then car = j and j.own and j.issue == issue and j.vehicle end
  if car then
    local full = fullHealth(car.car_key)
    local above = Config.cars[car.car_key].group == "trucks" and 0 or -1
    if Database.Execute("UPDATE cars SET health = ? WHERE account_id = ? AND car_key = ? AND health > ?",
      { full, p.account, car.car_key, above }) == 1 then
      car.health = full
      CnR.sendCars(p)
    end
  end
end

function CnR.restoreTruck(p, key)
  return Database.Execute("UPDATE cars SET health = ? WHERE account_id = ? AND car_key = ? AND health = 0",
    { Config.trucker.full, p.account, key }) == 1
end

-- Ubezpieczalnia zwykłego auta: pełny stan tylko dla zniszczonego (wrak albo poniżej progu).
function CnR.insureCar(p, key)
  local spec = Config.cars[key]
  if not spec or spec.group == "trucks" then return false end
  return Database.Execute([[UPDATE cars SET health = ? WHERE account_id = ? AND car_key = ?
    AND health >= 0 AND health < ?]], { fullHealth(key), p.account, key, Config.carHealth.wreckBelow }) == 1
end

function CnR.addCar(player, key, colour)
  return Database.Execute("INSERT OR IGNORE INTO cars (account_id, car_key, colour) VALUES (?, ?, ?)",
    { player.account, key, colour }) == 1
end

-- -1 w argumencie = ta rzecz bez zmian; car = wiersz z CnR.carsOf
function CnR.paintCar(player, car, colour, colour2, gloss, livery, extras)
  local function pick(new, old) return new >= 0 and new or old end
  -- zmiana samego głównego koloru nie rusza drugiego, który dotąd szedł za nim
  local second = car.colour2 >= 0 and car.colour2 or car.colour
  return Database.Execute([[UPDATE cars SET colour = ?, colour2 = ?, gloss = ?, livery = ?, extras = ?
    WHERE account_id = ? AND car_key = ?]], { pick(colour, car.colour), pick(colour2, second), pick(gloss, car.gloss),
    pick(livery, car.livery), pick(extras, car.extras), player.account, car.car_key }) == 1
end

-- Wpis odbioru zostaje na koncie, więc auto jest raz, także dla starych kont. Oba zapisy w jednej transakcji.
function CnR.claimStarter(player, key)
  return transaction(function()
    return Database.Execute("INSERT OR IGNORE INTO starter_cars (account_id, car_key) VALUES (?, ?)",
      { player.account, key }) == 1 and CnR.addCar(player, key, Config.carColours[1][1])
  end)
end

function CnR.starterKey(player)
  local row = Database.Select("SELECT car_key FROM starter_cars WHERE account_id = ?", { player.account })[1]
  return row and row.car_key
end

function CnR.removeCar(player, key)
  return Database.Execute([[DELETE FROM cars WHERE account_id = ? AND car_key = ?
    AND NOT EXISTS (SELECT 1 FROM starter_cars s WHERE s.account_id = cars.account_id AND s.car_key = cars.car_key)]], { player.account, key }) == 1
end

-- REPLACE, bo ponowny zakup tej samej broni (amunicja) też musi się liczyć jako udany zapis
function CnR.addWeapon(player, key, ammo)
  return Database.Execute("INSERT OR REPLACE INTO weapons (account_id, weapon, ammo) VALUES (?, ?, ?)",
    { player.account, key, ammo }) == 1
end

local serial = 0
function CnR.issueWeapon(player, key, gun, count)
  serial = serial + 1
  player.guns = player.guns or {}
  gun.issue = serial
  player.guns[key] = gun
  CnR.send(player, "cnr:weapon:give", Config.weapons[key].id, gun.ammo, serial, count)
end

-- Kilka broni może zgłosić zmianę w tym samym tyknięciu. Bez zapytań do bazy.
CnR.on("cnr:weapon:ammo", { CnR.str(16), CnR.int(1), CnR.int(0) },
  { role = "civ", alive = true, cooldown = 0 }, function(player, key, issue, ammo)
    local gun = player.guns and player.guns[key]
    if not gun or gun.issue ~= issue or Config.weapons[key].melee or ammo >= gun.ammo then return end
    gun.ammo, gun.dirty = ammo, true
  end)

-- false, gdy coś zostało niezapisane. Błąd bazy nie wychodzi na zewnątrz, bo zatrzymałby zapis konta i innych graczy.
local function saveAmmo(player)
  local all = true
  for key, gun in pairs(player.guns or {}) do
    if gun.dirty then
      local ok, changed = pcall(Database.Execute, "UPDATE weapons SET ammo = ? WHERE account_id = ? AND weapon = ?",
        { gun.ammo, player.account, key })
      if ok and changed == 1 then gun.dirty = nil
      else
        all = false
        Console.Log(("[cnr] Błąd zapisu amunicji konto=%d broń=%s"):format(player.account, key))
      end
    end
  end
  return all
end

CnR.every(Config.ammo.save, function()
  for _, player in pairs(CnR.players) do saveAmmo(player) end
end)

function CnR.carSlots(player)
  return Config.carSlots.base + player.level // Config.carSlots.every
end

-- kamizelki w ekwipunku: { light = 1, heavy = 2 } i ile razem
function CnR.vestsOf(player)
  local vests, total = {}, 0
  for _, row in ipairs(Database.Select("SELECT vest, count FROM vests WHERE account_id = ? AND count > 0", { player.account })) do
    vests[row.vest], total = row.count, total + row.count
  end
  return vests, total
end

function CnR.addVest(player, key)
  return Database.Execute([[INSERT INTO vests (account_id, vest, count) VALUES (?, ?, 1)
    ON CONFLICT (account_id, vest) DO UPDATE SET count = count + 1]], { player.account, key }) == 1
end

function CnR.useVest(player, key)
  return Database.Execute("UPDATE vests SET count = count - 1 WHERE account_id = ? AND vest = ? AND count > 0", { player.account, key }) == 1
end

function CnR.sendVests(player)
  CnR.sendUi(player, "vests", { list = (CnR.vestsOf(player)) })
end

-- zestawy naprawcze w ekwipunku: { repairkit = 1 } i ile razem
function CnR.kitsOf(player)
  local kits, total = {}, 0
  for _, row in ipairs(Database.Select("SELECT kit, count FROM kits WHERE account_id = ? AND count > 0", { player.account })) do
    kits[row.kit], total = row.count, total + row.count
  end
  return kits, total
end

function CnR.addKit(player, key)
  return Database.Execute([[INSERT INTO kits (account_id, kit, count) VALUES (?, ?, 1)
    ON CONFLICT (account_id, kit) DO UPDATE SET count = count + 1]], { player.account, key }) == 1
end

-- Apteczka: jedna sztuka schodzi jednym zapytaniem.
function CnR.takeKit(player, key)
  return Database.Execute("UPDATE kits SET count = count - 1 WHERE account_id = ? AND kit = ? AND count > 0",
    { player.account, key }) == 1
end

-- Zestaw znika i auto rośnie w jednej transakcji; wraka i auta z >= progiem nie rusza.
function CnR.useKit(player, key, carKey, health)
  return transaction(function()
    return Database.Execute("UPDATE kits SET count = count - 1 WHERE account_id = ? AND kit = ? AND count > 0",
      { player.account, key }) == 1
      and Database.Execute([[UPDATE cars SET health = ? WHERE account_id = ? AND car_key = ?
        AND health >= ? AND health < ?]], { health, player.account, carKey, Config.carHealth.wreckBelow, health }) == 1
  end)
end

function CnR.sendKits(player)
  CnR.sendUi(player, "kits", { list = (CnR.kitsOf(player)) })
end

-- Menu i zakup potrzebują tylko klucza, koloru i stanu, bez danych tuningu.
function CnR.garageList(player)
  return Database.Select("SELECT car_key AS key, colour, health FROM cars WHERE account_id = ? ORDER BY id", { player.account })
end

function CnR.sendCars(player, rows)
  local list = {}
  for i, car in ipairs(rows or CnR.garageList(player)) do
    local full = fullHealth(car.key)
    local health = car.health < 0 and full or math.max(0, math.min(full, car.health))
    local entry = { key = car.key, colour = car.colour, health = math.floor(health * 100 / full) }
    if CnR.carWrecked(car.health) then entry.insurance = CnR.insuranceFee(car.key) end
    list[i] = entry
  end
  CnR.sendUi(player, "cars", { list = list, slots = CnR.carSlots(player), starter = CnR.starterKey(player) })
end

-- gotówkę z ręki można stracić, w banku jest bezpieczna
CnR.on("cnr:bank", {}, { alive = true }, function(player)
  if not CnR.atPlace(player, "bank") and not (CnR.atAtm and CnR.atAtm(player)) then return CnR.say(player, "bank_where") end
  if player.stars > 0 then return CnR.say(player, "bank_wanted") end
  local cash = player.loot
  if cash == 0 then return CnR.say(player, "bank_empty") end
  if not changeMoney(player, cash, nil, true) then return CnR.say(player, "payment_failed") end
  if CnR.endChain then CnR.endChain(player) end -- seria napadów to ryzyko: kasa w banku ją kończy
  if CnR.payDriver then CnR.payDriver(player, cash) end
  CnR.say(player, "bank_done", cash)
end)

-- Po rozłączeniu konto może wrócić z innym ID gracza.
Database.Execute("CREATE TABLE IF NOT EXISTS pending_pay (account_id INTEGER PRIMARY KEY, amount INTEGER NOT NULL)", {})
local pending = {}
for _, row in ipairs(Database.Select("SELECT account_id, amount FROM pending_pay", {})) do
  pending[row.account_id] = row.amount
end

function CnR.deferPay(account, amount)
  pending[account] = (pending[account] or 0) + amount
  local ok, n = pcall(Database.Execute, "INSERT OR REPLACE INTO pending_pay VALUES (?, ?)", { account, pending[account] })
  if not ok or n ~= 1 then
    Console.Log(("[cnr] Wypłata tylko w pamięci, konto=%d kwota=%d"):format(account, pending[account]))
  end
end

local function payPending(account, amount)
  if transaction(function()
    if Database.Execute("UPDATE accounts SET money = money + ? WHERE id = ?", { amount, account }) ~= 1 then return false end
    -- Brak wiersza jest prawidłowy tylko dla zaległości przechowanej w pamięci.
    if Database.Execute("DELETE FROM pending_pay WHERE account_id = ?", { account }) == 1 then return true end
    return #Database.Select("SELECT 1 FROM pending_pay WHERE account_id = ?", { account }) == 0
  end) then
    pending[account] = nil
    for _, p in pairs(CnR.players) do
      if p.account == account then
        p.money = p.money + amount
        CnR.sendState(p)
      end
    end
  end
end

local function retryPay()
  for account, amount in pairs(pending) do payPending(account, amount) end
end
CnR.every(5000, retryPay)

-- Konto -> gracz, którego stanu baza nie przyjęła. Ponawiamy do skutku, a logowanie na to konto czeka.
-- shortcut: tylko w pamięci, więc zatrzymanie trybu przy niedziałającej bazie zostawia kwoty jedynie w logu
local unsaved = {}

-- true = konto zapisane; sama amunicja nie blokuje logowania
local function store(player)
  local ammo = saveAmmo(player)
  local ok, changed = pcall(Database.Execute,
    "UPDATE accounts SET stars = ?, bounty = ?, cash = ?, seen_at = ? WHERE id = ?",
    { player.stars, player.bounty, player.loot, os.time(), player.account })
  ok = ok and changed == 1
  unsaved[player.account] = not (ok and ammo) and player or nil
  return ok
end

-- Wołać przed odczytem konta przy logowaniu. false = stary stan nadal czeka, więc nie wolno wejść.
-- Drugi wynik: broń z pamięci, bo jej zapis mógł się nie udać.
function CnR.settleSave(account)
  local old = unsaved[account]
  if not old then return true end
  if not store(old) then return false end
  unsaved[account] = nil
  retryPay()
  return true, old.guns
end

CnR.every(5000, function()
  for _, player in pairs(unsaved) do store(player) end
end)

local function save(player)
  if not player.account then return end
  -- wyjście rannego kosztuje tyle, co szpital
  if player.dead and not player.zoneDeath then player.loot = math.min(player.loot, player.keptLoot or 0) end
  if not store(player) then Console.Log(("[cnr] Błąd zapisu konta %d, ponawiam"):format(player.account)) end
  if pending[player.account] then payPending(player.account, pending[player.account]) end
end
CnR.onLeave(save)
-- przeładowanie trybu: nikt nie wychodzi, a stan graczy jest tylko w pamięci
Events.Subscribe("resourceStop", function(name)
  if name ~= "cnr" then return end
  for _, player in pairs(CnR.players) do save(player) end
  for account, player in pairs(unsaved) do -- ostatnia próba, także za tych, którzy wyszli wcześniej
    if not store(player) then
      Console.Log(("[cnr] NIEZAPISANE konto %d: gotówka %d, gwiazdki %d, nagroda %d, zaległa wypłata %d"):format(
        account, player.loot, player.stars, player.bounty, pending[account] or 0))
    end
  end
  retryPay()
end)

-- NIESPRAWDZONE w grze. Osobna tabela, stare postępy zostają.
Database.Execute([[CREATE TABLE IF NOT EXISTS truck_stats (
  account_id INTEGER PRIMARY KEY, runs INTEGER, metres INTEGER, earned INTEGER, best INTEGER
)]], {})

function CnR.truckStats(p)
  return Database.Select("SELECT runs, metres, earned, best FROM truck_stats WHERE account_id = ?", { p.account })[1]
    or { runs = 0, metres = 0, earned = 0, best = 0 }
end

function CnR.recordTruck(p, metres, pay)
  return Database.Execute([[INSERT INTO truck_stats VALUES (?, 1, ?, ?, ?)
    ON CONFLICT(account_id) DO UPDATE SET runs = runs + 1, metres = metres + excluded.metres,
    earned = earned + excluded.earned, best = MAX(best, excluded.best)]], { p.account, metres, pay, pay }) == 1
end

-- zabójstwa i zgony do tabeli graczy
Database.Execute([[CREATE TABLE IF NOT EXISTS fights (
  account_id INTEGER PRIMARY KEY, kills INTEGER NOT NULL, deaths INTEGER NOT NULL
)]], {})

function CnR.fights(p)
  return Database.Select("SELECT kills, deaths FROM fights WHERE account_id = ?", { p.account })[1] or { kills = 0, deaths = 0 }
end

function CnR.recordFight(p, kills, deaths)
  if not p.account then return end
  Database.Execute([[INSERT INTO fights VALUES (?, ?, ?)
    ON CONFLICT(account_id) DO UPDATE SET kills = kills + excluded.kills, deaths = deaths + excluded.deaths]],
    { p.account, kills, deaths })
end
