-- Apteczka: zakup do ekwipunku, limit, osobne limity z zestawem, użycie, przerwa, brak sztuki, martwy, zatrzymany; klient: J, K, cisza, pełne zdrowie.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_work",
  "shared/text_ui", "shared/text_police", "server/core", "server/data", "server/shop")

local p = Mock.join(1, "civ", 0.0)
p.account = Database.Insert([[INSERT INTO accounts
  (name, rockstar_id, salt, hash, money, created_at, seen_at)
  VALUES ('Test', '1', '', '', 5000, 0, 0)]], {})
p.money, p.loot, p.xp, p.level = 5000, 0, 0, 1
CnR.allowTeleport(p, Config.base.x, Config.base.y, Config.base.z)
p.pos.at = Mock.now
CnR.arrested = function(player) return player.jailed end

local function fire(name, ...)
  Mock.now = Mock.now + Config.defaultCooldown + 1
  p.pos.at = Mock.now
  Mock.fire(1, name, ...)
end
local function lastSaid(key, ...)
  return #Mock.chat > 0 and Mock.chat[#Mock.chat].text == CnR.t("pl", key, ...)
end
local function kits() return CnR.kitsOf(p) end
local function countEvents(name)
  local n = 0
  for _, e in ipairs(Mock.sent) do if e.id == 1 and e.name == name then n = n + 1 end end
  return n
end

-- Zestaw: limit 2, choć w ekwipunku nie ma jeszcze apteczek.
for _ = 1, Config.kitLimit do fire("cnr:goods:buy", "repairkit") end
fire("cnr:goods:buy", "repairkit")
assert(lastSaid("kit_full", Config.kitLimit) and kits().repairkit == Config.kitLimit, "limit zestawów")
assert(not kits().medkit)

-- Apteczka: zakup do ekwipunku, limit 3 liczony osobno od zestawów.
Mock.sent = {}
Mock.chat = {}
for _ = 1, Config.medkitLimit do fire("cnr:goods:buy", "medkit") end
assert(p.money == 5000 - Config.kitLimit * Config.goods.repairkit.price - Config.medkitLimit * Config.goods.medkit.price)
assert(kits().medkit == Config.medkitLimit and kits().repairkit == Config.kitLimit)
assert(countEvents("cnr:goods:give") == 0, "zakup nie leczy od razu")
assert(lastSaid("medkit_bought", CnR.t("pl", "item_medkit"), Config.goods.medkit.price))
fire("cnr:goods:buy", "medkit")
assert(lastSaid("medkit_full", Config.medkitLimit) and kits().medkit == Config.medkitLimit, "limit apteczek")
-- Z 3 apteczkami zestaw nadal mieści się w swoim limicie 2.
Database.Execute("UPDATE kits SET count = 1 WHERE account_id = ? AND kit = 'repairkit'", { p.account })
fire("cnr:goods:buy", "repairkit")
assert(kits().repairkit == Config.kitLimit and kits().medkit == Config.medkitLimit, "apteczki nie zajmują limitu zestawów")

-- Przekąska dalej działa od razu.
Mock.sent = {}
fire("cnr:goods:buy", "snack")
assert(Mock.last(1, "cnr:goods:give")[1] == "snack" and kits().medkit == Config.medkitLimit)

-- Zestaw bez zestawu, ale z apteczką, odmawia.
Database.Execute("DELETE FROM kits WHERE account_id = ? AND kit = 'repairkit'", { p.account })
Mock.sent = {}
Mock.now = Mock.now + Config.defaultCooldown + 1
p.pos.at = Mock.now
Mock.fire(1, "cnr:kit:use", 1, p.pos.x, p.pos.y, p.pos.z)
assert(lastSaid("not_available") and countEvents("cnr:kit:start") == 0, "apteczka nie jest zestawem")

-- Użycie: sztuka schodzi od razu i idzie leczenie jak po zakupie.
Mock.sent = {}
Mock.chat = {}
fire("cnr:medkit:use")
assert(kits().medkit == Config.medkitLimit - 1 and Mock.last(1, "cnr:goods:give")[1] == "medkit")
assert(Mock.ui(1, "kits").list.medkit == Config.medkitLimit - 1)

