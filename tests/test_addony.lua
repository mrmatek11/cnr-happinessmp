-- Towar z dodatku: bez wpisu w settings.xml serwer go nie sprzeda, a mechanik dostaje zwykłe auto.
local settings = "<config>\n<addon>cnr_auta</addon>\n<!-- <addon>tlad_vehicles</addon> -->\n<addon>tlad_weapons</addon>\n</config>"
local open = io.open
io.open = function(path, mode)
  if path ~= "settings.xml" then return open(path, mode) end
  return { read = function() return settings end, close = function() end }
end
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_work", "server/core")
Mock.load("server/data", "server/shop")
local p = Mock.join(1, "civ", 0.0)
p.account = Database.Insert([[INSERT INTO accounts (name, rockstar_id, salt, hash, money, created_at, seen_at)
  VALUES ('Test', '1', '', '', 100000, 0, 0)]], {})
p.money, p.level = 100000, 50
function CnR.atPlace() return true end
function CnR.atMarket() return false end
local function fire(name, ...)
  Mock.now, Mock.sent = Mock.now + Config.carCooldown + 1000, {}
  Mock.fire(1, name, ...)
end
local function refused()
  assert(Mock.chat[#Mock.chat].text == CnR.t("pl", "not_available"), Mock.chat[#Mock.chat].text)
end
fire("cnr:car:buy", "rhapsody", 27) refused()
assert(p.money == 100000 and #CnR.carsOf(p) == 0, "nic nie pobrano")
fire("cnr:weapon:buy", "sawnoff")
assert(Mock.last(1, "cnr:weapon:give")[1] == Config.weapons.sawnoff.id, "dodatek z wpisem działa")
p.role = "mech"
function CnR.rankOf() return 20 end
fire("cnr:car:service", "best")
assert(Mock.last(1, "cnr:car:spawn")[1] == "BOBCAT", "auto, które jest na serwerze")
fire("cnr:car:service", "TOWTRUCK") refused()
p.role = "civ"
fire("cnr:car:buy", "blista", 27)
assert(#CnR.carsOf(p) == 1, "zwykłe auto bez zmian")
local before = p.money
fire("cnr:car:buy", "asterope", 27) refused()
assert(p.money == before and #CnR.carsOf(p) == 1)
fire("cnr:car:buy", "issi", 27)
assert(CnR.ownedCar(p, "issi"))
local balance = p.money
-- stare konto z autami też odbiera raz: nie to, co już ma, i tylko na wolne miejsce
fire("cnr:car:starter", "blista")
assert(not CnR.starterKey(p) and #CnR.carsOf(p) == 2)
local slots = CnR.carSlots
CnR.carSlots = function() return 2 end
fire("cnr:car:starter", "chavos")
assert(not CnR.starterKey(p) and #CnR.carsOf(p) == 2, "brak miejsca")
CnR.carSlots = slots
fire("cnr:car:starter", "chavos")
Mock.fire(1, "cnr:car:starter", "blista")
fire("cnr:car:starter", "faggio")
fire("cnr:car:sell", "chavos")
assert(CnR.starterKey({ account = p.account }) == "chavos" and not CnR.removeCar(p, "chavos"))
assert(p.money == balance and #CnR.carsOf(p) == 3 and CnR.ownedCar(p, "chavos"))
fire("cnr:car:sell", "issi")
fire("cnr:car:sell", "blista")
balance = p.money

-- Sam wpis bez plików nie wystarcza. Po instalacji działa także zakup z drugiej paczki.
settings = "<config><addon>cnr_auta2</addon></config>"
local installed = false
local mockOpen = io.open
io.open = function(path, mode)
  if path:match("^addons/cnr_auta2/") then return installed and { close = function() end } or nil end
  return mockOpen(path, mode)
end
Mock.subs["cnr:car:buy"] = nil
Mock.load("server/shop")
fire("cnr:car:buy", "asterope", 27) refused()
assert(p.money == balance)
installed = true
fire("cnr:car:buy", "asterope", 27)
assert(CnR.ownedCar(p, "asterope") and p.money == balance - 9000)
io.open = open
