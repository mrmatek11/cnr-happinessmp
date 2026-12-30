-- Kamera miasta: rusza po spawnie, a zamknięcie okna i zatrzymanie zasobu oddają kamerę i postać.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_ui", "client/main", "client/ui", "client/preview")
local function count(name) return Client.count(Client.calls, "Game." .. name) end
local frozen
Game.FreezeCharPosition = function(_, on) frozen = on end
Game.DoesCharExist, Game.DoesCamExist, Game.IsNetworkGameRunning = function() return true end, function() return true end, function() return true end
Game.CreateCam = function() return 5 end
Mock.builtin("scriptInit")
Client.ready()
CnR.openMenu("login")
Mock.run(500)
assert(not frozen, "przed spawnem bez kamery")
CnR.spawned = true
CnR.cityView()
Mock.run(500)
assert(frozen == true and count("ActivateScriptedCams") == 1)
CnR.closeMenu()
assert(frozen == false and count("DestroyCam") == 1 and count("ActivateScriptedCams") == 2, "po zalogowaniu wraca gracz")
CnR.openMenu("login")
Mock.run(500)
assert(frozen == true)
Mock.builtin("resourceStop", "cnr")
assert(frozen == false and count("DestroyCam") == 2, "zatrzymanie zasobu sprząta")
