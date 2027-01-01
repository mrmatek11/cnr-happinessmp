Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "shared/text_work", "server/core")

-- atrapy modułów danych i medyka
function CnR.sendState() end
function CnR.addMoney(p, delta) p.money = p.money + delta; return true end
function CnR.addXp(p, amount) p.xp = p.xp + amount end
function CnR.setDead(p, dead) p.dead = dead end
local arrestBonus = 1
function CnR.bonus(_, kind) return kind == "arrest" and arrestBonus or 1 end
function CnR.hotBonus() return 0 end
local did = {}
function CnR.did(p, kind) did[p.id .. kind] = (did[p.id .. kind] or 0) + 1 end
local party = {}
function CnR.sameParty(a, b) return party[a] ~= nil and party[a] == party[b] end

Mock.load("server/police", "server/robbery")

-- config: żadne przestępstwo nie wychodzi poza listę poziomów
local top = #Config.wanted.levels
assert(top == 6 and Config.hunt.stars == 5)
local reachesTop = { attackCop = true, murder = true, convoy = true, bank = true }
for _, list in ipairs({ Config.crimes, Config.robbery.kinds }) do
  for name, crime in pairs(list) do
    assert((crime.stars[2] == top) == (reachesTop[name] == true), name)
    assert(crime.stars[1] >= 1 and crime.stars[1] <= crime.stars[2] and crime.stars[2] <= top, name)
  end