-- Przerwa 30 s: druga próba czeka, sztuka zostaje.
local before = countEvents("cnr:goods:give")
Mock.now = Mock.now + 1000
p.pos.at = Mock.now
Mock.fire(1, "cnr:medkit:use")
assert(lastSaid("wait") and kits().medkit == Config.medkitLimit - 1 and countEvents("cnr:goods:give") == before)

-- Po przerwie zużywa kolejne sztuki; bez sztuki odmawia.
for left = Config.medkitLimit - 2, 0, -1 do
  Mock.now = Mock.now + Config.medkitCooldown
  p.pos.at = Mock.now
  Mock.fire(1, "cnr:medkit:use")
  assert((kits().medkit or 0) == left and countEvents("cnr:goods:give") > before)
end
before = countEvents("cnr:goods:give")
Mock.now = Mock.now + Config.medkitCooldown
p.pos.at = Mock.now
Mock.fire(1, "cnr:medkit:use")
assert(not kits().medkit and lastSaid("not_available") and countEvents("cnr:goods:give") == before, "brak sztuki")

-- Martwy i zatrzymany odmawiają bez zużycia.
fire("cnr:goods:buy", "medkit")
assert(kits().medkit == 1)
p.dead = true
Mock.now = Mock.now + 2500
p.pos.at = Mock.now
Mock.fire(1, "cnr:medkit:use")
assert(lastSaid("not_now") and kits().medkit == 1 and countEvents("cnr:goods:give") == before)
p.dead = false
p.jailed = true
Mock.now = Mock.now + 2500
p.pos.at = Mock.now
Mock.fire(1, "cnr:medkit:use")
assert(lastSaid("not_now") and kits().medkit == 1 and countEvents("cnr:goods:give") == before)
p.jailed = false

if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_ui",
  "shared/text_work", "shared/text_police", "client/main", "client/ui", "client/work")
local n = Client.natives
local health, armour = 50, 0
n.GetCharHealth = function() return health end
n.SetCharHealth = function(_, value) health = value end
n.GetCharArmour = function() return armour end
n.AddArmourToChar = function(_, value) armour = armour + value end
n.IsPlayerDead = function() return false end
n.GetCharCoordinates = function() return Config.base.x, Config.base.y, Config.base.z end
n.IsCarModel = function() return false end
n.IsAreaOccupied = function() return false end
n.IsCharInAnyCar = function() return false end
Mock.builtin("scriptInit")
Client.ready()
CnR.spawned, CnR.logged = true, true
Mock.run(200)
local function press(key)
  Client.key = Config.keys[key].id
  Mock.run(50)
  Client.key = nil
end
local function pressId(id)
  Client.key = id
  Mock.run(50)
  Client.key = nil
end

