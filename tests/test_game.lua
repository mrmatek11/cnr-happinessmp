-- Cała rozgrywka na wszystkich modułach serwera naraz, przez te same zdarzenia, które wysyła klient.
if not Mock.real then
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police", "shared/text_medic",
    "shared/text_work", "shared/text_party", "shared/text_progress", "server/core", "server/sha256", "server/data", "server/role", "server/account", "server/progress", "server/party", "server/police", "server/robbery", "server/medic", "server/market", "server/case", "server/director", "server/work", "server/company", "server/trucker", "server/shop", "server/dev")
  Mock.load("shared/text_achievements", "server/achievements")
  Config.event.kinds = { "bank", "convoy", "hot" } -- znaleziona walizka zmieniałaby kwoty w tym teście
end
-- premie dnia i awansu ma test_progress; tutaj kwoty mają nie zależeć od daty
for _, tier in ipairs(Config.achievements.tiers) do tier.money, tier.xp = 0, 0 end
Config.levelBonus, Config.levelReward = 0, 0
for _, day in ipairs(Config.days) do day.bonus = 1 end
Config.daily.first = {}
for _, group in ipairs(Config.daily.groups) do
  for _, c in ipairs(group) do c.money, c.xp = 0, 0 end
end
Config.daily.allMoney, Config.daily.allXp = 0, 0
Config.clerk.on = true
math.randomseed(1) -- losowe łupy i zdarzenia mają być powtarzalne
local base, spots = Config.spawn, {}

-- gracze co sekundę zgłaszają pozycję, tak jak klient
local function play(ms)
  while ms > 0 do
    for id, s in pairs(spots) do Mock.fire(id, "cnr:pos", s.x, s.y, s.z, s.foot ~= false) end
    Mock.run(math.min(ms, 1000))
    ms = ms - 1000
  end
end
-- przejazd: tyle czasu, żeby prędkość była możliwa
local function go(id, to, dx)
  local from = spots[id] or to
  spots[id] = { x = to.x + (dx or 0), y = to.y, z = to.z }
  play(math.ceil(CnR.distance(from, to) / 60) * 1000 + 1000)
end
local function act(id, name, ...) Mock.fire(id, name, ...) Mock.run(600) end
local function enter(id, mode, password)
  Mock.fire(id, "cnr:join", "rs" .. id, "pl")
  act(id, "cnr:auth", mode, password)
  return CnR.players[id]
end
local function leave(id) spots[id] = nil Mock.builtin("playerDisconnect", id, "nick" .. id, 1) end

-- wejście: bez konta nic nie działa
Mock.fire(1, "cnr:join", "rs1", "pl")
go(1, base)
act(1, "cnr:role:pick", "civ")
assert(CnR.players[1].role == nil)
act(1, "cnr:auth", "register", "tajne123")
local thief = CnR.players[1]
local cop, medic = enter(2, "register", "tajne222"), enter(3, "register", "tajne333")
assert(thief.account and cop.account and medic.account and thief.money == Config.account.startMoney)
go(2, base) go(3, base)
act(1, "cnr:role:pick", "civ") act(2, "cnr:role:pick", "cop") act(3, "cnr:role:pick", "cop")
assert(thief.role == "civ" and cop.role == "cop" and medic.role == "civ", "przy 3 graczach jeden policjant")
act(3, "cnr:role:pick", "med")
assert(medic.role == "med")

-- napad i udana ucieczka: łup jest bezpieczny dopiero w banku
local shop = Config.places[1]
go(1, shop)
act(1, "cnr:rob:start", 1)
assert(thief.rob and thief.stars == 2 and Mock.last(2, "cnr:alarm")[2] == true)
play(31000)
assert(not thief.rob and thief.loot >= 400 and thief.money == 500)
local loot = thief.loot
go(1, base)
act(1, "cnr:bank")
assert(thief.loot == loot, "poszukiwany nie wpłaca")
go(1, { x = 1500, y = 1500, z = 20 })
play(130000)
assert(thief.stars == 0 and thief.loot == loot and thief.money == 500, "ucieczka")
go(1, base)
act(1, "cnr:bank")
assert(thief.loot == 0 and thief.money == 500 + loot, "wpłata")

-- drugi napad kończy się aresztem: łup przepada, policjant dostaje nagrodę raz
go(1, Config.places[2])
act(1, "cnr:rob:start", 2)
play(31000)
assert(thief.loot > 0)
go(2, Config.places[2], 1.0)
local before, copBefore = thief.money, cop.money
act(2, "cnr:arrest:start", 1)
play(3500)
assert(thief.stars == 0 and thief.loot == 0 and thief.money == before and CnR.jailed(thief), "areszt")
assert(cop.money == copBefore + 2 * Config.police.bounty)
act(1, "cnr:rob:start", 3)
assert(not thief.rob, "z więzienia się nie rabuje")
act(1, "cnr:med:down")
assert(not thief.dead, "spóźnione zgłoszenie sprzed aresztu")
spots[1] = { x = Config.jail.x, y = Config.jail.y, z = Config.jail.z }
play(31000)
assert(not CnR.jailed(thief))

