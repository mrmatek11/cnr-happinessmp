Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "server/core")

-- atrapy modułu danych
function CnR.sendState() end
function CnR.addMoney(p, delta) p.money = p.money + delta; return true end
function CnR.addXp(p, amount) p.xp = p.xp + amount end

Mock.load("server/police")

local function place(kind)
  for id, p in ipairs(Config.places) do
    if p.kind == kind and not (Mock.used or {})[id] then
      Mock.used = Mock.used or {}
      Mock.used[id] = true
      return id, p
    end
  end
  error("brak miejsca " .. kind)
end

local function send(p, x, y, z, onFoot)
  CnR.allowTeleport(p, x, y, z)
  p.speed, p.onFoot = 0, onFoot ~= false
end

-- upływ czasu z żywymi pozycjami wszystkich graczy
local function run(ms)
  while ms > 0 do
    local step = math.min(ms, 1000)
    for _, p in pairs(CnR.players) do
      if p.pos and not p.silent then p.pos.at = Mock.now end
    end
    Mock.run(step)
    ms = ms - step
  end
end

local function said(p, key, ...)
  local text = CnR.t("pl", key, ...)
  for _, c in ipairs(Mock.chat) do
    if c.id == p.id and c.text == text then return true end
  end
end

local function count(id, name)
  local n = 0
  for _, s in ipairs(Mock.sent) do if s.id == id and s.name == name then n = n + 1 end end
  return n
end

local function reset(...)
  for _, p in ipairs({ ... }) do CnR.reset(p); CnR.players[p.id] = nil end
  Mock.chat, Mock.sent = {}, {}
end

local function rob(p, id) run(600); Mock.fire(p.id, "cnr:rob:start", id) end
local function arrest(cop, target) run(600); Mock.fire(cop.id, "cnr:arrest:start", target) end

-- napad: odmowy, łup, gwiazdki, ucieczka
local civ, cop = Mock.join(1, "civ"), Mock.join(2, "cop")
send(cop, 9000, 0, 0)
local food, at = place("food")
local bank, bankAt = place("bank")
local hospital = place("hospital")

send(civ, at.x + 50, at.y, at.z)
rob(civ, food)
assert(not civ.rob and said(civ, "too_far"))
send(civ, at.x, at.y, at.z)
rob(cop, food)
assert(not cop.rob, "policjant nie rabuje")
rob(civ, hospital)
assert(not civ.rob and said(civ, "police_rob_nothing"))
civ.job = {}
rob(civ, food)
assert(not civ.rob and said(civ, "police_busy"))
civ.job = nil
send(civ, bankAt.x, bankAt.y, bankAt.z)
rob(civ, bank)
assert(not civ.rob and said(civ, "police_rob_closed"))

send(civ, at.x, at.y, at.z)
rob(civ, food)
assert(civ.rob and civ.stars == 1 and civ.bounty == 1)
assert(Mock.last(2, "cnr:alarm")[2] == true and Mock.last(1, "cnr:rob")[2] == 30000)
run(29000)
assert(civ.loot == 0)
run(2000)
assert(not civ.rob and civ.loot >= 200 and civ.loot <= 400 and civ.xp == 20 and civ.money == 0)
assert(Mock.last(2, "cnr:alarm")[2] == false and Mock.last(2, "cnr:wanted")[3] == 1)
local loot = civ.loot
rob(civ, food)
assert(not civ.rob and said(civ, "police_rob_empty"), "miejsce odpoczywa")

-- policjant w pobliżu i stara pozycja wstrzymują wygasanie
send(cop, at.x + 100, at.y, at.z)
run(90000)
assert(civ.stars == 1 and CnR.inChase(civ) and CnR.inChase(cop))
send(cop, 9000, 0, 0)
civ.silent, civ.pos.at = true, Mock.now - 6000
Mock.run(2000)
assert(civ.stars == 1, "stara pozycja")
civ.silent = false
run(1000)
assert(civ.stars == 0 and civ.loot == 0 and civ.money == loot and said(civ, "police_got_away", loot))
assert(Mock.last(2, "cnr:wanted")[3] == 0 and not CnR.inChase(cop))

