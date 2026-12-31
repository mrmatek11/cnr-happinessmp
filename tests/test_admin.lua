-- Administracja i hasła na prawdziwym SQLite; admins.txt jest udawany.
local file = "\239\187\191Boss\r\n  zoe \r\n\r\n"
local realOpen = io.open
io.open = function(name, mode)
  if name ~= "admins.txt" then return realOpen(name, mode) end
  if not file then return nil end
  local f = io.tmpfile()
  f:write(file) f:seek("set")
  return f
end
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_party", "shared/text_admin",
  "server/core", "server/sha256", "server/data", "server/role", "server/account", "server/party", "server/admin")
assert(Mock.log:find(": 2", 1, true), Mock.log)
CnR.levelUp, CnR.enterProgress, CnR.inChase = function() end, function() end, function() end

local names, rockstar = {}, {}
Player.GetName = function(id) return names[id] end
local function wait(ms) Mock.now = Mock.now + (ms or 1000) end
local function enter(id, name, rs)
  if CnR.players[id] then Mock.builtin("playerDisconnect", id, "x", 0) end
  names[id], rockstar[id] = name, rs or ("rs-" .. name)
  Mock.fire(id, "cnr:join", rockstar[id], "en")
  return CnR.players[id]
end
local function auth(id, action, password) wait() Mock.fire(id, "cnr:auth", action, password) end
local function login(id, name, password, action, rs)
  local p = enter(id, name, rs)
  auth(id, action or "login", password)
  return p
end
local function last(id)
  for i = #Mock.chat, 1, -1 do if Mock.chat[i].id == id then return Mock.chat[i].text end end
end
local function said(id, key, ...) assert(last(id) == CnR.t("en", key, ...), last(id)) end
local function admin(id, ...) wait() Mock.fire(id, "cnr:admin", ...) end
local function gone(id)
  local reason = Mock.kicked[id]
  if reason then Mock.builtin("playerDisconnect", id, "x", 0) end
  return reason
end
Player.GetIP = function(id) return "ip" .. id end

login(1, "BOSS", "secret1", "register")
login(2, "Troll", "secret2", "register")
login(3, "Ann", "secret3", "register")

-- zwykły gracz i gość z nickiem admina nic nie mogą
admin(2, "kick", "3", 0, "") said(2, "admin_no")
enter(4, "zoe")
admin(4, "kick", "3", 0, "") assert(not Mock.kicked[3])
-- złe dane
Mock.log = nil
admin(1, "nuke", "3", 0, "") admin(1, "ban", "3", -1, "") admin(1, "ban", "3", 1.5, "") admin(1, "kick", 3, 0, "")
admin(1, "kick", "3", 0, ("x"):rep(201)) admin(1, "kick", "3", 0, "a\nb") admin(1, "kick", "3", 0)
assert(not Mock.log and not Mock.kicked[3])
admin(1, "kick", "99", 0, "") said(1, "admin_not_found")
admin(1, "kick", "boss", 0, "") said(1, "admin_protected")

-- wyrzucenie po ID i po nicku
admin(1, "kick", "3", 0, "spam {FF0000}x")
assert(gone(3) == CnR.t("en", "admin_kicked", "spam FF0000x"))
login(3, "Ann", "secret3") assert(CnR.players[3].account)
admin(1, "kick", "ANN", 0, "") assert(gone(3))
login(3, "Ann", "secret3")

-- wyciszenie: czat ekipy, przetrwa ponowne wejście, da się zdjąć
CnR.players[2].party = { leader = CnR.players[2], members = { CnR.players[2] } }
admin(1, "mute", "Troll", 10, "")
assert(Mock.last(2, "cnr:mute")[1] == 600000)
wait() Mock.fire(2, "cnr:party:chat", "hej") said(2, "muted", 10)
CnR.players[2].party = nil
Mock.sent = {}
login(2, "Troll", "secret2")
assert(CnR.muted(CnR.players[2]) and Mock.last(2, "cnr:mute")[1] > 590000)
admin(1, "mute", "2", 0, "") assert(not CnR.muted(CnR.players[2]))
-- wyciszony jeszcze przed zalogowaniem; krótsza kara gościa nie skraca dłuższej z konta
for _, minutes in ipairs({ 10, 1 }) do
  enter(2, "Troll")
  admin(1, "mute", "2", minutes, "")
  Mock.sent = {}
  auth(2, "login", "secret2")
  assert(CnR.players[2].account and CnR.muted(CnR.players[2]) and Mock.last(2, "cnr:mute")[1] > 580000, "wyciszenie gościa")
end
admin(1, "mute", "2", 0, "") assert(not CnR.muted(CnR.players[2]))

