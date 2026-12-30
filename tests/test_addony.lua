-- Towar z dodatku: bez wpisu w settings.xml serwer go nie sprzeda, a mechanik dostaje zwykłe auto.
local settings = "<config>\n<!-- <addon>tlad_vehicles</addon> -->\n<addon>tlad_weapons</addon>\n</config>"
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
io.open = open
