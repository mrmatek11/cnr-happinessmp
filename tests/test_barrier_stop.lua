-- Zasób zatrzymany w trakcie ładowania modelu szlabanu: potem nie powstaje już żaden obiekt.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "client/main", "client/barrier")
local n, own, created, asked, loaded = Client.natives, nil, 0, 0, false
for _, place in ipairs(Config.barriers.places) do if place.own then own = own or place end end
n.GetCharCoordinates = function() return own.x + 20, own.y, own.z end n.GetGroundZFor3dCoord = function() return true, 3.8 end
n.GetAllObjects = function() return 0 end
n.RequestModel = function() asked = asked + 1 end
n.HasModelLoaded = function() return loaded end
n.CreateObjectNoOffset = function() created = created + 1 return 500 + created end
n.DoesObjectExist = function(h) return h > 500 end
Mock.builtin("scriptInit")
CnR.spawned = true
Mock.run(1500)
assert(asked > 0 and created == 0, "model się ładuje")
Mock.builtin("resourceStop", "cnr")
loaded = true
Mock.run(2000)
assert(created == 0, "budka po zatrzymaniu")
local function released()
  return Client.count(Client.calls, "Game.MarkModelAsNoLongerNeeded") == Client.count(Client.calls, "Game.RequestModel")
end
assert(released(), "model budki zwolniony po zatrzymaniu")

-- zatrzymanie, gdy pierwsze ramię stoi, a drugie dopiero się ładuje
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "client/main", "client/barrier")
n = Client.natives
local alive, count, second = {}, 0, false
n.GetCharCoordinates = function() return own.x + 20, own.y, own.z end n.GetGroundZFor3dCoord = function() return true, 3.8 end
n.GetAllObjects = function() return 0 end
n.HasModelLoaded = function(hash) return hash ~= -869586478 or second end
n.CreateObjectNoOffset = function() count = count + 1 alive[500 + count] = true return 500 + count end
n.DoesObjectExist = function(h) return alive[h] == true end
n.DeleteObject = function(h) alive[h] = nil end
Mock.builtin("scriptInit")
CnR.spawned = true
Mock.run(1500)
assert(count == 2 and next(alive), "budka i pierwsze ramię stoją")
Mock.builtin("resourceStop", "cnr")
assert(not next(alive), "zatrzymanie sprząta też pierwsze ramię")
second = true
Mock.run(2000)
assert(not next(alive), "nic nie dochodzi po zatrzymaniu")
assert(released(), "model ramienia zwolniony po zatrzymaniu")
