-- Klient strefy bezpiecznej: nieśmiertelność tylko w środku, bez gwiazdek i bez świeżego strzału; onStop ją zdejmuje.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
local n, cfg = Client.natives, nil
local pos, shot, god, dead = { x = 0, y = 0, z = 0 }, false, false, false
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_safezone", "client/main", "client/ui", "client/safezone")
cfg = Config.safezone
n.GetPlayerId = function() return 1 end
n.GetPlayerChar = function() return 7 end
n.DoesCharExist = function() return true end
n.IsCharDead = function() return dead end
n.IsPlayerDead = function() return dead end
n.IsCharShooting = function() return shot end
n.GetCharCoordinates = function() return pos.x + 0.0, pos.y + 0.0, pos.z + 0.0 end
n.SetPlayerInvincible = function(_, on) god = on end
CnR.spawned, CnR.state.stars = true, 0
Mock.builtin("scriptInit")
Mock.run(1100)
assert(not god, "poza strefą")
pos = cfg
Mock.run(1100)
assert(not god, "strzał sprzed wejścia nie jest znany")
Mock.run(cfg.armed)
assert(god, "w strefie")
Mock.fire(0, "cnr:manhunt:runner", true) Mock.run(200)
assert(not god, "uciekający w obławie bez ochrony")
Mock.fire(0, "cnr:manhunt:runner", false) Mock.run(200)
assert(god)
shot = true Mock.run(150) shot = false Mock.run(100)
assert(not god, "krótki strzał zdejmuje ochronę")
Mock.run(cfg.armed + 200)
assert(god, "po czasie wraca")
CnR.state.stars = 1 Mock.run(200)
assert(not god, "poszukiwany bez ochrony")
CnR.state.stars = 0 Mock.run(200)
dead = true Mock.run(200)
assert(not god, "martwy bez ochrony")
dead = false Mock.run(200)
assert(god)
Mock.builtin("resourceStop", "cnr")
assert(not god, "onStop zdejmuje ochronę")
