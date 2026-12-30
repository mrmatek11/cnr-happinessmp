-- Kamera logowania: krąży blisko respa, nie rusza terenu, a zamknięcie okna i zatrzymanie zasobu ją oddają.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_ui", "client/main", "client/ui", "client/preview")
local function count(name) return Client.count(Client.calls, "Game." .. name) end
local s, c = Config.spawn, Config.login.camera
Game.DoesCharExist, Game.DoesCamExist, Game.IsNetworkGameRunning = function() return true end, function() return true end, function() return true end
Game.CreateCam = function() return 5 end
CnR.here = function() return { x = s.x, y = s.y, z = s.z } end
local seen, low, high = 0, math.huge, 0
Game.SetCamPos = function(_, x, y, z)
  local dx, dy = x - s.x, y - s.y
  local r = math.sqrt(dx * dx + dy * dy)
  local a = math.rad(s.heading)
  local front = (-math.sin(a) * dx + math.cos(a) * dy) / r
  assert(front >= math.cos(math.rad(c.arc)) - 0.001, "kamera zawsze przed postacią")
  assert(z >= s.z + c.low - 0.001 and z <= s.z + c.high + 0.001, "nad ziemią")
  seen, low, high = seen + 1, math.min(low, r), math.max(high, r)
end
Mock.builtin("scriptInit")
Client.ready()
CnR.openMenu("login")
Mock.run(500)
assert(seen == 0, "przed spawnem bez kamery")
CnR.spawned = true
CnR.openLoginCam()
Mock.run(c.period)
assert(count("ActivateScriptedCams") == 1 and low < c.near + 0.1 and high > c.far - 0.1 and high <= c.far + 0.001, "pełny łuk")
assert(count("LoadScene") == 0, "teren na respie zostaje wczytany")
CnR.closeMenu()
assert(count("DestroyCam") == 1 and count("ActivateScriptedCams") == 2, "po zalogowaniu wraca gracz")
CnR.openMenu("login")
Mock.run(500)
Mock.builtin("resourceStop", "cnr")
assert(count("DestroyCam") == 2, "zatrzymanie zasobu sprząta")
