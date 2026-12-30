-- 0.1: seria napadów, okradanie, taksówka, skrytki dnia i wypłata za aktywną grę.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police",
  "shared/text_medic", "shared/text_work", "shared/text_service", "shared/text_party", "shared/text_progress",
  "shared/text_achievements", "shared/text_freeroam", "shared/text_drift", "server/core", "server/sha256", "server/data", "server/role",
  "server/account", "server/progress", "server/achievements", "server/party", "server/police", "server/robbery",
  "server/medic", "server/case", "server/director", "server/work", "server/shop", "server/service", "server/freeroam")

Config.levelReward, Config.levelBonus, Config.event.kinds = 0, 0, {}
CnR.bonus = function() return 1 end -- dzień tygodnia nie zmienia kwot
Config.daily.first, Config.daily.groups = {}, {}
Config.achievements.tiers = { { goal = 1000, groupGoal = 1000, money = 0, xp = 0 } }

local function enter(n, role)
  Mock.fire(n, "cnr:join", "rs" .. n, "pl")
  Mock.fire(n, "cnr:auth", "register", "tajne123")
  local p = CnR.players[n]
  p.role, p.onFoot, p.speed = role or "civ", true, 0
  return p
end
local function at(p, x, y, z)
  if type(x) == "table" then x, y, z = x.x, x.y, x.z end
  CnR.allowTeleport(p, x, y, z)
end
local function said(p, text)
  local n = 0
  for _, c in ipairs(Mock.chat) do if c.id == p.id and c.text:find(text, 1, true) then n = n + 1 end end
  return n
end
local function fire(p, name, ...)
  Mock.now = Mock.now + 5000
  if p.pos then p.pos.at = Mock.now end
  Mock.fire(p.id, name, ...)
end
local far = { x = 9000, y = 9000, z = 0 } -- z dala od wszystkich miejsc

-- teksty osiągnięć i wyzwań istnieją
for _, lang in ipairs({ "pl", "en" }) do
  for _, key in ipairs(Config.achievements.kinds) do assert(CnR.allTexts(lang)["ach_" .. key], key) end
end

-- okradanie: przerwa, nowe miejsce, gwiazdka bez nagrody dla policji
local mug = Config.mug
local a = enter(1)
at(a, far)
fire(a, "cnr:mug")
assert(a.loot >= mug.min and a.loot <= mug.max and a.stars == 1 and a.bounty == 0 and a.xp == mug.xp)
local loot = a.loot
Mock.now = Mock.now + mug.cooldown
fire(a, "cnr:mug")
assert(a.loot == loot and said(a, "Odejdź") == 1, "to samo miejsce")
at(a, far.x - mug.move - 1, far.y, far.z)
fire(a, "cnr:mug")
assert(a.loot > loot)
loot = a.loot
at(a, far)
fire(a, "cnr:mug")
assert(a.loot == loot, "przerwa")
Mock.now = Mock.now + mug.cooldown
a.onFoot = false fire(a, "cnr:mug") a.onFoot = true
a.job = {} fire(a, "cnr:mug") a.job = nil
a.role = "cop" fire(a, "cnr:mug") a.role = "civ"
assert(a.loot == loot, "auto, zadanie i policjant")
CnR.clearStars(a, false)

