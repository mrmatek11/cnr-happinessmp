-- Ekipy: server/party.lua, potem client/party.lua na udawanym kliencie.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_party", "server/core", "server/party")

local function wait(ms) Mock.now = Mock.now + (ms or 1000) end
local function send(id, name, ...) wait(); Mock.fire(id, name, ...) end
local function said(id, key, ...)
  local text, n = CnR.t("pl", key, ...), 0
  for _, m in ipairs(Mock.chat) do
    if m.id == id and m.text == text then n = n + 1 end
  end
  return n
end
local function clear() Mock.sent, Mock.chat = {}, {} end
local function positions(id, from, active)
  local n = 0
  for _, e in ipairs(Mock.sent) do
    if e.id == id and e.name == "cnr:party" and e.args[1] == from and e.args[6] == active then n = n + 1 end
  end
  return n
end

local p = {}
for i = 1, 6 do p[i] = Mock.join(i, "civ", i * 10.0) end
Mock.join(7, "civ", 70.0).account = nil -- niezalogowany
local function invite(from, to) send(from, "cnr:party:invite", to) end
local function accept(id) send(id, "cnr:party:accept") end
local function later() wait(Config.party.inviteTime // 4) end

-- odmowy zaproszenia
invite(1, 1); assert(said(1, "party_self") == 1)
invite(1, 9); invite(1, 7)
assert(said(1, "no_target") == 2 and not Mock.ui(7, "invite"))

-- zignorowane zaproszenie nie zostawia ekipy i wygasa
invite(1, 2)
local data = Mock.ui(2, "invite")
assert(data.id == 1 and data.name == "nick1" and data.ms == Config.party.inviteTime)
assert(not p[1].party and not p[2].party, "pusta ekipa")
invite(1, 2); assert(said(1, "wait") == 1, "spam zaproszeń")
Mock.run(Config.party.inviteTime + 500)
assert(next(Mock.ui(2, "invite")) == nil and said(1, "party_expired", "nick2") == 1)
accept(2); assert(said(2, "party_no_invite") == 1 and not p[2].party)

-- wygasłe, zanim zadziałała pętla
invite(1, 2); wait(Config.party.inviteTime); accept(2)
assert(not p[2].party and said(2, "party_no_invite") == 2)

-- nowe zaproszenie zastępuje stare
invite(5, 2); invite(1, 2)
assert(Mock.ui(2, "invite").id == 1)
wait(); Mock.fire(1, "cnr:pos", 10.0, 0.0, 0.0, true); Mock.fire(2, "cnr:pos", 20.0, 0.0, 0.0, true)
accept(2)
assert(CnR.sameParty(p[1], p[2]) and not p[5].party and p[1].party.leader == p[1])
assert(not CnR.sameParty(p[1], p[1]) and not CnR.sameParty(p[3], p[4]))
assert(#CnR.mates(p[1]) == 1 and CnR.mates(p[1])[1] == p[2] and #CnR.mates(p[3]) == 0)
data = Mock.ui(2, "party")
assert(data.me == 2 and data.leader == 1 and #data.members == 2 and data.members[1].distance == 10)
assert(next(Mock.ui(2, "invite")) == nil)

-- tylko lider zaprasza i wyrzuca
invite(2, 3); assert(said(2, "party_not_leader") == 1 and not Mock.ui(3, "invite"))
send(2, "cnr:party:kick", 1); assert(said(2, "party_not_leader") == 2 and p[1].party)
send(1, "cnr:party:kick", 1); send(1, "cnr:party:kick", 3)
assert(said(1, "party_not_member") == 2)

-- przyjęcie, gdy ma się już ekipę
invite(5, 6); invite(5, 3); accept(6)
invite(3, 4); accept(4) -- 3 miał zaproszenie od 5, a sam zakłada ekipę
assert(next(Mock.ui(3, "invite")) == nil)
accept(3); assert(said(3, "party_already") == 1 and p[3].party.leader == p[3])
later(); invite(1, 3); assert(said(1, "party_target_busy", "nick3") == 1)
send(3, "cnr:party:leave"); send(6, "cnr:party:leave")
assert(not p[3].party and not p[4].party and not p[5].party and not p[6].party)
assert(said(4, "party_disbanded") == 1 and next(Mock.ui(4, "party")) == nil)

-- limit miejsc, także przy zaproszeniach wysłanych na zapas
later()
for _, id in ipairs({ 3, 4, 5 }) do invite(1, id) end
accept(3); accept(4); accept(5)
assert(#p[1].party.members == Config.party.size and not p[5].party and said(5, "party_full") == 1)
later(); invite(1, 6); assert(said(1, "party_full") == 1)

-- pozycje i czat tylko dla członków
clear()
wait(Config.pos.maxAge + 1)
for i = 1, 3 do Mock.fire(i, "cnr:pos", i * 10.0, 0.0, 0.0, true); Mock.fire(5, "cnr:pos", 50.0, 0.0, 0.0, true) end
Mock.run(Config.party.broadcast)
assert(positions(1, 2, true) == 1 and positions(2, 1, true) == 1)
assert(positions(1, 1, true) == 0, "własna pozycja")
assert(positions(1, 4, true) == 0, "stara pozycja")
assert(not Mock.last(5, "cnr:party") and not Mock.last(6, "cnr:party"), "obcy dostał pozycje")

clear()
send(2, "cnr:party:chat", "  {FF0000}cześć {x}  ")
for i = 1, 4 do assert(said(i, "party_chat", "nick2", "FF0000cześć x") == 1) end
assert(#Mock.chat == 4, "czat poza ekipą")
send(2, "cnr:party:chat", ("ą"):rep(Config.party.chatLength + 30))
assert(said(1, "party_chat", "nick2", ("ą"):rep(Config.party.chatLength)) == 1)
send(5, "cnr:party:chat", "halo"); assert(said(5, "party_none") == 1)
send(2, "cnr:party:chat", "{}"); assert(said(2, "party_usage_chat") == 1)

-- lista graczy: tylko zalogowani
clear()
Mock.run(5000)
local list = Mock.ui(6, "players")
assert(#list == 6 and list[1].party and not list[6].party and not Mock.ui(7, "players"))
assert(list[1].kills == 0 and list[1].deaths == 0 and list[1].runs == 0 and list[1].ping == 21 and list[1].stars == 0, "statystyki do tabeli")

-- wyrzucenie: active = false w obie strony
clear()
send(1, "cnr:party:kick", 4)
assert(not p[4].party and next(Mock.ui(4, "party")) == nil and said(4, "party_you_kicked") == 1)
assert(positions(4, 1, false) == 1 and positions(1, 4, false) == 1)

-- rozłączenie lidera: następny przejmuje, jego zaproszenie znika
later(); invite(1, 6)
Mock.builtin("playerDisconnect", 1)
assert(next(Mock.ui(6, "invite")) == nil)
accept(6); assert(not p[6].party)
assert(p[2].party.leader == p[2] and #p[2].party.members == 2)
assert(positions(2, 1, false) == 1 and said(3, "party_new_leader", "nick2") == 1)

-- zapraszający wychodzi z gry, zanim ktoś przyjął; zapraszany też może wyjść
invite(5, 6)
Mock.builtin("playerDisconnect", 5)
accept(6); assert(not p[6].party and next(Mock.ui(6, "invite")) == nil)
invite(2, 6)
Mock.builtin("playerDisconnect", 6)
Mock.run(Config.party.inviteTime + 500)

-- rozłączenie przedostatniego rozwiązuje ekipę
Mock.builtin("playerDisconnect", 2)
assert(not p[3].party and next(Mock.ui(3, "party")) == nil)
send(3, "cnr:party:leave"); send(3, "cnr:party:kick", 4)
assert(said(3, "party_none") == 2)

-- klient ------------------------------------------------------------------
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_party", "client/main", "client/party")
Mock.builtin("scriptInit")

local function server(...) Mock.fire(0, "cnr:party", ...) end
local function called(name) return Client.count(Client.calls, "Game." .. name) end

server(2, "a", 1, 2, 3, true) -- liczby z sieci przychodzą jako integer
server(3, "b", 4.0, 5.0, 6.0, true)
server(2, "a", 7, 8, 9, true)
assert(called("AddBlipForCoord") == 2)
server(2, "a", 0, 0, 0, false)
assert(called("RemoveBlip") == 1)
Mock.run(2 * Config.party.broadcast)
assert(called("RemoveBlip") == 1, "za wcześnie")
Mock.run(2 * Config.party.broadcast)
assert(called("RemoveBlip") == 2, "milczący członek został na mapie")

local function command(text) Mock.builtin("chatCommand", text) end
command("/invite 3"); command("/kick 4"); command("/accept"); command("/leave"); command("/p hej  wam")
local function last(name) return select(2, Client.count(Client.sent, name)) end
assert(last("cnr:party:invite").args[1] == 3 and last("cnr:party:kick").args[1] == 4)
assert(last("cnr:party:accept") and last("cnr:party:leave") and last("cnr:party:chat").args[1] == "hej wam")
local n = #Client.sent
command("/invite"); command("/kick x"); command("/p")
assert(#Client.sent == n and Client.said(CnR.t(CnR.lang, "party_usage_invite")) and Client.said(CnR.t(CnR.lang, "party_usage_chat")))