-- ranny: wstaje tylko na rozkaz serwera, medyk dostaje nagrodę raz
go(3, Config.jail, 1.0)
act(1, "cnr:med:down")
act(1, "cnr:med:up")
assert(thief.dead, "bez rozkazu nadal ranny")
play(6000)
local medicBefore = medic.money
act(3, "cnr:med:revive", 1)
assert(Mock.last(1, "cnr:med:revived"))
act(1, "cnr:med:up")
assert(not thief.dead and medic.money == medicBefore + Config.medic.reward)

-- transport: wypłata po dojeździe i tylko raz, zbyt szybki dojazd nic nie daje
go(1, Config.trucker.spots[1])
act(1, "cnr:trucker")
act(1, "cnr:trucker:load", Mock.ui(1, "trucker").orders[1].id)
local job, cash = thief.job, thief.money
assert(job)
act(1, "cnr:job:reach")
assert(thief.job and thief.money == cash)
for _, stage in ipairs({ "truckload", "truck" }) do -- załadunek, potem rozładunek
  assert(job.kind == stage and thief.money == cash)
  act(1, "cnr:trucker:state", true, 1000, job.issue)
  go(1, job)
  spots[1].foot = false
  play(math.ceil(job.minTime) + 2000)
  for _ = 1, 7 do
    if job.kind ~= stage then break end
    play(1000)
    act(1, "cnr:trucker:state", true, 1000, job.issue)
  end
end
assert(thief.job.kind == "truckback")
act(1, "cnr:job:quit")
assert(not thief.job and thief.money == cash + job.pay, "kurs")

-- Tylko ukończone akcje, mimo prób z więzienia i powtórzonych zgłoszeń.
act(1, "cnr:achievements", "menu")
local stats = Mock.ui(1, "achievements")
assert(stats.top[1].rows[1].score == 1 and stats.top[2].rows[1].score == 1 and stats.top[3].rows[1].score == 2)
assert(stats.top[4].key == "truck" and stats.top[4].rows[1].score == 1)
for _, task in ipairs(stats.tasks) do
  if task.key == "truck" then assert(task.progress == 1) end
end

-- auto: kupno w bazie, zapis w koncie
CnR.addMoney(thief, 1000)
go(1, base)
cash = thief.money
act(1, "cnr:car:buy", "faggio", Config.carColours[2][1])
act(1, "cnr:car:call", "faggio")
play(Config.carCall.wait)
assert(thief.money == cash - Config.cars.faggio.price and Mock.last(1, "cnr:car:spawn")[1] == "FAGGIO")

-- eksport: kradzież daleko od doków, gotówka po dojeździe, wpłata po zgubieniu gwiazdek
play(Config.export.broadcast)
go(1, Config.places[1])
act(1, "cnr:export:start")
assert(thief.job.kind == "export" and thief.stars == 1)
go(1, Config.export.docks)
play(60000)
act(1, "cnr:job:reach")
assert(thief.loot == Config.export.reward and not thief.job)

-- mandat za jedną gwiazdkę
CnR.clearStars(thief, true)
play(21000)
act(1, "cnr:crime:report", "shooting")
go(2, Config.export.docks, 1.0)
cash = thief.money
act(2, "cnr:ticket:give", 1)
act(1, "cnr:ticket:pay")
assert(thief.stars == 0 and thief.money == cash - Config.police.fine and thief.loot == Config.export.reward)
go(1, base)
act(1, "cnr:bank")
assert(thief.loot == 0 and thief.money == cash - Config.police.fine + Config.export.reward)

-- wyjście w trakcie napadu: alarm gaśnie, po powrocie zostają gwiazdki, kasa, auto i cooldown
local hotBonus = Config.event.hotBonus
Config.event.hotBonus = 0 -- sklep bywa akurat gorącym miejscem i premia zmieniałaby łup
go(1, Config.places[3])
Mock.run(60000) play(2000)
act(1, "cnr:rob:start", 3)
assert(thief.rob)
local money, xp = thief.money, thief.xp
play(10000)
local cashInHand = thief.loot
assert(cashInHand > 0)
leave(1)
assert(CnR.players[1] == nil and Mock.last(2, "cnr:alarm")[2] == false)
assert(not enter(1, "login", "zlehaslo").account)
act(1, "cnr:auth", "login", "tajne123")
local back = CnR.players[1]
assert(back.account and back.stars == 2 and back.role == "civ" and back.loot == cashInHand)
assert(back.money == money and back.xp >= xp and #CnR.carsOf(back) == 1)
go(1, Config.places[4])
act(1, "cnr:rob:start", 4)
assert(not back.rob, "ponowne wejście nie kasuje cooldownu")
Config.event.hotBonus = hotBonus

-- zdarzenia co 10 minut
local seen = {}
table.insert(Config.event.kinds, "case")
for _ = 1, 400 do
  for _, p in pairs(CnR.players) do p.movedAt = Mock.now end -- reżyser pomija stojących
  play(60000)
  local e = Mock.last(2, "cnr:event")
  if e and e[5] > 0 then seen[e[1]] = true end
  if seen.bank and seen.convoy and seen.hot and seen.case then break end
end
assert(seen.bank and seen.convoy and seen.hot and seen.case, "cztery rodzaje zdarzeń")
Mock.done = true
