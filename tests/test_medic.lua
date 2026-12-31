Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_medic", "server/core", "server/medic")

function CnR.addMoney(p, delta)
  if p.money + delta < 0 then return false end
  p.money = p.money + delta
  return true
end
function CnR.addXp(p, n) p.xp = p.xp + n end
function CnR.sendState() end
function CnR.clearStars(p, keep) assert(keep, "łup rozlicza szpital") p.stars = 0 end
function CnR.bonus() return 1 end
local did = {}
function CnR.did(p, kind) did[p.id .. kind] = (did[p.id .. kind] or 0) + 1 end
local arrested = false
function CnR.arrested() return arrested end
local deaths = 0
function CnR.killed() deaths = deaths + 1 end

local resets = 0
CnR.onReset(function() resets = resets + 1 end)

local function wait(ms) Mock.now = Mock.now + (ms or 1000) end
local function said(id, key, ...)
  local text = CnR.t("pl", key, ...)
  local n = 0
  for _, m in ipairs(Mock.chat) do
    if m.id == id and m.text == text then n = n + 1 end
  end
  return n
end
local function count(id, name)
  local n = 0
  for _, e in ipairs(Mock.sent) do
    if e.id == id and e.name == name then n = n + 1 end
  end
  return n
end
local function send(id, name, ...) wait(); Mock.fire(id, name, ...) end
local function here(id, x) wait(); Mock.fire(id, "cnr:pos", x, 0.0, 0.0, true) end

local m = Mock.join(1, "med", 0.0)
local t = Mock.join(2, "civ", 1.0)

-- pozycje przychodzą co sekundę
local places = {}
local function run(ms)
  for _ = 1, math.ceil(ms / 1000) do
    for id, x in pairs(places) do CnR.allowTeleport(CnR.players[id], x, 0.0, 0.0) end
    Mock.run(1000)
  end
end

-- medyka obok nie ma: szpital zaraz po respawnDelay, rachunek raz
t.money, t.loot, t.stars = 500, 70, 1
places = { [1] = Config.medic.nearDistance + 50, [2] = 1.0 }
run(1000)
send(2, "cnr:med:down")
run(1000)
assert(t.dead and not Mock.last(2, "cnr:med:hospital"), "chwila na policzenie strzału")
run(3000)
assert(Mock.last(2, "cnr:med:hospital") and not Mock.last(1, "cnr:med:call"))
assert(t.money == 490 and t.loot == 0 and t.stars == 0)
run(12000)
assert(count(2, "cnr:med:hospital") == 2 and t.money == 490, "ponowny rozkaz bez drugiego rachunku")
send(2, "cnr:med:up")
assert(not t.dead)

-- w trakcie aresztu nie ucieka do szpitala
arrested = true
send(2, "cnr:med:down"); run(6000)
wait(Config.medic.respawnAfter); Mock.fire(2, "cnr:med:respawn")
assert(count(2, "cnr:med:hospital") == 2)
arrested = false; run(1000)
assert(count(2, "cnr:med:hospital") == 3)
send(2, "cnr:med:up")

-- medyk obok: ranny czeka, a gdy medyk odejdzie, od razu szpital
places[1] = 0.0
send(2, "cnr:med:down"); run(4000)
assert(Mock.last(2, "cnr:med:wait")[2] == "nick1" and Mock.last(1, "cnr:med:call")[6])
places[1] = 1000; run(1000)
assert(count(2, "cnr:med:hospital") == 4)
send(2, "cnr:med:up")
m.dead, m.deadAt = true, Mock.now + 1e6; places[1] = 0.0
send(2, "cnr:med:down"); run(4000)
assert(count(2, "cnr:med:hospital") == 5, "ranny medyk nie pomoże")
m.dead = false
send(2, "cnr:med:up")
t.money, t.loot, t.stars, Mock.chat, Mock.sent, resets, deaths = 0, 0, 0, {}, {}, 0, 0

-- śmierć
run(3000)
send(2, "cnr:med:down")
run(4000)
local c = Mock.last(1, "cnr:med:call")
assert(t.dead and resets == 1 and c[1] == 2 and c[2] == "nick2" and c[3] == 1.0 and c[6] == true)
assert(said(1, "med_call", "nick2", 2, 2) == 1 and count(2, "cnr:med:wait") == 1)
local diedAt = t.deadAt
send(2, "cnr:med:down")
assert(t.deadAt == diedAt and resets == 1 and deaths == 1, "powtórka bez skutku")

-- bez rozkazu nie wstaje
send(2, "cnr:med:up")
assert(t.dead, "up bez rozkazu")

-- odmowy
send(2, "cnr:med:revive", 1)
assert(said(2, "wrong_role") == 1)
send(1, "cnr:med:revive", 1)
send(1, "cnr:med:revive", 9)
assert(said(1, "no_target") == 2)
here(2, 50.0); here(1, 0.0)
send(1, "cnr:med:revive", 2)
assert(said(1, "too_far") == 1 and not Mock.last(2, "cnr:med:revived"))
here(2, 1.0)

