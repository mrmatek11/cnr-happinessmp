-- Rozłączenie w trakcie zadania: po zalogowaniu wraca ten sam cel, zapłata i rola, a teleport do bazy nic nie daje.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_work", "shared/text_service",
  "shared/text_police", "server/core", "server/sha256", "server/data", "server/role", "server/account", "server/progress", "server/party",
  "server/police", "server/robbery", "server/case", "server/director", "server/work", "server/company", "server/trucker", "server/shop", "server/service", "server/smuggle")
Config.event.kinds = {}
Player.GetIP = function(id) return "10.0.0." .. id end
Mock.load("server/achievements")
Config.daily.first[1].money, Config.daily.first[2].money = 0, 0
Config.levelReward = 0
for _, group in ipairs(Config.daily.groups) do for _, item in ipairs(group) do item.money = 0 end end
local base, home = Config.spawn, Config.places[1]

local function fire(id, name, ...) Mock.now = Mock.now + 1100 Mock.fire(id, name, ...) end
local function at(p, place) CnR.allowTeleport(p, place.x, place.y, place.z) end
local function enter(id, mode)
  Mock.fire(id, "cnr:join", "rs" .. id, "pl")
  fire(id, "cnr:auth", mode or "login", "secret" .. id)
  local p = assert(CnR.players[id])
  assert(p.account)
  at(p, base)
  return p
end
local function leave(id) Mock.builtin("playerDisconnect", id, "nick" .. id, 1) end
local function back(id, away)
  leave(id)
  Mock.now = Mock.now + (away or 60000)
  return enter(id)
end
local function told(id, key)
  for _, line in ipairs(Mock.chat) do if line.id == id and line.text == CnR.t("pl", key) then return true end end
end

-- Stary kurs z pamięci sprzed zmiany zachowuje cel i zapłatę.
local function start(p)
  p.onFoot = true
  at(p, Config.trucker.spots[1])
  fire(p.id, "cnr:trucker")
  fire(p.id, "cnr:trucker:load", Mock.ui(p.id, "trucker").orders[1].id)
end
local function collect(p)
  if not p.job.issue then -- auto wyjeżdża, gdy gracz podejdzie pieszo pod stanowisko
    local sent = Mock.last(p.id, "cnr:trucker:bay")
    local site = Config.trucker.sites[sent[1]]
    local bay = site.lane[sent[2]]
    p.onFoot = true
    at(p, { x = bay[1], y = bay[2] + Config.trucker.halfWidth + 1, z = site.z + 1 })
    Mock.run(Config.tick)
  end
end
local function unload(p)
  collect(p)
  p.speed, p.onFoot = 0, false
  for _ = 1, 2 do -- załadunek (kurs z bazy) i rozładunek
    for _ = 1, 7 do
      if p.job.kind == "truckback" then break end
      at(p, p.job)
      fire(p.id, "cnr:trucker:state", true, 1000, p.job.issue)
    end
    Mock.now = Mock.now + math.ceil(p.job.minTime)
  end
  assert(p.job.kind == "truckback")
  fire(p.id, "cnr:job:quit")
end
local civ = enter(1, "register")
assert(not told(1, "job_resumed"))
Database.Execute("INSERT INTO achievements VALUES (?, ?, ?)", { civ.account, "courier", 4 })
CnR.addXp(civ, 70, true)
CnR.setRaceRecord("bike:1", civ, 12345)
local target = Config.places[18]
civ.job = { kind = "courier", target = target, x = target.x, y = target.y, z = target.z,
  pay = 420, xp = 25, startedAt = Mock.now, minTime = 30000 }
