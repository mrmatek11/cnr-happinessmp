-- Bitwa o sklep: punkty jak na wzgórzu, koło bez gwiazdek, udział właściciela z cudzych napadów.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "shared/text_medic",
  "shared/text_work", "shared/text_director", "server/core")
function CnR.sameParty(a, b) return a ~= b and a.party ~= nil and a.party == b.party end
function CnR.mates(a)
  local list = {}
  for _, p in pairs(CnR.players) do
    if CnR.sameParty(a, p) then list[#list + 1] = p end
  end
  return list
end
function CnR.addMoney(p, delta) p.money = p.money + delta return true end
function CnR.addXp(p, n) p.xp = p.xp + n end
function CnR.sendState() end
function CnR.bonus() return 1 end
function CnR.did() end
function CnR.hotBonus() return 0 end
Mock.load("server/director", "server/police", "server/robbery", "server/medic")
Config.director.perPlayer = 0 -- piąty gracz nie zmienia kwot
local acts = {} -- reżyser losuje, więc bitwę ruszamy wprost
function CnR.addActivity(kind, fits, start, running) acts[kind] = { fits = fits, start = start, running = running } end
Mock.load("server/hill")

local cfg, battle = Config.battle, acts.battle
local a, b, c, d = Mock.join(1, "civ"), Mock.join(2, "civ"), Mock.join(3, "civ"), Mock.join(4, "civ")
local centre, place, placeId

local function put(p, inside) CnR.allowTeleport(p, inside and centre.x or 9000.0, centre.y, centre.z) end
local function play(seconds, ...)
  for _ = 1, seconds do
    local here = {}
    for _, p in ipairs({ ... }) do here[p] = true end
    for _, p in pairs(CnR.players) do
      p.movedAt = Mock.now
      put(p, here[p])
    end
    Mock.run(1000)
  end
end
local function said(p, key, ...)
  local text = CnR.t("pl", key, ...)
  for _, m in ipairs(Mock.chat) do
    if m.id == p.id and m.text == text then return true end
  end
  return false
end
local function start()
  Mock.sent, Mock.chat = {}, {}
  assert(battle.start(Mock.now))
  local e = Mock.last(1, "cnr:event")
  assert(e[1] == "battle" and e[5] == cfg.duration and e[6] == cfg.radius)
  centre = { x = e[2], y = e[3], z = e[4] }
  for id, p in ipairs(Config.places) do
    if p.x == e[2] and p.y == e[3] then place, placeId = p, id end
  end
  assert(Config.robbery.kinds[place.kind] and place.kind ~= "bank" and not place.disabled and not place.inside)
  assert(#Mock.chat == 0, "start ogłasza tylko klient")
  assert(battle.running() and not acts.hill.running())
end
local function finish()
  play(cfg.duration // 1000)
  assert(Mock.last(2, "cnr:event")[5] == 0 and not battle.running())
end
local function reset()
  for _, p in ipairs({ a, b, c, d }) do p.loot, p.xp, p.stars, p.bounty, p.hitBy, p.party = 0, 0, 0, 0, nil, nil end
end
local function hit(x, y)
  Mock.now = Mock.now + Config.wanted.damageCooldown
  x.pos.at, y.pos.at = Mock.now, Mock.now
  Mock.canceled, Mock.source = false, x.id
  Mock.builtin("playerDamage", y.id)
  Mock.source = nil
  assert(not Mock.canceled)
end
local function fire(p, ...)
  Mock.now = Mock.now + Config.defaultCooldown
  if p.pos then p.pos.at = Mock.now end
  Mock.fire(p.id, ...)
end
local function up(p)
  Mock.run(Config.medic.respawnDelay + 1000)
  local h = assert(Mock.last(p.id, "cnr:med:hospital"), "zwykły szpital")
  assert(h[1] == Config.hospital.x)
  fire(p, "cnr:med:up")
  assert(not p.dead and not p.protectUntil)
end
reset()

-- kiedy reżyser może ją ruszyć
assert(battle.fits({ civ = cfg.civs, cop = 0 }) and not battle.fits({ civ = 1, cop = 0 })
  and not battle.fits({ civ = 4, cop = 1 }))

-- w kole bez gwiazdek, poza kołem jak zawsze
start(); reset()
put(a, true); put(b, true); put(c, false)
hit(a, b); hit(b, a)
assert(a.stars == 0 and b.stars == 0)
fire(a, "cnr:crime:report", "shooting")
assert(a.stars == 0, "strzały w kole")
fire(a, "cnr:crime:report", "theft")
assert(a.stars > 0, "kradzież auta to nadal przestępstwo")
a.stars = 0
hit(c, b) -- strzał spoza koła
assert(c.stars > 0, "poza kołem gwiazdki")

-- zabójstwo w kole: ani morderstwo, ani redzone, zwykły szpital
reset(); put(a, true); put(b, true)
hit(a, b)
fire(b, "cnr:med:down")
assert(a.stars == 0 and a.loot == 0 and a.xp == 0 and not b.zoneDeath)
up(b)

-- śmierć w kole też kosztuje łup; gwiazdki znikają dopiero w szpitalu
reset(); put(a, true); put(b, true)
b.stars, b.bounty, b.loot, b.lastCrimeAt = 2, 2, 500, Mock.now
hit(a, b)
fire(b, "cnr:med:down")
assert(b.stars == 2 and b.bounty == 2 and not b.zoneDeath and a.stars == 0 and a.money == 0)
up(b)
assert(b.stars == 0 and b.bounty == 0 and b.loot == 0)
finish()
put(a, true); put(b, true); a.stars, b.stars, a.hitBy, b.hitBy = 0, 0, nil, nil
hit(a, b)
assert(a.stars > 0, "po bitwie koło znika")

-- ekipa i wyjście z niej przed końcem: brak obcego, brak nagrody
reset(); local party = {}
a.party, b.party = party, party
start()
play(cfg.minScore + 5, a, b)
a.party, b.party = nil, nil
finish()
assert(a.loot == 0 and b.loot == 0 and said(a, "battle_nobody"))

-- miejsce wyłączone w trakcie: bez wypłaty
reset(); start()
play(cfg.minScore + 5, a)
play(2, a, b)
place.disabled = true
play(2, a)
assert(not battle.running() and Mock.last(1, "cnr:event")[5] == 0 and a.loot == 0 and said(a, "battle_nobody"))
place.disabled = nil

-- prowadzący wychodzi z gry: wygrywa drugi
reset(); start()
play(cfg.minScore + 20, a)
play(cfg.minScore + 5, b)
play(2, b, a)
Mock.builtin("playerDisconnect", a.id)
finish()
assert(b.loot == cfg.cash[1] and said(c, "battle_winner", b.name))
a = Mock.join(1, "civ"); reset()

-- wygrana: tylko pierwszy dostaje, a potem ma udział z napadów
local function win()
  reset(); start()
  play(cfg.minScore + 20, a)
  play(cfg.minScore + 5, b)
  play(1, a, b)
  finish()
  assert(a.loot == cfg.cash[1] and a.xp == cfg.xp[1] and b.loot == 0)
  assert(said(a, "battle_reward", cfg.cash[1], cfg.own // Config.minute, 10) and said(b, "battle_winner", a.name))
  a.loot = 0
  Mock.now = Mock.now + Config.rewardCooldown
end
win()

-- prawdziwy napad: rabuś ma całość, właściciel dodatek
c.cooldowns = {}
CnR.allowTeleport(c, place.x, place.y, place.z)
Mock.chat = {}
fire(c, "cnr:rob:start", placeId)
assert(c.rob, "napad ruszył")
for _ = 1, Config.robbery.kinds[place.kind].time // 1000 + 2 do
  CnR.allowTeleport(c, place.x, place.y, place.z)
  Mock.run(1000)
end
assert(not c.rob and c.loot >= Config.robbery.kinds[place.kind].min)
assert(a.loot == math.floor(c.loot * cfg.cut) and said(a, "battle_cut", a.loot), "udział " .. a.loot)

-- kto nie płaci udziału
local function cut(p, cash)
  local before = a.loot
  CnR.battleCut(p, placeId, cash or 1000)
  return a.loot - before
end
win()
assert(cut(a) == 0, "własny napad")
a.party, b.party = party, party
assert(cut(b) == 0, "ekipa")
a.party, b.party = nil, nil
a.role = "cop"
assert(cut(b) == 0, "właściciel już nie jest cywilem")
a.role = "civ"
local ip = Player.GetIP
Player.GetIP = function() return "1.1.1.1" end
assert(cut(b) == 0, "to samo IP")
Player.GetIP = ip
CnR.players[a.id] = nil
assert(cut(b) == 0, "właściciel offline")
CnR.players[a.id] = a
assert(cut(b) == math.floor(1000 * cfg.cut))
Mock.now = Mock.now + Config.rewardCooldown
assert(cut(b) == 0, "limit pary")
assert(cut(d, 1000000) == cfg.cap - math.floor(1000 * cfg.cut), "limit na przejęcie")
Mock.now = Mock.now + Config.rewardCooldown
assert(cut(Mock.join(5, "civ")) == 0, "limit wyczerpany")
win()
Mock.now = Mock.now + cfg.own
assert(cut(d) == 0, "własność wygasła")

-- kolega z ekipy z chwili bitwy nie płaci udziału także po wyjściu z niej
reset(); start()
a.party, d.party = party, party
play(cfg.minScore + 5, a)
play(1, a, b)
finish()
a.party, d.party = nil, nil
a.loot = 0
Mock.now = Mock.now + Config.rewardCooldown
assert(cut(d) == 0, "były z ekipy") -- limit pary z d dawno minął
assert(cut(c) > 0)

-- wyjście z gry w trakcie napadu nie daje udziału
Mock.now = Mock.now + Config.pairCooldown
c.cooldowns = {}
win()
CnR.allowTeleport(c, place.x, place.y, place.z)
fire(c, "cnr:rob:start", placeId)
assert(c.rob, "napad ruszył")
for _ = 1, Config.robbery.kinds[place.kind].time * 3 // 4000 do
  CnR.allowTeleport(c, place.x, place.y, place.z)
  Mock.run(1000)
end
assert(c.rob and c.loot > 0)
Mock.builtin("playerDisconnect", c.id)
assert(a.loot == 0)
