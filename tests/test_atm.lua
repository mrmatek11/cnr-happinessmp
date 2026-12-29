-- Bankomaty: dopisuje tylko administrator, wpłata tylko obok, klient trafia w obiekt z odległości.
local admin, open = "nick1", io.open
io.open = function(name)
  assert(name == "admins.txt")
  return { lines = function() return string.gmatch(admin, "%S+") end, close = function() end }
end
local function load(...) Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_atm", ...) end
Mock.subs = {}
load("server/core", "server/admin", "server/atm")
function CnR.banned() return false end -- konta są w innym teście
local boss, guest = Mock.join(1, "civ", 0.0), Mock.join(2, "civ", 0.0)
local function found(id, x, y, z)
  Mock.now = Mock.now + 1000
  CnR.allowTeleport(CnR.players[id], 0.0, 0.0, 0.0)
  Mock.fire(id, "cnr:atm:found", x, y, z)
end
found(2, 3.0, 0.0, 0.0)
assert(not CnR.atAtm(guest) and not Mock.last(2, "cnr:atms"), "zwykły gracz nie dopisuje")
found(1, 500.0, 0.0, 0.0)
assert(not Mock.last(1, "cnr:atms"), "za daleko")
found(1, 3.0, 0.0, 0.0)
assert(CnR.atAtm(guest) and Mock.last(2, "cnr:atms")[1][1].x == 3.0)
found(1, 6.0, 0.0, 0.0)
found(1, 60.0, 0.0, 0.0)
CnR.allowTeleport(guest, 30.0, 0.0, 0.0)
assert(not CnR.atAtm(guest))

-- restart: lista z bazy idzie do nowego gracza, bez powtórki sąsiada
Mock.subs = {}
load("server/core", "server/admin", "server/atm")
function CnR.banned() return false end -- konta są w innym teście
Mock.join(3, "civ", 60.0)
assert(#Mock.last(3, "cnr:atms")[1] == 2 and CnR.atAtm(CnR.players[3]))
local point
for _, p in ipairs(Config.places) do if p.kind == "point" then point = p end end
CnR.allowTeleport(CnR.players[3], point.x, point.y, point.z)
assert(CnR.atAtm(CnR.players[3]), "stałe punkty z configu też są bankomatami")

-- klient
io.open = open
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
local n, me, object = Client.natives, { x = 0.0, y = 0.0, z = 15.0 }, { x = 17.3, y = -9.1, z = 14.2 }
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.GetHashKey = function(name) return name == "GB_cashmachine02" and 7 or 1 end
n.DoesObjectOfTypeExistAtCoords = function(x, y, z, r, model)
  return model == 7 and (x - object.x) ^ 2 + (y - object.y) ^ 2 + (z - object.z) ^ 2 <= r * r
end
n.IsPlayerDead = function() return false end
n.IsCharInAnyCar = function() return false end
load("client/main")
local action, menu
function CnR.addAction(fn) action = fn end
function CnR.openMenu(name) menu = name end
Mock.load("client/atm")
Mock.builtin("scriptInit")
CnR.spawned, CnR.state.role = true, "civ"
Mock.run(1200)
assert(Client.count(Client.sent, "cnr:atm:found") == 0, "zwykły gracz nie szuka")
Mock.fire(0, "cnr:ui", "admin", {})
Mock.run(600)
local at = Client.sent[#Client.sent].args
assert(CnR.distance({ x = at[1], y = at[2], z = at[3] }, object) <= Config.atm.exact, "trafia w obiekt")
Mock.fire(0, "cnr:atms", { { x = at[1], y = at[2], z = at[3] } })
Mock.run(600)
local sent = Client.count(Client.sent, "cnr:atm:found")
Mock.run(3000)
assert(Client.count(Client.sent, "cnr:atm:found") == sent, "znanego nie zgłasza drugi raz")
local points = 0
for _, p in ipairs(Config.places) do if p.kind == "point" then points = points + 1 end end
assert(points == 14 and Client.count(Client.calls, "Game.AddBlipForCoord") == points + 1 and Client.count(Client.calls, "Game.DrawCheckpoint") > 0)
assert(not action(), "za daleko na klawisz")
me = { x = object.x + 1.0, y = object.y, z = object.z }
action().run()
assert(menu == "atm")
