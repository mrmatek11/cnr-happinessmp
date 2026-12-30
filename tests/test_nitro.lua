-- Nitro: kupno w warsztacie, strzały na serwerze dla auta, użycie klawiszem i płomień u klienta.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_workshop", "shared/text_nitro",
  "server/core")
Mock.load("server/data", "server/nitro")
local cfg = Config.nitro
local shop
for _, place in ipairs(Config.places) do
  if place.kind == "garage" and not place.atBase then shop = place end
end
assert(shop)

local p = Mock.join(1, "civ", 0.0)
p.account = Database.Insert([[INSERT INTO accounts (name, rockstar_id, salt, hash, money, created_at, seen_at)
  VALUES ('Test', '1', '', '', 10000, 0, 0)]], {})
assert(p.account == 1)
p.money, p.onFoot = 10000, false
Mock.join(2, "civ", 0.0)
local function atShop()
  CnR.allowTeleport(p, shop.x, shop.y, shop.z)
  p.onFoot = false
end
local function said(key, ...)
  local want = CnR.t("pl", key, ...)
  assert(Mock.chat[#Mock.chat] and Mock.chat[#Mock.chat].text == want, key .. ": " .. tostring(Mock.chat[#Mock.chat] and Mock.chat[#Mock.chat].text))
end
local function fire(name, ...)
  Mock.sent = {}
  Mock.fire(p.id, name, ...)
end
local function before()
  Mock.now = Mock.now + cfg.cooldown + 1000
  atShop()
end

atShop()
p.onFoot = true
fire("cnr:nitro:buy", 11)
said("nitro_in_car")
p.onFoot = false

fire("cnr:nitro:buy", 11)
local money = p.money
assert(money == 10000 - cfg.price and Database.Select("SELECT money FROM accounts WHERE id = 1", {})[1].money == money)
local state = Mock.last(1, "cnr:nitro:state")
assert(state[1] == 11 and state[2] == cfg.shots)
said("nitro_bought", cfg.price, cfg.shots)

fire("cnr:nitro:buy", 11)
assert(p.money == money)
said("nitro_full")

CnR.allowTeleport(p, Config.spawn.x, Config.spawn.y, Config.spawn.z)
fire("cnr:nitro:buy", 22)
said("workshop_where")
atShop()
p.money = cfg.price - 1
fire("cnr:nitro:buy", 22)
said("no_money")
p.money = 10000
fire("cnr:nitro:buy", 22)
assert(p.money == 10000 - cfg.price and Mock.last(1, "cnr:nitro:state")[1] == 22, "strzały osobno dla auta")

-- cudze auto: samo zgłoszenie numeru nie wystarcza, a gdy kierowca siedzi w środku, zgłasza go dwóch
local thief = CnR.players[2]
thief.onFoot = false
Mock.fire(1, "cnr:nitro:query", 11)
for _ = 1, 2 do
  Mock.now, Mock.sent = Mock.now + cfg.cooldown + 1, {}
  Mock.fire(2, "cnr:nitro:use", 11)
  assert(Mock.last(1, "cnr:nitro:start") == nil, "obcy nie odpala nitra w cudzym aucie")
  Mock.fire(2, "cnr:nitro:query", 11)
end
thief.onFoot = true

-- użycie: strzał zabiera serwer, start idzie do wszystkich, przerwa pilnowana
fire("cnr:nitro:use", 11)
assert(Mock.last(1, "cnr:nitro:start")[1] == 11 and Mock.last(1, "cnr:nitro:start")[2] == cfg.shots - 1)
assert(Mock.last(2, "cnr:nitro:start")[1] == 11 and Mock.last(2, "cnr:nitro:start")[2] == cfg.shots - 1)
fire("cnr:nitro:use", 11)
assert(Mock.last(1, "cnr:nitro:start") == nil, "przerwa")
Mock.now = Mock.now + cfg.cooldown + 1
fire("cnr:nitro:use", 11)
assert(Mock.last(1, "cnr:nitro:start")[2] == cfg.shots - 2)

for _, field in ipairs({ "race", "drift", "jump" }) do
  p[field] = {}
  Mock.now = Mock.now + cfg.cooldown + 1
  fire("cnr:nitro:use", 11)
  assert(Mock.last(1, "cnr:nitro:start") == nil, field)
  said("nitro_blocked")
  p[field] = nil
end
p.onFoot = true
fire("cnr:nitro:use", 11)
assert(Mock.last(1, "cnr:nitro:start") == nil)
p.onFoot = false

fire("cnr:nitro:query", 99)
fire("cnr:nitro:use", 99)
said("nitro_empty")
fire("cnr:nitro:query", 11)
for i = 1, cfg.shots - 2 do
  Mock.now = Mock.now + cfg.cooldown + 1
  fire("cnr:nitro:use", 11)
  assert(Mock.last(1, "cnr:nitro:start")[2] == cfg.shots - 2 - i)
end
fire("cnr:nitro:query", 11)
state = Mock.last(1, "cnr:nitro:state")
assert(state[1] == 11 and state[2] == 0)
Mock.now = Mock.now + cfg.cooldown + 1
fire("cnr:nitro:use", 11)
said("nitro_empty")

-- zapytanie o nieznane auto daje 0
fire("cnr:nitro:query", 22)
assert(Mock.last(1, "cnr:nitro:state")[2] == cfg.shots)
fire("cnr:nitro:query", 33)
assert(Mock.last(1, "cnr:nitro:state")[2] == 0)

-- ponowne kupno po zużyciu dopełnia do pełna i płaci
before()
p.money = 10000
fire("cnr:nitro:buy", 11)
assert(p.money == 10000 - cfg.price and Mock.last(1, "cnr:nitro:state")[2] == cfg.shots)
fire("cnr:nitro:buy", 11)
said("nitro_full")

---------------------------------------------------------------- klient
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_nitro", "shared/text_workshop", "shared/text_ui",
  "client/main", "client/ui", "client/nitro")
local n, car, net = Client.natives, 50, 900
cfg = Config.nitro
local inCar, alive, wheels, upside, chatOpen, speed, me = true, true, true, false, false, 0.0, { x = -275.5, y = -602.7, z = 5.2 }
n.GetPlayerId = function() return 1 end
n.GetPlayerChar = function() return 7 end
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.IsPlayerDead = function() return false end
n.IsCharInAnyCar = function() return inCar end
n.GetCarCharIsUsing = function() return car end
n.GetDriverOfCar = function(handle) return inCar and handle == car and 7 or 0 end
n.DoesVehicleExist = function(handle) return alive and handle == car end
n.GetNetworkIdFromVehicle = function(handle) return handle == car and net or 0 end
n.GetVehicleFromNetworkId = function(id) if alive and id == net then return car end return 0 end
n.IsVehicleOnAllWheels = function() return wheels end
n.IsCarInAirProper = function() return false end
n.IsCarUpsidedown = function() return upside end
n.GetCarSpeed = function() return speed end
n.GetVehicleComponentInfo = function() return true, 1.0, 2.0, 3.0, 0.0, 0.0, 0.0, 0 end
Chat.IsInputActive = function() return chatOpen end

Mock.builtin("scriptInit")
CnR.spawned, CnR.logged = true, true
Client.ready()
Mock.run(100)
local query = select(2, Client.count(Client.sent, "cnr:nitro:query"))
assert(Client.count(Client.sent, "cnr:nitro:query") == 1 and query.args[1] == net)

Mock.fire(0, "cnr:nitro:state", net, 3)
Mock.run(100)
local hud = Client.shown("nitro")
assert(hud.shots == 3 and hud.max == cfg.shots and hud.key == "X")

local function press(key)
  Client.key = key
  Mock.run(100)
  Client.key = nil
end
press(cfg.key.id)
assert(Client.count(Client.sent, "cnr:nitro:use") == 1 and select(2, Client.count(Client.sent, "cnr:nitro:use")).args[1] == net)
CnR.menu = "main"
press(cfg.key.id)
assert(Client.count(Client.sent, "cnr:nitro:use") == 1, "menu blokuje X")
CnR.menu = nil
chatOpen = true
press(cfg.key.id)
assert(Client.count(Client.sent, "cnr:nitro:use") == 1, "czat blokuje X")
chatOpen = false

Mock.builtin("chatCommand", "/nitro")
assert(Client.count(Client.sent, "cnr:nitro:buy") == 1 and select(2, Client.count(Client.sent, "cnr:nitro:buy")).args[1] == net)
Client.fromPage("nitro")
assert(Client.count(Client.sent, "cnr:nitro:buy") == 2)

Mock.fire(0, "cnr:nitro:start", net, 2)
Mock.run(100)
assert(Client.shown("nitro").shots == 2)
local fx = select(2, Client.count(Client.calls, "Game.StartPtfxOnVeh"))
assert(Client.count(Client.calls, "Game.StartPtfxOnVeh") == 4 and fx.args[1] == "nitro_burst" and fx.args[2] == car)
local push = select(2, Client.count(Client.calls, "Game.ApplyForceToCar"))
assert(push and push.args[1] == car and push.args[2] == 0 and push.args[4] == cfg.force and push.args[10] == true)

local pushes = Client.count(Client.calls, "Game.ApplyForceToCar")
wheels = false
Mock.run(100)
assert(Client.count(Client.calls, "Game.ApplyForceToCar") == pushes, "w powietrzu bez siły")
wheels = true
upside = true
Mock.run(100)
assert(Client.count(Client.calls, "Game.ApplyForceToCar") == pushes, "na dachu bez siły")
upside = false
speed = cfg.maxSpeed
Mock.run(100)
assert(Client.count(Client.calls, "Game.ApplyForceToCar") == pushes, "do maxSpeed")
speed = 0.0
Mock.run(100)
assert(Client.count(Client.calls, "Game.ApplyForceToCar") > pushes)
Mock.run(cfg.burst + 200)
assert(Client.count(Client.calls, "Game.StopPtfx") == 4, "płomień sprzątnięty po sekundzie")
stops = Client.count(Client.calls, "Game.ApplyForceToCar")
Mock.run(200)
assert(Client.count(Client.calls, "Game.ApplyForceToCar") == stops, "po sekundzie bez siły")

alive = false
Mock.run(600)
assert(not Client.shown("nitro").shots, "auto zniknęło")
