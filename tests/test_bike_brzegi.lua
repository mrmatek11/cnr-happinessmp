-- Brzegi toru: śmierć, areszt, wyjście, dwóch graczy, złe dane i sprzątanie ładowania.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_race", "shared/text_bike")
Mock.load("server/core", "server/bike")
local cfg = Config.bike
local paid, xp = {}, 0
function CnR.bonus(_, kind) assert(kind == "bike"); return 1 end
function CnR.pay(p, sum) paid[p.id] = (paid[p.id] or 0) + sum end
function CnR.addXp(_, sum) xp = xp + sum end
function CnR.raceRecord() end; function CnR.setRaceRecord() end
local function said(id, key) local text, n = CnR.t("pl", key), 0 for _, m in ipairs(Mock.chat) do if m.id == id and m.text == text then n = n + 1 end end return n end
local function start(p, id) Mock.now = Mock.now + 1000 local g = cfg.tracks[id].gates[1] CnR.allowTeleport(p, g.x, g.y, g.z) p.onFoot = true Mock.fire(p.id, "cnr:bike:start", id) end
local function at(p, id, i, delay) Mock.now = Mock.now + (delay or 1000) local g = cfg.tracks[id].gates[i] Mock.fire(p.id, "cnr:pos", g.x, g.y, g.z, false) end
local a, b = Mock.join(1, "civ"), Mock.join(2, "civ")
-- złe dane od gracza: nie ma toru o takim numerze ani nadmiarowych argumentów
for _, bad in ipairs({ 0, #cfg.tracks + 1, 1.5, "1" }) do Mock.now = Mock.now + Config.defaultCooldown Mock.fire(1, "cnr:bike:start", bad) end
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:bike:start", 1, 1)
assert(not a.bike)
-- dwóch graczy naraz: śmierć jednego nie przerywa drugiemu
start(a, 1); start(b, 2)
assert(a.bike and b.bike and a.bike.id == 1 and b.bike.id == 2)
a.dead = true
Mock.run(cfg.tick)
assert(not a.bike and b.bike and said(1, "bike_cancel") == 1)
a.dead = false
-- areszt w trakcie
start(a, 1)
assert(a.bike)
a.cooldowns.jail = Mock.now + cfg.time
Mock.run(cfg.tick)
assert(not a.bike and said(1, "bike_cancel") == 2)
a.cooldowns.jail = nil
-- wyjście gracza w trakcie: stan czyszczony, nic nie leci do nieobecnego
start(a, 1)
assert(a.bike)
local sent = #Mock.sent
Mock.builtin("playerDisconnect", 1)
assert(not a.bike and CnR.players[1] == nil and #Mock.sent == sent)
-- przejazd drugiego gracza płaci dokładnie raz
Mock.fire(2, "cnr:bike:run")
local t = Mock.now
for i = 2, #cfg.tracks[2].gates - 1 do at(b, 2, i, 500) end
Mock.now = t + cfg.tracks[2].gold * 1000
at(b, 2, #cfg.tracks[2].gates, 0)
Mock.fire(2, "cnr:bike:finish")
assert(paid[2] == cfg.rewards.gold.money and not paid[1] and xp == cfg.rewards.gold.xp)
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(2, "cnr:bike:finish")
assert(paid[2] == cfg.rewards.gold.money)
-- klient: zatrzymanie zasobu w trakcie ładowania nie tworzy auta i zwalnia model
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "client/main")
function CnR.addAction() end
Mock.load("client/bike")
Mock.fire(0, "cnr:bike:go", 2)
Mock.builtin("resourceStop", "cnr")
Mock.run(100)
assert(Client.count(Client.calls, "Game.CreateCar") == 0 and Client.count(Client.calls, "Game.MarkModelAsNoLongerNeeded") == 1)
