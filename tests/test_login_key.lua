-- Klucz komputera: wydanie, wymiana i wszystkie odmowy.
local fileOpen, adminNick = io.open, "Boss"
io.open = function(path, ...)
  if path == "cnr-auth.key" then return { read = function() return ("a"):rep(64) end, close = function() end } end
  if path == "admins.txt" then
    local left = { adminNick }
    return { lines = function() return function() return table.remove(left) end end, close = function() end }
  end
  return fileOpen(path, ...)
end
local random, n, held = true, 0, nil
local hash = "$argon2id$v=19$m=65536,t=3,p=1$c2FsdA$dGVzdA"
HTTP = { RequestAsync = function(host, _, data, _, headers, done)
  assert(headers["X-CnR-Key"] == ("a"):rep(64))
  if not host:find("/token", 1, true) then return done(200, #data == 64 and hash or "ok") end
  n = n + 1
  if held then held = done return end
  done(random and 200 or 403, random and ("%064x"):format(n) or "")
end }
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_admin", "shared/text_ui",
  "server/core", "server/sha256", "server/data", "server/account", "server/admin")
CnR.enterProgress, CnR.dress = function() end, function() end
local ip = "10.0.0.1"
Player.GetIP = function(id) return id == 1 and ip or "10.0.0." .. id end
local names = { "Niko", "Roman" }
Player.GetName = function(id) return names[id] end

local function join(id)
  id = id or 1
  if CnR.players[id] then Mock.builtin("playerDisconnect", id) end
  Mock.now = Mock.now + 1000
  Mock.fire(id, "cnr:join", "rs" .. id, "pl")
  return CnR.players[id]
end
local function fire(id, event, ...)
  Mock.now = Mock.now + 1000
  Mock.fire(id, event, ...)
end
local function key(id) return Mock.ui(id or 1, "loginKey") end
local function rows() return Database.Select("SELECT * FROM login_keys", {}) end
local function login() local p = join() fire(1, "cnr:auth", "loginSave", "sekret12") assert(p.account) return key().value end
local function enters(value) local p = join() fire(1, "cnr:key", value) return p.account ~= nil end

-- bez zaznaczonego pola nie ma klucza
join() fire(1, "cnr:auth", "register", "sekret12")
assert(CnR.players[1].account and #rows() == 0 and not key())

-- wydanie: w bazie tylko skrót
local first = login()
assert(#first == 64 and #rows() == 1 and rows()[1].digest == CnR.sha256(first .. "|" .. ip))
-- użycie wymienia klucz, stary przepada
assert(enters(first))
local second = key().value
assert(second ~= first and #rows() == 1 and not enters(first) and key().value == nil)
-- jedna próba na wejście, także dobrym kluczem
fire(1, "cnr:key", second) assert(not CnR.players[1].account)
assert(enters(second))
local good = key().value

-- inny adres i inny nick
ip = "10.0.0.9" assert(not enters(good)) ip = "10.0.0.1"
names[1] = "Roman" assert(not enters(good)) names[1] = "Niko"
assert(enters(good)) good = key().value

-- brak losowości: klucz nie wpuszcza, ale hasło działa i nie daje nowego
random = false
assert(not enters(good))
join() local before = #rows() fire(1, "cnr:auth", "loginSave", "sekret12")
assert(CnR.players[1].account and #rows() == before)
random = true

-- odpowiedź po wyjściu gracza nic nie robi
held = true
good = nil
local p = join() fire(1, "cnr:auth", "loginSave", "sekret12") assert(p.account)
local late = held held = nil
join() before = #rows() late(200, ("f"):rep(64)) assert(#rows() == before)

-- wygaśnięcie i limit na konto
good = login()
Database.Execute("UPDATE login_keys SET expires = ?", { os.time() - 1 })
assert(not enters(good) and #rows() == 0)
Database.Execute("DELETE FROM login_keys", {})
for _ = 1, Config.account.keyLimit + 2 do good = login() end
assert(#rows() == Config.account.keyLimit and enters(good))
good = key().value

-- konto już w grze
names[2] = "Niko"
join() join(2) fire(2, "cnr:auth", "login", "sekret12") assert(CnR.players[2].account)
assert(not enters(good)) Mock.builtin("playerDisconnect", 2)

-- wylogowanie komputera, zmiana hasła i ban kasują klucze
good = login() before = #rows() fire(1, "cnr:forget") assert(#rows() == before - 1 and not enters(good))
login() fire(1, "cnr:password", "sekret12", "sekret34") assert(#rows() == 0, "zmiana hasła")
good = login() assert(#rows() == 1)
Database.Execute("INSERT INTO bans (name, account_id, rockstar_id, until, reason, admin, created_at) VALUES ('Niko', ?, '', 0, '', 'x', 0)",
  { CnR.players[1].account })
assert(#rows() == 0, "ban") Database.Execute("DELETE FROM bans", {})

-- administrator: ani wydania, ani wejścia, także gdy został nim później
good = login() adminNick = "niko"
assert(not enters(good) and #rows() == 0 and Mock.ui(1, "adminPassword"))
join() fire(1, "cnr:auth", "loginSave", "sekret12") assert(CnR.players[1].account and #rows() == 0)
adminNick = "Boss"

-- złe klucze liczą się do limitu prób hasła
Mock.now = Mock.now + Config.account.lockTime + 1000
for _ = 1, Config.account.tries do assert(not enters(("0"):rep(64))) end
good = nil
join() fire(1, "cnr:auth", "login", "sekret12") assert(not CnR.players[1].account, "limit wspólny z hasłem")
io.open = fileOpen
