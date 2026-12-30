-- Zlot: zegar i zdarzenia serwera, bez klienta.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_work", "shared/text_meet", "server/core")
local cfg, desk = Config.meet, Config.scenery.meet.people[1]
cfg.duration = 5000
function CnR.ownedCar(p, key) return key == "comet" and not p.sold end
function CnR.addMoney(p, amount) p.money = p.money + amount return true end
Mock.load("server/party", "server/meet")
local a, b, c = Mock.join(1, "cop"), Mock.join(2, "civ"), Mock.join(3, "med")
local function arrive(p)
  p.pos = { x = desk.x, y = desk.y, z = desk.z, at = Mock.now }
end
local function wait(n)
  for _ = 1, n do
    for _, p in pairs(CnR.players) do p.pos.at = Mock.now end
    Mock.run(cfg.tick)
  end
end
local function enter(p) Mock.fire(p.id, "cnr:meet:enter", "comet") end
local function vote(p, owner) Mock.fire(p.id, "cnr:meet:vote", owner.id) end
local function last(key) assert(Mock.chat[#Mock.chat].text == CnR.t("pl", key), Mock.chat[#Mock.chat].text .. tostring(Mock.log)) end
arrive(a) arrive(b) arrive(c)
Mock.fire(a.id, "cnr:meet:enter", "turismo")
last("car_not_owned")
wait(1)
enter(a)
vote(a, a) last("meet_invalid")
vote(b, a)
wait(1)
vote(b, a) last("meet_invalid")
wait(5)
assert(a.money == 0, "tylko dwie osoby")

local ip = Player.GetIP
Player.GetIP = function(id) return ip(id == 3 and 1 or id) end
enter(a) enter(c) vote(b, a)
vote(c, a) last("meet_invalid")
wait(6)
assert(a.money == 0, "tylko dwa IP")
Player.GetIP = function(id) return ip(id == 3 and 2 or id) end
enter(a) vote(b, a) vote(c, a) last("meet_invalid")
wait(6)
assert(a.money == 0, "jeden adres głosujących")
Player.GetIP = ip

enter(a) enter(b) vote(a, b) vote(c, a)
wait(6)
assert(a.money == 0 and b.money == 0, "remis")

enter(a) vote(b, a) vote(c, a)
c.pos.x = 0
wait(1)
arrive(c)
vote(c, a) last("meet_invalid")
wait(5)
assert(a.money == 0, "powrót nie przywraca głosu")

for _, reason in ipairs({ "wyjazd", "śmierć", "areszt", "sprzedaż", "rozłączenie" }) do
  enter(a) vote(b, a) vote(c, a)
  if reason == "wyjazd" then a.pos.x = 0
  elseif reason == "śmierć" then a.dead = true
  elseif reason == "areszt" then a.cooldowns.jail = Mock.now + 3000
  elseif reason == "sprzedaż" then a.sold = true
  else
    Mock.builtin("playerDisconnect", a.id)
    a = Mock.join(1, "cop")
    arrive(a)
    enter(a)
  end
  wait(6)
  assert(a.money == 0, reason)
  a.dead, a.sold = false, false
  arrive(a)
end
enter(a) enter(c) vote(b, a)
wait(4)
assert(a.money == 0)
wait(2)
assert(a.money == cfg.money, "dwa zgłoszenia i jeden głos")
enter(a) vote(c, a) vote(b, a)
wait(6)
assert(a.money == cfg.money, "przerwa zwycięzcy")
enter(b) enter(c) vote(a, b)
wait(6)
assert(b.money == 0, "odwrócona para")

if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_meet", "client/main", "client/ui", "client/meet")
Mock.builtin("chatCommand", "/meet")
Mock.builtin("chatCommand", "/enter COMET")
Mock.builtin("chatCommand", "/vote 2")
assert(Client.count(Client.sent, "cnr:meet") == 1)
local _, car = Client.count(Client.sent, "cnr:meet:enter")
local _, ballot = Client.count(Client.sent, "cnr:meet:vote")
assert(car.args[1] == "comet" and ballot.args[1] == 2)
Mock.fire(0, "cnr:meet:route", 1)
assert(Client.count(Client.calls, "Game.SetRoute") == 1)
