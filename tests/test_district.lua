-- Prawdziwy strażnik, baza wskazówek, rozliczenie napadu i zakup broni.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_police",
  "server/core", "server/data", "server/progress", "server/police", "server/robbery", "server/market")
Config.event.kinds, Config.event.hotPlaces = { "hot" }, { 3 }
Mock.load("server/director", "server/work", "server/shop")

function CnR.sendState() end
function CnR.bonus() return 1 end
function CnR.did() end
function CnR.addXp(p, xp) p.xp = p.xp + xp end
function CnR.atPlace() return false end
function CnR.addMoney(p, delta, write)
  if p.money + delta < 0 or (write and not write()) then return false end
  p.money = p.money + delta
  return true
end
local bought = 0
function CnR.addWeapon() bought = bought + 1 return true end
local p = Mock.join(1, "civ")
local function at(place) CnR.allowTeleport(p, place.x, place.y, place.z) end
local function fire(name, ...)
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(1, name, ...)
end

local spots, day = Config.market.spots, CnR.today()
local spot = spots[day % #spots + 1]
local place = Config.places[spot.id]
for _, s in ipairs(spots) do assert(Config.places[s.id].kind == "point") end
fire("cnr:blackmarket")
assert(Mock.chat[#Mock.chat].text == CnR.t("pl", spot.hint))
Mock.builtin("playerDisconnect", 1)
p = Mock.join(1, "civ")
fire("cnr:blackmarket")
assert(Mock.chat[#Mock.chat].text == CnR.t("pl", "market_used"))
p.money = 1000
at(Config.spawn)
Mock.fire(1, "cnr:pos", place.x, place.y, place.z, true)
fire("cnr:weapon:buy", "bat")
Mock.run(500)
assert(not Mock.last(1, "cnr:market") and bought == 0)
at(place)
Mock.run(500)
assert(Mock.last(1, "cnr:market")[1] == spot.id)
fire("cnr:weapon:buy", "bat", 0)
fire("cnr:weapon:buy", "pistol")
p.role = "cop"
fire("cnr:weapon:buy", "bat")
p.role, p.stars = "civ", Config.market.stars + 1
fire("cnr:weapon:buy", "bat")
p.stars = Config.market.stars
assert(bought == 0 and p.money == 1000)
fire("cnr:weapon:buy", "bat")
Mock.fire(1, "cnr:weapon:buy", "bat")
assert(bought == 1 and p.money == 1000 - math.floor(Config.weapons.bat.price * Config.market.price))
Mock.now = Mock.now + Config.pos.maxAge
fire("cnr:weapon:buy", "bat")
assert(bought == 1)
at(place)
function CnR.today() return day + 1 end
fire("cnr:weapon:buy", "bat")
assert(bought == 1, "po północy stary punkt nie sprzedaje")
p.stars = 0
Mock.run(500)
assert(Mock.last(1, "cnr:market")[1] == 0)
fire("cnr:blackmarket")
assert(Mock.chat[#Mock.chat].text == CnR.t("pl", spots[(day + 1) % #spots + 1].hint))

-- Napad w sąsiednim lokalu, premia dopiero przy rozliczeniu.
assert(CnR.hotBonus(3, 100) == 0)
Mock.now = Mock.now + Config.director.pause
p.movedAt = Mock.now
Mock.run(500)
local e = Mock.last(1, "cnr:event")
assert(e[1] == "hot" and e[2] == Config.places[3].x and not CnR.bankOpen)
assert(CnR.hotBonus(4, 100) == 0)
fire("cnr:hot")
assert(Mock.chat[#Mock.chat].text:find("Gorąca"))
at(Config.places[3])
fire("cnr:rob:start", 3)
local total = p.rob.total
for _ = 1, p.rob.kind.time // 1000 + 1 do
  at(Config.places[3])
  Mock.run(1000)
  if p.rob then assert(p.loot <= total) end
end
assert(not p.rob and p.loot == total + math.floor(total * Config.event.hotBonus))
local loot = p.loot
CnR.reset(p)
fire("cnr:rob:start", 3)
assert(not p.rob and p.loot == loot)

-- Zdarzenie wygasa przed wypłatą, nawet przed następnym obiegiem pętli.
Mock.now = Mock.now + Config.robbery.playerCooldown
at(Config.places[8])
fire("cnr:rob:start", 8)
Mock.run(2000)
local partial = p.rob.given
assert(partial > 0)
Mock.now = Mock.now + Config.event.duration
CnR.reset(p)
assert(p.loot == loot + partial and CnR.hotBonus(8, 100) == 0)
fire("cnr:hot")
assert(Mock.chat[#Mock.chat].text == CnR.t("pl", "hot_none"))

-- Zabicie za gwiazdki zabiera też premię.
Mock.run(500)
Mock.now = Mock.now + Config.director.pause
p.movedAt = Mock.now
at(Config.places[15])
Mock.run(500)
fire("cnr:rob:start", 15)
Mock.run(2000)
assert(p.rob.given > 0 and CnR.hotBonus(15, p.rob.given) > 0)
CnR.clearStars(p, false)
CnR.reset(p)
assert(p.loot == 0)
