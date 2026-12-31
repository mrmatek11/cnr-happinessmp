-- Mechanik: zgłoszenie auta, wezwanie, naprawa, zapłata, zadanie "wreck" i klient.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_mech", "shared/text_work", "server/core")
function CnR.addMoney(p, delta) p.money = p.money + delta return true end
function CnR.addXp(p, n) p.xp = p.xp + n end
function CnR.sendState() end
local fixed = 0
local truck
function CnR.fixTruck(_, issue) fixed, truck = fixed + 1, issue end
function CnR.bonus() return 1 end
local did = {}
function CnR.did(p, kind) did[p.id .. kind] = (did[p.id .. kind] or 0) + 1 end
Mock.load("server/director", "server/mech", "server/work")

local cfg = Config.mech
local function said(id, key, ...)
  local text, n = CnR.t("pl", key, ...), 0
  for _, m in ipairs(Mock.chat) do if m.id == id and m.text == text then n = n + 1 end end
  return n
end
local places = {}
local function fire(id, name, ...)
  Mock.now = Mock.now + 1000
  for p, x in pairs(places) do
    CnR.allowTeleport(CnR.players[p], x, 0.0, 0.0)
    CnR.players[p].onFoot = true
  end
  Mock.fire(id, name, ...)
end
local function calls(id) local last = Mock.last(id, "cnr:mech:calls") return last and last[1] end
-- klient potwierdza ostatni rozkaz
local function confirm(id, issue) fire(id, "cnr:mech:fixed", Mock.last(id, "cnr:mech:fix")[1], issue or 0) end

local m, t = Mock.join(1, "mech", 0.0), Mock.join(2, "civ", 100.0)
places = { [1] = 0.0, [2] = 100.0 }
assert(CnR.online().mech == 1 and CnR.online().total == 2)

