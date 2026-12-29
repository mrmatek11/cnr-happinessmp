-- Gotówka w miejscu śmierci: tylko dla właściciela, raz, do czasu, także po rozłączeniu.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_medic", "server/core", "server/medic")
function CnR.addMoney(p, delta) p.money = p.money + delta return true end
function CnR.sendState() end
function CnR.arrested() return false end
function CnR.killed() end

local owner, thief = Mock.join(1, "civ", 0.0), Mock.join(2, "civ", 500.0)
local at = { 0.0, 500.0 }
local function run(ms)
  for _ = 1, math.ceil(ms / 1000) do
    for id, x in pairs(at) do CnR.allowTeleport(CnR.players[id], x, 0.0, 0.0) end
    Mock.run(1000)
  end
end
local function die(loot)
  owner.money, owner.loot = 500, loot
  run(1000)
  CnR.setDead(owner, true)
  run(Config.medic.respawnDelay + 1000)
  at[1] = 1000.0
  CnR.setDead(owner, false)
end
local function drop() return Mock.last(1, "cnr:drop") end

die(0)
run(2000)
assert(not drop(), "bez gotówki nie ma po co wracać")

at[1] = 0.0
die(765)
run(2000)
assert(owner.loot == 0 and owner.money == 500 - Config.medic.hospitalFee and drop()[1] == 0.0 and drop()[4])
at[2] = 0.0
run(2000)
assert(thief.loot == 0 and not Mock.last(2, "cnr:drop"), "cudzej nie widać i nie da się podnieść")

-- rozłączony widzi znacznik od nowa
local old = owner
Mock.builtin("playerDisconnect", 1)
Mock.sent, at[1] = {}, nil
owner = Mock.join(1, "civ", 1000.0) -- konto w atrapie = ID
assert(owner ~= old)
run(2000)
assert(drop() and drop()[4], "znacznik po powrocie")

owner.role = "cop"
at[1] = 0.0
run(2000)
assert(owner.loot == 0, "policjant nie nosi łupu")
owner.role = "civ"
run(2000)
assert(owner.loot == 765 and not drop()[4])
run(3000)
assert(owner.loot == 765, "raz")

die(100)
run(Config.medic.dropTime)
assert(not drop()[4])
at[1] = 0.0
run(2000)
assert(owner.loot == 0, "po czasie nie ma czego podnieść")
