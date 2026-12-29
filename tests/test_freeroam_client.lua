-- client/freeroam.lua: kogo wolno okraść, przerwanie i znacznik skrytki.
dofile(ROOT .. "/tests/mock_client.lua")

local me, ped, drop
local n
local function fresh()
  Client.reset()
  n = Client.natives
  me = { x = 0.0, car = false, weapon = 7 }
  ped = { x = 3.0, exists = true, mission = false, aimed = true }
  n.GetCharCoordinates = function(h) return h == 50 and ped.x or me.x, 0.0, 0.0 end
  n.IsCharInAnyCar = function(h) return h ~= 50 and me.car end
  n.IsPlayerDead = function() return false end
  n.IsCharDead = function() return false end
  n.DoesCharExist = function() return ped.exists end
  n.GetCurrentCharWeapon = function() return true, me.weapon end
  n.GetOffsetFromCharInWorldCoords = function(_, x, y, z) return me.x + x, y, z end
  n.GetClosestChar = function(_, _, _, _, random, mission) assert(random and not mission) return ped.exists, 50 end
  n.IsPedAMissionPed = function() return ped.mission end
  n.IsPlayerFreeAimingAtChar = function(_, h) return h == 50 and ped.aimed end
  n.IsPlayerTargettingChar = function() return false end
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_freeroam", "client/main")
  CnR.timer = function() end
  CnR.ui = function(name, data) if name == "drop" then drop = data end end
  Mock.load("client/freeroam")
  Mock.builtin("scriptInit")
  CnR.spawned, CnR.state.role = true, "civ"
end
local function sent() return Client.count(Client.sent, "cnr:mug") end
local function calls(name) return Client.count(Client.calls, "Game." .. name) end
local hold

fresh()
hold = Config.mug.hold
Mock.run(400)
assert(calls("TaskHandsUp") == 1 and sent() == 0)
Mock.run(hold + 400)
assert(sent() == 1 and calls("TaskSmartFleeChar") == 1)
Mock.run(Config.mug.cooldown + 1000)
assert(sent() == 1, "to samo miejsce")
me.x, ped.x = Config.mug.move + 5.0, Config.mug.move + 8.0
Mock.run(hold + 800)
assert(sent() == 2)

-- odmowy: bez broni, w aucie, policjant, zadanie, postać z misji, bez celowania
for _, bad in ipairs({
  function() me.weapon = 0 end, function() me.car = true end, function() CnR.state.role = "cop" end,
  function() Mock.subs["cnr:job"][1].fn("taxi", 0, 0, 0) end,
  function() ped.mission = true end, function() ped.aimed = false end, function() ped.exists = false end,
}) do
  fresh()
  bad()
  Mock.run(hold * 2)
  assert(sent() == 0 and calls("TaskHandsUp") == 0)
end

-- odejście w trakcie przerywa i puszcza przechodnia
fresh()
Mock.run(400)
ped.x, ped.aimed = Config.mug.range + 5.0, false
Mock.run(hold + 400)
assert(sent() == 0 and calls("ClearCharTasks") == 1 and calls("TaskSmartFleeChar") == 0)

-- skrytka
fresh()
ped.exists = false
local blips = calls("AddBlipForCoord")
Mock.subs["cnr:stash"][1].fn(10, 20, 30, true)
Mock.run(600)
assert(calls("AddBlipForCoord") == blips + 1 and calls("DrawCheckpoint") > 0)
Mock.subs["cnr:stash"][1].fn(0, 0, 0, false)
-- własna gotówka w miejscu śmierci
local before = calls("DrawCheckpoint")
Mock.subs["cnr:drop"][1].fn(10, 20, 30, true, 765, 300000)
Mock.run(600)
assert(drop.cash == 765 and drop.ms < 300000 and drop.ms > 298000 and drop.distance > 0)
assert(calls("AddBlipForCoord") == blips + 2 and calls("DrawCheckpoint") > before)
Mock.subs["cnr:drop"][1].fn(0, 0, 0, false, 0, 0)
Mock.run(400)
assert(not drop.cash)
local drawn = calls("DrawCheckpoint")
Mock.run(400)
assert(calls("DrawCheckpoint") == drawn)
