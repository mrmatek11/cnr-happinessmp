-- Noc w klubie: godziny, jeden klub na dobę, aktywność, limit rund i taniec u klienta.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_club", "server/core", "server/progress")
function CnR.sendState() end
function CnR.addXp(p, xp) p.xp = p.xp + xp end
function CnR.bonus() return 1 end
Mock.load("server/club")
local cfg = Config.club
assert(cfg.hour + cfg.hours <= 24, "limit jest na dobę")

local a = Mock.join(1, "civ", 0.0)
local function said(key, ...)
  local text, n = CnR.t("pl", key, ...), 0
  for _, c in ipairs(Mock.chat) do if c.id == 1 and c.text == text then n = n + 1 end end
  return n
end
local function count(name)
  local n = 0
  for _, s in ipairs(Mock.sent) do if s.id == 1 and s.name == name then n = n + 1 end end
  return n
end
-- upływ czasu ze świeżą pozycją; still = stoi w miejscu
local function wait(ms, still)
  for _ = 1, ms // 1000 do
    a.pos.at = Mock.now
    if not still then a.movedAt = Mock.now end
    Mock.run(1000)
  end
end
local function send(name) a.pos.at = Mock.now; Mock.fire(1, name) end

wait(2000)
send("cnr:club")
assert(said("club_closed", cfg.hour, cfg.hour + cfg.hours) == 1 and said("club_open", cfg.hour + cfg.hours) == 0)

-- otwarcie i trasa
Mock.hour = cfg.hour
wait(3000)
assert(said("club_open", cfg.hour + cfg.hours) == 1, "jedno ogłoszenie")
send("cnr:club")
local route = Mock.last(1, "cnr:club")
assert(route[4] == true)
local club
for _, place in ipairs(Config.places) do
  if place.kind == "club" and place.x == route[1] and place.y == route[2] then club = place end
end
assert(club)
send("cnr:dance"); assert(said("club_where") == 1 and count("cnr:dance") == 0)

CnR.allowTeleport(a, club.x + 5, club.y, club.z)
wait(2000)
assert(Mock.last(1, "cnr:club")[4] == false, "trasa znika na miejscu")
wait(cfg.every * 2); assert(a.xp == 0, "samo bycie w środku")

send("cnr:dance"); assert(count("cnr:dance") == 1)
send("cnr:dance"); assert(count("cnr:dance") == 1)
wait(cfg.every * 3, true); assert(a.xp < cfg.xp, "stoi: AFK")
wait(cfg.every); assert(a.xp == cfg.xp and said("club_round", cfg.xp, 1, cfg.rounds) == 1)
wait(cfg.every * 2); assert(a.xp == cfg.xp, "jeden taniec to jedna runda")
CnR.clubAction(a); wait(cfg.every); assert(a.xp == 2 * cfg.xp, "zakup przy barze")

for _ = 1, cfg.rounds + 2 do CnR.clubAction(a); wait(cfg.every) end
assert(a.xp == cfg.rounds * cfg.xp and said("club_full", cfg.xp, cfg.rounds, cfg.rounds) == 1, "limit na noc")

-- inny klub: wolno tańczyć, bez nagrody
local b = Mock.join(2, "civ", 0.0)
for _, place in ipairs(Config.places) do
  if place.kind == "club" and not place.disabled and place ~= club then
    CnR.allowTeleport(b, place.x, place.y, place.z)
    break
  end
end
Mock.fire(2, "cnr:dance")
assert(Mock.last(2, "cnr:dance") and not b.clubAct)

Mock.hour = cfg.hour + cfg.hours
a.clubAct, a.clubTime = true, 5000
wait(2000); assert(said("club_over") == 1)
assert(not a.clubAct and not a.clubTime, "taniec nie przechodzi na następną noc")
CnR.clubAction(a); assert(not a.clubAct)
Mock.hour = 12

-- klient: animacja istnieje na liście, wczytuje się i kończy sama
if not DEFS then return end
local anims = assert(io.open(ROOT .. "/docs/ANIMACJE.md", "rb")):read("a")
for _, list in pairs(cfg.dances) do
  for _, dance in ipairs(list) do
    assert(anims:find(("| `%s` | %s |"):format(dance[1], dance[2]), 1, true), dance[1])
  end
end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_club", "client/main", "client/club")
Client.natives.HaveAnimsLoaded = function() return true end
Client.natives.IsCharDead = function() return false end
Client.natives.IsCharInAnyCar = function() return false end
Mock.fire(0, "cnr:dance")
Mock.run(cfg.dance // 2)
local function calls(name) return Client.count(Client.calls, "Game." .. name) end
assert(calls("TaskPlayAnim") == 1 and calls("ClearCharTasks") == 0)
Mock.run(cfg.dance)
assert(calls("ClearCharTasks") == 1 and calls("RemoveAnims") == 1)
Mock.fire(0, "cnr:club", 1, 2, 3, true); assert(calls("SetRoute") == 1)
Mock.fire(0, "cnr:club", 0, 0, 0, false); assert(calls("RemoveBlip") == 1)
Mock.builtin("chatCommand", "/club"); Mock.builtin("chatCommand", "/dance")
assert(Client.count(Client.sent, "cnr:club") == 1 and Client.count(Client.sent, "cnr:dance") == 1)
