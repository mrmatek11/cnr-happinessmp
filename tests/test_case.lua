-- Zaginiona walizka: wskazówki bez zdradzania punktu, znalazca po pozycji serwera, jedna wypłata.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_police",
  "server/core", "server/police", "server/robbery", "server/case")
Config.event.kinds = { "case" }
local paid = {}
function CnR.sendState() end
function CnR.sameParty() return false end
function CnR.bonus() return 1 end
function CnR.addXp(p, xp) p.xp = p.xp + xp; paid[#paid + 1] = p end
function CnR.addMoney(p, delta) p.money = p.money + delta; return true end
Mock.load("server/director", "server/work")

local cfg, duration = Config.event.case, Config.event.duration
local civ, cop = Mock.join(1, "civ"), Mock.join(2, "cop")
local function at(p, x, y, z) CnR.allowTeleport(p, x, y, z) end
local function away(p) at(p, 9000.0, 9000.0, 0.0) end
local function stay(ms, ...)
  for _ = 1, ms // 500 do
    for _, p in ipairs({ ... }) do CnR.allowTeleport(p, p.pos.x, p.pos.y, p.pos.z); p.movedAt = Mock.now end
    Mock.run(500)
  end
end
local function command(id)
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(id, "cnr:case")
  return Mock.chat[#Mock.chat].text
end
local function start()
  away(civ); away(cop)
  Mock.sent = {}
  repeat stay(500, civ, cop) until CnR.case
  return CnR.case
end

away(civ); away(cop)
assert(command(1) == CnR.t("pl", "case_none"))
local e = start()
assert(not e.target.disabled)

-- każde wysłane koło zawiera walizkę, ale nie jest nią; dokładny punkt dopiero na końcu
local seen, sent = {}, 0
while CnR.case do
  local now = Mock.last(1, "cnr:event")
  local x, y, z, radius = now[2], now[3], now[4], now[6]
  if radius > 0 then
    assert(z == 0 and (x ~= e.x or y ~= e.y), "wskazówka zdradza punkt")
    assert(math.sqrt((x - e.x) ^ 2 + (y - e.y) ^ 2) <= radius * cfg.shift + 0.001)
    local key = x .. ":" .. y
    assert(not seen[radius] or seen[radius] == key, "środek nie może skakać w etapie")
    if not seen[radius] then sent = sent + 1 end
    seen[radius] = key
    local text = command(1)
    x, y, _, radius = CnR.caseHint(e) -- komenda mogła już trafić w następny etap
    local far = math.floor(math.sqrt((civ.pos.x - x) ^ 2 + (civ.pos.y - y) ^ 2))
    local left = math.ceil((e.endsAt - Mock.now) / Config.minute)
    assert(text == (radius > 0 and CnR.t("pl", "case_circle", radius, far, left) or CnR.t("pl", "case_point", far, left)))
  else
    assert(Mock.now - (e.endsAt - duration) >= duration * #cfg.radii / (#cfg.radii + 1))
    assert(x == e.x and y == e.y and z == e.z)
  end
  stay(5000, civ, cop)
end
assert(sent == #cfg.radii)
local last = Mock.last(1, "cnr:event")
assert(last[5] == 0 and last[2] == 0 and last[3] == 0, "koniec bez punktu")
assert(#paid == 0 and civ.loot == 0 and command(1) == CnR.t("pl", "case_none"), "nikt nie znalazł")

-- odmowy: za daleko, ranny, więzienie, bez roli, bez konta, w napadzie, w zadaniu, stara pozycja
e = start()
local function tries() at(civ, e.x, e.y, e.z); Mock.run(500); assert(CnR.case and civ.loot == 0) end
at(civ, e.x + Config.event.radius + 1, e.y, e.z); Mock.run(500)
assert(CnR.case and civ.loot == 0)
civ.dead = true; tries(); civ.dead = false
civ.cooldowns.jail = Mock.now + 10000; tries(); civ.cooldowns.jail = 0
civ.role = nil; tries(); civ.role = "civ"
civ.account = nil; tries(); civ.account = 1
civ.rob = {}; tries(); civ.rob = nil
civ.job = { startedAt = Mock.now }; tries(); civ.job = nil
away(civ)
at(civ, e.x, e.y, e.z); civ.pos.at = Mock.now - Config.pos.maxAge - 1; Mock.run(500)
assert(CnR.case and civ.loot == 0, "stara pozycja")
-- skok pozycji z daleka nie przechodzi przez kontrolę prędkości
away(civ)
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:pos", e.x, e.y, e.z, true)
Mock.run(500)
assert(CnR.case and civ.loot == 0, "teleport")
-- śmieciowe argumenty nic nie robią
local lines = #Mock.chat
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:case", e.x, e.y)
assert(#Mock.chat == lines)

-- cywil: łup do ręki i gwiazdki, tylko raz
at(civ, e.x, e.y, e.z); Mock.run(500)
assert(not CnR.case and civ.loot >= cfg.cashMin and civ.loot <= cfg.cashMax and civ.money == 0)
assert(civ.stars == Config.crimes.case.stars[1] and civ.bounty == civ.stars and #paid == 1)
local loot = civ.loot
at(cop, e.x, e.y, e.z); stay(5000, civ, cop)
assert(civ.loot == loot and cop.money == 0 and #paid == 1, "jeden zwycięzca")

-- policjant: mniejsza nagroda na konto; przy dwóch w jednym takcie wygrywa bliższy
CnR.clearStars(civ, false)
e = start()
at(civ, e.x + Config.event.radius, e.y, e.z); at(cop, e.x, e.y, e.z)
Mock.run(500)
assert(cop.money == cfg.secureReward and cop.stars == 0 and civ.loot == 0 and #paid == 2)

-- przeniesione miejsce kończy zdarzenie
e = start()
CnR.stopPlaceWork(e.target)
assert(not CnR.case and Mock.last(1, "cnr:event")[5] == 0)

-- po czasie nie ma już czego brać, nawet przed następnym obiegiem pętli
e = start()
Mock.now = e.endsAt
Mock.chat = {}
at(civ, e.x, e.y, e.z); Mock.run(500)
assert(not CnR.case and civ.loot == 0 and #paid == 2)
-- nikt nie wziął: bez tego komunikatu koło znikłoby po cichu
assert(Mock.chat[1].text == CnR.t("pl", "event_end"))

-- klient: koło podmieniane przy nowym etapie, potem znacznik, na końcu sprzątanie
if DEFS then
  dofile(ROOT .. "/tests/mock_client.lua")
  Client.reset()
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "client/main", "client/ui", "client/work")
  function CnR.npcAt() end
  local function hear(name, ...) for _, sub in ipairs(Mock.subs[name]) do sub.fn(...) end end
  local function calls(name) return (Client.count(Client.calls, "Game." .. name)) end
  Mock.builtin("scriptInit")
  CnR.spawned = true
  hear("chatCommand", "/case")
  assert(Client.count(Client.sent, "cnr:case") == 1)
  hear("cnr:event", "case", 1, 2, 0, 300000, 600)
  hear("cnr:event", "case", 1, 2, 0, 295000, 600)
  hear("cnr:event", "case", 3, 4, 0, 200000, 300)
  assert(calls("AddBlipForRadius") == 2 and calls("RemoveBlip") == 1 and calls("AddBlipForCoord") == 0)
  hear("cnr:event", "case", 5, 6, 7, 70000, 0)
  assert(calls("AddBlipForCoord") == 1 and calls("RemoveBlip") == 2)
  hear("cnr:event", "case", 0, 0, 0, 0, 0)
  assert(calls("RemoveBlip") == 3)
  local strips = {} -- pasek z czasem trwa przez całe zdarzenie, także po powtórce od serwera
  CnR.timer = function(key, ms) strips[#strips + 1] = key .. ms end
  hear("cnr:event", "bank", 1, 2, 3, 300000, 0)
  hear("cnr:event", "bank", 1, 2, 3, 240000, 0)
  hear("cnr:event", "hot", 1, 2, 3, 100, 0)
  hear("cnr:event", "hot", 1, 2, 3, 0, 0)
  hear("cnr:event", "bank", 1, 2, 3, 0, 0)
  assert(table.concat(strips, " ") == "bank300000 bank240000 hot100 hot0 bank0")
  for _, key in ipairs({ "bank", "convoy", "case", "hot" }) do assert(CnR.t("pl", "timer_" .. key) ~= "timer_" .. key) end
end
