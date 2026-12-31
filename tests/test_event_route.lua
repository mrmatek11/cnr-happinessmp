-- Zdarzenie nie zabiera trasy GPS dostawie.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_work", "client/main", "client/ui", "client/work")
CnR.npcAt = function() end
Mock.builtin("scriptInit")
Client.ready()
CnR.spawned = true
Mock.run(500)
local function routes() return Client.count(Client.calls, "Game.SetRoute") end
local function event(left) Mock.fire(0, "cnr:event", "drop", 50.0, 60.0, 5.0, left, 0) end
event(60000)
assert(routes() == 1, "bez pracy zdarzenie prowadzi")
event(0)
Mock.fire(0, "cnr:job", "delivery", 10.0, 20.0, 5.0)
assert(routes() == 2 and CnR.hasRoute("event"), "dostawa ma trasę")
event(60000)
assert(routes() == 2, "zdarzenie w trakcie dostawy bez trasy")
event(0)
Mock.fire(0, "cnr:job", "", 0.0, 0.0, 0.0)
assert(not CnR.hasRoute(), "po dostawie trasa wolna")
event(60000)
assert(routes() == 3, "następne zdarzenie znów prowadzi")
