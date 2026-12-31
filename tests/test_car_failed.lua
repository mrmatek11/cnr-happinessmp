-- Odmowa podstawienia auta: powód w logu, ponowienie i jego limit, bez ponowień po śmierci, zmianie roli i nowym wezwaniu.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "server/core", "server/data", "server/shop")
local cfg = Config.carCall
function CnR.inChase(p) return p.stars > 0 end
local received = 0
function CnR.did(_, kind) if kind == "car" then received = received + 1 end end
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
assert(received == 0 and Mock.last(1, "cnr:car:wait")[1] == cfg.retryDelay)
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

-- Opóźniona odmowa starej roli nie wydaje prywatnego auta policjantowi.
Mock.waitCar(p)
local previous = assert(spawn())[9]
CnR.reset(p)
p.role, p.rank = "cop", 1
fail("garage_busy", previous)
assert(not p.carCall)
Mock.fire(1, "cnr:car:service", "best")
Mock.waitCar(p)
fail("garage_busy")
assert(p.carCall and received == 0, "radiowóz też ponawiamy")
Mock.waitCar(p)
local current = assert(spawn())[9]
Mock.fire(1, "cnr:car:received", current)
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:car:received", current)
fail("garage_busy", current)
assert(received == 1 and not p.carCall, "odbiór rozlicza wydanie tylko raz")

-- Brak odpowiedzi nie może zlecić drugiego auta ani dać spóźnionej nagrody.
CnR.reset(p)
p.role = "civ"
call()
Mock.waitCar(p)
local expired = assert(spawn())[9]
Mock.run(cfg.wait + Config.tick)
assert(not p.carUndo and not p.carCall, "wydanie bez odpowiedzi wygasa")
Mock.fire(1, "cnr:car:received", expired)
assert(received == 1)

-- Wrak starego pojazdu podczas wczytywania wydłuża też ponowienie.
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
local sold = assert(spawn())[9]
CnR.allowTeleport(p, Config.base.x, Config.base.y, Config.base.z)
Mock.fire(1, "cnr:car:sell", "blista")
assert(not CnR.ownedCar(p, "blista"))
Mock.fire(1, "cnr:car:received", sold)
assert(received == 1 and not p.carUndo, "sprzedane auto nie zalicza odbioru")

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
local accepted, response = Client.count(Client.sent, "cnr:car:received")
assert(accepted == 1 and response.args[1] == 43)
assert(count("CreateCar") == 1, "zajęty parking: auto na ulicy")

-- odmowa zajętego auta (gracz siedzi w starym): powód do serwera, bez powielenia auta
n.IsAreaOccupied = function() return false end
n.IsCharInCar = function() return true end
Client.sent, Client.log = {}, {}
hear("spawn", "BLISTA", 27, "blista", -1, -1, -1, -1, -1, 44)
Mock.run(500)
local failed, last = Client.count(Client.sent, "cnr:car:failed")
assert(failed == 1 and last.args[1] == 44 and last.args[2] == "garage_busy", "odmowa z powodem")
assert(count("CreateCar") == 1, "bez powielenia auta")
assert(Client.log[#Client.log]:find("car:spawn model=BLISTA refuse=garage_busy"), "powód w logu klienta")