-- ban: działa od razu, po nicku i po Rockstar ID, nowe konto nie pomaga, a po czasie mija
admin(1, "ban", "2", 1, "cheats") said(1, "admin_ban_done", "Troll", 1)
assert(gone(2):find("cheats", 1, true))
assert(not enter(2, "Troll", "inne") and Mock.kicked[2])
assert(not enter(2, "Nowy", "rs-Troll") and Mock.kicked[2])
assert(enter(5, "Ktos") and CnR.players[3])
local realTime = os.time
os.time = function(...) return ... and realTime(...) or realTime() + 86401 end
assert(enter(2, "Troll")) os.time = realTime
assert(#Mock.ui(1, "admin").bans == 1 and Mock.ui(1, "admin").bans[1].left > 86000)
admin(1, "unban", "tROLL", 0, "") said(1, "admin_unban_done", "tROLL")
admin(1, "unban", "Troll", 0, "") said(1, "admin_unban_none", "Troll")
assert(#Mock.ui(1, "admin").bans == 0 and login(2, "Troll", "secret2").account)

-- ban na zawsze dla kogoś, kogo nie ma na serwerze
Mock.builtin("playerDisconnect", 2, "x", 0)
admin(1, "ban", "Troll", 0, "") said(1, "admin_ban_ever_done", "Troll")
assert(not enter(2, "Troll"))
-- ponowny ban zastępuje stary; nieudany zapis zostawia stary i nie mówi, że się udało
admin(1, "ban", "Troll", 3, "") said(1, "admin_ban_done", "Troll", 3)
assert(#Database.Select("SELECT id FROM bans WHERE name = ?", { "troll" }) == 1)
local realExecute = Database.Execute
Database.Execute = function(sql, params) return sql:find("INSERT INTO bans", 1, true) and 0 or realExecute(sql, params) end
admin(1, "ban", "Troll", 5, "") said(1, "admin_ban_fail", "Troll")
Database.Execute = realExecute
assert(not enter(2, "Troll"), "stary ban zostaje") admin(1, "unban", "Troll", 0, "")

-- gość podszywa się pod nick Ann: ban konta Ann nie bierze jego Rockstar ID, a ban gościa po ID nie rusza Ann
Mock.builtin("playerDisconnect", 3, "x", 0)
enter(6, "Ann", "podszywacz")
admin(1, "ban", "6", 0, "") assert(gone(6))
assert(login(3, "Ann", "secret3").account, "ban gościa zablokował właściciela nicku")
admin(1, "unban", "Ann", 0, "")

-- drugi klient z tym samym Rockstar ID co admin: ban nie wyrzuca admina
login(7, "Boss_2", "secret7", "register", "rs-BOSS")
admin(1, "ban", "7", 0, "") assert(gone(7) and not Mock.kicked[1] and CnR.players[1])
enter(7, "Boss_3", "rs-BOSS")
admin(1, "ban", "7", 0, "") said(1, "admin_ban_nothing")

-- reset hasła: stare nie działa, nowe działa, IP odblokowane, konto w grze wylatuje
local function newPassword(id) return last(id):match("{FFFFFF}(%w+)$") end
Mock.builtin("playerDisconnect", 3, "x", 0)
enter(3, "Ann")
for _ = 1, 6 do auth(3, "login", "zgaduje") end
said(3, "auth_locked")
admin(1, "reset", "3", 0, "")
local temp = newPassword(1)
assert(#temp == 20 and not Mock.log:find(temp, 1, true), "hasło w logu")
auth(3, "login", "secret3") said(3, "auth_wrong")
auth(3, "login", temp) assert(CnR.players[3].account)
admin(1, "reset", "ann", 0, "") assert(gone(3) == CnR.t("en", "admin_reset_kick") and newPassword(1) ~= temp)
admin(1, "reset", "boss", 0, "") said(1, "admin_reset_self")
admin(1, "reset", "nikt", 0, "") said(1, "admin_not_found")

-- własna zmiana hasła, z tym samym limitem prób
admin(1, "reset", "Ann", 0, "") login(8, "Ann", newPassword(1))
local mine = newPassword(1)
local function change(old, new) wait() Mock.fire(8, "cnr:password", old, new) end
change(mine, "abc") said(8, "auth_length", 6, 32)
change("zlezle", "nowehaslo") said(8, "password_wrong")
change(mine, "nowehaslo") said(8, "password_done")
assert(not login(8, "Ann", mine).account and login(8, "Ann", "nowehaslo").account)
for _ = 1, 5 do change("zlezle", "nowehaslo2") end
change("nowehaslo", "nowehaslo2") said(8, "auth_locked")

-- dane panelu dostaje tylko admin; usunięcie z pliku działa od razu
Mock.sent = {}
Mock.run(6000)
assert(Mock.ui(1, "admin") and not Mock.ui(8, "admin"))
file = nil
admin(1, "kick", "8", 0, "") said(1, "admin_no")
io.open = realOpen