-- przerwany napad nie daje łupu; cooldown gracza
local food2, at2 = place("food")
send(civ, at2.x, at2.y, at2.z)
rob(civ, food2)
send(civ, at2.x + 30, at2.y, at2.z)
run(500)
assert(not civ.rob and civ.loot == 0 and Mock.last(1, "cnr:rob")[2] == 0)
run(61000)
local food3, at3 = place("food")
send(civ, at3.x, at3.y, at3.z)
rob(civ, food3)
run(100)
assert(civ.rob, "po przerwie gracza")
civ.dead = true
run(500)
civ.dead = false
assert(not civ.rob and civ.loot == 0)
local food4, at4 = place("food")
send(civ, at4.x, at4.y, at4.z)
rob(civ, food4)
assert(not civ.rob and said(civ, "wait"))
reset(civ, cop)

-- zgłoszenia klienta: tylko gwiazdki, z cooldownem, do maksimum
civ = Mock.join(3, "civ", 0.0)
Mock.fire(3, "cnr:crime:report", "shooting")
Mock.fire(3, "cnr:crime:report", "assault")
Mock.fire(3, "cnr:crime:report", "shooting")
assert(civ.stars == 2 and civ.bounty == 0 and civ.money == 0)
CnR.addStars(civ, 10, true)
assert(civ.stars == 6 and civ.bounty == 6)
CnR.clearStars(civ, false)

-- obrażenia
cop = Mock.join(4, "cop", 0.0)
local other = Mock.join(5, "civ", 0.0)
local function hit(a, b)
  Mock.canceled, Mock.source = false, a
  Mock.builtin("playerDamage", b, 7, 0, false, 0)
  Mock.source = nil
  return Mock.canceled
end
assert(hit(4, 3) and cop.stars == 0, "policjant w niewinnego")
assert(not hit(3, 5) and civ.stars == 1 and civ.bounty == 1)
assert(not hit(3, 5) and civ.stars == 1, "cooldown")
run(11000)
assert(not hit(5, 3) and other.stars == 0, "w poszukiwanego bez gwiazdki")
assert(not hit(4, 3), "policjant w poszukiwanego")
assert(not hit(3, 99) and not hit(99, 3))
other.jailedUntil = Mock.now + 1000
assert(hit(3, 5) and civ.stars == 1, "więzień")
reset(civ, cop, other)

-- areszt
civ, cop, other = Mock.join(6, "civ", 0.0), Mock.join(7, "cop", 0.0), Mock.join(8, "cop", 0.0)
arrest(cop, 99); assert(said(cop, "no_target"))
arrest(cop, 6); assert(said(cop, "police_not_wanted"))
CnR.addStars(civ, 2, true)
civ.loot = 500
cop.onFoot = false
arrest(cop, 6); assert(said(cop, "police_on_foot") and count(7, "cnr:arrest") == 0)
cop.onFoot = true
civ.onFoot, civ.speed = false, 20
arrest(cop, 6); assert(said(cop, "police_too_fast") and count(7, "cnr:arrest") == 0)
civ.speed = 2 -- wolne auto nie chroni
arrest(cop, 6); assert(Mock.last(7, "cnr:arrest")[2] == 3000 and Mock.last(6, "cnr:arrest")[1] == 7)
arrest(other, 6); assert(said(other, "police_busy"))
send(civ, 10, 0, 0)
run(500)
assert(Mock.last(7, "cnr:arrest")[2] == 0 and civ.stars == 2 and cop.money == 0, "ucieczka")
send(civ, 0, 0, 0)
arrest(cop, 6)
CnR.reset(cop)
run(4000)
assert(civ.stars == 2 and not civ.jailedUntil, "reset policjanta")
arrest(cop, 6)
run(3500)
assert(cop.money == 300 and cop.xp == 80)
assert(civ.stars == 0 and civ.bounty == 0 and civ.loot == 0 and civ.money == 0 and civ.jailedUntil)
assert(Mock.last(6, "cnr:jailed")[5] == 30000 and civ.pos.x == Config.jail.x)
send(cop, Config.jail.x, Config.jail.y, Config.jail.z)
arrest(cop, 6); assert(not civ.rob and count(6, "cnr:jailed") == 1)
run(31000)
assert(not civ.jailedUntil and said(civ, "police_free"))

