Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_work", "shared/text_police",
  "shared/text_workshop", "server/core")
-- baza sprzed warsztatu: auto bez kolumn wyglądu musi przetrwać start serwera
Database.Connect(1, "cnr.db")
Database.Execute([[CREATE TABLE cars (id INTEGER PRIMARY KEY AUTOINCREMENT, account_id INTEGER NOT NULL,
  car_key TEXT NOT NULL, colour INTEGER NOT NULL DEFAULT 0, UNIQUE (account_id, car_key))]], {})
Database.Execute("INSERT INTO cars (account_id, car_key, colour) VALUES (1, 'blista', 27)", {})
Mock.load("server/data", "server/police", "server/shop")
Mock.load("server/data") -- drugi start na nowej bazie nie dodaje kolumn po raz drugi

local cfg, shop, base = Config.workshop, nil, nil
for _, place in ipairs(Config.places) do
  if place.kind == "garage" then
    if place.atBase then base = place else shop = place end
  end
end
assert(CnR.atWorkshop(base) and CnR.atWorkshop(shop) and not CnR.atWorkshop(Config.base), "baza to nie warsztat")
assert(CnR.byGarage(base) and CnR.byGarage(Config.spawn) and not CnR.byGarage({ x = 0, y = 0, z = 0 }))
assert(#CnR.placesWhere(function(place) return place == base end) == 0, "przy bazie bez zdarzeń")

local p = Mock.join(1, "civ", 0.0)
p.account = Database.Insert([[INSERT INTO accounts (name, rockstar_id, salt, hash, money, created_at, seen_at)
  VALUES ('Test', '1', '', '', 5000, 0, 0)]], {})
assert(p.account == 1)
p.money, p.onFoot = 5000, false
local function did() end
CnR.did = did
local at = shop
local function paint(...)
  Mock.now = Mock.now + 1100
  CnR.allowTeleport(p, at.x, at.y, at.z)
  for _, other in pairs(CnR.players) do if other.pos then other.pos.at = Mock.now end end
  Mock.sent = {}
  Mock.fire(1, "cnr:car:paint", ...)
  return Mock.last(1, "cnr:car:paint")
end
local function said(key, ...) assert(Mock.chat[#Mock.chat].text == CnR.t("pl", key, ...), key .. ": " .. Mock.chat[#Mock.chat].text) end
local function row() return CnR.carsOf(p)[1] end
assert(row().health == -1, "stare auto bez zapisanego stanu jest sprawne")
local function look(c1, c2, gloss, livery, extras)
  local car = row()
  assert(car.colour == c1 and car.colour2 == c2 and car.gloss == gloss and car.livery == livery and car.extras == extras, "zapis")
end
local a, b, c = Config.carColours[1][1], Config.carColours[2][1], Config.carColours[3][1]

look(27, -1, -1, -1, -1) -- stare auto wygląda jak dotąd

-- własne auto: opłata, zapis, przywołanie; sam główny kolor nie zmienia drugiego
assert(paint("blista", b, -1, -1, -1, -1, 0)[1] == b)
assert(p.money == 5000 - cfg.paint)
look(b, 27, -1, -1, -1)
assert(paint("blista", -1, c, a, 2, 5, 0))
assert(p.money == 5000 - 2 * cfg.paint - cfg.gloss - cfg.livery - cfg.extras)
look(b, c, a, 2, 5)
Mock.fire(1, "cnr:car:call", "blista")
Mock.waitCar(p)
local sent = Mock.last(1, "cnr:car:spawn")
assert(sent[2] == b and sent[3] == "blista" and sent[4] == c and sent[5] == a and sent[6] == 2 and sent[7] == 5)

-- obce i służbowe auto: płatne, bez zapisu; cudzy klucz odrzucony
local money = p.money
assert(paint("-", a, a, -1, -1, -1, 0) and p.money == money - cfg.paint)
look(b, c, a, 2, 5)
money = p.money
assert(not paint("faggio", a, a, -1, -1, -1, 0)); said("car_not_owned")
-- nic nie wybrano, śmieci, złe miejsce
assert(not paint("blista", -1, -1, -1, -1, -1, 0)); said("workshop_nothing")
for _, bad in ipairs({ { 999, a, a, 0, 0, 0 }, { a, a, a, 32, 0, 0 }, { a, a, a, 0, 512, 0 }, { a, a, a, 0, 0, 2 }, { a, a, a, 0.5, 0, 0 } }) do
  assert(not paint("blista", table.unpack(bad)))
end
at = Config.base
assert(not paint("blista", a, a, -1, -1, -1, 0)); said("workshop_where")
at = base
-- brak pieniędzy i nieudany zapis: ani opłaty, ani lakieru
p.money = cfg.paint - 1
assert(not paint("blista", a, a, -1, -1, -1, 0)); said("no_money")
p.money = money
local execute = Database.Execute
Database.Execute = function(sql, params) if sql:find("UPDATE cars", 1, true) then return 0 end return execute(sql, params) end
assert(not paint("blista", a, a, -1, -1, -1, 0)); said("payment_failed")
Database.Execute = execute
assert(p.money == money and Database.Select("SELECT money FROM accounts WHERE id = 1", {})[1].money == money)
look(b, c, a, 2, 5)

-- gwiazdki
local stars = cfg.stars
local function hide() return paint("-", a, b, -1, -1, -1, 1) end
assert(not hide()); said("workshop_no_stars")
p.stars, p.bounty, p.loot = 2, 2, 700
assert(paint("-", a, b, -1, -1, -1, 0) and p.stars == 2, "zwykły lakier nie zdejmuje gwiazdek")
money = p.money
assert(not paint("-", -1, -1, a, -1, -1, 1)); said("workshop_nothing")
p.stars = stars.max + 1
assert(not hide()); said("workshop_too_hot", stars.max)
p.stars, p.onFoot = 2, true
assert(not hide()); said("workshop_in_car")
p.onFoot, p.rob = false, {}
assert(not hide()); said("not_now")
p.rob, p.job = nil, { heist = true }
assert(not hide()); said("not_now")
p.job = nil
local cop = Mock.join(2, "cop", 0.0)
cop.account = 2
local function copAt(d) cop.pos = { x = base.x + d, y = base.y, z = base.z, at = Mock.now } end
copAt(Config.police.chaseDistance - 1)
assert(not hide()); said("workshop_cop")
copAt(Config.police.chaseDistance + 1)
p.money = cfg.paint + 2 * stars.price - 1
assert(not hide()); said("no_money")
assert(p.stars == 2)
p.money = money
assert(hide())
assert(p.stars == 0 and p.bounty == 0 and p.loot == 700 and p.money == money - cfg.paint - 2 * stars.price, "gwiazdki płatne, łup zostaje")
p.stars, money = 1, p.money
assert(not hide() and p.stars == 1 and p.money == money); said("workshop_wait", 10)
Mock.now = Mock.now + stars.cooldown
assert(hide() and p.stars == 0)

---------------------------------------------------------------- klient
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_work", "shared/text_ui",
  "shared/text_workshop", "client/main", "client/ui", "client/data", "client/mech", "client/work", "client/workshop")
local n, me, inCar = Client.natives, base, true
local paintOf = {} -- auto -> { c1, c2, c3, c4, malowanie, dodatki = { [nr] = bool } }
local function of(car) paintOf[car] = paintOf[car] or { 1, 2, 3, 4, 0, { [1] = true, [3] = false } } return paintOf[car] end
local CAR = 500
n.GetPlayerChar = function() return 7 end
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.GetCarCoordinates = function() return base.x, base.y, base.z end
n.IsCharInAnyCar = function() return inCar end
n.GetCarCharIsUsing = function() return CAR end
n.GetDriverOfCar = function() return inCar and 7 or 0 end
n.IsCarDead = function() return false end
n.IsPlayerDead = function() return false end
n.GetCarColours = function(car) return of(car)[1], of(car)[2] end
n.ChangeCarColour = function(car, x, y) of(car)[1], of(car)[2] = x, y end
n.GetExtraCarColours = function(car) return of(car)[3], of(car)[4] end
n.SetExtraCarColours = function(car, x, y) of(car)[3], of(car)[4] = x, y end
n.GetNumCarLiveries = function() return 3 end
n.GetCarLivery = function(car) return of(car)[5] end
n.SetCarLivery = function(car, x) of(car)[5] = x end
n.DoesExtraExist = function(car, i) return of(car)[6][i] ~= nil end
n.IsVehicleExtraTurnedOn = function(car, i) return of(car)[6][i] end
n.TurnOffVehicleExtra = function(car, i, off) assert(off, "włączenie naprawiałoby auto") of(car)[6][i] = false end
n.TurnOnVehicleExtraNoRepair = function(car, i) of(car)[6][i] = true return true end
Mock.builtin("scriptInit")
CnR.spawned, CnR.logged = true, true
Client.ready()
local function looks(c1, c2, gloss, livery, one, three)
  local x = of(CAR)
  assert(x[1] == c1 and x[2] == c2 and x[3] == gloss and x[4] == 4 and x[5] == livery and x[6][1] == one and x[6][3] == three,
    table.concat({ x[1], x[2], x[3], x[4], x[5], tostring(x[6][1]), tostring(x[6][3]) }, " "))
end
local function order() return select(2, Client.count(Client.sent, "cnr:car:paint")).args end

-- podgląd widać od razu, zamknięcie menu wszystko cofa
CnR.openMenu("garage")
Client.fromPage("workshop", "open")
local shown = Client.shown("workshop")
assert(shown.car == "-" and shown.liveries == 3 and shown.look[1] == 1 and shown.look[5] == 1 and #shown.extras == 2)
Client.fromPage("workshop", "look", a, -1, b, 2, 4)
looks(a, 2, b, 2, false, true)
CnR.closeMenu()
looks(1, 2, 3, 0, true, false)

-- zakup: serwer odsyła to, za co wziął pieniądze; późniejszy podgląd nie zostaje za darmo
CnR.openMenu("garage")
Client.fromPage("workshop", "open")
Client.fromPage("workshop", "look", a, -1, -1, -1, -1)
Client.fromPage("workshop", "buy", 0)
local args = order()
assert(args[1] == "-" and args[2] == a and args[3] == -1 and args[7] == 0)
Client.fromPage("workshop", "look", a, -1, -1, 2, -1)
Mock.fire(0, "cnr:car:paint", a, -1, -1, -1, -1)
looks(a, 2, 3, 0, true, false)
CnR.closeMenu()
looks(a, 2, 3, 0, true, false)

-- prywatne auto: wygląd wraca z bazy, a zamówienie idzie z kluczem
n.IsCarModel = function(_, hash) return hash == Game.GetHashKey("BLISTA") end
Mock.fire(0, "cnr:car:spawn", "BLISTA", 27, "blista", 30, b, 1, 4)
Mock.run(500)
CAR = select(2, Client.count(Client.calls, "Game.SetCarOnGroundProperly")).args[1]
looks(27, 30, b, 1, false, true)
Mock.builtin("chatCommand", "/paint " .. a .. " " .. b)
args = order()
assert(args[1] == "blista" and args[2] == a and args[3] == b and args[4] == -1 and args[7] == 0)
Mock.builtin("chatCommand", "/respray")
assert(order()[2] >= 0 and order()[7] == 1)
Mock.builtin("chatCommand", "/livery 3")
assert(order()[5] == 2)
Mock.builtin("chatCommand", "/extra 1")
assert(order()[6] == 5, "dodatek 1 dochodzi do 3")
-- naprawa myje auto, którym przyjechał, także gdy stoi obok
inCar = false
Mock.fire(0, "cnr:goods:give", "repair")
assert(select(2, Client.count(Client.calls, "Game.FixCar")).args[1] == CAR and Client.count(Client.calls, "Game.SetVehicleDirtLevel") == 1)
-- złe argumenty i brak auta: nic nie wychodzi na serwer
local before = Client.count(Client.sent, "cnr:car:paint")
for _, text in ipairs({ "/paint", "/paint 999", "/livery 4", "/livery x", "/extra 2", "/extra", "/workshop" }) do Mock.builtin("chatCommand", text) end
me = { x = 0.0, y = 0.0, z = 0.0 }
for _, text in ipairs({ "/paint " .. a, "/respray", "/livery 1", "/extra 1" }) do Mock.builtin("chatCommand", text) end
assert(Client.count(Client.sent, "cnr:car:paint") == before)
-- auto z fabryki: drugi kolor taki jak pierwszy
Mock.fire(0, "cnr:car:spawn", "BLISTA", 27, "blista", -1, -1, -1, -1)
Mock.run(500)
CAR = select(2, Client.count(Client.calls, "Game.SetCarOnGroundProperly")).args[1]
assert(of(CAR)[1] == 27 and of(CAR)[2] == 27)
