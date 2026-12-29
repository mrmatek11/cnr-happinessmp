-- Kierowca na ucieczkę: kto, za co i ile razy dostaje premię.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_party", "server/core")
function CnR.sendState() end
function CnR.addMoney(p, delta) p.money = p.money + delta; return true end
function CnR.addXp(p, amount) p.xp = p.xp + amount end
Mock.load("server/party", "server/getaway")
local cfg = Config.getaway

local a, b = Mock.join(1, "civ"), Mock.join(2, "civ")
a.party = { leader = a, members = { a, b } }; b.party = a.party

local x = 0
-- a jedzie z b tyle sekund, 25 m/s; pasażer wysyła pozycję pół sekundy później
local function ride(seconds, gap)
  for _ = 1, seconds do
    x = x + 25
    Mock.fire(b.id, "cnr:pos", x, 0.0, 0.0, false)
    Mock.fire(a.id, "cnr:pos", x - 12.0 - (gap or 0), 0.0, 0.0, false)
    Mock.run(1000)
  end
end
local function fresh()
  Mock.run(Config.pairCooldown + 1000)
  x, a.pos, b.pos, b.money, b.xp = 0, nil, nil, 0, 0 -- mapa kończy się na pos.limit
  a.loot, a.stars, a.ride = cfg.minLoot, 0, nil
end
local long = cfg.minDistance // 25 + 5
local function paid(cash) CnR.payDriver(a, cash or cfg.minLoot); return b.money == cfg.money and b.xp == cfg.xp end

fresh()
ride(long)
assert(not paid(), "nikt nie zgłosił, że prowadzi")
Mock.fire(b.id, "cnr:driving", true)

fresh(); ride(long)
assert(paid() and a.loot == cfg.minLoot, "premia nie z łupu")
b.money, b.xp = 0, 0
ride(long); assert(not paid(), "limit pary")

fresh(); a.loot, a.stars = 0, 2; ride(long); assert(paid(), "z samymi gwiazdkami")
fresh(); ride(cfg.minDistance // 25 - 5); assert(not paid(), "za krótko")
fresh(); ride(long); assert(not paid(cfg.minLoot - 1), "za mały łup")
fresh(); a.loot = 0; ride(long); assert(not paid(), "bez łupu w drodze")
fresh(); ride(long, cfg.distance + 50); assert(not paid(), "osobne auta")
fresh(); ride(long); Mock.run(cfg.window + Config.pos.maxAge + 1000); assert(not paid(), "za późno")
fresh(); ride(long); CnR.reset(a); assert(not paid(), "areszt albo śmierć")
fresh(); ride(long); b.dead = true; assert(not paid()); b.dead = false
fresh(); a.driving = true; ride(long); assert(not paid(), "łup wiezie sam kierowca"); a.driving = false
local ip = Player.GetIP
Player.GetIP = function() return "10.0.0.1" end
fresh(); ride(long); assert(not paid(), "to samo IP")
Player.GetIP = ip
fresh(); ride(long); local party = b.party; b.party = nil; assert(not paid(), "nie ta ekipa"); b.party = party
fresh(); ride(long); assert(paid())

-- klient zgłasza tylko zmianę
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_party", "client/main", "client/party")
local wheel, inCar = 1, false
Client.natives.IsCharInAnyCar = function() return inCar end
Client.natives.GetDriverOfCar = function() return wheel end
Mock.builtin("scriptInit")
CnR.spawned = true
local function sent() return Client.count(Client.sent, "cnr:driving") end
Mock.run(3000); assert(sent() == 0, "pieszo")
inCar = true; Mock.run(3000)
local n, event = sent()
assert(n == 1 and event.args[1] == true)
wheel = 50; Mock.run(3000)
n, event = sent()
assert(n == 2 and event.args[1] == false, "pasażer")
