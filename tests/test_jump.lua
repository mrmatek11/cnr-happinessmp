-- Skok ze spadochronem: serwer sam mierzy lądowanie, klient opada i skręca, a po lądowaniu zgłasza koniec.
local function load(...) Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_jump", ...) end
Mock.subs = {}
load("server/core", "server/jump")
local cfg, paid, xp = Config.jump, 0, 0
function CnR.bonus() return 1 end
function CnR.pay(_, sum) paid = paid + sum end
function CnR.addXp(_, sum) xp = xp + sum end
local p = Mock.join(1, "civ", 0.0)
local function at(x, y, z) p.pos = { x = x, y = y, z = z, at = Mock.now }; p.onFoot = true end
local spot = cfg.spots[1]
local function jump(dx, wait, dz)
  at(spot.x, spot.y, spot.z)
  Mock.now = Mock.now + 1000
  p.pos.at = Mock.now
  Mock.fire(1, "cnr:jump:start", 1)
  Mock.now = Mock.now + (wait or cfg.minTime)
  at(spot.to.x + dx, spot.to.y, spot.to.z + (dz or 0))
  Mock.fire(1, "cnr:jump:land")
end
at(0.0, 0.0, 0.0)
Mock.fire(1, "cnr:jump:start", 1)
assert(not p.jump, "za daleko od startu")
Mock.fire(1, "cnr:jump:land")
at(spot.x, spot.y, spot.z)
p.stars = 1
Mock.now = Mock.now + 1000
Mock.fire(1, "cnr:jump:start", 1)
assert(not p.jump, "z gwiazdką nie")
p.stars = 0
jump(0, 1000); assert(paid == 0, "za szybko")
jump(0, cfg.time + 1000); assert(paid == 0, "za długo")
jump(0, nil, 100); assert(paid == 0, "w powietrzu")
jump(cfg.radius + 5); assert(paid == 0 and not p.cooldowns.jump, "obok celu, bez przerwy")
jump(2)
assert(paid == cfg.money and xp == cfg.xp and Mock.last(1, "cnr:jump:go")[1] == 1)
jump(2)
assert(paid == cfg.money, "przerwa między nagrodami")
p.cooldowns.jump = nil
jump(cfg.radius)
assert(paid == cfg.money + cfg.money // 2, "brzeg koła płaci połowę")
paid, xp, p.cooldowns.jump = 0, 0, nil
function CnR.bonus() return 2 end
jump(2)
assert(paid == 2 * cfg.money and xp == 2 * cfg.xp, "premia dla kasy i XP")
function CnR.bonus() return 1 end
-- bez zgłoszenia lądowania skok wygasa sam, ale nie wcześniej niż u klienta
at(spot.x, spot.y, spot.z)
Mock.now = Mock.now + 1000
p.pos.at = Mock.now
Mock.fire(1, "cnr:jump:start", 1)
Mock.now = Mock.now + cfg.time - 1000
Mock.run(Config.tick * 2)
assert(p.jump, "skok jeszcze trwa")
Mock.run(1000)
assert(not p.jump, "skok po czasie blokuje misje i nitro")
p.pos.at = Mock.now
Mock.fire(1, "cnr:jump")
assert(Mock.last(1, "cnr:jump:route")[1] == 1)

-- klient: spadanie, otwarcie samo nisko nad ziemią, skręt, lądowanie, zgłoszenie
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
local n = Client.natives
load("client/main")
cfg, spot = Config.jump, Config.jump.spots[1]
local me, vz, held, vx, vy = { x = spot.x, y = spot.y, z = spot.z }, 0.0, nil, 0.0, 0.0
local ground = spot.z - 1.0
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.SetCharCoordinates = function(_, x, y, z) me, vz = { x = x, y = y, z = z }, -40.0 end
n.GetCharHeightAboveGround = function() return me.z - ground end
n.GetCharVelocity = function() return 0.0, 0.0, vz end
n.SetCharVelocity = function(_, x, y, z) vx, vy, vz = x, y, z end
n.GetCharHeading = function() return 0.0 end
n.IsPlayerDead = function() return false end
n.IsCharInAnyCar = function() return false end
n.IsCharInWater = function() return false end
n.GetPositionOfAnalogueSticks = function() return 0, 0, 0, 0 end
n.IsGameKeyboardKeyPressed = function(k) return k == held end
local action
function CnR.addAction(fn) action = fn end
Mock.load("client/scenery", "client/jump")
Mock.builtin("scriptInit")
CnR.spawned = true
Mock.run(1000)
assert(Client.count(Client.calls, "Game.AddBlipForCoord") == #cfg.spots)
action().run()
assert(Client.sent[#Client.sent].name == "cnr:jump:start")
Mock.fire(0, "cnr:jump:go", 1)
assert(me.z == spot.z + cfg.height and action().text == CnR.t(CnR.lang, "jump_open"))
Mock.run(1000)
assert(Client.count(Client.calls, "Game.CreateObject") == 0, "wysoko czeka na klawisz")
me.z = ground + cfg.auto - 1
Mock.run(500)
assert(Client.count(Client.calls, "Game.AttachObjectToPed") == 1 and vz == -cfg.sink and vy == cfg.speed + 0.0, "otwarty leci do przodu")
held = 30
Mock.run(500)
assert(vx < 0, "A skręca w lewo")
held = 31
Mock.run(100)
assert(vz == -cfg.slow[2])
held = nil
me.z, vz = ground + 1.0, 0.0
Mock.run(Config.pos.interval + 3000)
assert(Client.count(Client.calls, "Game.DeleteObject") == 1)
assert(Client.count(Client.sent, "cnr:jump:land") == 1)

-- lądowanie w trakcie ładowania modelu: bez spadochronu, a model zwolniony
local loaded = false
n.HasModelLoaded = function() return loaded end
me.z, vz = ground + cfg.auto - 1, -40.0
local objects, marks = Client.count(Client.calls, "Game.CreateObject"), Client.count(Client.calls, "Game.MarkModelAsNoLongerNeeded")
action().run()
Mock.run(100)
me.z, vz, loaded = ground + 1.0, 0.0, true
Mock.run(200)
assert(Client.count(Client.calls, "Game.CreateObject") == objects)
assert(Client.count(Client.calls, "Game.MarkModelAsNoLongerNeeded") == marks + 1, "model spadochronu zostaje w pamięci")
