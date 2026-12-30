-- Brzegi botów: dwóch graczy, areszt, śmierć, wyjście, złe dane i sprzątanie klienta.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "shared/text_medic")
Mock.load("server/core")
function CnR.sendState() end
function CnR.sameParty() return false end
function CnR.addMoney(p, n) p.money = p.money + n return true end
function CnR.addXp(p, n) p.xp = p.xp + n end
Mock.load("server/bots")
local cfg = Config.bots
cfg.delay = Config.tick
local function run(ms) local stop = Mock.now + ms while Mock.now < stop do for _, p in pairs(CnR.players) do if p.pos then p.pos.at = Mock.now end end Mock.run(math.min(Config.tick, stop - Mock.now)) end assert(not Mock.log, Mock.log) end
local lvl = #cfg.levels
local function armed(p) p.stars, p.bounty, p.lastCrimeAt, p.crimeAt = lvl, lvl, Mock.now, p.pos end
local a, b = Mock.join(1, "civ", 0), Mock.join(2, "civ", 0)
armed(a); armed(b)
run(cfg.delay + Config.tick)
assert(a.botLevel == lvl and b.botLevel == lvl and Mock.last(1, "cnr:bots")[1] == lvl, "dwóch naraz")
-- areszt w trakcie odbiera patrol tylko temu graczowi
a.cooldowns.jail = Mock.now + Config.minute
run(Config.tick)
assert(not a.botLevel and b.botLevel == lvl and Mock.last(1, "cnr:bots")[1] == 0)
a.cooldowns.jail = nil
-- śmierć w trakcie
a.dead = true
run(Config.tick)
assert(a.botLevel == nil and b.botLevel == lvl)
a.dead = false
run(cfg.delay + Config.tick)
assert(a.botLevel == lvl, "po śmierci znów patrol")
-- wyjście gracza w trakcie
Mock.builtin("playerDisconnect", 1)
assert(CnR.players[1] == nil and a.botLevel == nil and b.botLevel == lvl, "wyjście sprząta patrol")
-- złe dane: liczba argumentów i NaN, martwy gracz
local c = Mock.join(3, "civ", 0)
for _, args in ipairs({ {}, { 1, 2 }, { 0 / 0 } }) do Mock.now = Mock.now + Config.defaultCooldown Mock.fire(3, "cnr:dev:bots", table.unpack(args)) end
assert(not c.botLevel)
c.dead = true
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(3, "cnr:dev:bots", lvl)
assert(not c.botLevel and not Mock.log, "złe dane")
-- klient: areszt sprząta ładowanie modeli, a zatrzymanie zasobu zdejmuje policję z gry
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua"); Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "client/main", "client/bots")
local cfgc, n = Config.bots, Client.natives; cfgc.native = false
n.HasModelLoaded = function() return false end
Mock.fire(0, "cnr:bots", lvl, true)
local models = 1 + (cfgc.levels[lvl].cars > 0 and 1 or 0)
assert(Client.count(Client.calls, "Game.RequestModel") == models)
Mock.fire(0, "cnr:jailed")
assert(Client.count(Client.calls, "Game.MarkModelAsNoLongerNeeded") == models and Client.count(Client.calls, "Game.CreateChar") == 0, "areszt sprząta ładowanie")
cfgc.native = true
local wanted = 0; n.IsWantedLevelGreater = function(_, l) return wanted > l end
n.AlterWantedLevel = function(_, l) wanted = l end; n.ClearWantedLevel = function() wanted = 0 end
Mock.fire(0, "cnr:bots", lvl, true)
assert(wanted == lvl and CnR.nativeCops)
Mock.builtin("resourceStop", "cnr")
assert(wanted == 0 and not CnR.nativeCops, "onStop sprząta policję z gry")
