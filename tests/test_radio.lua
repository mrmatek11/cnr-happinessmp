Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "server/core", "server/radio")
local cop = Mock.join(1, "cop", 42)
Mock.join(2, "cop")
Mock.join(3, "civ", 12)
Mock.join(4, "cop", 15).account = nil

local function clear() Mock.sent, Mock.chat = {}, {} end
local function refused(id)
  clear()
  Mock.fire(id, "cnr:radio", "hej")
  Mock.fire(id, "cnr:backup")
  for _, line in ipairs(Mock.chat) do assert(line.id == id) end
  assert(not Mock.last(2, "cnr:backup"))
  assert(not Mock.log, Mock.log)
end

Mock.fire(1, "cnr:radio", "  {łódź}  ")
assert(#Mock.chat == 2)
for _, line in ipairs(Mock.chat) do
  assert(line.id <= 2 and line.text == CnR.t("pl", "radio_chat", "nick1", "łódź"))
end
clear()
Mock.fire(1, "cnr:backup")
local marker = Mock.last(2, "cnr:backup")
assert(marker[1] == 1 and marker[2] == 42 and marker[3] == 0 and marker[4] == 0)
assert(#Mock.chat == 1 and Mock.chat[1].id == 2)
for _, id in ipairs({ 1, 3, 4 }) do assert(not Mock.last(id, "cnr:backup")) end
refused(1) -- cooldown
refused(3)
refused(4)

local function reset()
  clear()
  cop.cooldowns = {}
end
reset()
cop.cooldowns.mute = Mock.now + 10000
refused(1)
reset()
Mock.fire(1, "cnr:radio", ("ą"):rep(Config.party.chatLength + 1))
assert(#Mock.chat == 1 and Mock.chat[1].id == 1)
Mock.fire(1, "cnr:backup", 1, 2, 3)
assert(not Mock.last(2, "cnr:backup"))
reset()
cop.dead = true
Mock.fire(1, "cnr:backup")
assert(not Mock.last(2, "cnr:backup"))
reset()
cop.dead = false
Mock.now = Mock.now + Config.pos.maxAge + 1
Mock.fire(1, "cnr:backup")
assert(not Mock.last(2, "cnr:backup") and not Mock.log)

dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "client/main", "client/radio")
Mock.builtin("scriptInit")
Mock.builtin("chatCommand", "/radio hej tam")
Mock.builtin("chatCommand", "/backup")
assert(select(2, Client.count(Client.sent, "cnr:radio")).args[1] == "hej tam")
assert(#select(2, Client.count(Client.sent, "cnr:backup")).args == 0)
CnR.state.role = "cop"
Mock.fire(0, "cnr:backup", 1, 42, 0, 0)
assert(Client.count(Client.calls, "Game.AddBlipForCoord") == 1)
Mock.run(Config.radio.duration - 1)
assert(Client.count(Client.calls, "Game.RemoveBlip") == 0)
Mock.run(Config.radio.tick + 1)
assert(Client.count(Client.calls, "Game.RemoveBlip") == 1)
