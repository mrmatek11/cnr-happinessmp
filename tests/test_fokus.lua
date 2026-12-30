-- Zatrzymanie trybu przy otwartym menu oddaje mysz i klawiaturę.
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
local PAGE, focus = 77, -1
WebUI.Create = function() return PAGE end
WebUI.GetFocus = function() return focus end
WebUI.SetFocus = function(id) focus = id end
Mock.load("shared/config", "shared/util", "shared/locale", "client/main", "client/ui")
CnR.commandHints = CnR.commandHints or function() return {} end
Mock.builtin("scriptInit")
Events.Call("webUIReady", { PAGE })
CnR.logged = true
CnR.openMenu("main")
assert(focus == PAGE)
Mock.builtin("resourceStop", "cnr")
assert(focus == -1)
