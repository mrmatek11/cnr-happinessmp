Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "shared/text_medic",
  "shared/text_redzone", "server/core", "server/director", "server/police", "server/robbery", "server/medic", "server/redzone")

function CnR.addMoney(p, delta)
  if p.money + delta < 0 then return false end
  p.money = p.money + delta
  return true
end
function CnR.addXp(p, n) p.xp = p.xp + n end
function CnR.sendState() end
function CnR.bonus() return 1 end
function CnR.did() end
function CnR.sameParty(a, b) return a ~= b and a.party ~= nil and a.party == b.party end

local cfg = Config.redzone
cfg.places = { 8 }
local centre = Config.places[8]
local where = {} -- id -> {x, y, z}; pozycje przychodzą stale
local function at(p, dx) -- dx metrów od środka
  where[p.id] = { centre.x + (dx or 0), centre.y, centre.z }
  CnR.allowTeleport(p, table.unpack(where[p.id]))
end
local function run(ms)
  repeat
    for id, w in pairs(where) do
      if CnR.players[id] then
        CnR.allowTeleport(CnR.players[id], table.unpack(w))
        CnR.players[id].movedAt = Mock.now
      end
    end
    local step = math.min(ms, 1000)
    Mock.run(step)
    ms = ms - step
  until ms <= 0
end
local function join(id, role, dx)
  local p = Mock.join(id, role)
  at(p, dx)
  return p
end
local function said(p, key, ...)
  local text = CnR.t("pl", key, ...)
  for _, m in ipairs(Mock.chat) do
    if m.id == p.id and m.text == text then return true end
  end
  return false
end
local function count(p, name)
  local n = 0
  for _, e in ipairs(Mock.sent) do
    if e.id == p.id and e.name == name then n = n + 1 end
  end
  return n
end
local function hit(a, b)
  Mock.canceled, Mock.source = false, a.id
  Mock.builtin("playerDamage", b.id)
  Mock.source = nil
  return not Mock.canceled
end
local function die(p)
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(p.id, "cnr:med:down")
end
local function up(p)
  run(cfg.respawn + 500)
  assert(Mock.last(p.id, "cnr:med:hospital"))
  local h = Mock.last(p.id, "cnr:med:hospital")
  where[p.id] = { h[1], h[2], h[3] }
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(p.id, "cnr:med:up")
  assert(not p.dead)
  return h
end
-- świeża walka: ofiara wraca na nogi, limity minęły, obaj w środku
local function revive(p)
  if p.dead then up(p) end
  p.protectUntil = nil
  at(p, 10)
  run(500)
end
local function fresh() Mock.now = Mock.now + Config.pairCooldown; run(500) end

-- start: brak policji, dwóch cywilów, dopiero po cfg.quiet -------------
local a = join(1, "civ", 0)
run(cfg.quiet + 2000)
assert(not said(a, "rz_open"), "jeden cywil to za mało")
local cop = join(9, "cop", 1000)
local b = join(2, "civ", 10)
run(cfg.quiet + 2000)
assert(not said(a, "rz_open"), "jest policjant")
cop.role = "med"
run(cfg.quiet - 2000)
assert(not said(a, "rz_open"), "za wcześnie po zejściu policji")
run(5000)
assert(said(a, "rz_open") and said(a, "rz_in") and a.inZone and b.inZone)
local e = Mock.last(1, "cnr:redzone")
assert(e[1] == centre.x and e[4] == cfg.radius and e[5] > 0 and e[6] == true)
assert(Mock.last(9, "cnr:redzone")[6] == false, "medyk widzi koło, ale nie jest w strefie")

-- broń raz
local gun = Config.weapons[cfg.gun.weapon]
assert(count(a, "cnr:weapon:give") == 1 and Mock.last(1, "cnr:weapon:give")[1] == gun.id)
at(a, 500) run(500)
assert(said(a, "rz_out") and not a.inZone and Mock.last(1, "cnr:redzone")[6] == false)
at(a, 0) run(500)
assert(a.inZone and count(a, "cnr:weapon:give") == 1)

-- spóźniony gracz
local c, d, f = join(3, "civ", 20), join(4, "civ", 30), join(5, "civ", 40)
run(cfg.broadcast + 500)
assert(c.inZone and Mock.last(3, "cnr:redzone")[5] > 0)

-- oboje w środku: bez gwiazdek, także oddanie i zgłoszenia klienta -----
assert(hit(a, b) and hit(b, a) and a.stars == 0 and b.stars == 0)
for _, kind in ipairs({ "shooting", "assault" }) do
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(1, "cnr:crime:report", kind)
end
assert(a.stars == 0)
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:crime:report", "theft")
assert(a.stars > 0, "kradzież auta się liczy")
CnR.clearStars(a, true)