end
assert(Config.police.bounty > Config.hunt.bounty and Config.hunt.bounty > Config.police.killBounty, "areszt płaci najlepiej")
-- Warsztat mechanika należy do bazy: nie jest celem napadów ani zdarzeń.
local workshop = Config.places[44]
assert(workshop.kind == "garage" and workshop.atBase and workshop.npc and workshop.npc.kind == "garage")
assert(#CnR.placesWhere(function(place) return place == workshop end) == 0, "warsztat przy bazie poza napadami")

local used = {}
local function place(kind)
  for id, p in ipairs(Config.places) do
    if p.kind == kind and not used[id] then
      used[id] = true
      return id, p
    end
  end
  error("brak miejsca " .. kind)
end

local function send(p, x, y, z, onFoot)
  if type(x) == "table" then x, y, z = x.x, x.y, x.z end
  CnR.allowTeleport(p, x, y, z)
  p.speed, p.onFoot = 0, onFoot ~= false
end

-- upływ czasu z żywymi pozycjami wszystkich graczy
local function run(ms)
  while ms > 0 do
    local step = math.min(ms, 1000)
    for _, p in pairs(CnR.players) do
      if p.pos and not p.silent then p.pos.at = Mock.now end
    end
    Mock.run(step)
    ms = ms - step
  end
end

local function said(p, key, ...)
  local text = CnR.t("pl", key, ...)
  for _, c in ipairs(Mock.chat) do
    if c.id == p.id and c.text == text then return true end
  end
end

local function count(id, name)
  local n = 0
  for _, s in ipairs(Mock.sent) do if s.id == id and s.name == name then n = n + 1 end end
  return n
end

local function reset(...)
  for _, p in ipairs({ ... }) do CnR.reset(p); CnR.players[p.id] = nil end
  Mock.chat, Mock.sent = {}, {}
end

local function rob(p, id) run(600); Mock.fire(p.id, "cnr:rob:start", id) end
local function arrest(cop, target) run(600); Mock.fire(cop.id, "cnr:arrest:start", target) end
local function ticket(cop, target) run(600); Mock.fire(cop.id, "cnr:ticket:give", target) end
local function crime(stars) return { stars = { stars, top } } end

-- Jeden sprzedawca na napad, także gdy wspólnik dołącza później.
do
  local id, spot = place("guns")
  local a, b, outsider = Mock.join(41, "civ"), Mock.join(42, "civ"), Mock.join(43, "civ")
  send(a, spot); send(b, spot); send(outsider, spot)
  Mock.fire(a.id, "cnr:dev:clerk", id)
  local first = Mock.last(a.id, "cnr:rob")
  assert(first[4] == Config.clerk.delay)
  local function report(p, token) Mock.fire(p.id, "cnr:clerk:dead", token) end
  report(a, first[3])
  assert(not a.rob.clerk.dead, "przed obroną")
  rob(b, id)
  local second = Mock.last(b.id, "cnr:rob")
  assert(second[3] == first[3] and second[4] == first[4] - 600)
  run(Config.clerk.delay)
  report(outsider, first[3])
  a.pos.at = Mock.now - Config.pos.maxAge - 1
  report(a, first[3])
  run(600)
  report(a, first[3] + 1)
  send(b, spot.x + 100, spot.y, spot.z)
  report(b, first[3])
  send(b, spot)
  assert(not a.rob.clerk.dead and outsider.stars == 0)
  run(600)
  local stars, bounty, loot = a.stars, a.bounty, a.loot
  report(a, first[3])
  report(b, first[3])
  run(600)
  report(a, first[3])
  assert(a.rob and a.loot > loot and a.stars == stars + 1 and a.bounty == bounty)
  assert(b.stars == stars and Mock.last(b.id, "cnr:clerk:down")[1] == first[3])
  rob(outsider, id)
  assert(Mock.last(outsider.id, "cnr:rob")[5], "zabity nie wraca dla nowego wspólnika")
  reset(a, b, outsider)
end

-- napad: odmowy ----------------------------------------------------------
local civ, cop, pal = Mock.join(1, "civ"), Mock.join(2, "cop"), Mock.join(3, "civ")
send(cop, 9000, 0, 0); send(pal, 8000, 0, 0)
local food, at = place("food")
local bank, bankAt = place("bank")
local hospital = place("hospital")

send(civ, at.x + 50, at.y, at.z)
rob(civ, food)
assert(not civ.rob and said(civ, "too_far"))
send(civ, at)
rob(cop, food)
assert(not cop.rob, "policjant nie rabuje")
rob(civ, hospital)
assert(not civ.rob and said(civ, "police_rob_nothing"))
civ.job = {}
rob(civ, food)
assert(not civ.rob and said(civ, "job_busy"), "odmowa mówi, jak zakończyć pracę")
for _, lang in ipairs({ "pl", "en" }) do
  assert(CnR.t(lang, "job_busy"):find(lang == "pl" and "M > Praca" or "M > Work", 1, true), lang)
end
civ.job = nil
send(civ, bankAt)
rob(civ, bank)
assert(not civ.rob and said(civ, "police_rob_closed"))

-- cały napad: łup rośnie do pełnego
send(civ, at)
rob(civ, food)
assert(civ.rob and civ.stars == 2 and civ.bounty == 2)
assert(Mock.last(2, "cnr:alarm")[2] == true and Mock.last(1, "cnr:rob")[2] == 30000)
local total = civ.rob.total
run(15000)
Mock.fire(civ.id, "cnr:clerk:dead", civ.rob.clerk.id)
assert(not civ.rob.clerk.dead and civ.stars == 2, "bezbronny")
assert(math.abs(civ.loot - total / 2) < total * 0.02, "połowa czasu, połowa łupu")
run(16000)
assert(not civ.rob and civ.loot == total and total >= 200 and total <= 400 and civ.xp == 20 and civ.money == 0)
assert(Mock.last(2, "cnr:alarm")[2] == false and said(civ, "police_rob_done", total))
rob(civ, food)
assert(not civ.rob and said(civ, "police_rob_empty"), "miejsce odpoczywa")

-- gwiazdki spadają tylko z dala od policji i od miejsca napadu, ze świeżą pozycją
run(90000)
assert(civ.stars == 2 and civ.loot == total, "stoi na miejscu przestępstwa")
send(civ, at.x + 1000, at.y, at.z)
send(cop, at.x + 1100, at.y, at.z)
run(3000)
assert(civ.stars == 2 and CnR.inChase(civ) and CnR.inChase(cop) and not Mock.last(1, "cnr:escape"))
send(cop, 9000, 0, 0)
run(Config.wanted.decayTime - 5000)
assert(civ.stars == 2 and Mock.last(1, "cnr:escape")[1] == Config.wanted.decayTime)
-- zobaczenie przez policjanta, trafienie z daleka i nowe przestępstwo zaczynają liczenie od nowa
send(cop, at.x + 1100, at.y, at.z); run(500)
assert(Mock.last(1, "cnr:escape")[1] == 0 and count(1, "cnr:escape") == 2)
send(cop, 9000, 0, 0); run(Config.wanted.decayTime - 5000)
civ.stars = 3; Mock.source = cop.id; Mock.builtin("playerDamage", civ.id); civ.stars, civ.hitBy = 2, nil
run(6000)
assert(civ.stars == 2 and count(1, "cnr:escape") == 5, "trafiony")
run(Config.wanted.decayTime - 10000)
civ.lastCrimeAt = Mock.now
run(6000)
assert(civ.stars == 2 and count(1, "cnr:escape") == 6, "nowe przestępstwo")
civ.silent, civ.pos.at = true, Mock.now - 6000
Mock.run(2000)
assert(civ.stars == 2, "stara pozycja")
local stale = Mock.last(2, "cnr:wanted")
assert(stale[3] == 2 and stale[4] == false and stale[5] == 0 and stale[6] == 0, "policja nie dostaje starej pozycji")
civ.silent = false
run(1000)
assert(civ.stars == 2 and Mock.last(1, "cnr:escape")[1] > 0)
run(2000)
assert(Mock.last(2, "cnr:wanted")[4] == true, "świeża pozycja wraca")
run(Config.wanted.decayTime)
assert(civ.stars == 1 and civ.bounty == 1 and Mock.last(1, "cnr:escape")[1] == Config.wanted.decayTime)
run(61000)
assert(Mock.last(1, "cnr:escape")[1] == 0)
assert(civ.stars == 0 and civ.loot == total and civ.money == 0, "gotówka zostaje w ręku")
assert(did["1rob"] == 1 and did["1escape"] == 1 and Mock.ui(1, "rob"))
assert(Mock.last(1, "cnr:loot:route"), "trasa do wpłaty")
assert(said(civ, "police_got_away", total) and Mock.last(2, "cnr:wanted")[3] == 0 and not CnR.inChase(cop))
civ.loot = 0

-- wcześniejsza ucieczka: część łupu, a miejsce odpoczywa krócej
local shop, shopAt = place("shop")
send(civ, shopAt)
rob(civ, shop)
total = civ.rob.total
run(10000)
send(civ, shopAt.x + 500, shopAt.y, shopAt.z)
run(500)
assert(not civ.rob and math.abs(civ.loot - total / 3) < total * 0.02 and Mock.last(1, "cnr:rob")[2] == 0)
send(pal, shopAt)
run(100000)
rob(pal, shop)
assert(not pal.rob and said(pal, "police_rob_empty"))
run(110000)

-- wspólnik: własny łup o partnerBonus większy, trzeci się nie zmieści
civ.loot = 0
send(civ, shopAt)
local percent = math.floor(Config.robbery.partnerBonus * 100)
rob(civ, shop)
assert(said(pal, "police_rob_join", "nick1", percent) and not said(civ, "police_rob_join", "nick1", percent))
assert(not said(cop, "police_rob_join", "nick1", percent), "policjant nie dostaje zaproszenia")
rob(pal, shop)
assert(civ.rob and pal.rob and said(civ, "police_partner", "nick3"))
assert(not said(civ, "police_rob_join", "nick3", percent), "zaprasza tylko pierwszy")
local third = Mock.join(4, "civ")
send(third, shopAt)
local limit = Config.robbery.robbers
Config.robbery.robbers = 2
rob(third, shop)
assert(not third.rob)
Config.robbery.robbers = limit
local solo = pal.rob.total
total = civ.rob.total
run(29000)
assert(pal.rob and Mock.last(2, "cnr:alarm")[2] == true)
run(3000)
assert(not civ.rob and not pal.rob and Mock.last(2, "cnr:alarm")[2] == false)
assert(civ.loot > total * 1.2 and civ.loot <= total * 1.25 + 1 and pal.loot > solo * 1.2)
rob(third, shop)
assert(not third.rob, "nie da się dołączać bez końca")

-- wspólnik na chwilę nie skraca przerwy po całym napadzie
run(61000)
local garage, garageAt = place("garage")
send(civ, garageAt); send(pal, garageAt)
rob(civ, garage)
run(38000)
rob(pal, garage)
assert(pal.rob)
run(3000)
send(pal, 8000, 0, 0)
run(100000)
assert(not civ.rob and not pal.rob)
send(third, garageAt)
rob(third, garage)
assert(not third.rob, "przerwa po całym napadzie")

-- śmierć kończy napad; cooldown gracza
run(61000)
local food2, at2 = place("food")
send(civ, at2)
rob(civ, food2)
assert(civ.rob, "po przerwie gracza")
civ.dead = true
CnR.reset(civ)
civ.dead = false
assert(not civ.rob)
rob(civ, food2)
assert(not civ.rob and said(civ, "wait"))
reset(civ, cop, pal, third)

-- przestępstwa: minimum i maksimum, zgłoszenia klienta bez bounty --------
civ, cop, pal = Mock.join(5, "civ", 0.0), Mock.join(6, "cop", 0.0), Mock.join(7, "civ", 0.0)
Mock.fire(5, "cnr:crime:report", "shooting")
Mock.fire(5, "cnr:crime:report", "assault")
Mock.fire(5, "cnr:crime:report", "shooting")
assert(civ.stars == 1 and civ.bounty == 0 and civ.money == 0, "strzał i pobicie naraz to jedna gwiazdka")
run(21000)
Mock.fire(5, "cnr:crime:report", "assault")
assert(civ.stars == 1, "wspólna przerwa")
civ.cooldowns["crime:report"] = nil
Mock.fire(5, "cnr:crime:report", "assault")
assert(civ.stars == 2)
civ.cooldowns["crime:report"] = nil
Mock.fire(5, "cnr:crime:report", "shooting")
assert(civ.stars == 2, "powyżej maksimum nic nie dodaje")
Mock.fire(5, "cnr:crime:report", "murder")
assert(civ.stars == 2, "tego klient nie zgłasza")
Mock.fire(5, "cnr:crime:report", "theft")
civ.cooldowns["crime:report"] = nil
Mock.fire(5, "cnr:crime:report", "theft")
assert(civ.stars == 2 and civ.bounty == 0)
CnR.addCrime(civ, Config.crimes.convoy, false)
CnR.addCrime(civ, Config.crimes.convoy, true)
assert(civ.stars == 4 and civ.bounty == 1)

-- pozycję zna policja; od hunt.stars każdy, razem z kwotą za zabicie
run(2500)
assert(Mock.last(6, "cnr:wanted")[4] == true and Mock.last(7, "cnr:wanted")[4] == false)
assert(Mock.last(7, "cnr:wanted")[8] == 0)
assert(Mock.last(7, "cnr:wanted")[3] == 4 and Mock.last(5, "cnr:wanted")[4] == false)
-- każdy jest na mapie: poszukiwany w kolorze gwiazdek, reszta w kolorze roli, bez zmiany `visible`
local seen, spot = {}, {}
for _, e in ipairs(Mock.sent) do
  if e.name == "cnr:wanted" and e.id == 7 then seen[e.args[1]], spot[e.args[1]] = e.args[10], e.args end
end
assert(seen[5] == Config.wanted.levels[4].colour and seen[6] == Config.playerColours.cop and spot[6][4] == false)
assert(spot[6][5] ~= 0 or spot[6][6] ~= 0 or spot[6][7] ~= 0 or cop.pos.x == 0, "pozycja razem z kolorem")
assert(not seen[7], "siebie nie widać")
CnR.addCrime(civ, Config.crimes.convoy, true)
assert(civ.stars == 5 and civ.bounty == 2 and Mock.last(7, "cnr:wanted")[4] == true)
assert(said(pal, "police_hunted", "nick5", 2 * Config.hunt.bounty))
assert(Mock.last(6, "cnr:wanted")[9] == 2 * Config.hunt.bounty)
assert(Mock.last(7, "cnr:wanted")[8] == 2 * Config.hunt.bounty and Mock.last(6, "cnr:wanted")[8] == 450)
reset(civ, cop, pal)

-- obrażenia: kto kogo może -----------------------------------------------
civ, cop = Mock.join(8, "civ", 0.0), Mock.join(9, "cop", 0.0)
local other, med, guest = Mock.join(10, "civ", 0.0), Mock.join(11, "med", 0.0), Mock.join(12, "civ", 0.0)
guest.account = nil
local function hit(a, b)
  Mock.canceled, Mock.source = false, a.id
  Mock.builtin("playerDamage", b.id, 7, 0, false, 0)
  Mock.source = nil
  return Mock.canceled
end
med.role = "mech"
assert(hit(med, civ), "mechanik jak medyk")
med.role = "med"
Mock.now = Mock.now + 1000
assert(hit(cop, civ) and hit(med, civ) and hit(guest, civ) and hit(civ, guest))
assert(not hit(civ, other) and civ.stars == 2 and civ.bounty == 2 and hit(cop, civ), "2 gwiazdki: tylko areszt")
assert(not hit(other, civ) and other.stars == 0, "obrona")
assert(not hit(civ, other) and civ.stars == 2, "cooldown")
run(21000)
assert(not hit(civ, other) and civ.stars == 3, "obrona ofiary nie usprawiedliwia napastnika")
assert(not hit(cop, civ) and hit(med, civ), "od 3 gwiazdek policja strzela, medyk nie")
run(21000)
assert(not hit(civ, cop) and civ.stars == 4, "strzał do policjanta to nie obrona")
run(31000)
assert(not hit(other, civ) and other.stars == 2, "po czasie to już atak, choć cel jest poszukiwany")
CnR.clearStars(other, false)
assert(civ.stars == 4 and hit(med, civ), "przy 4 gwiazdkach medyk nie poluje")
CnR.addCrime(civ, Config.crimes.attackCop, true)
run(11000)
assert(not hit(other, civ) and other.stars == 0 and not hit(med, civ), "na 5 gwiazdek polują wszyscy")
civ.cooldowns.jail = Mock.now + 1000
assert(not hit(other, civ), "stary termin nie chroni")
Mock.source, Mock.canceled = 99, false; Mock.builtin("playerDamage", 8, 7, 0, false, 0); Mock.source = nil
assert(Mock.canceled, "klient bez cnr:join nie rani")
reset(civ, cop, other, med, guest)

-- ekipa: bez obrażeń, bez gwiazdek i bez nagród za swoich
civ, cop, other = Mock.join(30, "civ", 0.0), Mock.join(31, "cop", 0.0), Mock.join(32, "civ", 0.0)
party = { [civ] = 1, [cop] = 1, [other] = 1 }
assert(hit(civ, other) and civ.stars == 0)
CnR.addCrime(civ, crime(top), true)
assert(hit(cop, civ))
arrest(cop, 30)
run(3500)
assert(civ.stars == 0 and cop.money == 0 and not did["31arrest"])
party = {}
reset(civ, cop, other)

-- zabicie: nagroda za głowę, morderstwo, limit pary ------------------------
civ, cop, other = Mock.join(13, "civ", 0.0), Mock.join(14, "cop", 0.0), Mock.join(15, "civ", 0.0)
local function die(p) p.dead = true; CnR.killed(p); CnR.reset(p); p.dead = false end
CnR.addCrime(civ, crime(3), true)
civ.loot = 900
die(civ)
assert(civ.stars == 3 and civ.loot == 900, "sam zginął: gwiazdki zostają")
hit(cop, civ); die(civ)
assert(civ.stars == 0 and civ.loot == 0 and cop.money == 3 * Config.police.killBounty)
CnR.addCrime(civ, crime(top), true)
hit(other, civ); run(16000); die(civ)
assert(civ.stars == top and other.money == 0, "trafienie było za dawno")
hit(other, civ); die(civ)
assert(civ.stars == 0 and other.money == top * Config.hunt.bounty and other.stars == 0)
CnR.addCrime(civ, crime(top), true)
run(31000)
hit(other, civ); die(civ)
assert(civ.stars == 0 and other.money == top * Config.hunt.bounty, "limit pary")
run(31000)
CnR.addCrime(civ, crime(top), true)
civ.dead, other.money = true, 0
CnR.killed(civ); CnR.reset(civ)
other.account = 99 -- inna para
hit(other, civ)
assert(civ.stars == 0 and other.money == top * Config.hunt.bounty, "śmierć zgłoszona przed strzałem nie chroni")
civ.dead = false
run(31000)
hit(other, civ); die(civ)
assert(other.stars == 3, "zabicie niewinnego to morderstwo")
reset(civ, cop, other)

-- Ranny policjant nie prowadzi pościgu. Mandat po zejściu ze służby nie daje XP.
civ, cop = Mock.join(60, "civ", 0.0), Mock.join(61, "cop", 0.0)
cop.dead = true
assert(not CnR.copNear(civ))
cop.dead = false
assert(CnR.copNear(civ))
CnR.addCrime(civ, Config.crimes.shooting, false)
ticket(cop, civ.id)
assert(civ.ticket)
cop.role, civ.money = "med", 150
Mock.fire(civ.id, "cnr:ticket:pay")
assert(civ.stars == 0 and cop.xp == 0)
reset(civ, cop)

-- mandat -------------------------------------------------------------------
civ, cop = Mock.join(16, "civ", 0.0), Mock.join(17, "cop", 0.0)
civ.money, civ.loot = 1000, 70
ticket(cop, 16); assert(said(cop, "police_not_wanted"))
CnR.addCrime(civ, Config.crimes.shooting, false)
arrest(cop, 16); assert(said(cop, "police_ticket_only") and count(17, "cnr:arrest") == 0)
Mock.fire(16, "cnr:ticket:pay"); assert(civ.stars == 1 and said(civ, "police_no_ticket"))
ticket(cop, 16)
local addMoney = CnR.addMoney
CnR.addMoney = function() return false end
Mock.fire(16, "cnr:ticket:pay")
assert(civ.stars == 1 and civ.ticket and civ.money == 1000 and civ.loot == 70 and cop.xp == 0, "nieudany zapis nie kasuje mandatu")
assert(said(civ, "payment_failed"))
CnR.addMoney = addMoney
run(600)
Mock.fire(16, "cnr:ticket:pay")
assert(civ.stars == 0 and civ.money == 1000 - Config.police.fine and civ.loot == 70)
assert(cop.money == 0 and cop.xp == Config.police.ticketXp, "grzywna nie jest przelewem")
CnR.addCrime(civ, Config.crimes.shooting, false)
ticket(cop, 16)
run(Config.police.ticketTime + 500)
assert(civ.stars == 2 and not civ.ticket and said(civ, "police_ticket_ignored"))
ticket(cop, 16); assert(said(cop, "police_use_arrest"))
CnR.clearStars(civ, true)
civ.money, civ.loot = 50, 99
CnR.addCrime(civ, Config.crimes.shooting, false)
ticket(cop, 16)
Mock.fire(16, "cnr:ticket:pay")
assert(civ.money == 50 and civ.loot == 99 and civ.ticket and said(civ, "police_short", 150))
Mock.now = civ.ticket.endsAt
civ.loot = 100
Mock.fire(16, "cnr:ticket:pay")
assert(civ.money == 50 and civ.loot == 100 and not civ.ticket and civ.stars == 2)
CnR.clearStars(civ, true)
civ.money, civ.loot = 50, 500
CnR.addCrime(civ, Config.crimes.shooting, false)
ticket(cop, 16)
civ.dead = true
Mock.fire(16, "cnr:ticket:pay")
civ.dead = false
assert(civ.stars == 0 and civ.money == 0 and civ.loot == 500 - (Config.police.fine - 50), "reszta z ręki")
CnR.addCrime(civ, Config.crimes.shooting, false)
ticket(cop, 16)
civ.dead = true
CnR.reset(civ)
run(Config.police.ticketTime + 500)
assert(civ.stars == 2, "ranny też musi zapłacić")
reset(civ, cop)

-- areszt ---------------------------------------------------------------------
civ, cop, other = Mock.join(18, "civ", 0.0), Mock.join(19, "cop", 0.0), Mock.join(20, "cop", 0.0)
arrest(cop, 99); assert(said(cop, "no_target"))
arrest(cop, 18); assert(said(cop, "police_not_wanted"))
CnR.addCrime(civ, crime(2), true)
civ.loot = 500
cop.onFoot = false
arrest(cop, 18); assert(said(cop, "police_on_foot") and count(19, "cnr:arrest") == 0)
cop.onFoot = true
civ.onFoot, civ.speed = false, 20
arrest(cop, 18); assert(said(cop, "police_too_fast") and count(19, "cnr:arrest") == 0)
civ.speed = 2 -- wolne auto nie chroni
arrest(cop, 18); assert(Mock.last(19, "cnr:arrest")[2] == 2000 and Mock.last(18, "cnr:arrest")[1] == 19)
send(civ, 10, 0, 0)
run(500)
assert(Mock.last(19, "cnr:arrest")[2] == 0 and civ.stars == 2 and cop.money == 0, "ucieczka")
send(civ, 0, 0, 0)
arrest(cop, 18)
CnR.reset(cop)
run(4000)
assert(civ.stars == 2 and not CnR.arrested(civ), "reset policjanta")

-- drugi policjant nie blokuje, a "jestem ranny" nie chroni
arrestBonus = 1.5
run(Config.wanted.broadcast + 100)
local advertised = Mock.last(19, "cnr:wanted")[8]
arrest(other, 18)
arrest(cop, 18)
other.onFoot = false
civ.dead = true
CnR.reset(civ)
run(3500)
arrestBonus = 1
assert(advertised == 675 and cop.money == advertised, "premia za areszt widoczna przed wypłatą")
assert(cop.xp == 120 and other.money == 0 and did["19arrest"] == 1)
assert(civ.stars == 0 and civ.bounty == 0 and civ.loot == 0 and civ.money == 0 and CnR.able(civ))
assert(Mock.last(18, "cnr:jailed")[5] == nil and civ.pos.x == Config.jail.x)
assert(not civ.cooldowns.jail and said(civ, "police_jailed", 500))
send(cop, Config.jail)
arrest(cop, 18); assert(count(18, "cnr:jailed") == 1)
run(31000)

-- Drugi raz połowa, bez potwierdzonych gwiazdek nic.
CnR.addCrime(civ, crime(2), true)
arrest(cop, 18)
run(3500)
assert(cop.money == 900 and cop.xp == 160 and did["19arrest"] == 2)
run(31000)
CnR.addCrime(civ, crime(3), false)
send(other, Config.jail)
arrest(other, 18)
run(3500)
assert(civ.stars == 0 and other.money == 0 and other.xp == 0, "bez bounty")

-- Wyjście nie chroni, trzecia nagroda to ćwierć.
run(31000)
CnR.addCrime(civ, crime(2), true)
send(cop, Config.jail)
arrest(cop, 18)
civ.dead, civ.loot = true, 90
Mock.builtin("playerDisconnect", 18, "nick18", 2)
run(4000)
assert(cop.money == 1012 and cop.xp == 180 and Mock.last(19, "cnr:arrest")[2] == 0)
assert(not civ.dead and civ.stars == 0 and civ.loot == 0, "wyjście nie ratuje przed aresztem")
reset(cop, other)
civ, cop, other = Mock.join(33, "civ", 0.0), Mock.join(34, "cop", 0.0), Mock.join(35, "cop", 0.0)
CnR.addCrime(civ, crime(3), true)
arrest(cop, 33); arrest(other, 33)
Mock.builtin("playerDisconnect", 33, "nick33", 2)
run(4000)
assert(cop.money + other.money == 675, "nagroda raz, choć aresztowało dwóch")
civ = Mock.join(36, "civ", 0.0)
CnR.addCrime(civ, Config.crimes.shooting, false)
ticket(cop, 36)
Mock.builtin("playerDisconnect", 36, "nick36", 2)
assert(civ.stars == 2, "wyjście nie kasuje mandatu")
reset(cop, other)

-- Bieg 8 m/s z przesunięciem próbek o 750 ms i odstępem poprzecznym 5 m.
civ, cop = Mock.join(71, "civ"), Mock.join(72, "cop")
CnR.addCrime(civ, crime(2), true)
local function step(id, x, y, ms)
  Mock.run(ms)
  Mock.fire(id, "cnr:pos", x, y, 0, true)
end
step(71, 0, 5, 0)
step(72, 2, 0, 250)
step(71, 8, 5, 750)
Mock.fire(72, "cnr:arrest:start", 71)
assert(CnR.arrested(civ))
step(72, 10, 0, 250)
step(71, 16, 5, 750)
step(72, 18, 0, 250)
Mock.run(1000)
assert(civ.stars == 0 and cop.money == 450)
cop.role, civ.role = "civ", "cop"
for _, total in ipairs({225, 337, 449, 449}) do
  run(Config.rewardCooldown)
  send(civ, 0, 0, 0)
  send(cop, 5, 0, 0)
  CnR.addCrime(cop, crime(2), true)
  arrest(civ, 72)
  run(2500)
  assert(cop.stars == 0 and civ.money == total, "wspólne okno po zamianie ról")
end
reset(civ, cop)

-- Sześć potwierdzonych gwiazdek przy każdej możliwej wypłacie przez godzinę.
do
  local a, b = { account = 81, cooldowns = {} }, { account = 82, cooldowns = {} }
  local amount = 0
  for _ = 1, 3600000 // Config.rewardCooldown do
    local share = CnR.arrestFactor(a, b) or 0
    amount = amount + math.floor(top * Config.police.bounty * Config.police.arrestMoney * share)
    Mock.now = Mock.now + Config.rewardCooldown
  end
  assert(amount == 16194 and amount <= 2 * 30 * (Config.job.base + Config.job.perKm))
end

Mock.load("server/medic")
civ, cop, other = Mock.join(73, "civ", 0), Mock.join(74, "cop", 100), Mock.join(75, "cop", 101)
local hurt = Mock.join(76, "cop", 1)
hurt.dead, hurt.deadAt = true, Mock.now
civ.loot = 123
CnR.addCrime(civ, crime(2), true)
Mock.fire(73, "cnr:med:down")
Mock.fire(73, "cnr:med:down")
run(Config.medic.respawnDelay + 500)
assert(cop.money == 225 and cop.xp == 40 and hurt.money == 0 and other.money == 0)
assert(Mock.last(73, "cnr:drop")[5] == 123)
Mock.fire(73, "cnr:med:up")
run(Config.rewardCooldown)
send(civ, 0, 0, 0)
send(cop, 2, 0, 0)
send(other, 3, 0, 0)
local helper = Mock.join(77, "med", 4)
CnR.addCrime(civ, crime(2), true)
Mock.fire(73, "cnr:med:down")
run(Config.medic.respawnDelay + 500)
assert(civ.waiting and cop.money == 337 and cop.xp == 60 and other.money == 0)
arrest(other, 73)
run(2500)
assert(not civ.dead and civ.stars == 0 and other.money == 0, "areszt rannego bez drugiej wypłaty")
run(Config.rewardCooldown)
send(civ, 0, 0, 0)
CnR.addCrime(civ, crime(3), true)
Mock.fire(73, "cnr:med:down")
hit(other, civ)
run(Config.medic.respawnDelay + 500)
assert(other.money == 3 * Config.police.killBounty and cop.money == 337, "spóźniony strzał")
reset(civ, cop, other, hurt, helper)

-- cisza poszukiwanego = wyrzucenie, także gdy nigdy nie wysłał pozycji ----------
civ, cop, other = Mock.join(21, "civ", 0.0), Mock.join(22, "cop", 500.0), Mock.join(23, "civ")
CnR.addCrime(civ, crime(1), false)
CnR.addCrime(other, crime(1), false)
civ.silent = true
run(30000)
assert(not Mock.kicked[21] and not Mock.kicked[23], "ostatnia znana pozycja")
run(33000)
assert(Mock.kicked[21] and Mock.kicked[23])
Mock.builtin("playerDisconnect", 21, "nick21", 2)
assert(Mock.last(22, "cnr:wanted")[1] == 21 and Mock.last(22, "cnr:wanted")[3] == 0)

-- klient
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_police", "client/main", "client/ui", "client/police")
local me = Config.places[4] -- food
local shooting, locked, colours = false, nil, { [5] = 77, [6] = 78 }
Client.natives.GetCharCoordinates = function() return me.x, me.y, me.z end
Client.natives.IsCharShooting = function() return shooting end
Client.natives.IsPedJacking = function() return shooting end
Client.natives.SetPlayerControlForNetwork = function(_, on) locked = not on end
Client.natives.GetPlayerColour = function(id) return colours[id] end
Client.natives.SetPlayerColour = function(id, colour) colours[id] = colour end
Player.GetIDFromServerID = function(id) return id end

local function remote(name, ...)
  for _, sub in ipairs(Mock.subs[name]) do sub.fn(...) end
end
local function command(text) remote("chatCommand", text) end
local function lastSent(name) return select(2, Client.count(Client.sent, name)) end

Mock.builtin("scriptInit")
CnR.spawned, CnR.state.role = true, "civ"
command("/testclerk")
assert(lastSent("cnr:dev:clerk").args[1] == 4)
command("/rob"); command("/pay"); command("/wanted")
assert(lastSent("cnr:rob:start").args[1] == 4 and lastSent("cnr:ticket:pay"))
shooting = true
Mock.run(2000)
assert(Client.count(Client.sent, "cnr:crime:report") == 2, "strzał i kradzież, raz na cooldown")
remote("cnr:rob", 4, 30000); remote("cnr:ticket", 15000)
Mock.run(1000)
assert(Client.count(Client.calls, "Game.PrintStringWithLiteralStringNow") > 0, "bez strony zwykły napis")
Client.ready()
assert(Client.shown("timer").ms)
Mock.run(500)
Client.key = Config.keys.use.id
CnR.timer("arrest", 2000)
local pays = Client.count(Client.sent, "cnr:ticket:pay")
Mock.run(300)
assert(Client.count(Client.sent, "cnr:ticket:pay") == pays + 1, "E płaci mandat")
remote("cnr:ticket", 0)
CnR.timer("arrest", 0)

CnR.state.role = "cop"
remote("cnr:wanted", 6, "b", 1, true, me.x + 4, me.y, me.z)
remote("cnr:wanted", 5, "a", 2, true, me.x + 5.1, me.y, me.z)
Mock.run(300)
assert(not Client.shown("prompt").text)
remote("cnr:wanted", 5, "a", 2, true, me.x + 5, me.y, me.z)
Mock.run(300)
assert(Client.shown("prompt").text == CnR.t(CnR.lang, "police_action_arrest", "a"))
remote("cnr:wanted", 5, "a", 0, false, 0, 0, 0)
remote("cnr:wanted", 6, "b", 0, false, 0, 0, 0)
command("/arrest")
assert(Client.count(Client.sent, "cnr:arrest:start") == 0)
local levels = Config.wanted.levels
local function show5() remote("cnr:wanted", 5, "a", 2, true, math.floor(me.x) + 100, 0, 0, 420) end -- liczby z sieci bywają integer
show5()
remote("cnr:wanted", 6, "b", 1, true, math.floor(me.x) + 1, math.floor(me.y), math.floor(me.z))
remote("cnr:alarm", 4, true)
command("/arrest"); command("/ticket")
assert(lastSent("cnr:arrest:start").args[1] == 5 and lastSent("cnr:ticket:give").args[1] == 6, "komenda pasuje do gwiazdek")
assert(colours[5] == levels[2].colour and colours[6] == levels[1].colour)
Mock.run(600)
assert(#Client.shown("wanted") == 2 and Client.shown("wanted")[1].id == 5)
assert(Client.shown("wanted")[1].distance > 0 and Client.shown("wanted")[1].bounty == 420)
local function routes() return Client.count(Client.calls, "Game.SetRoute") end
local routeCount = routes()
Client.fromPage("track", 5)
Mock.run(600)
assert(routes() == routeCount + 1 and Client.shown("wanted")[1].tracked)
Client.fromPage("track", 6)
assert(routes() == routeCount + 3, "przełączenie wyłącza poprzedni GPS")
command("/wanted")
assert(Client.said("{" .. levels[2].chat .. "}a (ID 5), stars: 2. " .. CnR.t(CnR.lang, "police_react_arrest")))
remote("cnr:wanted", 6, "b", 0, false, 0, 0, 0)
assert(routes() == routeCount + 4, "koniec pościgu wyłącza trasę")
Client.fromPage("track", 6)
assert(routes() == routeCount + 4)
remote("cnr:alarm", 4, false)
do -- strzelanina na mapie policjanta
  local old = Config.missions
  Config.missions = { spots = { { x = 1, y = 2, z = 3 } } }
  local function calls(name) return Client.count(Client.calls, "Game." .. name) end
  local added, removed = calls("AddBlipForCoord"), calls("RemoveBlip")
  remote("cnr:mission:alarm", 1, true)
  assert(calls("AddBlipForCoord") == added + 1)
  remote("cnr:mission:alarm", 1, false)
  assert(calls("RemoveBlip") == removed + 1)
  Config.missions = old
end
assert(colours[6] == 78, "dawny kolor nicku")
for _ = 1, 5 do show5(); Mock.run(2000) end
assert(colours[5] == levels[2].colour)
Mock.run(7000)
assert(colours[5] == 77, "bez powtórek z serwera znika sam")
command("/arrest 5")
assert(lastSent("cnr:arrest:start").args[1] == 5)
do -- gracz w trakcie wchodzenia nie ma jeszcze postaci
  local n, asked, looked = Client.natives, false, false
  local active, char, coords, there = n.IsNetworkPlayerActive, n.GetPlayerChar, n.GetCharCoordinates, n.DoesCharExist
  n.IsNetworkPlayerActive = function(id) return id == 3 end
  n.GetPlayerChar = function(id) looked = looked or id == 3; return id == 3 and 0 or 1 end
  n.DoesCharExist = function(c) return c ~= 0 end
  n.GetCharCoordinates = function(c) asked = asked or c == 0; return me.x, me.y, me.z end
  Mock.run(600)
  assert(looked and not asked, "pozycja nieistniejącej postaci")
  n.IsNetworkPlayerActive, n.GetPlayerChar, n.GetCharCoordinates, n.DoesCharExist = active, char, coords, there
end

-- przy ukrytej pozycji jest kolor, nie ma znacznika
CnR.state.role = "civ"
local blips = Client.count(Client.calls, "Game.AddBlipForCoord")
remote("cnr:wanted", 5, "a", 3, false, 0, 0, 0)
assert(colours[5] == levels[3].colour and Client.count(Client.calls, "Game.AddBlipForCoord") == blips)
-- zwykły gracz: znacznik bez gwiazdek nad nickiem, znika po wyjściu
local removed = Client.count(Client.calls, "Game.RemoveBlip")
remote("cnr:wanted", 9, "c", 0, false, 1, 2, 3, 0, 0, 3)
assert(Client.count(Client.calls, "Game.AddBlipForCoord") == blips + 1 and not (colours[9] and colours[9] == levels[1].colour))
remote("cnr:wanted", 9, "c", 0, false, 0, 0, 0, 0)
assert(Client.count(Client.calls, "Game.RemoveBlip") == removed + 1)

-- Cywil widzi napis bez pozycji z serwera, tylko nad żywą, widoczną postacią.
local distance, exists, visible, dead = 10, true, true, false
Client.natives.IsNetworkPlayerActive = function() return true end
Client.natives.GetPlayerChar = function(id) return id + 1 end
Client.natives.DoesCharExist = function() return exists end
Client.natives.IsCharDead = function() return dead end
Client.natives.IsNetworkPlayerVisible = function() return visible end
Client.natives.GetCharCoordinates = function(ped)
  return me.x + (ped == 1 and 0 or distance), me.y, me.z
end
Client.natives.GetCamPos = function() return me.x + 10 + 16, me.y - 45, me.z + Config.wanted.tag.height end
Client.natives.GetCamRot = function() return 0.0, 0.0, 0.0 end
Client.natives.GetCamFov = function() return 90.0 end
local function draws() return Client.count(Client.calls, "Game.DisplayText") end
Mock.run(600)
local count, draw = draws()
assert(count > 0 and math.abs(draw.args[1] - 0.4) < 1e-9 and math.abs(draw.args[2] - (0.5 - Config.wanted.tag.offset)) < 1e-9)
assert(select(2, Client.count(Client.calls, "Text.AddEntry")).args[2] == "3/6")
distance = Config.wanted.tag.distance + 1
Mock.run(600)
assert(draws() == count, "za daleko")
distance, exists = 10, false
Mock.run(600)
assert(draws() == count, "brak postaci")
exists, visible = true, false
Mock.run(600)
assert(draws() == count, "za ścianą")
visible, dead = true, true
Mock.run(600)
assert(draws() == count, "martwy")
dead = false
remote("cnr:wanted", 5, "a", top, true, 0, 0, 0)
Mock.run(600)
assert(draws() > count and select(2, Client.count(Client.calls, "Text.AddEntry")).args[2] == "6/6 BOUNTY")
local rgb = select(2, Client.count(Client.calls, "Game.SetTextColour")).args
assert(rgb[1] > rgb[2] and rgb[2] == rgb[3], "czerwony napis")
CnR.lang = "pl"
Mock.run(100)
assert(select(2, Client.count(Client.calls, "Text.AddEntry")).args[2] == "6/6 NAGRODA")
remote("cnr:wanted", 5, "a", 5, true, 0, 0, 0, 500, 500)
Mock.run(600)
assert(Client.shown("wanted")[1].huntPrize == 500 and not Client.shown("wanted")[1].bounty)
assert(select(2, Client.count(Client.calls, "Text.AddEntry")).args[2] == "5/6 NAGRODA $500")
remote("cnr:wanted", 5, "a", 0, false, 0, 0, 0)
count = draws()
Mock.run(600)
assert(draws() == count, "bez gwiazdek")

-- Podgląd na sobie: współrzędne w pikselach, jeden wpis w logu.
Config.dev = true
Mock.load("client/dev")
Client.natives.GetCamPos = function() return me.x + 16, me.y - 45, me.z + Config.wanted.tag.height end
local logs, sent, stars = #Client.log, #Client.sent, CnR.state.stars
command("/tag 6")
assert(#Client.sent == sent)
Mock.run(600)
local total, preview = draws()
assert(total > count + 1 and preview.args[3] == "CNRWpl6_600" and CnR.state.stars == stars)
assert(math.abs(preview.args[1] - 0.4) < 1e-9 and math.abs(preview.args[2] - (0.5 - Config.wanted.tag.offset)) < 1e-9)
assert(#Client.log == logs + 1 and Client.said("[TEST] tag x=768.0 y=540.0 ekran=1920x1080"))
command("/tag 0")
Mock.run(600)
assert(draws() == total)

-- Postać jest już obok, choć ostatni punkt z mapy został daleko.
CnR.state.role, distance, dead = "cop", 4, false
show5()
Mock.run(300)
assert(Client.shown("prompt").text == CnR.t(CnR.lang, "police_action_arrest", "a"))
distance = 6
Mock.run(300)
assert(not Client.shown("prompt").text)
remote("cnr:jailed", -222, 430, 14, 122)
assert(locked == false and not CnR.inCustody())
assert(select(2, Client.count(Client.calls, "Game.ResurrectNetworkPlayer")).args[2] == -222.0)


colours[5] = 77
remote("cnr:wanted", 5, "a", 0, false, 0, 0, 0, 0)
colours[5] = 77
remote("cnr:wanted", 5, "a", 2, true, 1, 0, 0, 0)
assert(colours[5] == levels[2].colour)
Mock.builtin("resourceStop", "cnr")
assert(colours[5] == 77, "zatrzymany zasób oddaje kolor nicku")
