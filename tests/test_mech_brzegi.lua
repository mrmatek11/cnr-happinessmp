-- Brzegi mechanika: złe dane, dwóch mechaników, odejście, śmierć i areszt.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_mech")
Mock.load("server/core")
local cfg = Config.mech
local fixed, xp = 0, 0
function CnR.bonus() return 1 end
function CnR.did() end
function CnR.fixTruck() fixed = fixed + 1 end
function CnR.addXp(_, n) xp = xp + n end
function CnR.addMoney(p, n) if p.money + n < 0 then return false end p.money = p.money + n return true end
Mock.load("server/mech")
local function said(id, key, ...) local text, n = CnR.t("pl", key, ...), 0 for _, m in ipairs(Mock.chat) do if m.id == id and m.text == text then n = n + 1 end end return n end
local function fire(id, name, ...) Mock.now = Mock.now + 1000 for _, p in pairs(CnR.players) do CnR.allowTeleport(p, p.pos.x, p.pos.y, p.pos.z) p.onFoot = true end Mock.fire(id, name, ...) end
local function fixes() local n = 0 for _, e in ipairs(Mock.sent) do if e.name == "cnr:mech:fix" then n = n + 1 end end return n end
local m1, m2 = Mock.join(1, "mech", 101.0), Mock.join(2, "mech", 102.0)
local t, t2, t3 = Mock.join(3, "civ", 100.0), Mock.join(4, "civ", 100.0), Mock.join(5, "civ", 100.0)
-- złe dane od gracza: złe ID, liczba argumentów, podszyte potwierdzenie
for _, bad in ipairs({ {}, { -1 }, { 1.5 }, { "5" }, { 5, 5 } }) do fire(m1.id, "cnr:mech:repair", table.unpack(bad)) end
assert(fixes() == 0 and not Mock.log, "złe dane naprawy")
-- dwóch mechaników naraz przy jednym aucie: płaci ostatniemu i tylko raz
fire(3, "cnr:mech:broken", 100.0, 0.0, 0.0)
assert(t.wreck)
Mock.now = Mock.now + cfg.minBroken
fire(1, "cnr:mech:repair", 3)
fire(2, "cnr:mech:repair", 3)
assert(fixes() == 2 and m1.money == 0 and m2.money == 0 and fixed == 0)
local order = Mock.last(3, "cnr:mech:fix")[1]
fire(1, "cnr:mech:fixed", order, 0)
assert(t.wreck and t.wreck.fix and m2.money == 0 and fixed == 0, "obcy nie potwierdza")
fire(3, "cnr:mech:fixed", order, 0)
assert(m2.money == cfg.reward and m1.money == 0 and xp == cfg.xp and fixed == 1)
fire(3, "cnr:mech:fixed", order, 0)
fire(3, "cnr:mech:fixed", order - 1, 0)
assert(m2.money == cfg.reward and fixed == 1, "wypłata dokładnie raz")
-- mechanik wychodzi po przyjęciu zlecenia: auto naprawione, ale bez wypłaty
fire(4, "cnr:mech:broken", 100.0, 0.0, 0.0)
Mock.now = Mock.now + cfg.minBroken
fire(1, "cnr:mech:repair", 4)
Mock.builtin("playerDisconnect", 1)
fire(4, "cnr:mech:fixed", Mock.last(4, "cnr:mech:fix")[1], 0)
assert(m1.money == 0 and fixed == 2 and xp == cfg.xp and said(4, "mech_fixed", "nick1") == 1)
-- śmierć mechanika i areszt właściciela blokują akcje
fire(5, "cnr:mech:broken", 100.0, 0.0, 0.0)
m2.dead = true
fire(2, "cnr:mech:repair", 5)
assert(not t3.wreck.fix and said(2, "not_now") == 1)
m2.dead = false
t3.cooldowns.jail = Mock.now + cfg.callCooldown
fire(5, "cnr:mech:request")
assert(not t3.wreck.called and said(5, "not_now") == 1)
t3.cooldowns.jail = nil
