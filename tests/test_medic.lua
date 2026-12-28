Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_medic", "server/core", "server/medic")

function CnR.addMoney(p, delta)
  if p.money + delta < 0 then return false end
  p.money = p.money + delta
  return true
end
function CnR.addXp(p, n) p.xp = p.xp + n end
function CnR.sendState() end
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

-- śmierć
send(2, "cnr:med:down")
local c = Mock.last(1, "cnr:med:call")
assert(t.dead and resets == 1 and c[1] == 2 and c[2] == "nick2" and c[3] == 1.0 and c[6] == true)
assert(said(1, "med_call", "nick2", 2, 2) == 1 and said(2, "med_called", 30) == 1)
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
assert(Mock.last(3, "cnr:med:call")[3] == 2.0)

-- wypłata dopiero po potwierdzeniu
here(1, 0.0); here(2, 1.0)
send(1, "cnr:med:revive", 2)
assert(Mock.last(2, "cnr:med:revived") and t.dead and m.money == 0, "przed potwierdzeniem")
send(2, "cnr:med:up")
assert(not t.dead and m.money == 200 and m.xp == 40)
assert(Mock.last(1, "cnr:med:call")[6] == false)
send(2, "cnr:med:up")
assert(m.money == 200, "raz")

-- ta sama para: podnosi, ale nie płaci
send(2, "cnr:med:down")
wait(6000); here(1, 0.0); here(2, 1.0)
send(1, "cnr:med:revive", 2)
send(2, "cnr:med:up")
assert(not t.dead and m.money == 200, "limit na parę")

-- za szybko po śmierci: bez nagrody
send(2, "cnr:med:down")
here(3, 0.0); here(2, 1.0)
send(3, "cnr:med:revive", 2)
send(2, "cnr:med:up")
assert(not t.dead and m2.money == 0, "minDown")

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
assert(said(2, "med_you_not_down") == 1 and t.money == 30)
send(2, "cnr:med:down")
send(2, "cnr:med:respawn")
assert(said(2, "med_respawn_wait", 29) == 1 and t.money == 30 and t.loot == 500, "za wcześnie")
wait(30000)
send(2, "cnr:med:respawn")
assert(t.money == 0 and t.loot == 0 and t.stars == 2 and t.pos.x == Config.hospital.x)
assert(Mock.last(2, "cnr:med:hospital")[4] == Config.hospital.heading)
t.money = 500
send(2, "cnr:med:respawn")
assert(t.money == 500 and count(2, "cnr:med:hospital") == 2, "drugi rachunek")
send(2, "cnr:med:up")
assert(not t.dead)

-- wyjście rannego zdejmuje wezwanie
send(2, "cnr:med:down")
Mock.builtin("playerDisconnect", 2)
assert(Mock.last(1, "cnr:med:call")[6] == false)

-- klient
Mock.subs, Mock.threads, CnR = {}, {}, nil
local sent, raised, shown, blips = {}, {}, {}, {}
local dead = false
Events.CallRemote = function(name, args) sent[#sent + 1] = { name = name, args = args } end
Chat.AddMessage = function(text) shown[#shown + 1] = text end
Game = {
  GetPlayerId = function() return 0 end,
  GetPlayerChar = function() return 1 end,
  IsPlayerDead = function() return dead end,
  GetCharCoordinates = function() return 10.0, 20.0, 30.0 end,
  GetCharHeading = function() return 90.0 end,
  RequestCollisionAtPosn = function() end,
  ResurrectNetworkPlayer = function(_, x, y, z, h) raised[#raised + 1] = { x, y, z, h }; dead = false end,
  ClearCharTasksImmediately = function() end,
  SetCharHealth = function() end,
  AddBlipForCoord = function(x) blips[#blips + 1] = x; return #blips end,
  SetBlipCoordinates = function(b, x) blips[b] = x end,
  ChangeBlipSprite = function() end,
  RemoveBlip = function(b) blips[b] = false end,
}
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_medic", "client/main", "client/medic")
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
