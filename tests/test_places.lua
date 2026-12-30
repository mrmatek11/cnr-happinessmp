-- Tylko nick1 jest administratorem. SQLite w pamięci, bez plików serwera.
local admin = "nick1"
io.open = function(name)
  if name == "cnr-auth.key" then return nil end
  assert(name == "admins.txt")
  return { lines = function() return string.gmatch(admin, "%S+") end, close = function() end }
end

local function start(dev)
  Mock.subs = {}
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_places", "shared/text_admin",
    "server/core", "server/data", "server/role", "server/account", "server/police", "server/robbery", "server/case", "server/director", "server/work", "server/admin")
  Config.dev = dev
  Mock.load("server/places")
  function CnR.bonus() return 1 end
end

start(false) -- komendy działają administratorowi także bez dev
local a, b = Mock.join(1, "civ"), Mock.join(2, "civ")
local p, dest = Config.places[1], Config.places[4]
local original = p.x
local function fire(player, name, ...)
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(player.id, name, ...)
end
local function place(action, id, heading)
  fire(a, "cnr:place", action, id or 0, heading or 0)
end

fire(b, "cnr:place", "go", 1, 0)
fire(b, "cnr:place:ready", 1)
fire(b, "cnr:place", "off", 1, 0)
assert(not b.pos and not b.placeId and not p.disabled)
place("set")
place("go", #Config.places + 1)
place("go", 1.5)
a.dead = true
place("go", 1)
a.dead = false
assert(not a.placeId)
place("prev")
assert(a.placeId == #Config.places)
place("next")
assert(a.placeId == 1 and not a.pos)
fire(a, "cnr:place:ready", 2)
admin = ""
fire(a, "cnr:place:ready", 1)
assert(not a.pos)
admin = "nick1"
Mock.now = Mock.now + Config.placeEdit.loadTime
fire(a, "cnr:place:ready", 1)
assert(not a.pos)
place("go", 1)
fire(a, "cnr:place:ready", 1)
assert(CnR.near(a, p, 0))
place("set", 0, 90)
assert(p.heading == 0)
fire(a, "cnr:pos", p.x, p.y, p.z, false)
local accepted = a.pos
fire(a, "cnr:pos", dest.x, dest.y, dest.z, false)
fire(a, "cnr:place:ready", 1)
assert(a.pos == accepted)
Mock.now = Mock.now + Config.pos.maxAge
place("set", 0, 90)
assert(p.heading == 0)

-- Po wystarczającym czasie dochodzimy do innego miejsca.
Mock.now = Mock.now + Config.minute
fire(a, "cnr:pos", dest.x, dest.y, dest.z, true)
place("set", 0, 0/0)
place("set", 0, 361)
fire(a, "cnr:place", "set", 0, 90, original)
assert(p.x == original)
fire(b, "cnr:pos", p.x, p.y, p.z, true)
assert(CnR.atPlace(b, "clothes"))
place("set", 0, 90)
assert(p.x == dest.x and p.heading == 90 and CnR.atPlace(a, "clothes"))
assert(not CnR.atPlace(b, "clothes") and Mock.last(2, "cnr:place:update")[2] == dest.x)
fire(b, "cnr:rob:start", 1)
assert(not b.rob)
fire(a, "cnr:rob:start", 1)
assert(a.rob)
place("off")
assert(not a.rob and p.disabled and not CnR.atPlace(a, "clothes"))
local c = Mock.join(3, "civ")
assert(Mock.last(3, "cnr:place:update")[6])
fire(c, "cnr:pos", dest.x, dest.y, dest.z, true)
fire(c, "cnr:rob:start", 1)
assert(not c.rob)
place("list")
local line = Mock.last(1, "cnr:place:line")[1]
assert(line:find("Config.places[1]", 1, true) and line:find("disabled = true") and load(line))
fire(a, "cnr:pos", dest.x, dest.y, dest.z, true)
place("set", 0, 45)
assert(not p.disabled and p.heading == 45)

c.role = "cop"
fire(c, "cnr:job:start", "patrol")
assert(not c.job and a.stars > 0, "najpierw prawdziwy napad")
CnR.clearStars(a, true)
fire(c, "cnr:job:start", "patrol")
c.role = "civ"
local target = assert(c.job).target
for id, spot in ipairs(Config.places) do
  if spot == target then place("go", id) end
end
place("off")
assert(target.disabled and not c.job and Mock.last(3, "cnr:job")[1] == "")
for id, spot in ipairs(Config.places) do
  if spot.kind == "docks" then place("go", id) end
end
place("off")
fire(c, "cnr:export:start")
assert(Config.export.docks.disabled and not c.job)

-- Restart z tą samą bazą.
start(false)
assert(Config.places[1].heading == 45 and Config.places[1].x == dest.x)
assert(Config.export.docks.disabled )
Mock.join(4, "civ")
assert(Mock.last(4, "cnr:place:update"))

-- Komisariaty są w całym mieście, każdy z postacią na dworze, i żaden nie zmienia tras wyścigów.
local stations = {}
for _, spot in ipairs(Config.places) do
  if spot.kind == "police" then
    assert(not spot.inside and not spot.atBase)
    for _, other in ipairs(stations) do assert(CnR.distance(spot, other) > 200) end
    stations[#stations + 1] = spot
  end
end
assert(#stations == 15)