-- nowy medyk widzi wezwanie, znacznik idzie za ciałem
local m2 = Mock.join(3, "med", 0.0)
here(2, 2.0)
Mock.run(3100)
assert(Mock.last(3, "cnr:med:call")[3] == 2.0 and m2)

-- wypłata dopiero po potwierdzeniu
here(1, 0.0); here(2, 1.0)
send(1, "cnr:med:revive", 2)
here(3, 0.0)
Mock.fire(3, "cnr:med:revive", 2)
assert(count(2, "cnr:med:revived") == 1, "drugi medyk przejął wezwanie")
assert(Mock.last(2, "cnr:med:revived") and t.dead and m.money == 0, "przed potwierdzeniem")
send(2, "cnr:med:up")
assert(not t.dead and m.money == 200 and m.xp == 40 and did["1revive"] == 1)
assert(Mock.last(1, "cnr:med:call")[6] == false)
send(2, "cnr:med:up")
assert(m.money == 200, "raz")

-- ta sama para: podnosi, ale nie płaci
send(2, "cnr:med:down")
wait(6000); here(1, 0.0); here(2, 1.0)
send(1, "cnr:med:revive", 2)
send(2, "cnr:med:up")
assert(not t.dead and m.money == 200 and did["1revive"] == 1, "limit na parę")

-- za szybko po śmierci: bez nagrody
send(2, "cnr:med:down")
here(3, 0.0); here(2, 1.0)
send(3, "cnr:med:revive", 2)
send(2, "cnr:med:up")
assert(not t.dead and m2.money == 0, "minDown")

-- medyk zmienił rolę albo leży
local function noPay(id, label, breakMedic)
  local med = Mock.join(id, "med", 0.0)
  send(2, "cnr:med:down")
  wait(6000)
  here(id, 0.0); here(2, 1.0)
  send(id, "cnr:med:revive", 2)
  breakMedic(med)
  send(2, "cnr:med:up")
  assert(not t.dead and med.money == 0 and med.xp == 0 and not did[id .. "revive"], label)
end
noPay(4, "zmiana roli", function(med) med.role = "civ" end)
noPay(5, "medyk leży", function(med) med.dead, med.deadAt = true, Mock.now end)

-- spóźnione potwierdzenie
send(2, "cnr:med:down")
CnR.revive(t)
wait(10001)
send(2, "cnr:med:up")
assert(t.dead, "stary rozkaz")

-- szpital
CnR.setDead(t, false)
t.money, t.loot, t.stars = 30, 500, 2
send(2, "cnr:med:respawn")
assert(said(2, "med_respawn_wanted") == 1 and count(2, "cnr:med:fall") == 0 and t.money == 30, "z gwiazdkami nie wolno")
t.stars = 0
send(2, "cnr:med:respawn")
assert(count(2, "cnr:med:fall") == 1 and not t.dead and t.money == 30 and t.loot == 500, "zdrowego kładzie gra, rachunek dopiero po śmierci")
t.stars = 2
send(2, "cnr:med:down")
send(2, "cnr:med:respawn")
assert(said(2, "med_respawn_wait", 29) == 1 and t.money == 30 and t.loot == 500, "za wcześnie")
wait(30000)
send(2, "cnr:med:respawn")
assert(t.money == 30 and t.loot == 0 and t.stars == 0 and t.pos.x == Config.hospital.x)
assert(Mock.last(2, "cnr:med:hospital")[4] == Config.hospital.heading)
t.money = 500
send(2, "cnr:med:respawn")
assert(t.money == 500 and count(2, "cnr:med:hospital") == 2, "drugi rachunek")
send(2, "cnr:med:up")
assert(not t.dead)

-- policjant wstaje na najbliższym komisariacie
do
  local sent = Mock.sent -- liczniki niżej nie widzą tego przypadku
  Mock.sent = {}
  local station
  for _, place in ipairs(Config.places) do if place.kind == "police" then station = place end end
  t.role, t.pos = "cop", { x = station.x + 30, y = station.y, z = station.z, at = Mock.now }
  CnR.setDead(t, true)
  wait(30000)
  send(2, "cnr:med:respawn")
  assert(CnR.distance(t.pos, station) < 3, "najbliższy komisariat")
  assert(math.type(Mock.last(2, "cnr:med:hospital")[4]) == "float")
  send(2, "cnr:med:up")
  assert(not t.dead)
  t.role, t.money, Mock.sent = "civ", 500, sent
end

-- /respawn wysłany w tej samej chwili nie nadpisuje podnoszenia.
send(2, "cnr:med:down")
wait(Config.medic.respawnAfter)
here(3, 0.0); here(2, 1.0)
send(3, "cnr:med:revive", 2)
Mock.fire(2, "cnr:med:respawn")
send(2, "cnr:med:up")
assert(not t.dead and m2.money == Config.medic.reward and t.money == 500, "szpital w trakcie podnoszenia")