-- zgłoszenie: auto musi być przy graczu; bez zgłoszenia nie ma wezwania
fire(2, "cnr:mech:request")
assert(said(2, "mech_no_wreck") == 1)
fire(2, "cnr:mech:broken", 1000.0, 0.0, 0.0)
fire(2, "cnr:mech:broken", 0 / 0, 0.0, 0.0)
fire(2, "cnr:mech:broken", "x", 0.0, 0.0)
assert(not t.wreck)
fire(2, "cnr:mech:broken", 103.0, 0.0, 0.0)
assert(t.wreck and #(calls(1) or {}) == 0, "z daleka bez wezwania niewidoczne")

-- wezwanie
m.dead = true
fire(2, "cnr:mech:request")
assert(said(2, "mech_none") == 1, "ranny mechanik nie przyjedzie")
m.dead = false
fire(2, "cnr:mech:request")
fire(2, "cnr:mech:request")
assert(said(2, "mech_called") == 1 and said(2, "mech_waiting") == 1 and said(1, "mech_call", "nick2", 2) == 1)
local c = calls(1)[1]
assert(c.id == 2 and c.x == 103.0 and c.called == true)

-- odmowy
fire(2, "cnr:mech:repair", 1)
assert(said(2, "wrong_role") == 1)
fire(1, "cnr:mech:repair", 9)
fire(1, "cnr:mech:repair", 1)
fire(1, "cnr:mech:repair", 2)
assert(said(1, "no_target") == 1 and said(1, "mech_own") == 1 and said(1, "too_far") == 1)
places[1] = 104.0
fire(1, "cnr:pos", 104.0, 0.0, 0.0, false)
m.onFoot = false
Mock.now = Mock.now + 1000
Mock.fire(1, "cnr:mech:repair", 2)
assert(said(1, "mech_on_foot") == 1 and not Mock.last(2, "cnr:mech:fix"))

-- wypłata dopiero po potwierdzeniu właściciela, raz na parę
fire(1, "cnr:mech:repair", 2)
assert(Mock.last(2, "cnr:mech:fix") and m.money == 0)
confirm(2, 77)
assert(truck == 77, "numer naprawionej ciężarówki")
assert(m.money == cfg.reward and m.xp == cfg.xp and did["1repair"] == 1 and t.money == 0, "właściciel nie płaci")
assert(fixed == 1, "naprawa cofa zapisane szkody")
assert(#calls(1) == 0 and said(2, "mech_fixed", "nick1") == 1)
confirm(2)
fire(1, "cnr:mech:repair", 2)
assert(m.money == cfg.reward and said(1, "mech_not_broken") == 1)
Mock.now = Mock.now + Config.rewardCooldown
fire(2, "cnr:mech:broken", 103.0, 0.0, 0.0)
Mock.now = Mock.now + cfg.minBroken
fire(1, "cnr:mech:repair", 2)
confirm(2)
assert(m.money == cfg.reward and said(1, "mech_free") == 1, "ta sama para")

-- auto przepadło tuż po rozkazie: odwołanie to nie naprawa, a spóźniony numer już nic nie daje
do
  local x = Mock.join(4, "civ", 100.0)
  places[4] = 100.0
  Mock.now = Mock.now + Config.rewardCooldown
  fire(4, "cnr:mech:broken", 100.0, 0.0, 0.0)
  Mock.now = Mock.now + cfg.minBroken
  fire(1, "cnr:mech:repair", 4)
  local before = fixed
  fire(4, "cnr:mech:fixed", 0, 0)
  assert(not x.wreck, "odwołane zgłoszenie znika")
  confirm(4)
  assert(m.money == cfg.reward and fixed == before and said(4, "mech_fixed", "nick1") == 0, "odwołanie bez zapłaty")
  Mock.builtin("playerDisconnect", 4)
  places[4] = nil
end

-- za szybko, spóźnione potwierdzenie i zwykłe odwołanie: bez nagrody
local u = Mock.join(3, "cop", 100.0)
places[3] = 100.0
fire(3, "cnr:mech:broken", 100.0, 0.0, 0.0)
fire(1, "cnr:mech:repair", 3)
confirm(3)
assert(m.money == cfg.reward and said(1, "mech_free") == 2, "minBroken")
fire(3, "cnr:mech:broken", 100.0, 0.0, 0.0)
Mock.now = Mock.now + cfg.minBroken
fire(1, "cnr:mech:repair", 3)
Mock.now = Mock.now + 10000
confirm(3)
fire(3, "cnr:mech:broken", 100.0, 0.0, 0.0)
fire(3, "cnr:mech:fixed", 0, 0)
assert(m.money == cfg.reward and not u.wreck)

-- auto obok widać bez wezwania, a po wyjściu właściciela znika
fire(3, "cnr:mech:broken", 100.0, 0.0, 0.0)
fire(1, "cnr:pos", 104.0, 0.0, 0.0, true)
Mock.run(2100)
assert(calls(1)[1].id == 3 and calls(1)[1].called == false)
Mock.builtin("playerDisconnect", 3)
places[3] = nil
Mock.run(2100)
assert(#calls(1) == 0)

-- zadanie: rola, wypłata dopiero pieszo
fire(2, "cnr:job:start", "wreck")
assert(said(2, "job_wrong_role") == 1)
local spot = Config.places[1]
CnR.allowTeleport(m, spot.x + 400.0, spot.y, spot.z)
Mock.fire(1, "cnr:job:start", "wreck")
local job = m.job
assert(job and job.kind == "wreck")
Mock.now = Mock.now + 600000
CnR.allowTeleport(m, job.x, job.y, job.z)
m.onFoot = false
Mock.fire(1, "cnr:job:reach")
assert(m.job, "z auta się nie liczy")
Mock.now = Mock.now + 1000
m.onFoot = true
Mock.fire(1, "cnr:job:reach")
assert(not m.job and m.money == cfg.reward + job.pay and did["1wreck"] == 1)

---------------------------------------------------------------- klient
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
local me = { x = 0.0, inCar = true }
local veh = { health = 1000, engine = 1000.0, x = 0.0, driver = 1, exists = true }
local n = Client.natives
n.GetCharCoordinates = function() return me.x, 0.0, 0.0 end
n.IsCharInAnyCar = function() return me.inCar end
n.IsPlayerDead = function() return false end
n.GetCarCharIsUsing = function() return 5 end
n.GetDriverOfCar = function() return veh.driver end
n.DoesVehicleExist = function() return veh.exists end
n.IsCarDead = function() return false end
n.GetCarHealth = function() return veh.health end
n.GetEngineHealth = function() return veh.engine end
n.GetCarCoordinates = function() return veh.x, 0.0, 0.0 end
n.FixCar = function() veh.health, veh.engine = 1000, 1000.0 end
n.GetClosestCarNodeWithHeading = function(x, y, z) return true, x, y, z, 0.0 end
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_mech", "client/main")
local actions = {}
CnR.addAction = function(fn) actions[#actions + 1] = fn end
CnR.ui = function() end
Mock.load("client/mech")
Mock.builtin("scriptInit")
CnR.spawned = true
local function count(name) return Client.count(Client.sent, name) end
local function called(name) return Client.count(Client.calls, "Game." .. name) end

veh.engine = 100.0
Mock.run(3000)
assert(count("cnr:mech:broken") == 0, "bez roli serwer i tak odmówi")
CnR.state.role = "civ"
Mock.run(2000)
assert(count("cnr:mech:broken") == 1)
Mock.run(3000)
assert(count("cnr:mech:broken") == 2 and count("cnr:mech:fixed") == 0, "ponawiane")
me.inCar, me.x, veh.driver = false, 100.0, 0
Mock.run(2000)
assert(count("cnr:mech:fixed") == 1, "za daleko od auta")
me.x = 5.0
Mock.run(2000)
assert(count("cnr:mech:broken") == 3, "wrócił pieszo")
local function answer() return select(2, count("cnr:mech:fixed")).args end
assert(answer()[1] == 0, "odjazd to odwołanie")
Mock.fire(0, "cnr:mech:fix", 7)
assert(veh.engine == 1000.0 and count("cnr:mech:fixed") == 2)
assert(answer()[1] == 7 and answer()[2] == 0, "potwierdzenie z numerem rozkazu")
Mock.run(3000)
assert(count("cnr:mech:broken") == 3 and count("cnr:mech:fixed") == 2)
veh.engine, veh.driver = 100.0, 9
Mock.run(3000)
assert(count("cnr:mech:broken") == 3, "cudzy kierowca zgłasza sam")

-- przesiadka do drugiego zepsutego auta: rozkaz na pierwsze go nie naprawia
me.inCar, veh.driver = true, 1
Mock.run(3000)
assert(count("cnr:mech:broken") > 3)
local used, answers, repairs = 6, count("cnr:mech:fixed"), called("FixCar")
n.GetCarCharIsUsing = function() return used end
Mock.fire(0, "cnr:mech:fix", 8)
assert(called("FixCar") == repairs and count("cnr:mech:fixed") == answers, "inne auto niż zgłoszone")
Mock.run(1000)
assert(count("cnr:mech:fixed") == answers + 1 and answer()[1] == 0, "stare zgłoszenie odwołane")
Mock.run(1000)
Mock.fire(0, "cnr:mech:fix", 9)
assert(called("FixCar") == repairs + 1 and answer()[1] == 9, "nowe zgłoszenie, nowy rozkaz")
me.inCar, veh.driver = false, 0

-- mechanik: znacznik tylko dla wezwania, klawisz także bez niego
Mock.fire(0, "cnr:mech:calls", { { id = 4, x = 300.0, y = 0.0, z = 0.0, called = true }, { id = 6, x = 6.0, y = 0.0, z = 0.0, called = false } })
assert(called("AddBlipForCoord") == 1 and not actions[1](), "nie mechanik")
CnR.state.role = "mech"
actions[1]().run()
assert(Client.sent[#Client.sent].name == "cnr:mech:repair" and Client.sent[#Client.sent].args[1] == 6)
Mock.builtin("chatCommand", "/repair 4")
assert(Client.sent[#Client.sent].args[1] == 4)
Mock.fire(0, "cnr:role", "civ")
assert(called("RemoveBlip") == 1 and not actions[1]())

-- auto przy zadaniu: dopiero z bliska, po wykonaniu naprawione, po odjeździe znika
CnR.state.role, veh.exists = "mech", true
Mock.fire(0, "cnr:job", "wreck", 500, 0, 0)
Mock.run(1100)
assert(called("CreateCar") == 0)
me.x = 480.0
Mock.run(1100)
local _, made = called("CreateCar")
assert(called("CreateCar") == 1 and made.args[5] == false, "tylko na tym ekranie")
local fixes = called("FixCar")
Mock.fire(0, "cnr:job", "", 0, 0, 0)
assert(called("FixCar") == fixes + 1 and called("DeleteCar") == 0)
me.x = 0.0
Mock.run(1100)
assert(called("DeleteCar") == 1)
Mock.fire(0, "cnr:job", "wreck", 0, 0, 0)
Mock.run(1100)
Mock.builtin("resourceStop", "cnr")
assert(called("DeleteCar") == 2)