-- ta sama para drugi raz i same zgłoszenia klienta: bez nagrody
CnR.addStars(civ, 2, true)
arrest(cop, 6)
run(3500)
assert(civ.jailedUntil and cop.money == 300, "limit pary")
run(31000)
CnR.addStars(civ, 3, false)
send(other, Config.jail.x, Config.jail.y, Config.jail.z)
arrest(other, 6)
run(3500)
assert(civ.jailedUntil and other.money == 0 and other.xp == 0, "bez bounty")
reset(civ, cop, other)

-- cisza poszukiwanego = wyrzucenie; wyjście czyści znacznik u policji
civ, cop = Mock.join(9, "civ", 0.0), Mock.join(10, "cop", 500.0)
CnR.addStars(civ, 1, false)
civ.silent = true
run(30000)
assert(not Mock.kicked[9] and Mock.last(10, "cnr:wanted")[1] == 9, "ostatnia znana pozycja")
run(33000)
assert(Mock.kicked[9])
Mock.builtin("playerDisconnect", 9, "nick9", 2)
assert(Mock.last(10, "cnr:wanted")[3] == 0)

-- klient: liczba i typy argumentów natyw, komendy, więzienie
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "client/main", "client/police")
local me = Config.places[4] -- food
local shooting, locked = false, nil
Client.natives.GetCharCoordinates = function() return me.x, me.y, me.z end
Client.natives.IsCharShooting = function() return shooting end
Client.natives.SetPlayerControlForNetwork = function(_, on) locked = not on end

local function remote(name, ...)
  for _, sub in ipairs(Mock.subs[name]) do sub.fn(...) end
end
local function command(text) remote("chatCommand", text) end

CnR.spawned, CnR.state.role = true, "civ"
command("/rob")
local _, sent = Client.count(Client.sent, "cnr:rob:start")
assert(sent.args[1] == 4)
shooting = true
Mock.run(2000)
assert(Client.count(Client.sent, "cnr:crime:report") == 1, "raz na cooldown")
assert(Client.count(Client.calls, "Game.DrawCheckpoint") > 0)
remote("cnr:rob", 4, 30000)
Mock.run(1000)
assert(Client.count(Client.calls, "Game.PrintStringWithLiteralStringNow") > 0)

CnR.state.role = "cop"
command("/arrest")
assert(Client.count(Client.sent, "cnr:arrest:start") == 0)
remote("cnr:wanted", 5, "a", 2, math.floor(me.x) + 100, 0, 0) -- liczby z sieci bywają integer
remote("cnr:wanted", 6, "b", 2, math.floor(me.x) + 1, math.floor(me.y), math.floor(me.z))
remote("cnr:alarm", 4, true)
command("/arrest")
local _, arrestSent = Client.count(Client.sent, "cnr:arrest:start")
assert(arrestSent.args[1] == 6, "najbliższy")
remote("cnr:wanted", 6, "b", 0, 0, 0, 0)
remote("cnr:alarm", 4, false)
command("/arrest 5")
_, arrestSent = Client.count(Client.sent, "cnr:arrest:start")
assert(arrestSent.args[1] == 5)

remote("cnr:jailed", -222, 430, 14, 122, 3000)
Mock.run(1000)
assert(locked == true)
Mock.run(3000)
assert(locked == false)