-- wyjście rannego zdejmuje wezwanie
places = { [1] = 0.0, [2] = 1.0 }
send(2, "cnr:med:down"); run(4000)
Mock.builtin("playerDisconnect", 2)
assert(Mock.last(1, "cnr:med:call")[6] == false)

places = {}
for i, row in ipairs({ {0, 0, 0}, {100, 0, 2}, {150000, 0, 2000}, {1, 999, 20} }) do
  local p = Mock.join(20 + i, "civ", 9000.0)
  p.money, p.loot = row[1], row[2]
  CnR.setDead(p, true)
  p.keptLoot = p.loot
  run(Config.medic.respawnDelay + Config.tick)
  assert(p.money + p.loot == row[1] + row[2] - row[3] and said(p.id, "med_hospital", row[3]) == 1)
  send(p.id, "cnr:med:up")
  assert(not p.dead)
end

-- klient
Mock.subs, Mock.threads, CnR = {}, {}, nil
local sent, raised, shown, blips = {}, {}, {}, {}
local dead = false
Events.CallRemote = function(name, args) sent[#sent + 1] = { name = name, args = args } end
Chat = { AddMessage = function(text) shown[#shown + 1] = text end }
Game = {
  GetPlayerId = function() return 0 end,
  GetPlayerChar = function() return 1 end,
  IsPlayerDead = function() return dead end,
  GetCharCoordinates = function() return 10.0, 20.0, 30.0 end,
  GetCharHeading = function() return 90.0 end,
  RequestCollisionAtPosn = function() end,
  FreezeCharPosition = function() end, SetPlayerControlForNetwork = function() end,
  ResurrectNetworkPlayer = function(_, x, y, z, h) raised[#raised + 1] = { x, y, z, h }; dead = false end,
  ClearCharTasksImmediately = function() end,
  SetCharHealth = function() end,
  AddBlipForCoord = function(x) blips[#blips + 1] = x; return #blips end,
  SetBlipCoordinates = function(b, x) blips[b] = x end,
  ChangeBlipSprite = function() end,
  RemoveBlip = function(b) blips[b] = false end,
}
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_medic", "client/main")
local actions, page = {}, {}
CnR.ui = function(name, data) page[name] = data end
CnR.addAction = function(fn) actions[#actions + 1] = fn end
Mock.load("client/medic")
for _, sub in ipairs(Mock.subs.scriptInit) do
  if sub ~= Mock.subs.scriptInit[1] then sub.fn() end -- bez pętli z main (cnr:pos)
end
local function reports(name)
  local n = 0
  for _, e in ipairs(sent) do
    if e.name == name then n = n + 1 end
  end
  return n
end
local function command(text) Mock.builtin("chatCommand", text) end

CnR.spawned, dead = true, true
Mock.run(11000)
assert(reports("cnr:med:down") == 3, "co 5 s")
Mock.fire(0, "cnr:med:revived")
assert(raised[1][1] == 10.0 and raised[1][4] == 90.0)
Mock.run(500)
assert(reports("cnr:med:up") == 1)

-- gra odrodziła sama, serwer jeszcze nie wie: rozkaz nie rusza gracza, ale potwierdza
Mock.fire(0, "cnr:med:revived")
Mock.run(500)
assert(#raised == 1 and reports("cnr:med:up") == 2)
Mock.fire(0, "cnr:med:hospital", 1, 2, 3, 4)
Mock.run(500)
assert(#raised == 2 and math.type(raised[2][1]) == "float" and reports("cnr:med:up") == 3)

Mock.fire(0, "cnr:med:call", 4, "a", 500, 0, 0, true)
Mock.fire(0, "cnr:med:call", 5, "b", 11, 20, 30, true)
command("/revive")
assert(sent[#sent].args[1] == 5, "najbliższe")
command("/revive 4")
assert(sent[#sent].args[1] == 4)
local before = #sent
command("/revive x")
Mock.fire(0, "cnr:med:call", 5, "b", 11, 20, 30, false)
Mock.fire(0, "cnr:role", "civ")
command("/revive")
assert(#sent == before and blips[1] == false and blips[2] == false)

-- czekanie na medyka: szpital do wyboru dopiero po czasie, po wstaniu znika
dead = true
Mock.run(500)
assert(page.dead.text and not actions[1]())
Mock.fire(0, "cnr:med:wait", 2000, "Ola")
assert(page.dead.ms == 2000 and not actions[1]())
Mock.run(2500)
assert(actions[1]().allowed)
actions[1]().run()
assert(sent[#sent].name == "cnr:med:respawn")
dead = false
Mock.run(500)
assert(not page.dead.text and not actions[1]())