-- na zewnątrz i przez granicę: zwykłe zasady
at(a, 500)
assert(hit(a, b) and a.stars > 0, "z zewnątrz do środka")
CnR.clearStars(a, true)
a.cooldowns.damage, b.hitBy = nil, nil
assert(hit(b, a) and b.stars > 0, "ze środka na zewnątrz")
CnR.clearStars(b, true)
a.hitBy, b.hitBy, b.cooldowns.damage = nil, nil, nil
at(a, 0) run(500)
assert(hit(a, b) and a.stars == 0)
-- walka w strefie nie daje "obrony" na zewnątrz
at(a, 500) at(b, 510)
b.cooldowns.damage = nil
assert(hit(b, a) and b.stars > 0)
CnR.clearStars(b, true)
at(a, 0) at(b, 10) run(500)
a.hitBy, b.hitBy = nil, nil

-- ekipa nadal się nie rani
a.party, b.party = {}, nil
b.party = a.party
assert(not hit(a, b))
a.party, b.party = nil, nil

-- zabójstwo: kasa do ręki, XP, bez morderstwa --------------------------
a.loot, a.xp = 100, 0
assert(hit(a, b))
die(b)
assert(a.stars == 0 and a.loot == 100 + cfg.cash and a.zoneCash == cfg.cash and a.xp == cfg.xp and a.zoneStreak == 1)
-- strzał w leżącego nic nie daje
assert(hit(c, b) and c.loot == 0)

-- śmierć w strefie bez gwiazdek: bez rachunku, łup z napadu zostaje
b.money, b.loot = 1000, 70
b.zoneCash = 0
local h = up(b)
assert(b.money == 1000 and b.loot == 70)
local real = false
for _, place in ipairs(Config.places) do
  if place.x == h[1] and place.y == h[2] and place.z == h[3] then
    real = math.abs(CnR.distance(centre, place) - cfg.radius) <= cfg.edge or place == centre
  end
end
assert(real, "wstanie w prawdziwym miejscu przy strefie")

-- ochrona po wstaniu: kończy ją własne trafienie albo czas
at(b, 10) run(500)
assert(not hit(a, b))
assert(hit(b, c) and hit(a, b), "atak kończy ochronę")
die(b) up(b) at(b, 10)
run(cfg.protect + 500)
assert(hit(a, b))
b.hitBy, c.hitBy = nil, nil

-- limit pary: drugi raz ten sam nie płaci
revive(b)
local loot = a.loot
assert(hit(a, b)) die(b)
assert(a.loot == loot and a.zoneStreak == 1 and a.stars == 0 and said(a, "rz_no_reward", b.name))
up(b)

-- to samo IP (drugie konto) nie płaci
local ip = Player.GetIP
Player.GetIP = function() return "1.2.3.4" end
revive(c)
assert(hit(a, c)) die(c)
assert(a.loot == loot and a.zoneStreak == 1)
Player.GetIP = ip
up(c)

-- seria 3 daje mnożnik i lidera
local function kill(killer, victim)
  revive(victim)
  victim.hitBy = nil
  Mock.now = Mock.now + Config.rewardCooldown
  run(500)
  local before = killer.loot
  assert(hit(killer, victim))
  die(victim)
  return killer.loot - before
end
fresh()
assert(kill(a, c) == cfg.cash)
assert(kill(a, d) == math.floor(cfg.cash * cfg.streaks[1][2]))
assert(a.zoneStreak == 3 and said(f, "rz_streak", a.name, 3) and said(f, "rz_leader", a.name, 3, cfg.bounty))

