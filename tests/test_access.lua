-- Hasło serwera: bez niego nie ma nowego konta, a niezalogowany po czasie wylatuje.
local fileOpen, password = io.open, "wejscie"
io.open = function(path, ...)
  if path ~= "haslo-serwera.txt" then return fileOpen(path, ...) end
  if not password then return nil end
  return { read = function() return "\239\187\191 " .. password .. " " end, close = function() end }
end
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_admin",
  "server/core", "server/sha256", "server/data", "server/account")
CnR.enterProgress = function() end
Config.dev = true
local kicked = {}
Player.Kick = function(id, why) kicked[id] = why end
local function fire(id, ...) Mock.now = Mock.now + 1000; Mock.fire(id, ...) end
local function account(id) return CnR.players[id] and CnR.players[id].account end
for id = 1, 5 do Mock.fire(id, "cnr:join", "rs" .. id, "pl") end

fire(1, "cnr:hello")
assert(Mock.ui(1, "account").access == true)
fire(1, "cnr:auth", "register", "tajne123")
assert(not account(1))
fire(1, "cnr:access", "zle")
fire(1, "cnr:auth", "register", "tajne123")
assert(not account(1))
fire(1, "cnr:access", "wejscie")
fire(1, "cnr:auth", "register", "tajne123")
assert(account(1))

-- zgadywanie kończy się blokadą, także dla dobrego hasła
for _ = 1, Config.account.tries do fire(2, "cnr:access", "zle") end
fire(2, "cnr:access", "wejscie")
fire(2, "cnr:auth", "register", "tajne123")
assert(not account(2))

fire(3, "cnr:hello")
Mock.run(Config.account.guestTime + 1000)
assert(kicked[3] and not kicked[1])
assert(kicked[5], "limit działa także bez wczytanej strony (bez cnr:hello)")

password = nil -- bez pliku serwer jest otwarty
fire(4, "cnr:hello")
assert(Mock.ui(4, "account").access == false)
fire(4, "cnr:auth", "register", "tajne123")
assert(account(4))
