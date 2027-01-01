-- Odmowa podstawienia auta: powód w logu, ponowienie i jego limit, bez ponowień po śmierci, zmianie roli i nowym wezwaniu.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "server/core", "server/data", "server/shop")
local cfg = Config.carCall
function CnR.inChase(p) return p.stars > 0 end
local did = 0
function CnR.did(_, kind) assert(kind == "car") did = did + 1 end
function CnR.sendCars() end
function CnR.addMoney(p, amount, fn) if fn() then p.money = p.money + amount return true end end
function CnR.rankOf(p) return p.rank end
local p = Mock.join(1, "civ", 0.0)
assert(CnR.addCar(p, "blista", 27))
local function call()
  Mock.sent = {}
  Mock.now = Mock.now + Config.defaultCooldown
  p.pos.at = Mock.now
  Mock.fire(1, "cnr:car:call", "blista")
end
local function spawn() return Mock.last(1, "cnr:car:spawn") end
local function fail(reason, issue)
  Mock.fire(1, "cnr:car:failed", issue or assert(spawn())[9], reason)
end

-- powód idzie do logu z numerem, pozycją i licznikiem, a serwer ponawia po krótkiej przerwie
call()
Mock.waitCar(p)
local issue = assert(spawn())[9]
fail("garage_busy", issue)
assert(p.carCall and p.carCall.due == Mock.now + cfg.retryDelay, "zaplanowano ponowienie")
assert(p.carRetries == 1)
assert(did == 0 and Mock.last(1, "cnr:car:wait")[1] == cfg.retryDelay)
assert(Mock.log:find("car:failed #1 reason=garage_busy"), Mock.log)
assert(Mock.log:find("pos=0,0,0"), Mock.log)

