-- Własny czat: serwer (wyciszenie, czyszczenie, odbiorcy), potem klient (klawisze, fokus, komendy, podpowiedzi).
do
  dofile(ROOT .. "/tests/mock.lua")
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_admin", "server/core", "server/chat")
  CnR.isAdmin = function(player) return player.id == 2 end
  local cop = Mock.join(1, "cop")
  Mock.join(2, "civ")
  Mock.join(3, "civ").account = nil
  local function heard(id) local m = Mock.last(id, "cnr:chat") return m and m[1] end
  local function say(text) Mock.sent, Mock.chat = {}, {}; Mock.now = Mock.now + 600; Mock.fire(1, "cnr:chat", text) end

  say("  {FF0000}łódź {} ")
  assert(heard(2) == "{6FB2FF}nick1: {FFFFFF}FF0000łódź", heard(2))
  assert(heard(1) == heard(2) and not heard(3), "nadawca widzi swoje, niezalogowany nic")
  assert(Mock.last(2, "cnr:chat")[2] == "cop")
  Mock.fire(2, "cnr:chat", "hej")
  assert(Mock.last(1, "cnr:chat")[2] == "admin" and heard(1):find("^{FFCA80}"), "admin wyróżniony")
  Mock.sent = {}
  Mock.fire(1, "cnr:chat", "za szybko")
  assert(not heard(2))
  for _, bad in ipairs({ "", "{}", "a\nb", ("a"):rep(Config.party.chatBytes + 1), 5 }) do
    say(bad)
    assert(not heard(2) and #Mock.chat == 0)
  end
  say(("ż"):rep(200))
  assert(utf8.len(heard(2)) == utf8.len("{6FB2FF}nick1: {FFFFFF}") + Config.party.chatLength)
  cop.cooldowns.mute = Mock.now + 60000
  say("hej")
  assert(not heard(2) and #Mock.chat == 1 and Mock.chat[1].id == 1, "wyciszony dostaje powód")
  Mock.sent = {}
  Mock.fire(3, "cnr:chat", "hej")
  assert(not heard(2))
end

dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
local PAGE, focus = 78, -1
WebUI.GetFocus = function() return focus end
WebUI.SetFocus = function(id) focus = id end
Mock.load("shared/config", "shared/util", "shared/locale")
for src in assert(io.open(ROOT .. "/resources/cnr/meta.xml")):read("a"):gmatch('src="(shared/text_[^"]+)%.lua"') do Mock.load(src) end
Mock.load("client/main", "client/ui", "client/chat")
local function press(key) Client.key = Config.keys[key].id Mock.run(50) Client.key = nil end
local function fromChat(...) Client.source = PAGE Events.Call("cnr:chat:page", { ... }) Client.source = nil end

Mock.builtin("scriptInit")
CnR.chat("wcześnie")
assert(#Client.chat == 0)
Mock.builtin("webUIReady", PAGE)
assert(Client.said("wcześnie"), "wiersz czeka na stronę: " .. table.concat(Client.chat, "|"))
local lineOf
local call = WebUI.CallEvent
WebUI.CallEvent = function(id, name, args) if args[1] == "line" then lineOf = args[2] end return call(id, name, args) end
Mock.fire(0, "cnr:chat", "Niko: hej", "admin")
assert(lineOf.kind == "admin" and lineOf.badge == CnR.t(CnR.lang, "role_admin"))
Mock.fire(0, "cnr:chat", "Niko: hej", "civ")
assert(not lineOf.badge and lineOf.text == "Niko: hej")
press("chat")
assert(not CnR.chatOpen(), "przed zalogowaniem")
CnR.logged = true
press("command")
assert(CnR.chatOpen() and focus == PAGE and Client.chatPage.data.text == "/")
press("chat")
assert(Client.chatPage.data.text == "/", "T przy otwartym czacie to zwykła litera")

local ran
CnR.command("/ticket", function(a, b) ran = a .. b end)
local before = #Client.sent
fromChat("send", "/ticket 3 x")
assert(ran == "3x" and #Client.sent == before and not CnR.chatOpen() and focus == -1, "komenda zostaje u gracza")
press("chat")
fromChat("send", "cześć")
assert(Client.sent[#Client.sent].name == "cnr:chat" and Client.sent[#Client.sent].args[1] == "cześć")
before = #Client.sent
press("chat") fromChat("send", "") press("chat") fromChat("cancel")
assert(#Client.sent == before and not CnR.chatOpen() and focus == -1)
Events.Call("cnr:chat:page", { "send", "z innej strony" })
assert(#Client.sent == before)

press("chat")
focus = 77 CnR.menu = "main" -- serwer otworzył menu
Mock.run(50)
assert(not CnR.chatOpen() and focus == 77, "menu zostaje z fokusem")
press("chat")
assert(not CnR.chatOpen(), "w menu T nie otwiera czatu")
CnR.menu, focus = nil, -1

local hints = {}
for _, h in ipairs(CnR.commandHints()) do
  assert(h.name ~= "/testbots" and not h.text:find("[{}]") and #h.text < 80, h.name .. h.text)
  hints[h.name] = h.text
end
Events.Call("chatCommand", { "/discord" })
assert(Client.chat[#Client.chat]:find(Config.discord.link, 1, true) and hints["/discord"], "zaproszenie na czacie")
assert(hints["/ticket"] == "[ID]" and hints["/lang"] ~= "x")

-- pod kołem broni T nie otwiera czatu
CnR.menu, focus, CnR.wheelOpen = nil, -1, true
press("chat")
assert(not CnR.chatOpen())
CnR.wheelOpen = false

-- strona przeładowana w trakcie pisania oddaje klawiaturę
press("chat")
assert(CnR.chatOpen() and focus ~= -1)
Events.Call("webUIReady", { focus })
assert(not CnR.chatOpen() and focus == -1)