-- seria napadów
local shops, chain = {}, Config.robbery.chain
for id, place in ipairs(Config.places) do if place.kind == "food" or place.kind == "shop" then shops[#shops + 1] = id end end
local function rob(id, share)
  local place = Config.places[id]
  a.cooldowns.rob = 0
  at(a, place)
  fire(a, "cnr:rob:start", id)
  local r = assert(a.rob)
  while a.rob and Mock.now < r.startedAt + r.kind.time * (share or 1) do at(a, place) Mock.run(500) end
  at(a, far) Mock.run(Config.tick * 2)
  assert(not a.rob)
  return r
end
local r = rob(shops[1], 0.25)
assert(not a.chain, "porzucony napad nie zaczyna serii")
assert(rob(shops[2]).bonus == 1 and a.chain.n == 1)
assert(math.abs(rob(shops[3]).bonus - (1 + chain.step)) < 1e-9 and a.chain.n == 2)
a.chain.n = 50
r = rob(shops[4])
assert(math.abs(r.bonus - (1 + chain.step * chain.max)) < 1e-9 and r.total <= r.kind.max * r.bonus)
Mock.now = Mock.now + chain.window
assert(rob(shops[5]).bonus == 1 and a.chain.n == 1, "po czasie od nowa")
CnR.clearStars(a, true)
at(a, Config.base)
fire(a, "cnr:bank")
assert(a.loot == 0 and a.money > 0 and not a.chain, "wpłata kończy serię")
assert(Mock.ui(1, "timer").key == "chain" and Mock.ui(1, "timer").ms == 0)
rob(shops[6])
assert(a.chain)
CnR.reset(a)
assert(not a.chain, "śmierć i areszt kończą serię")
CnR.clearStars(a, false)

-- taksówka: kurs za kursem, tylko autem, które stoi
local taxi = Config.service.taxi
local function arrive()
  Mock.now = Mock.now + math.ceil(a.job.minTime)
  at(a, a.job)
  Mock.run(Config.tick * 2)
end
Mock.now = Mock.now + Config.job.cooldown
at(a, Config.spawn)
fire(a, "cnr:job:start", "taxi")
assert(a.job.kind == "taxi")
fire(a, "cnr:car:service", "best")
assert(Mock.last(1, "cnr:car:spawn")[1] == "TAXI")
arrive()
assert(a.job.kind == "taxi" and said(a, "czeka na auto") == 1, "pieszo nikt nie wsiada")
a.onFoot, a.speed = false, 30
arrive()
assert(a.job.kind == "taxi", "w biegu nikt nie wsiada")
a.speed = 0
arrive()
assert(a.job.kind == "taxidrop")
local money, km = a.money, a.job.fare
fire(a, "cnr:job:reach")
assert(a.money == money, "zgłoszenie klienta nic nie płaci")
Mock.now = a.job.tipUntil
arrive()
assert(a.job.kind == "taxi" and a.money - money == math.floor(taxi.base + taxi.perKm * km), "bez napiwku")
arrive()
money, km = a.money, a.job.fare
arrive()
assert(a.money - money == math.floor((taxi.base + taxi.perKm * km) * (1 + taxi.streak) * (1 + taxi.tip)), "seria i napiwek")
local started = a.job.startedAt
assert(Mock.now - started < 5000, "limit czasu liczy się od nowa")
a.stars, a.lastCrimeAt = 1, math.huge -- bez wygasania w drodze
arrive()
assert(not a.job, "poszukiwany kończy zmianę")
a.stars, a.onFoot = 0, true

-- skrytki: najbliższa bez zdradzania miejsca, każda raz na dzień, premia za komplet
local b, stash = enter(2, "med"), Config.stash
local spots = {}
for id, place in ipairs(Config.places) do
  if not place.inside and not place.disabled and place.kind ~= "base" then spots[#spots + 1] = place end
end
local function sweep()
  for _, place in ipairs(spots) do
    at(b, place)
    Mock.run(Config.tick * 2)
  end
end
at(b, far)
fire(b, "cnr:stash")
assert(said(b, "Skrytki dnia: 0 z " .. stash.count) == 1)
b.onFoot = false
money = b.money
sweep()
assert(b.money == money and Mock.last(2, "cnr:stash"), "z auta widać znacznik, ale nie da się zabrać")
b.onFoot = true
sweep()
assert(b.money - money == stash.count * stash.money + stash.allMoney, b.money - money)
assert(b.xp == stash.count * stash.xp + stash.allXp)
sweep()
assert(said(b, "Wszystkie skrytki") == 1)
Mock.builtin("playerDisconnect", 2)
Mock.now = Mock.now + 5000
Mock.fire(2, "cnr:join", "rs2", "pl")
Mock.fire(2, "cnr:auth", "login", "tajne123")
b = CnR.players[2]
b.role, b.onFoot = "med", true
money = b.money
sweep()
assert(b.money == money, "ponowne wejście nie oddaje skrytek")
local day = CnR.today()
CnR.today = function() return day + 1 end
sweep()
assert(b.money - money == stash.count * stash.money + stash.allMoney, "następnego dnia nowe")

-- wypłata za grę: tylko minuty w ruchu
local pay = Config.playPay
at(b, far)
money = b.money
for _ = 1, pay.minutes * 2 do Mock.run(Config.minute) end
assert(b.money == money, "stojący nic nie dostaje")
b.played = 0
for _ = 1, pay.minutes do b.movedAt = Mock.now + Config.minute Mock.run(Config.minute) end
assert(b.money - money == math.floor(pay.money * pay.service), b.money - money)
