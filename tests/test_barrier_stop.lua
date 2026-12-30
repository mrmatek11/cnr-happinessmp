-- Zasób zatrzymany w trakcie ładowania modelu szlabanu: potem nie powstaje już żaden obiekt.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "client/main", "client/barrier")
local n, own, created, asked, loaded = Client.natives, nil, 0, 0, false
for _, place in ipairs(Config.barriers.places) do if place.own then own = own or place end end
n.GetCharCoordinates = function() return own.x + 20, own.y, own.z end
n.GetAllObjects = function() return 0 end
n.RequestModel = function() asked = asked + 1 end
n.HasModelLoaded = function() return loaded end
n.CreateObject = function() created = created + 1 return 500 + created end
n.DoesObjectExist = function(h) return h > 500 end
Mock.builtin("scriptInit")
CnR.spawned = true
Mock.run(1500)
assert(asked > 0 and created == 0, "model się ładuje")
Mock.builtin("resourceStop", "cnr")
loaded = true
Mock.run(2000)
assert(created == 0, "budka po zatrzymaniu")
