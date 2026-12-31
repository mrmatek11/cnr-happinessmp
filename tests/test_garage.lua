Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "server/core", "server/data", "server/shop")
local p = Mock.join(1, "civ", 0.0)
assert(CnR.addCar(p, "blista", 27))
function CnR.inChase(player) return player.stars > 0 end
function CnR.did() end
local function park(spot, key, age)
  Mock.now = Mock.now + 1000
  CnR.allowTeleport(p, spot.x, spot.y, spot.z)
  p.pos.at = Mock.now - (age or 0)
  Mock.sent = {}
  Mock.fire(1, "cnr:car:park", key or "blista")
  return Mock.last(1, "cnr:car:park")
end
local garage
for _, place in ipairs(Config.places) do
  if Config.garage.places[place.kind] then assert(park(place)[1] == "blista") end
  if place.kind == "garage" and not place.atBase then garage = place end
end
garage.disabled = true
assert(not park(garage) and CnR.nearestGarage(garage) ~= garage)
garage.disabled = false
assert(not park(Config.base, "faggio") and not park(Config.base, nil, Config.pos.maxAge + 1))
assert(not park({ x = 0, y = 0, z = 0 }))
p.stars = 1; assert(not park(Config.base)); p.stars = 0
p.role = "cop"; assert(not park(Config.base)); p.role = "civ"
p.race = {}; assert(not park(Config.base)); p.race = nil
p.dead = true; assert(not park(Config.base)); p.dead = false
assert(park(Config.base) and #CnR.carsOf(p) == 1)
Mock.fire(1, "cnr:car:call", "blista")
Mock.waitCar(p)
local sent = assert(Mock.last(1, "cnr:car:spawn"))
assert(sent[2] == 27 and sent[3] == "blista")
assert(park(Config.base))
Mock.fire(1, "cnr:car:call", "blista")
assert(not Mock.last(1, "cnr:car:spawn"), "schowanie nie pomija czekania")
CnR.reset(p)

-- schowanie ciężarówki czyści śledzone auto
Mock.now = Mock.now + Config.carCooldown
assert(CnR.addCar(p, "burrito", 27))
Mock.fire(1, "cnr:car:call", "burrito")
Mock.waitCar(p)
assert(p.garageTruck and p.garageTruck.car_key == "burrito")
Mock.fire(1, "cnr:car:parked", "burrito")
assert(p.garageTruck, "potwierdzenie bez prośby o schowanie nic nie daje")
assert(park(Config.base, "burrito"))
assert(p.garageTruck, "klient mógł odmówić schowania")
Mock.fire(1, "cnr:car:parked", "burrito")
assert(not p.garageTruck, "schowana ciężarówka")

if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "client/main", "client/ui", "client/work")
local n, me, x = Client.natives, Config.base, Config.base.x
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.GetCarCoordinates = function() return x, Config.base.y, Config.base.z end
n.IsCarModel = function(_, hash) return hash == Game.GetHashKey("BLISTA") end
local function count(name) return Client.count(Client.calls, "Game." .. name) end
local function hear(event, ...) Mock.fire(0, "cnr:car:" .. event, ...) end
local function command(text) Mock.builtin("chatCommand", text) end
Mock.builtin("scriptInit")
CnR.spawned = true
n.IsAreaOccupied = function() return true end
hear("spawn", "BLISTA", 27, "blista")
Mock.run(500)
assert(count("CreateCar") == 0 and count("GetClosestCarNodeWithHeading") == 0)
n.IsAreaOccupied = function() return false end
n.SetCarOnGroundProperly = function() return false end
hear("spawn", "BLISTA", 27, "blista")
Mock.run(500)
assert(count("DeleteCar") == 1)
Client.calls = {}
n.SetCarOnGroundProperly = function() return true end
hear("spawn", "BLISTA", 27, "blista")
Mock.run(500)
command("/park")
assert(select(2, Client.count(Client.sent, "cnr:car:park")).args[1] == "blista")
n.GetDriverOfCar = function() return 7 end
hear("park", "blista")
n.GetDriverOfCar = function() return 0 end
n.GetNumberOfPassengers = function() return 1 end
hear("park", "blista")
n.GetNumberOfPassengers = function() return 0 end
x = x + 100
hear("park", "blista")
x = Config.base.x
hear("park", "faggio")
assert(count("DeleteCar") == 0 and Client.count(Client.sent, "cnr:car:parked") == 0)
hear("park", "blista"); hear("park", "blista")
assert(Client.count(Client.sent, "cnr:car:parked") == 1)
assert(count("DeleteCar") == 1, "puste i blisko, tylko raz")
hear("spawn", "BLISTA", 27, "blista")
hear("sold", "blista")
Mock.run(500)
assert(count("CreateCar") == 1, "anulowany załadunek po sprzedaży")
hear("spawn", "BLISTA", -1, "")
Mock.run(500)
command("/park")
assert(Client.count(Client.sent, "cnr:car:park") == 1, "służbowe")
me = { x = 0.0, y = 0.0, z = 0.0 }
command("/garage")
assert(count("SetRoute") == 1)
me = Config.base
Mock.run(Config.pos.interval + 600)
assert(count("RemoveBlip") == 1)
n.GetNumberOfPassengers = function() return 1 end
hear("spawn", "BLISTA", 27, "blista")
Mock.run(500)
assert(count("DeleteCar") == 1)
n.GetNumberOfPassengers = function() return 0 end
Mock.run(Config.pos.interval + 500)
assert(count("DeleteCar") == 1 and count("CreateCar") == 2, "odmowa wymiany zajętego auta")
Mock.fire(0, "cnr:role", "cop")
hear("spawn", "POLICE", -1, "")
Mock.run(500)
local removed = count("DeleteCar")
Mock.fire(0, "cnr:role", "cop")
assert(count("DeleteCar") == removed, "zmiana munduru zachowuje auto")
Mock.fire(0, "cnr:role", "civ")
assert(count("DeleteCar") == removed + 1, "zejście ze służby usuwa pusty radiowóz")
Mock.fire(0, "cnr:role", "cop")
local created = count("CreateCar")
hear("spawn", "POLICE", -1, "")
Mock.fire(0, "cnr:role", "civ")
Mock.run(500)
assert(count("CreateCar") == created, "anulowane ładowanie")
-- karetka i auto mechanika tak samo jak radiowóz
for _, role in ipairs({ "med", "mech" }) do
  Mock.fire(0, "cnr:role", role)
  hear("spawn", "POLICE", -1, "")
  Mock.run(500)
  removed = count("DeleteCar")
  Mock.fire(0, "cnr:role", role)
  assert(count("DeleteCar") == removed)
  Mock.fire(0, "cnr:role", "civ")
  assert(count("DeleteCar") == removed + 1, role)
