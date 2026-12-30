-- Kierunkowskazy, awaryjne, ręce do góry i kamera w pauzie.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
local n = Client.natives
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_ui", "client/main", "client/ui", "client/basics")
local keys, held, inCar, paused = Config.keys, {}, true, false
local lamp, hazard, camera, playing, time = { left = false, right = false }, false, true, false, 0.0
CnR.inCustody = function() return false end
CnR.chatOpen = function() return false end
n.IsGameKeyboardKeyPressed = function(id) return held[id] == true end
n.IsPauseMenuActive = function() return paused end
n.IsPlayerDead = function() return false end
n.IsCharDead = function() return false end
n.DoesCharExist = function() return true end
n.DoesVehicleExist = function() return true end
n.IsCharInAnyCar = function() return inCar end
n.IsCharOnFoot = function() return not inCar end
n.IsCharInAir = function() return false end
n.IsCharInWater = function() return false end
local using = 50
n.GetCarCharIsUsing = function() return using end
n.GetDriverOfCar = function() return 1 end
n.SetVehTurnIndicatorlights = function(_, left, on) lamp[left and "left" or "right"] = on end
n.SetVehHazardlights = function(_, on) hazard = on end
n.SetGameCameraControlsActive = function(on) camera = on end
n.HaveAnimsLoaded = function() return true end
n.TaskPlayAnim = function() playing, time = true, 0.3 end
n.IsCharPlayingAnim = function() return playing end
n.GetCharAnimCurrentTime = function() return time end
n.ClearCharTasks = function() playing = false end
Mock.builtin("scriptInit")
CnR.spawned = true
Mock.run(600)
local function tap(key) held[key.id] = true Mock.run(100) held[key.id] = nil Mock.run(100) end

tap(keys.signalLeft) assert(lamp.left and not lamp.right)
tap(keys.signalRight) assert(lamp.right and not lamp.left, "prawy gasi lewy")
tap(keys.signalRight) assert(not lamp.right, "drugi raz gasi")
tap(keys.signalLeft) Mock.run(5200) assert(not lamp.left, "gaśnie sam")
tap(keys.signalLeft) tap(keys.hazards) assert(hazard and not lamp.left, "awaryjne gaszą kierunkowskaz")
tap(keys.signalLeft) assert(lamp.left and not hazard, "kierunkowskaz gasi awaryjne")
CnR.menu = true tap(keys.signalRight) assert(lamp.left and not lamp.right, "w menu nic") CnR.menu = false

-- X za kierownicą to nitro
tap(keys.hands) assert(not playing)
tap(keys.hazards) tap(keys.hazards) tap(keys.signalLeft)
inCar = false Mock.run(100)
assert(not lamp.left, "wyjście gasi kierunkowskaz")
held[keys.hands.id] = true Mock.run(300)
assert(playing and Client.count(Client.calls, "Game.SetCharAnimSpeed") == 1, "ręce w górze, zatrzymane raz")
held[keys.hands.id] = nil Mock.run(100)
assert(not playing, "puszczenie kończy")
assert(Client.count(Client.calls, "Game.RemoveAnims") == Client.count(Client.calls, "Game.RequestAnims"))

-- awaryjne zostają na aucie po wyjściu; po powrocie jedno naciśnięcie je gasi
inCar = true Mock.run(100) tap(keys.hazards) assert(hazard)
inCar = false Mock.run(100) assert(hazard)
inCar = true Mock.run(100) tap(keys.hazards) assert(not hazard, "powrót do auta")

-- awaryjne w dwóch autach: po powrocie do pierwszego też gasną od razu
tap(keys.hazards) assert(hazard)
using = 60 Mock.run(100) tap(keys.hazards) assert(hazard)
using = 50 Mock.run(100) tap(keys.hazards) assert(not hazard, "powrót do pierwszego z dwóch aut")

paused = true Mock.run(100) assert(not camera, "pauza zatrzymuje kamerę")
paused = false Mock.run(100) assert(camera)
paused = true Mock.run(100)
Mock.builtin("resourceStop", "cnr")
assert(camera, "onStop oddaje kamerę")
