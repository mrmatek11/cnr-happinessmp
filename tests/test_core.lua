Config = { pos = { maxSpeed = 10, maxAge = 5000, slack = 2, limit = 1000 }, defaultCooldown = 100, pairCooldown = 5000, rewardCooldown = 1000 }
dofile(ROOT .. "/resources/cnr/shared/util.lua")
CnR.t = function(lang, key, ...) return lang .. ":" .. key .. ":" .. table.concat({ ... }, ",") end
CnR.onChat = function() return false end
Mock.load("server/core")

local function wait(ms) Mock.now = Mock.now + (ms or 1000) end

local calls = {}
CnR.on("t:args", { CnR.int(1, 10), CnR.num(0, 5), CnR.str(4), CnR.oneOf({ "a", "b" }) }, { guest = true },
  function(_, ...) calls[#calls + 1] = { ... } end)

-- nieznane źródło i wejście
Mock.fire(1, "t:args", 1, 1, "x", "a")
Mock.fire(1, "cnr:pos", 0, 0, 0, true)
assert(#calls == 0 and CnR.players[1] == nil, "nieznane źródło")
Mock.fire(1, "cnr:join", 123, "pl")
Mock.fire(1, "cnr:join", "rs1")
assert(CnR.players[1] == nil, "złe wejście")
Mock.fire(1, "cnr:join", "rs1", "pl")
local p = CnR.players[1]
assert(p.id == 1 and p.name == "nick1" and p.lang == "pl" and p.rockstarId == "rs1")
assert(p.account == nil and p.role == nil)
wait()
Mock.fire(1, "cnr:join", "rs2", "en")
assert(CnR.players[1] == p and p.rockstarId == "rs1" and p.lang == "pl", "drugie wejście")
Mock.fire(2, "cnr:join", "rs2", 7)
assert(CnR.players[2].lang == "en")

-- typy i liczba argumentów
local nan, inf = 0 / 0, math.huge
local bad = {
  { "3", 1, "x", "a" }, { 3.5, 1, "x", "a" }, { 0, 1, "x", "a" }, { 11, 1, "x", "a" }, { nan, 1, "x", "a" },
  { 3, nan, "x", "a" }, { 3, inf, "x", "a" }, { 3, -inf, "x", "a" }, { 3, "1", "x", "a" },
  { 3, 1, "", "a" }, { 3, 1, "abcde", "a" }, { 3, 1, "a\nb", "a" }, { 3, 1, "a\0", "a" }, { 3, 1, 5, "a" },
  { 3, 1, "x", "c" }, { 3, 1, "x", {} },
  { 3, 1, "x", "a", 1 }, { 3, 1, "x" }, { 3, 1, "x", "a", n = 5 }, {},
}
for i, args in ipairs(bad) do
  wait()
  Mock.fire(1, "t:args", table.unpack(args, 1, args.n or #args))
  assert(#calls == 0, "przyjęto zły zestaw " .. i)
end
assert(CnR.num()(inf) == nil and CnR.num()(-inf) == nil and CnR.num()(nan) == nil and CnR.int()(inf) == nil)
wait()
Mock.fire(1, "t:args", 3.0, 0, "x", "b")
assert(#calls == 1 and math.type(calls[1][1]) == "integer" and calls[1][1] == 3, "3.0 -> 3")

-- cooldown: na gracza i na zdarzenie, złe argumenty też go zużywają
Mock.fire(1, "t:args", 3, 1, "x", "a")
assert(#calls == 1, "cooldown")
Mock.fire(2, "t:args", 3, 1, "x", "a")
assert(#calls == 2, "cooldown innego gracza")
wait(100)
Mock.fire(1, "t:args", "spam")
Mock.fire(1, "t:args", 3, 1, "x", "a")
assert(#calls == 2, "spam zużywa cooldown")
wait(100)
Mock.fire(1, "t:args", 3, 1, "x", "a")
assert(#calls == 3)

-- konto, rola, życie
local hits = 0
CnR.on("t:cop", {}, { role = "cop", alive = true, cooldown = 0 }, function() hits = hits + 1 end)
p.role = "cop"
Mock.fire(1, "t:cop")
assert(hits == 0, "bez konta")
p.account = 5
Mock.fire(1, "t:cop")
assert(hits == 1)
p.role = "civ"
Mock.fire(1, "t:cop")
p.role, p.dead = "cop", true
Mock.fire(1, "t:cop")
assert(hits == 1, "rola i śmierć")
p.dead = false

-- błąd w obsłudze nie zabija subskrypcji
local n = 0
CnR.on("t:err", {}, { cooldown = 0 }, function() n = n + 1; if n == 1 then error("boom") end end)
Mock.fire(1, "t:err")
Mock.fire(1, "t:err")
assert(n == 2)

-- pozycja
local function pos(x, onFoot) Mock.fire(1, "cnr:pos", x, 0, 0, onFoot ~= false) end
wait(); pos(0)
assert(p.pos.x == 0 and p.onFoot == true)
wait(); pos(12, false)
assert(p.pos.x == 12 and p.onFoot == false, "na granicy prędkości")
wait(); pos(500)
assert(p.pos.x == 12, "skok odrzucony")
wait(); pos(nan); wait(); pos(1001)
assert(p.pos.x == 12)
wait(47000); pos(500)
assert(p.pos.x == 500, "po czasie wraca")
CnR.allowTeleport(p, -900, 0, 0)
wait(); pos(500)
assert(p.pos.x == -900, "po teleporcie z serwera stare miejsce jest odrzucane")
wait(); pos(-900)
assert(p.pos.x == -900 and p.pos.at == Mock.now, "teleport z serwera")

-- near
local q = CnR.players[2]
assert(CnR.near(p, { x = -897, y = 4, z = 0 }, 5) and not CnR.near(p, { x = -897, y = 4, z = 0 }, 4.9))
assert(not CnR.near(p, q, 1e9), "brak pozycji")
Mock.fire(2, "cnr:pos", -900, 0, 0, true)
assert(CnR.near(p, q, 1))
wait(5001)
assert(not CnR.near(p, q, 1) and not CnR.near(p, { x = -900, y = 0, z = 0 }, 1), "stara pozycja")

-- wysyłanie
CnR.send(p, "cnr:rob", 3, 10)
assert(Mock.sent[1].id == 1 and Mock.sent[1].name == "cnr:rob" and Mock.sent[1].args[2] == 10)
CnR.say(p, "hi", "x")
assert(Mock.chat[#Mock.chat].id == 1 and Mock.chat[#Mock.chat].text == "pl:hi:x")

-- rozłączenie
local left = {}
CnR.onLeave(function() error("boom") end)
CnR.onLeave(function(pl) left[#left + 1] = pl; assert(CnR.players[pl.id] == pl) end)
Mock.builtin("playerDisconnect", 99, "x", 0)
assert(#left == 0)
Mock.builtin("playerDisconnect", 1, "nick1", 0)
assert(left[1] == p and CnR.players[1] == nil and CnR.players[2] == q)
Mock.fire(1, "t:err")
assert(n == 2, "po wyjściu nieznany")
Mock.fire(1, "cnr:join", "rs1", "pl")
assert(CnR.players[1] and CnR.players[1] ~= p and CnR.players[1].account == nil)

-- cnr:lang: także bez konta, tylko pl i en
p = CnR.players[1]
wait(); Mock.fire(1, "cnr:lang", "en")
assert(p.lang == "en")
wait(); Mock.fire(1, "cnr:lang", "de"); wait(); Mock.fire(1, "cnr:lang", 1)
assert(p.lang == "en")

-- więzienie: opts.alive odmawia do końca kary, reszta działa
local free, any = 0, 0
CnR.on("t:free", {}, { alive = true, cooldown = 0 }, function() free = free + 1 end)
CnR.on("t:any", {}, { cooldown = 0 }, function() any = any + 1 end)
p.account, p.cooldowns.jail = 5, Mock.now + 1000
Mock.fire(1, "t:free"); Mock.fire(1, "t:any")
assert(free == 0 and any == 1, "więzień")
wait(1000)
Mock.fire(1, "t:free")
assert(free == 1, "po karze wolno")

-- prędkość z przyjętych pozycji
wait(); pos(0)
assert(p.speed == 0, "pierwsza pozycja")
wait(); pos(8)
assert(p.speed == 8)
wait(); pos(500)
assert(p.speed == 8, "odrzucony skok nie zmienia prędkości")
wait(2000); pos(8)
assert(p.speed == 0)

-- ready: na gracza i na nazwę, odmowa nie przedłuża
q = CnR.players[2]
assert(CnR.ready(p, "job", 1000) and not CnR.ready(p, "job", 1000))
assert(CnR.ready(p, "car", 1000) and CnR.ready(q, "job", 1000))
wait(999)
assert(not CnR.ready(p, "job", 1000))
wait(1)
assert(CnR.ready(p, "job", 1000))

-- pairReady: na rodzaj i parę kont, nie na numer połączenia
q.account = 6
assert(CnR.pairReady("arrest", p, q) and not CnR.pairReady("arrest", p, q))
assert(CnR.pairReady("revive", p, q), "inny rodzaj")
assert(not CnR.pairReady("arrest", p, { account = 7 }), "ten sam zarabiający za szybko")
wait(1000)
assert(CnR.pairReady("arrest", p, { account = 7 }), "inna para")
assert(not CnR.pairReady("arrest", { id = 9, account = 5, cooldowns = {} }, { id = 10, account = 6 }), "to samo konto po wejściu")
assert(not CnR.pairReady("arrest", { id = 10, account = 6, cooldowns = {} }, { id = 9, account = 5 }), "zamiana ról")
wait(3999)
assert(not CnR.pairReady("arrest", p, q))
wait(1)
assert(CnR.pairReady("arrest", p, q))

-- every: błąd w fn nie kończy pętli
local ticks = 0
Mock.log = nil
CnR.every(100, function() ticks = ticks + 1; error("tick boom") end)
Mock.run(500)
assert(ticks >= 4 and ticks <= 6, "pętla po błędzie: " .. ticks)
assert(Mock.log:find("tick boom", 1, true), "błąd w logu")

-- sendRole i sayAll
p.role, q.role, p.lang, q.lang = "cop", "civ", "en", "pl"
Mock.sent, Mock.chat = {}, {}
CnR.sendRole("cop", "cnr:wanted", 2, "x")
assert(#Mock.sent == 1 and Mock.sent[1].id == 1 and Mock.sent[1].args[2] == "x")
CnR.sayAll("boss", 3)
local heard = {}
for _, m in ipairs(Mock.chat) do heard[m.id] = m.text end
assert(#Mock.chat == 2 and heard[1] == "en:boss:3" and heard[2] == "pl:boss:3")

-- wyjście: najpierw onReset (gracz jeszcze jest), potem onLeave; błąd w jednym nie gubi reszty
local order = {}
CnR.onReset(function() error("boom") end)
CnR.onReset(function(pl) assert(CnR.players[pl.id] == pl); order[#order + 1] = "reset" end)
CnR.onLeave(function() order[#order + 1] = "leave" end)
CnR.reset(p)
assert(#order == 1 and order[1] == "reset" and CnR.players[1] == p, "sam reset")
order = {}
Mock.builtin("playerDisconnect", 1, "nick1", 0)
assert(order[1] == "reset" and order[2] == "leave" and #order == 2)