-- /redzone: czas, odległość, pierwsza trójka
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:redzone:info", "chat")
assert(said(a, "rz_top", 1, a.name, 3))
Mock.now = Mock.now + Config.defaultCooldown
local lines = #Mock.chat
Mock.fire(1, "cnr:redzone:info", "menu")
local ui = Mock.last(1, "cnr:ui")
assert(ui[1] == "redzones" and ui[2].top[1].name == a.name and ui[2].top[1].kills == 3 and #Mock.chat == lines)
assert(#ui[2].always == #cfg.always and ui[2].always[1].key == cfg.always[1].key)

-- nagroda za lidera; po śmierci lider traci serię i kasę ze strefy, nie resztę łupu
local zoneCash = a.zoneCash
loot = a.loot
up(d)
assert(kill(f, a) == cfg.cash + cfg.bounty)
assert(a.loot == loot - zoneCash and not a.zoneStreak and not a.zoneCash)
up(a)

-- wyjście z gry pod ostrzałem zabiera kasę ze strefy, spokojne nie
local oldLoot = a.loot
a.inZone, a.leaving = a.inZone or {}, true
for _, case in ipairs({ { 100, 200 }, { Config.wanted.killWindow + 1, 500 } }) do
  a.loot, a.zoneCash, a.hitBy = 500, 300, { by = f, at = Mock.now - case[1], zone = true }
  CnR.reset(a)
  assert(a.loot == case[2], a.loot)
end
a.loot, a.zoneCash, a.hitBy, a.leaving = oldLoot, nil, nil, nil

-- poszukiwany ginie normalnie: szpital, rachunek, cały łup -------------
revive(a)
a.stars, a.bounty, a.money, a.loot, a.zoneCash = 2, 0, 500, 300, 100
a.lastCrimeAt = Mock.now
die(a)
assert(not a.zoneDeath and a.stars == 2)
run(Config.medic.respawnDelay + 500)
h = Mock.last(1, "cnr:med:hospital")
assert(h[1] == Config.hospital.x and a.money == 490 and a.loot == 0)
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:med:up")
assert(not a.protectUntil or a.protectUntil < Mock.now + 1)
CnR.clearStars(a, true)

-- Stary termin nie odbiera odrodzenia w strefie.
revive(a)
a.cooldowns.jail = Mock.now + 1000
assert(CnR.redzoneDeath(a))
a.cooldowns.jail = nil

-- policjant na służbie: ostrzeżenie, zamknięcie po cfg.closing ----------
revive(b) revive(c)
cop.role = "cop"
where[9] = { centre.x + 1000, centre.y, centre.z }
run(1000)
assert(said(a, "rz_cops", cfg.closing // 1000))
assert(hit(a, b) and a.stars == 0, "do zamknięcia zasady trwają")
run(cfg.closing)
assert(said(a, "rz_closed") and not a.inZone and Mock.last(1, "cnr:redzone")[5] == 0)
b.hitBy, a.hitBy, a.cooldowns.damage = nil, nil, nil
assert(hit(a, b) and a.stars > 0)
CnR.clearStars(a, true)
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:redzone:info", "chat")
assert(said(a, "rz_none"))

-- za mało cywilów też zamyka
cop.role = "med"
run(cfg.quiet + 2000)
assert(a.inZone)
local opened = #Mock.chat
for _, p in ipairs({ b, c, d, f }) do p.role = "med" end
run(cfg.closing + 1000)
assert(said(a, "rz_few", cfg.closing // 1000) and not a.inZone and #Mock.chat > opened)

-- stała strefa: działa przy policji i bez strefy ruchomej, wstaje się na jej punktach
do
  for _, p in pairs(CnR.players) do if p.dead then up(p) end end
  local z = cfg.always[1]
  local guard = join(21, "cop", 1000)
  local x, y = join(22, "civ"), join(23, "civ")
  for _, p in ipairs({ x, y }) do where[p.id] = { z.x, z.y, z.z } end
  run(cfg.closing + 3000)
  fresh()
  x.protectUntil, y.protectUntil = nil, nil
  assert(guard.role == "cop" and CnR.inRedzone(x) and x.inZone.place == z and not CnR.inRedzone(guard))
  assert(hit(x, y))
  die(y)
  assert(x.stars == 0 and y.dead, "bez gwiazdek przy policji")
  local spot, h = false, up(y)
  for _, p in ipairs(z.up) do
    if p.x == h[1] and p.y == h[2] then spot = true end
    assert(CnR.distance(p, z) <= z.radius)
  end
  assert(spot, "wstanie na punkcie strefy")
end

-- stałe strefy nie nachodzą na strefę bezpieczną, bazę, szpitale ani tereny gangów
do
  local base, hospitals = nil, {}
  for _, place in ipairs(Config.places) do
    if place.kind == "base" then base = place end
    if place.kind == "hospital" then hospitals[#hospitals + 1] = place end
  end
  for _, z in ipairs(cfg.always) do
    assert(CnR.distance(z, Config.safezone) > z.radius + Config.safezone.radius, z.key)
    assert(CnR.distance(z, base) > z.radius + Config.baseRadius, z.key)
    assert(CnR.distance(z, Config.hospital) > z.radius, z.key)
    for _, h in ipairs(hospitals) do assert(CnR.distance(z, h) > z.radius, z.key) end
    for _, id in ipairs(Config.gang.turf.places) do
      assert(CnR.distance(z, Config.places[id]) > z.radius + Config.gang.turf.radius, z.key)
    end
  end
end
