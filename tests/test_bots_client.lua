if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "client/main", "client/bots")
local cfg, n = Config.bots, Client.natives
cfg.native = false -- najpierw nasze boty, na końcu policja z gry
local peds, cars, inside = {}, {}, {}
local handle, loaded, far, dead = 100, true, false, false
local speed, targetX = nil, 100.0
local function count(name) return Client.count(Client.calls, "Game." .. name) end
local function ped(car)
  handle = handle + 1
  peds[handle], inside[handle] = true, car
  return handle
end
n.CreateChar = function(_, _, _, _, _, network) assert(not network); return ped() end
n.CreateCar = function(_, x, y, z, network)
  assert(not network)
  handle = handle + 1
  cars[handle] = { x, y, z }
  return handle
end
n.CreateCharInsideCar, n.CreateCharAsPassenger = ped, ped
n.DeleteChar = function(id) assert(peds[id]); peds[id] = nil end
n.DeleteCar = function(id) assert(cars[id]); cars[id] = nil end
n.IsCharInCar = function(id, car) return inside[id] == car end
n.IsCarPassengerSeatFree = function() return true end
n.GetDriverOfCar = function() return 101 end
n.GetCarCoordinates = function(id) return table.unpack(cars[id]) end
n.GetCharCoordinates = function(id)
  if id == 1 then return 0.0, 0.0, 0.0 end
  return far and 301.0 or targetX, 0.0, 0.0
end
n.GetClosestCarNodeWithHeading = function(x, y, z) return true, x, y, z, 0.0 end
n.HasModelLoaded = function() return loaded end
n.IsPlayerDead = function() return dead end
-- cel w aucie: jedzie na wschód albo stoi
n.IsCharInAnyCar = function() return speed ~= nil end
n.GetCarCharIsUsing = function() return 1 end
n.GetCarSpeedVector = function() return speed, 0.0, 0.0 end
Mock.builtin("scriptInit")
Mock.builtin("chatCommand", "/testbots 3")
assert(Client.sent[#Client.sent].name == "cnr:dev:bots")
local function send(level, refill)
  Mock.fire(0, "cnr:bots", level, refill)
  Mock.run(Config.tick * 2)
end
Mock.fire(0, "cnr:state", "civ", 0, 0, 1, 1, 0, 0, 0)
send(1, true)
assert(count("CreateChar") == 1 and count("CreateCar") == 0 and count("TaskGoToChar") > 0)
send(2, false)
assert(count("CreateCar") == 1 and count("TaskCarMissionPedTarget") == 1)
assert(count("GiveWeaponToChar") == 0 and count("TaskCombat") == 0)
send(3, false)
assert(count("GiveWeaponToChar") == 2 and count("TaskCombat") > 0)
Mock.fire(0, "cnr:state", "civ", 0, 0, 1, 0, 0, 0, 0)
assert(not next(peds) and not next(cars))
send(6, true)
assert(count("CreateCharAsPassenger") == 3 and count("CreateCar") == 4)
far = true
Mock.run(Config.tick)
assert(not next(peds))
far = false
send(6, false)
assert(not next(peds))
send(6, true)
assert(next(peds))
dead = true
Mock.run(Config.tick)
assert(not next(peds) and not next(cars))
dead, loaded = false, false
send(3, true)
Mock.run(cfg.loadTimeout)
assert(#Client.log > 0 and not next(peds) and not next(cars))
send(3, true)
send(0, false)
loaded = true
Mock.run(Config.tick)
assert(not next(peds) and not next(cars))
send(2, true)
Mock.run(cfg.expiry)
assert(not next(peds) and not next(cars))
-- cel jedzie: radiowozy stają tylko przed nim i nie wysiadają obok; wysiadają, gdy się zatrzyma
speed = 30.0
send(6, true)
assert(next(cars))
for _, car in pairs(cars) do assert(car[1] > 0, "radiowóz z tyłu") end
local left = count("TaskLeaveCar")
targetX = 10.0
Mock.run(Config.tick * 2)
assert(count("TaskLeaveCar") == left, "wysiada przy jadącym")
speed = 1.0
Mock.run(Config.tick * 2)
assert(count("TaskLeaveCar") > left, "zatrzymanego gonią pieszo")
-- odwołani na oczach gracza zostają w świecie i odjeżdżają, poza kadrem znikają
n.IsCharOnScreen = function() return true end
n.IsCarOnScreen = function() return true end
local deleted = count("DeleteChar") + count("DeleteCar")
send(0, false)
assert(count("DeleteChar") + count("DeleteCar") == deleted and next(peds) and next(cars))
assert(count("TaskCarDriveWander") > 0 and count("MarkCharAsNoLongerNeeded") > 0 and count("MarkCarAsNoLongerNeeded") > 0)
peds, cars, speed, targetX = {}, {}, nil, 100.0

-- koniec zasobu sprząta wszystko, także to, co widać
send(2, true)
Mock.builtin("resourceStop", "cnr")
assert(not next(peds) and not next(cars))

-- policja z gry: gwiazdki gry równe naszym, poprawka po zmianie w grze, a po odwołaniu cisza
Client.reset()
n = Client.natives
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "client/main", "client/bots")
cfg = Config.bots
assert(cfg.native)
local wanted = 0
n.IsWantedLevelGreater = function(_, l) return wanted > l end
n.AlterWantedLevel = function(_, l) wanted = l end
n.ClearWantedLevel = function() wanted = 0 end
Mock.builtin("scriptInit")
Mock.fire(0, "cnr:state", "civ", 0, 0, 1, 4, 0, 0, 0)
send(4, true)
assert(wanted == 4 and CnR.nativeCops and count("CreateChar") == 0 and count("CreateCar") == 0)
send(4, false)
assert(count("AlterWantedLevel") == 1, "bez zmiany nie rusza")
wanted = 1
send(4, false)
assert(wanted == 4)
wanted = 6
send(2, false)
assert(wanted == 2)
Mock.run(cfg.expiry)
assert(wanted == 0 and not CnR.nativeCops, "cisza z serwera odwołuje")
send(3, true)
Mock.fire(0, "cnr:state", "civ", 0, 0, 1, 0, 0, 0, 0)
assert(wanted == 0 and not CnR.nativeCops)
