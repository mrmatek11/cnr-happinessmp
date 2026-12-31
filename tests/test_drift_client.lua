-- Drift u klienta: kąt, combo, zderzenie i przyczepność driftowozów.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_dev", "shared/text_drift",
  "client/main", "client/ui", "client/work", "client/drift", "client/dev")
local cfg, n = Config.drift, Client.natives
local car = { id = 50, health = 1000, angle = 0, speed = 20.0, wheels = true, driver = 1 }
local inside, bike, spawned = true, false, nil
n.IsCharInAnyCar = function() return inside end
n.IsCharOnAnyBike = function() return bike end
n.GetCarCharIsUsing = function() return car.id end
n.GetDriverOfCar = function() return car.driver end
n.IsThisModelACar = function() return true end
n.GetCarHealth = function() return car.health end
n.IsVehicleOnAllWheels = function() return car.wheels end
n.GetCarForwardX = function() return 0.0 end
n.GetCarForwardY = function() return 1.0 end
n.GetCarSpeedVector = function()
  return math.sin(math.rad(car.angle)) * car.speed, math.cos(math.rad(car.angle)) * car.speed, 0.0
end
n.IsCarModel = function(_, hash) return hash == Game.GetHashKey("FUTO") end
n.CreateCar = function() spawned = (spawned or 48) + 1 return spawned end

Mock.builtin("scriptInit")
Client.ready()
CnR.spawned = true
Mock.run(1000)
local function stops() return Client.count(Client.sent, "cnr:drift:stop") end
local function starts() return Client.count(Client.sent, "cnr:drift:start") end
local function traction() return Client.count(Client.calls, "Game.SetCarTraction") end

-- na wprost, tyłem, w miejscu, w powietrzu, na motorze i jako pasażer: nic
local function nothing(label, change, back)
  car.angle = 40
  change()
  Mock.run(3000)
  back()
  car.angle = 0
  Mock.run(500)
  assert(starts() == 0, label)
end
nothing("na wprost", function() car.angle = 5 end, function() end)
nothing("tyłem", function() car.angle = 170 end, function() end)
nothing("w miejscu", function() car.speed = 3.0 end, function() car.speed = 20.0 end)
nothing("w powietrzu", function() car.wheels = false end, function() car.wheels = true end)
nothing("motor", function() bike = true end, function() bike = false end)
nothing("pasażer", function() car.driver = 7 end, function() car.driver = 1 end)
Mock.run(1000)

-- combo: start raz, przerwa krótsza niż link łączy, mnożnik rośnie, koniec wysyła punkty w granicy serwera
car.angle = 50
Mock.run(2000)
car.angle = 0
Mock.run(cfg.link - 500)
assert(stops() == 0 and Client.shown("drift").mult == 1 and Client.shown("drift").left < cfg.link)
car.angle = 50
Mock.run(2000)
assert(starts() == 1 and Client.shown("drift").mult == 2)
car.angle = 0
Mock.run(cfg.link + 200)
local count, last = stops()
assert(count == 1 and not Client.shown("drift").mult)
local expected = cfg.rate * 20 / cfg.fullSpeed * 5 -- 3 s razy 1 i 1 s razy 2
assert(math.type(last.args[1]) == "integer" and math.abs(last.args[1] - expected) < 40, last.args[1])

-- za słabe combo nie idzie do serwera
car.angle = 20
Mock.run(500)
car.angle = 0
Mock.run(cfg.link + 200)
assert(stops() == 1)
local function cancels() return (Client.count(Client.sent, "cnr:drift:cancel")) end
assert(cancels() == 1, "serwer nie wie o końcu słabego combo")

-- drobne otarcie zostawia combo, zderzenie kasuje
car.angle = 50
Mock.run(4000)
car.health = car.health - cfg.crash
Mock.run(100)
assert(Client.shown("drift").mult)
car.health = car.health - cfg.crash - 1
Mock.run(100)
assert(not Client.shown("drift").mult and Client.shown("toast").text == CnR.t(CnR.lang, "drift_lost"))
car.angle = 0
Mock.run(cfg.link * 2)
assert(stops() == 1, "zderzenie nie płaci")
assert(cancels() == 2, "zderzenie")

-- wyjście z auta też kasuje; za długie combo kończy się samo
car.angle = 50
Mock.run(4000)
inside = false
Mock.run(1000)
inside = true
assert(stops() == 1 and not Client.shown("drift").mult)
assert(cancels() == 3, "wyjście z auta")
Mock.run(cfg.maxTime + 200)
assert(stops() == 2, "limit czasu combo")
assert(cancels() == 3, "płatne combo kończy tylko stop")
car.angle = 0
Mock.run(cfg.link * 2)

-- przyczepność: nie zwykłe auto o tym samym modelu, tylko driftowóz, także po ponownym wejściu
assert(traction() == 0)
Mock.fire(0, "cnr:car:spawn", "FUTO", 1, "futo")
Mock.run(2000)
assert(spawned and not CnR.driftCar() and traction() == 0)
Mock.fire(0, "cnr:car:spawn", "FUTO", 1, "drift_futo")
Mock.run(2000)
assert(not CnR.driftCar(), "kierowca nie wymienia auta, w którym siedzi")
car.driver, inside = 0, false
Mock.fire(0, "cnr:car:spawn", "FUTO", 1, "drift_futo")
Mock.run(2000)
car.driver, inside = 1, true
Mock.run(2000)
local calls, tuned = traction()
assert(CnR.driftCar() == 50 and calls >= 1 and tuned.args[1] == 50 and tuned.args[2] == cfg.traction)
Mock.fire(0, "cnr:car:sold", "futo")
assert(CnR.driftCar() == 50, "sprzedaż zwykłego Futo nie zabiera driftowozu")
car.id = 51 -- przesiadka do obcego auta
Mock.run(2000)
_, tuned = traction()
assert(tuned.args[1] == 50)
calls = traction()
Mock.run(2000)
assert(traction() == calls)
car.id = 50
Mock.run(1500)
assert(traction() > calls, "po powrocie znowu")
Mock.builtin("chatCommand", "/traction 0.4")
_, tuned = traction()
assert(cfg.traction == 0.4 and tuned.args[2] == 0.4)