local job = assert(civ.job)
local x, pay, cash = job.x, job.pay, civ.money
Mock.now = Mock.now + math.ceil(job.minTime) -- dojechał prawie do celu i go rozłączyło
civ = back(1)
assert(civ.job and civ.job.x == x and civ.job.pay == pay and told(1, "job_resumed"))
local sent = Mock.last(1, "cnr:job")
assert(sent[1] == "truck" and sent[2] == x)
collect(civ)
at(civ, civ.job)
fire(1, "cnr:job:reach")
assert(civ.job and civ.money == cash, "czas dojazdu liczy się od nowa")
Mock.now = Mock.now + math.ceil(civ.job.minTime)
at(civ, civ.job)
unload(civ)
assert(not civ.job and civ.money == cash + pay, "zapłata raz")
civ = back(1)
assert(not civ.job, "skończone zadanie nie wraca")
assert(civ.xp >= 70 + 25 and CnR.raceRecord("bike:1").ms == 12345)
assert(Database.Select("SELECT progress FROM achievements WHERE account_id = ? AND key = ?", { civ.account, "courier" })[1].progress == 5)
assert(CnR.truckStats(civ).earned == pay and not civ.firstTruck)

-- porzucone nie wraca, a za długa przerwa kasuje
Mock.now = Mock.now + Config.job.cooldown
at(civ, base)
start(civ); fire(1, "cnr:job:quit")
civ = back(1)
assert(not civ.job, "porzucone")
Mock.now = Mock.now + Config.job.cooldown
at(civ, base)
start(civ)
assert(civ.job)
civ = back(1, Config.job.resume + 5000)
assert(not civ.job, "za późno")

-- policjant wraca jako policjant, z tym samym etapem
local cop = enter(2, "register")
CnR.setRole(cop, "cop")
fire(2, "cnr:job:start", "witness")
assert(cop.job).stop = 2
cop = back(2)
assert(cop.role == "cop" and cop.job.task == "witness" and cop.job.stop == 2)
assert(Mock.last(2, "cnr:role")[1] == "cop")
-- pod jego nieobecność ktoś zajął miejsce w policji
leave(2)
CnR.setRole(civ, "cop"); civ.movedAt = Mock.now + 60000
cop = enter(2)
assert(cop.role == "civ" and not cop.job, "limit policji")
CnR.setRole(civ, "civ")

-- transport krwi: termin stoi w czasie nieobecności, ale starcza na drogę z bazy
CnR.setRole(cop, "med")
Mock.now = Mock.now + Config.job.cooldown
at(cop, base)
fire(2, "cnr:job:start", "blood")
job = assert(cop.job)
job.kind, job.deadline = "blooddrop", Mock.now + 5000
cop = back(2)
assert(cop.job.kind == "blooddrop" and Mock.last(2, "cnr:job")[5] >= 3000)
assert(cop.job.deadline >= Mock.now + CnR.distance(base, cop.job) / Config.service.blood.speed * 1000 - 2000)

-- przemyt: zostaje czas, przepada premia za szybkość; gwiazdki też wracają
at(civ, base)
fire(1, "cnr:smuggle")
job = assert(civ.job)
local deadline = job.deadline
civ = back(1)
assert(civ.job.smuggle and civ.job.rushed and civ.job.deadline <= deadline and Mock.last(1, "cnr:job")[5] == civ.job.deadline)

-- Stary termin kary nie przerywa kursu.
civ.cooldowns.jail = Mock.now + 600000
civ = back(1)
assert(civ.job and civ.job.smuggle)