-- najwyżej retries ponowień, potem jasny powód i koniec
Mock.waitCar(p)
fail("garage_busy")
assert(p.carRetries == 2)
Mock.waitCar(p)
fail("garage_busy")
assert(p.carRetries == 3)
Mock.waitCar(p)
fail("garage_busy")
assert(not p.carCall and not p.carRetries, "limit ponowień")
assert(Mock.chat[#Mock.chat].text == CnR.t(p.lang, "garage_busy"), "jasny powód po wyczerpaniu")

-- po śmierci ponowienie nie dostarcza auta
call()
Mock.waitCar(p)
fail("garage_busy")
assert(p.carCall, "zaplanowano ponowienie")
p.dead = true
Mock.sent = {}
Mock.waitCar(p)
assert(not p.carCall and not Mock.last(1, "cnr:car:spawn"), "po śmierci bez dostawy")
p.dead = false

-- cancelled (np. zmiana roli w trakcie ładowania) nie ponawia
call()
Mock.waitCar(p)
fail("cancelled")
assert(not p.carCall and not p.carUndo, "cancelled bez ponowienia")

-- stary numer wydania po nowym wezwaniu nie ponawia
call()
Mock.waitCar(p)
local old = assert(spawn())[9]
Mock.now = Mock.now + Config.defaultCooldown
p.pos.at = Mock.now
Mock.fire(1, "cnr:car:call", "blista")
Mock.waitCar(p)
assert(assert(spawn())[9] ~= old)
fail("garage_busy", old)
assert(not p.carCall, "stary numer nie ponawia")

-- nowe wezwanie w toku: stara odmowa go nie nadpisuje
call()
Mock.waitCar(p)
local old2 = assert(spawn())[9]
Mock.now = Mock.now + Config.defaultCooldown
p.pos.at = Mock.now
Mock.fire(1, "cnr:car:call", "blista")
local due = p.carCall.due
fail("garage_busy", old2)
assert(p.carCall and p.carCall.due == due, "nowe wezwanie nietknięte")

-- odebranie auta liczy się dopiero, gdy klient je postawił, i raz na wydanie
assert(did == 0, "same odmowy nie zaliczają odbioru")
local function ready(issue)
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(1, "cnr:car:ready", issue)
end
Mock.sent = {}
Mock.waitCar(p)
issue = assert(spawn())[9]
ready(issue + 1)
ready(0)
assert(did == 0, "obcy numer")
ready(issue)
ready(issue)
assert(did == 1, "raz na wydanie")
-- służbowe bez numeru wydania: tak samo
p.role, p.rank, p.cooldowns.car = "med", 1, nil
CnR.allowTeleport(p, Config.base.x, Config.base.y, Config.base.z)
Mock.sent = {}
Mock.fire(1, "cnr:car:service", "best")
assert(spawn() and did == 1, "wysłane to jeszcze nie odebrane")
ready(0)
ready(0)
assert(did == 2, "karetka raz")
p.role, p.cooldowns.car = "civ", nil
Mock.now = Mock.now + Config.defaultCooldown
p.pos.at = Mock.now
Mock.fire(1, "cnr:car:call", "blista")
Mock.waitCar(p)
local private = spawn()[9]
CnR.reset(p)
p.role, p.rank = "cop", 1
fail("garage_busy", private)
assert(not p.carUndo and not p.carCall, "zmiana roli unieważnia wydanie")

Mock.now = Mock.now + Config.defaultCooldown
p.pos.at = Mock.now
Mock.fire(1, "cnr:car:service", "best")
Mock.waitCar(p)
local patrol = spawn()
assert(patrol[3] == "" and patrol[9] ~= private)
fail("garage_failed")
assert(p.carCall.role == "cop" and Mock.last(1, "cnr:car:wait")[1] == cfg.retryDelay)
Mock.waitCar(p)
assert(spawn()[1] == patrol[1] and spawn()[9] ~= patrol[9])
CnR.reset(p)
fail("garage_busy")
assert(not p.carCall, "reset bez zmiany roli też kończy ponowienia")

-- Wrak starego pojazdu podczas wczytywania wydłuża też ponowienie.
p.role = "civ"
call()
Mock.waitCar(p)
local wreck = assert(spawn())[9]
Mock.fire(1, "cnr:car:wreck", wreck)
fail("garage_busy", wreck)
assert(p.carCall.due == Mock.now + cfg.wreck and Mock.last(1, "cnr:car:wait")[1] == cfg.wreck)
CnR.reset(p)

-- Sprzedaż podczas ładowania zamyka dostawę przed odpowiedzią klienta.
call()
Mock.waitCar(p)
local sold, before = assert(spawn())[9], did
CnR.allowTeleport(p, Config.base.x, Config.base.y, Config.base.z)
Mock.fire(1, "cnr:car:sell", "blista")
assert(not CnR.ownedCar(p, "blista"))
ready(sold)
assert(did == before and not p.carUndo, "sprzedane auto nie zalicza odbioru")

if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "client/main", "client/ui", "client/work")
local n, me = Client.natives, Config.base
n.GetCharCoordinates = function() return me.x, me.y, me.z end
n.GetCarCoordinates = function() return me.x, me.y, me.z end
n.IsCarModel = function() return true end
local function count(name) return Client.count(Client.calls, "Game." .. name) end
local function hear(event, ...) Mock.fire(0, "cnr:car:" .. event, ...) end
Mock.builtin("scriptInit")
CnR.spawned = true

-- parking bazy zajęty: auto staje na węźle ulicy
local occupied = 0
n.IsAreaOccupied = function()
  occupied = occupied + 1
  return occupied <= #Config.parking
end
hear("spawn", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 43)
Mock.run(500)
local accepted, response = Client.count(Client.sent, "cnr:car:ready")
assert(accepted == 1 and response.args[1] == 43)
assert(count("CreateCar") == 1, "zajęty parking: auto na ulicy")

-- odmowa zajętego auta (gracz siedzi w starym): powód do serwera, bez powielenia auta
n.IsAreaOccupied = function() return false end
n.IsCharInCar = function() return true end
Client.sent, Client.log = {}, {}
local shown
CnR.show = function(key) shown = key end
hear("spawn", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
Mock.run(500)
local failed, last = Client.count(Client.sent, "cnr:car:failed")
assert(failed == 1 and last.args[1] == 44 and last.args[2] == "garage_busy", "odmowa z powodem")
assert(count("CreateCar") == 1, "bez powielenia auta")
assert(Client.log[#Client.log]:find("car:spawn model=BLISTA refuse=garage_busy"), "powód w logu klienta")
assert(not shown, "o końcu prób decyduje serwer")
hear("spawn", "BLISTA", -2, "")
Mock.run(500)
assert(shown == "garage_busy", "bez kolejki zostaje lokalny powód")