end

-- Ulica: węzeł na graczu, zajęty i dopiero wolny. NIESPRAWDZONE w grze.
Client.calls = {}
me = { x = 0.0, y = 0.0, z = 0.0 }
n.GetNthClosestCarNodeWithHeading = function(_, _, _, i) return true, (i-1)*8.0, 0.0, 0.0, 0.0 end
n.IsAreaOccupied = function(x) return x < 10 end
local cars, handle, refuseOld, refuseAll = {}, 0, true, false
n.CreateCar = function()
  handle = handle + 1
  cars[handle] = true
  return handle
end
n.DoesVehicleExist = function(h) return cars[h] == true end
n.DeleteCar = function(h)
  if not refuseAll and not (refuseOld and h == 1) then cars[h] = nil end
end
local function street()
  hear("spawn", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
  Mock.run(500)
end
n.GetInteriorFromChar = function() return 1 end
street()
assert(count("CreateCar") == 0)
n.GetInteriorFromChar = function() return 0 end
street()
local made, event = count("CreateCar")
assert(made == 1 and event.args[2] == 16.0)
n.IsCarDead = function() return true end
Mock.run(Config.pos.interval * 3)
local reports, wreck = Client.count(Client.sent, "cnr:car:wreck")
assert(reports == 1 and wreck.args[1] == 44)
n.IsAreaOccupied = function() return true end
street()
assert(count("CreateCar") == 1 and count("DeleteCar") == 0)
n.IsAreaOccupied = function() return false end
n.IsCarDead = function() return false end
street()
local failed, id = Client.count(Client.sent, "cnr:car:failed")
assert(cars[1] and not cars[2] and handle == 2 and failed > 0 and id.args[1] == 44)
refuseAll = true
street()
assert(cars[1] and cars[3])
street()
assert(handle == 3, "bez kolejnego auta przed sprzątnięciem")
refuseAll = false
Mock.run(Config.pos.interval + 500)
assert(cars[1] and not cars[3])
refuseOld = false
street()
assert(not cars[1] and cars[4] and handle == 4)

refuseAll = true
n.SetCarOnGroundProperly = function() return false end
street()
assert(cars[4] and cars[5])
n.SetCarOnGroundProperly = function() return true end
street()
assert(handle == 5, "nieudane ustawienie auta też wymaga sprzątnięcia")
-- gra nigdy go nie skasuje: po chwili oddajemy je grze i można wzywać dalej
Mock.run(Config.carCall.giveUp + 2 * Config.pos.interval)
refuseAll = false
street()
assert(cars[5] and not cars[4] and cars[6] and handle == 6, "nieusuwalne auto nie blokuje wezwań na zawsze")
-- gra nie utworzyła nowego: stare zostaje
local deleted, create = count("DeleteCar"), n.CreateCar
n.CreateCar = function() return 0 end
street()
assert(count("DeleteCar") == deleted)
n.CreateCar = create
n.IsCarDead = function() return true end
refuseAll = true
street()
assert(handle == 7 and cars[7] and count("MarkCarAsNoLongerNeeded") == 2, "wrak nie blokuje nowego auta")
