Config = { pos = { maxSpeed = 10, maxAge = 5000, slack = 2, limit = 1000 }, defaultCooldown = 100 }
CnR = { t = function(lang, key, ...) return lang .. ":" .. key .. ":" .. table.concat({ ... }, ",") end }
dofile(ROOT .. "/resources/cnr/server/core.lua")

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
assert(Mock.chat[1].id == 1 and Mock.chat[1].text == "pl:hi:x")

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
