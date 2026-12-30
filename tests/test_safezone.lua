Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "server/core")

function CnR.sendState() end
function CnR.addMoney(p, delta) p.money = p.money + delta; return true end
function CnR.addXp(p, amount) p.xp = p.xp + amount end
function CnR.setDead(p, dead) p.dead = dead end
function CnR.bonus() return 1 end
function CnR.hotBonus() return 0 end
function CnR.did(p, kind) end
function CnR.sameParty(a, b) return false end

Mock.load("server/police", "server/safezone")

local cfg = Config.safezone
local function put(p, dx)
  CnR.allowTeleport(p, cfg.x + (dx or 0), cfg.y, cfg.z)
end
local function hit(a, b)
  Mock.canceled, Mock.source = false, a.id
  Mock.builtin("playerDamage", b.id)
  Mock.source = nil
  return not Mock.canceled
end

local a = Mock.join(1, "civ")
local b = Mock.join(2, "civ")

put(a, 0) put(b, 0)
assert(not hit(a, b), "ofiara w strefie")

put(a, 0) put(b, 200)
assert(not hit(a, b), "napastnik w strefie")

put(a, 200) put(b, 210)
assert(hit(a, b), "obaj poza")

put(a, 200) put(b, 0)
b.stars = 2
assert(hit(a, b), "poszukiwany w strefie nadal trafialny")

put(a, 200) put(b, 0)
b.stars = 0
b.lastShotAt = Mock.now
assert(hit(a, b), "ofiara po własnym strzale nadal trafialna")

-- strzał ze strefy przepada, ale strzelec przestaje być nietykalny
Mock.now = Mock.now + cfg.armed + 1
a.stars, b.stars = 0, 0 -- zostaje sam strzał
put(a, 0) put(b, 200)
assert(not hit(b, a), "nietykalny")
Mock.now = Mock.now + cfg.armed + 1
put(a, 0) put(b, 200)
assert(not hit(a, b) and hit(b, a), "kto strzela ze strefy, sam jest trafialny")
Mock.now = Mock.now + cfg.armed + 1
a.stars = 0
put(a, 0) put(b, 200)
assert(not hit(b, a), "ochrona wraca")