-- Pierwszy kurs czeka na wolnego cywila.
local rookie = enter(3, "register")
Mock.load("server/market")
fire(3, "cnr:weapon:buy", "pistol")
local level = Config.weapons.pistol.level
assert(Mock.chat[#Mock.chat].text == CnR.t("pl", "purchase_level_chat", level, CnR.xpFor(level) - rookie.xp))
local function tick()
  rookie.onFoot = true
  at(rookie, base)
  Mock.run(Config.tick)
end
for _, role in ipairs({ "med", "mech", "cop" }) do
  rookie.role = role
  tick()
  assert(not rookie.job)
end
rookie.role, rookie.dead = "civ", true
tick()
assert(not rookie.job)
rookie.dead, rookie.stars = false, 1
tick()
assert(not rookie.job)
fire(3, "cnr:trucker:first")
assert(not rookie.job, "bez propozycji nic nie rusza")
rookie.stars = 0
tick()
assert(not rookie.job and rookie.firstOffer and Mock.last(3, "cnr:trucker:first")[1] == Config.trucker.firstWait, "sama propozycja")
local offers = rookie.firstOffer
tick()
assert(not rookie.job and rookie.firstOffer == offers, "propozycja raz")
rookie.stars = 1
fire(3, "cnr:trucker:first")
assert(not rookie.job, "z gwiazdkami nie")
rookie.stars = 0
fire(3, "cnr:trucker:first")
job = assert(rookie.job)
assert(job.kind == "truckload" and Mock.last(3, "cnr:job")[2] == job.x)
assert(Mock.chat[#Mock.chat].text == CnR.t("pl", "first_truck_chat", job.pay, job.xp))
-- nowy dopiero się rozgląda: stanowisko czeka dłużej niż zwykłe wait, ale nie bez końca
local first, began = Config.trucker.firstWait, Mock.now
assert(first and first > Config.trucker.wait)
while Mock.now < began + first - 2000 do tick() end
assert(rookie.job == job and job.kind == "truckload" and job.bay, "pierwszy kurs czeka firstWait")
while Mock.now < began + first + 1000 do tick() end
assert(job.kind == "trucklost" and not job.bay, "potem stanowisko się zwalnia")
fire(3, "cnr:job:quit")
CnR.enterProgress(rookie)
Mock.now = Mock.now + Config.job.cooldown
tick()
assert(not rookie.job, "po /quit")
rookie = back(3)
tick()
Mock.now = Mock.now + Config.trucker.firstWait
at(rookie, base)
fire(3, "cnr:trucker:first")
assert(not rookie.job, "propozycja wygasła")
rookie = back(3)
tick()
fire(3, "cnr:trucker:first")
assert(rookie.job)
CnR.reset(rookie)
Mock.now = Mock.now + Config.job.cooldown
tick()
assert(not rookie.job, "po przerwaniu")

start(rookie)
job = assert(rookie.job)
Mock.now = Mock.now + math.ceil(job.minTime)
at(rookie, job)
unload(rookie)
assert(not rookie.job)
rookie = back(3)
tick()
assert(not rookie.job, "po ukończeniu na koncie")

-- Po terminie serwer zwalnia zadanie także bez ponownego logowania.
rookie.job = { kind = "export" }
local weak = setmetatable({ rookie.job }, { __mode = "v" })
leave(3)
Mock.now = Mock.now + Config.job.resume
Mock.run(Config.tick)
collectgarbage()
assert(not weak[1], "przeterminowane zadanie")

-- miejsce wyłączone, gdy gracz jest rozłączony: zadanie na nim przepada
do
  local place = Config.places[2]
  local p = enter(40, "register")
  p.job = { kind = "delivery", target = place, x = place.x, y = place.y, z = place.z, pay = 1, startedAt = Mock.now, minTime = 0 }
  leave(40)
  CnR.stopPlaceWork(place)
  assert(not enter(40).job, "wyłączone miejsce nie wraca")
  p = CnR.players[40]
  p.job = { kind = "delivery", target = place, x = place.x, y = place.y, z = place.z, pay = 1, startedAt = Mock.now, minTime = 0 }
  leave(40)
  CnR.stopPlaceWork(Config.places[3])
  assert(enter(40).job, "inne miejsce nie rusza zadania")
end

-- policjant wracający do przerwanego zadania ma kamizelkę, a cywil nie
local guard = enter(40, "register")
CnR.setRole(guard, "cop")
guard.job = { kind = "witness", target = target, x = target.x, y = target.y, z = target.z,
  pay = 100, xp = 10, startedAt = Mock.now, minTime = 1000, stop = 1 }
leave(40)
Mock.now, Mock.sent = Mock.now + 60000, {}
guard = enter(40)
assert(guard.role == "cop" and Mock.last(40, "cnr:vest")[1] == Config.police.vests[1].armour)
