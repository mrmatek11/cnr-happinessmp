-- Brzegi misji: złe dane, dwóch naraz, śmierć/areszt, wyjście, jedna wypłata; klient sprząta po resourceStop.
local function load(...) Mock.load("shared/config", "shared/missions", "shared/util", "shared/locale", "shared/text_missions", ...) end
Mock.subs = {}; load("server/core", "server/missions"); local cfg, xp, mates = Config.missions, {}, {}
function CnR.bonus() return 1 end; function CnR.sendState() end
function CnR.addXp(p, n) xp[p.id] = (xp[p.id] or 0) + n end; function CnR.mates(p) return mates[p.id] or {} end
local a, b, c, d = Mock.join(1, "civ", 0.0), Mock.join(2, "civ", 0.0), Mock.join(3, "civ", 0.0), Mock.join(4, "civ", 0.0)
local ID, ID2, spot, spot2 = 4, 5, cfg.spots[4], cfg.spots[5]
local function wait(ms) Mock.now = Mock.now + (ms or 1000) end
local function at(pl, s, dx) pl.pos = { x = s.x + (dx or 0), y = s.y, z = s.z, at = Mock.now }; pl.onFoot = true end
local function start(pl, s, id) wait(); pl.cooldowns.mission, pl.stars, pl.dead = nil, 0, false; at(pl, s, 0); Mock.fire(pl.id, "cnr:mission:start", id) end
wait(); Mock.log = nil; for _, bad in ipairs({ 0, #cfg.spots + 1, "4", 4.5 }) do wait(); Mock.fire(1, "cnr:mission:start", bad) end
wait(); Mock.fire(1, "cnr:mission:start", ID, "x"); wait(); Mock.fire(1, "cnr:mission:clear", "x"); wait(); Mock.fire(1, "cnr:mission:peds", { "1" })
assert(not a.mission and not Mock.log, "złe dane od gracza")
-- dwóch naraz na różnych miejscach, każdy płaci raz
start(a, spot, ID); wait(); d.cooldowns.mission, d.stars = nil, 0; at(d, spot2, 0); Mock.fire(d.id, "cnr:mission:start", ID2)
assert(a.mission and d.mission and a.mission ~= d.mission and a.mission.id == ID and d.mission.id == ID2, "dwie misje naraz")
Mock.fire(a.id, "cnr:mission:clear"); Mock.fire(a.id, "cnr:mission:clear"); Mock.fire(d.id, "cnr:mission:clear")
for i = 1, math.max(#spot.enemies, #spot2.enemies) * cfg.perEnemy // 1000 + 1 do at(a, spot, i % 2 * 5); at(d, spot2, i % 2 * 5); Mock.run(1000) end
local pa, pd = math.floor(cfg.pay * #spot.enemies), math.floor(cfg.pay * #spot2.enemies)
assert(not a.mission and not d.mission and a.loot == pa and d.loot == pd and xp[a.id] == cfg.xp * #spot.enemies and xp[d.id] == cfg.xp * #spot2.enemies, "obie wypłacone raz")
wait(); Mock.fire(a.id, "cnr:mission:clear"); Mock.fire(d.id, "cnr:mission:clear"); Mock.run(Config.tick * 3)
assert(a.loot == pa and d.loot == pd and xp[a.id] == cfg.xp * #spot.enemies, "wypłata dokładnie raz")
-- śmierć, areszt i wyjście w trakcie duo kończą obu bez wypłaty i zwalniają miejsce
mates[b.id] = { c }
local function duo() wait(); b.cooldowns.mission, b.stars, c.cooldowns.mission, c.stars, b.dead, c.dead = nil, 0, nil, 0, false, false; at(b, spot, 0); at(c, spot, 0); Mock.fire(b.id, "cnr:mission:start", ID); assert(b.mission and c.mission == b.mission) end
duo(); b.dead = true; CnR.reset(b); b.dead = false; assert(not b.mission and not c.mission and b.loot == 0 and c.loot == 0 and Mock.last(c.id, "cnr:mission:end"), "śmierć przerywa duo bez wypłaty")
duo(); CnR.reset(b); assert(not b.mission and not c.mission and c.loot == 0 and Mock.last(c.id, "cnr:mission:end"), "areszt przerywa duo bez wypłaty")
duo(); Mock.builtin("playerDisconnect", b.id); assert(not c.mission and c.loot == 0 and not CnR.players[b.id] and Mock.last(c.id, "cnr:mission:end"), "wyjście przerywa duo")
wait(cfg.retry + 1000); c.cooldowns.mission, c.stars = nil, 0; at(c, spot, 0); Mock.fire(c.id, "cnr:mission:start", ID)
assert(c.mission and c.mission.members[1] == c, "po wyjściu miejsce wolne")
---------------------------------------------------------------- klient
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
local n, peds, handle, deleted, pos, CID, spotC = Client.natives, {}, 100, 0, nil, 5, nil
local function fresh()
  Client.reset(); load("client/main", "client/ui", "client/missions"); spotC = Config.missions.spots[CID]
  peds, handle, deleted, pos, n = {}, 100, 0, { x = spotC.x, y = spotC.y, z = spotC.z }, Client.natives
  n.HasModelLoaded = function() return true end; n.IsPlayerDead = function() return false end; n.IsPedInCombat = function() return true end
  n.IsCharShooting = function() return false end; n.HasCharBeenDamagedByChar = function() return false end; n.IsCharDead = function() return false end
  n.DoesCharExist = function(ped) return ped == 1 or peds[ped] ~= nil end
  n.CreateChar = function(_, _, x, y, z) handle = handle + 1; peds[handle] = { x = x, y = y, z = z }; return handle end
  n.DeleteChar = function(ped) peds[ped] = nil; deleted = deleted + 1 end
  n.GetCharCoordinates = function(ped) local q = peds[ped] or pos; return q.x + 0.0, q.y + 0.0, q.z + 0.0 end
  n.SetCharCoordinates = function(_, x, y, z) pos = { x = x, y = y, z = z } end
  Mock.builtin("scriptInit"); Client.ready(); CnR.spawned = true
end
fresh(); Mock.fire(0, "cnr:mission:go", CID, 1, 0, 1000); Mock.run(Config.tick * 2)
local alive = 0; for _ in pairs(peds) do alive = alive + 1 end
local added = Client.count(Client.calls, "Game.AddBlipForCoord") + Client.count(Client.calls, "Game.AddBlipForChar")
assert(alive > 0 and alive < #spotC.enemies, "część przeciwników czeka")
Mock.builtin("resourceStop", "cnr")
local left = 0; for _ in pairs(peds) do left = left + 1 end
assert(left == 0 and deleted == alive and Client.count(Client.calls, "Game.MarkModelAsNoLongerNeeded") > 0, "onStop usuwa peds i modele")
assert(Client.count(Client.calls, "Game.RemoveBlip") == added, "onStop usuwa blipy")
Mock.fire(0, "cnr:mission:go", CID, 1, 0, 1000); Mock.run(Config.tick * 2)
assert(Client.count(Client.calls, "Game.CreateChar") == alive, "po stopie nic nie powstaje")
