-- Gotówka w miejscu śmierci: tylko dla właściciela, raz, do czasu, także po rozłączeniu.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_medic", "server/core", "server/medic")
function CnR.addMoney(p, delta) p.money = p.money + delta return true end
function CnR.sendState() end
function CnR.arrested() return false end
function CnR.killed(p) if p.gunned then p.loot = 0 end end -- zabity za gwiazdki
local function said(key, ...)
  local text = CnR.t(owner_lang, key, ...)
  local n = 0
  for _, line in ipairs(Mock.chat) do if line.id == 1 and line.text == text then n = n + 1 end end
  return n
end

local owner, thief = Mock.join(1, "civ", 0.0), Mock.join(2, "civ", 500.0)
owner_lang = owner.lang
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
assert(said("med_drop_risk", 765) == 1 and said("med_drop", 765, 5) == 1)
assert(drop()[5] == 765 and drop()[6] > 0 and drop()[6] <= Config.medic.dropTime, "kwota i pozostały czas")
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
assert(drop()[5] == 765 and drop()[6] < Config.medic.dropTime - 3000, "licznik nie zaczyna od nowa")

owner.role = "cop"
at[1] = 0.0
run(2000)
assert(owner.loot == 0, "policjant nie nosi łupu")
run(5000)
assert(said("med_drop_role") == 1, "powód raz, bez spamu")
owner.role = "civ"
run(2000)
assert(owner.loot == 765 and not drop()[4])
run(3000)
assert(owner.loot == 765, "raz")

die(100)
at[1] = 300.0 -- druga śmierć gdzie indziej, z dala od pierwszej kupki
die(200)
assert(said("med_drop_replaced", 100) == 1)
run(Config.medic.dropTime - Config.medic.dropWarn)
run(Config.medic.dropWarn)
local warned = 0
for _, line in ipairs(Mock.chat) do
  if line.text:find("odebrać $200", 1, true) or line.text:find("get your $200", 1, true) then warned = warned + 1 end
end
assert(warned == 1, "minuta przed końcem, raz")
assert(not drop()[4] and said("med_drop_gone", 200) == 1)
at[1] = 0.0
run(2000)
assert(owner.loot == 0, "po czasie nie ma czego podnieść")

-- Po upływie czasu serwer nie trzyma sesji nieobecnego właściciela.
do
  die(120)
  run(2000)
  local weak = setmetatable({ owner }, { __mode = "v" })
  Mock.builtin("playerDisconnect", 1)
  owner, at[1] = nil, nil
  Mock.run(Config.medic.dropTime + Config.tick)
  collectgarbage()
  assert(not weak[1], "stara sesja")
  owner, at[1] = Mock.join(1, "civ", 0.0), 0.0
end

-- zabity za gwiazdki: nie ma ani zapowiedzi, ani kupki
owner.gunned, Mock.chat = true, {}
die(300)
assert(said("med_drop_risk", 300) == 0 and said("med_drop", 300, 5) == 0)
