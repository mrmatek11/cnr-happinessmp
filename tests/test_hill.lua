-- Król wzgórza: punkty tylko samemu lub z ekipą, nagroda tylko przy obcym w grze.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_director", "server/core")
local cfg = Config.hill
Config.director.pause = cfg.duration + 100000 -- następne wzgórze nie zdąży przed sprawdzeniem
Config.battle.civs = 99 -- reżyser losuje; bitwa o sklep ma osobny test (test_battle.lua)
function CnR.sameParty(a, b) return a ~= b and a.party ~= nil and a.party == b.party end
function CnR.bonus() return 1 end
function CnR.sendState() end
function CnR.addXp(p, xp) p.xp = p.xp + xp end
Mock.load("server/director", "server/hill")

local a, b, c = Mock.join(1, "civ"), Mock.join(2, "civ"), Mock.join(3, "civ")
local centre
local function put(p, inside)
  local x = inside and centre.x or 9000.0
  CnR.allowTeleport(p, x, centre.y, centre.z)
end
-- kto wymieniony, stoi w kole; reszta daleko
local function play(seconds, ...)
  for _ = 1, seconds do
    local here = {}
    for _, p in ipairs({ ... }) do here[p] = true end
    for _, p in pairs(CnR.players) do
      p.movedAt = Mock.now
      put(p, here[p])
    end
    Mock.run(1000)
  end
end
local function start()
  Mock.sent = {}
  repeat
    for _, p in pairs(CnR.players) do p.movedAt = Mock.now end
    Mock.run(1000)
  until Mock.last(1, "cnr:event")
  local e = Mock.last(1, "cnr:event")
  assert(e[1] == "hill" and e[5] > 0 and e[6] == cfg.radius)
  centre = { x = e[2], y = e[3], z = e[4] }
  local real
  for _, place in ipairs(Config.places) do
    if place.x == e[2] and place.y == e[3] then real = place end
  end
  assert(real and not real.disabled and real.kind ~= "base", "istniejące miejsce")
end
local function finish()
  Mock.run(cfg.duration)
  assert(Mock.last(1, "cnr:event")[5] == 0)
end
local function reset() a.loot, b.loot, c.loot, a.xp, b.xp, c.xp = 0, 0, 0, 0, 0, 0 end
for _, p in ipairs({ a, b, c }) do p.loot = 0 end

-- z policjantem na służbie nie rusza
local cop = Mock.join(9, "cop")
Mock.sent = {}
for _ = 1, Config.director.pause // 1000 + 2 do cop.movedAt, a.movedAt, b.movedAt = Mock.now, Mock.now, Mock.now Mock.run(1000) end
assert(not Mock.last(1, "cnr:event"))
CnR.players[9] = nil

-- samotny gracz z bezczynnym kolegą daleko: brak nagrody
start(); reset()
play(cfg.minScore + 10, a)
finish()
assert(a.loot == 0 and a.xp == 0, "nikt inny nie wszedł do koła")

-- we dwóch w kole bez ekipy: nikt nie zbiera; potem każdy sam
start(); reset()
play(cfg.minScore + 10, a, b)
play(cfg.minScore + 20, a)
play(cfg.minScore + 5, b)
play(cfg.minScore - 10, c)
finish()
assert(a.loot == cfg.cash[1] and b.loot == cfg.cash[2] and a.xp == cfg.xp[1], "sporne sekundy się nie liczą")
assert(c.loot == 0, "poniżej progu")

-- sama ekipa nie jest przeciwnikiem
local party = {}
a.party, b.party = party, party
start(); reset()
play(cfg.minScore + 10, a, b)
finish()
assert(a.loot == 0 and b.loot == 0, "farma w ekipie")

-- ekipa punktuje razem, gdy obcy choć raz wszedł
start(); reset()
play(cfg.minScore + 10, a, b)
play(2, a, b, c)
finish()
assert(a.loot == cfg.cash[1] and b.loot == cfg.cash[2] and c.loot == 0)
a.party, b.party = nil, nil

-- wyjście z ekipy przed końcem nie robi z kolegi przeciwnika
a.party, b.party = party, party
start(); reset()
play(cfg.minScore + 10, a, b)
a.party, b.party = nil, nil
finish()
assert(a.loot == 0 and b.loot == 0, "farma i wyjście z ekipy")

-- A w ekipie z B i w gangu z C, a B i C obcy: sekundy są sporne
a.party, b.party = party, party
function CnR.sameGang(x, y) return x == a and y == c or x == c and y == a end
start(); reset()
play(cfg.minScore + 10, a, b, c)
finish()
assert(a.loot == 0 and b.loot == 0 and c.loot == 0, "wspólny kolega nie łączy obcych")
a.party, b.party, CnR.sameGang = nil, nil, nil

-- ranny, więzień i policjant nie zbierają ani nie blokują; /hill
start(); reset()
b.dead = true
c.cooldowns.jail = Mock.now + cfg.duration * 2
play(cfg.minScore, a, b, c)
b.dead, c.cooldowns.jail = false, 0
Mock.fire(1, "cnr:hill")
assert(Mock.chat[#Mock.chat].text:find(tostring(cfg.minScore)), Mock.chat[#Mock.chat].text)
play(3, a, b)
finish()
assert(a.loot == cfg.cash[1] and b.loot == 0 and c.loot == 0)
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:hill")
assert(Mock.chat[#Mock.chat].text == CnR.t("pl", "hill_none"))

-- klient: wzgórze i obława to znacznik z odliczaniem, nie koło dzielnicy
if DEFS then
  dofile(ROOT .. "/tests/mock_client.lua")
  Client.reset()
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_director",
    "client/main", "client/ui", "client/work")
  function CnR.npcAt() end
  local function hear(name, ...) for _, sub in ipairs(Mock.subs[name]) do sub.fn(...) end end
  local function calls(name) return (Client.count(Client.calls, "Game." .. name)) end
  Mock.builtin("scriptInit")
  CnR.spawned = true
  for _, command in ipairs({ "/events", "/hill", "/manhunt" }) do hear("chatCommand", command) end
  assert(Client.count(Client.sent, "cnr:events") == 1 and Client.count(Client.sent, "cnr:hill") == 1
    and Client.count(Client.sent, "cnr:manhunt") == 1)
  hear("cnr:event", "hill", 50, 0, 0, 300000, 25)
  Mock.run(1000)
  assert(calls("AddBlipForCoord") == 1 and calls("AddBlipForRadius") == 0 and calls("DrawCheckpoint") > 0)
  hear("cnr:event", "hill", 50, 0, 0, 0, 25)
  local drawn = calls("DrawCheckpoint")
  hear("cnr:event", "manhunt", 0, 0, 0, 240000, 0)
  Mock.run(1000)
  assert(calls("AddBlipForCoord") == 2 and calls("DrawCheckpoint") == drawn, "uciekający bez koła")
  hear("cnr:event", "manhunt", 0, 0, 0, 0, 0)
  assert(calls("RemoveBlip") == 2)
end
