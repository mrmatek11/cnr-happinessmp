-- Brzegi panelu admina u klienta: złe dane komend, lista graczy i wyciszenie.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_admin", "shared/text_ui", "client/main", "client/admin")
local function command(text) Mock.builtin("chatCommand", text) end
local function sent(name) local n, last = Client.count(Client.sent, name) return n, last and last.args end
local carName
for name in pairs(Config.cars) do if name:match("^%a+$") then carName = name break end end
-- /password: brak nowego albo nadmiar słów to tylko podpowiedź
command("/password")
command("/password stare nowe dodatkowe")
assert(sent("cnr:password") == 0 and Client.said(CnR.t(CnR.lang, "password_usage")))
command("/password stare nowe")
local n, args = sent("cnr:password")
assert(n == 1 and args[1] == "stare" and args[2] == "nowe")
-- /admin bez danych panelu nic nie robi, a złe liczby nie lecą do serwera
local before = #Client.chat
command("/admin car " .. carName:upper())
assert(sent("cnr:test") == 0 and #Client.chat == before, "przed panelem cisza")
command("/admin ban 2 abc")
command("/admin mute 2 1.5")
command("/admin ban")
assert(sent("cnr:admin") == 0)
-- panel z dwoma graczami: bez argumentów pokazuje użycie i obu
Mock.fire(0, "cnr:ui", "admin", { players = { { id = 4, name = "Ala" }, { id = 9, name = "Bob" } }, bans = {} })
before = #Client.chat
command("/admin")
assert(sent("cnr:admin") == 0 and #Client.chat > before and Client.said(CnR.t(CnR.lang, "admin_usage")) and Client.said("4: Ala") and Client.said("9: Bob"))
-- /admin car z panelem: kieruje do testu, a zła nazwa wypisuje grupy
before = #Client.chat
command("/admin car " .. carName:upper())
n, args = sent("cnr:test")
assert(n == 1 and args[1] == "car" and args[2] == Player.GetServerID(Game.GetPlayerId()) and args[3] == carName and args[4] == 0 and #Client.chat == before)
command("/admin car " .. carName .. " extra")
assert(sent("cnr:test") == 1 and Client.said(CnR.t(CnR.lang, "ui_" .. Config.carGroups[1])) and Client.said(carName))
-- /admin kick skleja powód
command("/admin kick Ala spam tu")
n, args = sent("cnr:admin")
assert(n == 1 and args[1] == "kick" and args[2] == "Ala" and args[3] == 0 and args[4] == "spam tu")
-- wyciszenie: blokuje zwykły czat, przepuszcza komendy i mija po czasie
Mock.fire(0, "cnr:mute", 2 * Config.minute)
local minutes = math.ceil((2 * Config.minute) / Config.minute)
Mock.canceled = false
Mock.builtin("chatSubmit", "hej")
assert(Mock.canceled and Client.said(CnR.t(CnR.lang, "muted", minutes)))
Mock.canceled = false
Mock.builtin("chatSubmit", "/admin")
assert(not Mock.canceled)
Mock.now = Mock.now + 2 * Config.minute + 1
local chats = #Client.chat
Mock.canceled = false
Mock.builtin("chatSubmit", "hej")
assert(not Mock.canceled and #Client.chat == chats)