-- J: apteczka, pieszo i w aucie, przy zdrowiu poniżej pełnego.
Client.sent = {}
press("medkit")
local ask = Client.sent[#Client.sent]
assert(ask and ask.name == "cnr:medkit:use" and #ask.args == 0, "J wysyła użycie apteczki")
n.IsCharInAnyCar = function() return true end
Client.sent = {}
press("medkit")
assert(Client.count(Client.sent, "cnr:medkit:use") == 1, "J działa w aucie")
n.IsCharInAnyCar = function() return false end

-- Pełne zdrowie: bez wysyłania, komunikat, sztuka zostaje serwerowi.
health = Config.medic.health
Client.sent, Client.page = {}, {}
press("medkit")
assert(Client.count(Client.sent, "cnr:medkit:use") == 0 and Client.shown("toast").text == CnR.t(CnR.lang, "ui_medkit_full"))
Client.fromPage("send", "cnr:medkit:use")
assert(Client.count(Client.sent, "cnr:medkit:use") == 0, "Użyj w menu też nie marnuje sztuki")
health = 50
Client.fromPage("send", "cnr:medkit:use")
assert(Client.count(Client.sent, "cnr:medkit:use") == 1, "Użyj w menu wysyła")
health = 50
-- Leczenie z serwera działa jak dotąd.
Mock.fire(0, "cnr:goods:give", "medkit")
assert(health == Config.medic.health)

-- K: najlepsza kamizelka z zapasu, która daje więcej niż obecna.
Mock.fire(0, "cnr:ui", "vests", { list = { light = 1, heavy = 1 } })
armour = 0
Client.sent = {}
press("vest")
local wear = Client.sent[#Client.sent]
assert(wear and wear.name == "cnr:vest:wear" and wear.args[1] == "heavy", "K zakłada najlepszą")
armour = 100
Client.sent, Client.page = {}, {}
press("vest")
assert(Client.count(Client.sent, "cnr:vest:wear") == 0 and Client.shown("toast").text == CnR.t(CnR.lang, "ui_vest_worn"))
Mock.fire(0, "cnr:ui", "vests", { list = {} })
armour = 0
Client.sent, Client.page = {}, {}
press("vest")
assert(Client.count(Client.sent, "cnr:vest:wear") == 0 and Client.shown("toast").text == CnR.t(CnR.lang, "ui_vest_none"))

-- Cisza przy otwartym menu, czacie i zatrzymaniu.
Client.sent = {}
CnR.openMenu("main")
press("medkit"); press("vest")
CnR.closeMenu()
Chat.IsInputActive = function() return true end
press("medkit"); press("vest")
Chat.IsInputActive = nil
CnR.timer("arrest", 2000)
press("medkit"); press("vest")
CnR.timer("arrest", 0)
assert(#Client.sent == 0, "klawisze milczą")
CnR.logged = false
press("medkit"); press("vest")
assert(#Client.sent == 0, "klawisze przed zalogowaniem")
CnR.logged = true

-- Katalog podaje dozwolone klawisze i domyślne nazwy.
Client.ready() -- strona po przeładowaniu dostaje katalog od nowa
local cat = Client.shown("catalog")
local allowed = {}
for _, name in ipairs(cat.bindable) do allowed[name] = true end
assert(allowed.B and allowed.I and allowed.J and allowed.K and allowed.L and allowed.O and allowed.U and allowed.Y, "dozwolone klawisze")
assert(cat.medkitKey == "J" and cat.vestKey == "K", "domyślne klawisze w katalogu")

-- Zmiana klawiszy z Ustawień: nowy działa, stary nie; zła nazwa odrzucona.
health = 50
Mock.fire(0, "cnr:ui", "vests", { list = { heavy = 1 } })
armour = 0
Client.fromPage("keys", "Y", "U")
Client.sent = {}
pressId(Config.bindable.Y)
assert(Client.count(Client.sent, "cnr:medkit:use") == 1, "nowy klawisz apteczki")
Client.sent = {}
pressId(Config.keys.medkit.id)
assert(Client.count(Client.sent, "cnr:medkit:use") == 0, "stary klawisz apteczki milczy")
Client.sent = {}
pressId(Config.bindable.U)
local _, wear2 = Client.count(Client.sent, "cnr:vest:wear")
assert(wear2 and wear2.args[1] == "heavy", "nowy klawisz kamizelki")
Client.sent = {}
pressId(Config.keys.vest.id)
assert(Client.count(Client.sent, "cnr:vest:wear") == 0, "stary klawisz kamizelki milczy")
Client.fromPage("keys", "Q", "U")
Client.fromPage("keys", "Y", "Y")
Client.sent = {}
pressId(Config.bindable.Y)
assert(Client.count(Client.sent, "cnr:medkit:use") == 1, "zła nazwa odrzucona")
Client.sent = {}
pressId(Config.bindable.U)
assert(Client.count(Client.sent, "cnr:vest:wear") == 1, "zła nazwa nie zmienia kamizelki")

-- Klawisz z momentu wyboru w menu nie używa apteczki po zamknięciu.
Client.sent = {}
CnR.openMenu("main")
Client.key = Config.bindable.Y
Mock.run(50)
CnR.closeMenu()
Mock.run(50)
Client.key = nil
assert(Client.count(Client.sent, "cnr:medkit:use") == 0, "bez użycia po zamknięciu menu")
