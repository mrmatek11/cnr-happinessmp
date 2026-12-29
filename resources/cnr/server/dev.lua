-- Zakładka Test w menu: także na publicznym serwerze, tylko dla administratora.
if Config.dev then -- to może każdy gracz
  Console.Log("[cnr] UWAGA: Config.dev = true, komendy testowe sa wlaczone")
  CnR.on("cnr:dev:self", {}, { cooldown = 1000 }, function(player)
    if player.dead then CnR.revive(player) end
  end)
end

-- Panel testowy: tylko dla nicków z admins.txt. Znaczniki zostają w bazie i w server.log.
Database.Execute([[CREATE TABLE IF NOT EXISTS test_marks (
  id INTEGER PRIMARY KEY AUTOINCREMENT, text TEXT NOT NULL,
  x REAL NOT NULL, y REAL NOT NULL, z REAL NOT NULL, heading REAL NOT NULL, author TEXT NOT NULL
)]], {})
local marks = Database.Select("SELECT id, text, x, y, z, heading FROM test_marks ORDER BY id", {})

function CnR.pushTest()
  local players, viewers = {}, {}
  for _, p in pairs(CnR.players) do
    if p.account then
      players[#players + 1] = { id = p.id, name = p.name, role = p.role or "", level = p.level, stars = p.stars,
        dead = p.dead, god = p.god == true,
        noWanted = p.noWanted == true }
      if CnR.isAdmin(p) then viewers[#viewers + 1] = p end
    end
  end
  table.sort(players, function(a, b) return a.id < b.id end)
  local kinds, running = CnR.activityKinds()
  for _, p in ipairs(viewers) do
    CnR.sendUi(p, "test", { me = p.id, players = players, events = kinds, event = running, marks = marks, place = p.placeId })
  end
end
CnR.every(5000, CnR.pushTest)

local function whole(value, min, max)
  local n = math.tointeger(tonumber(value))
  return n and n >= min and n <= max and n or nil
end

-- klient potwierdza przez cnr:test:ready i dopiero wtedy go przenosimy; na grunt czeka już na miejscu
local function travel(player, spot, heading)
  if not spot or player.dead or CnR.jailed(player) then return false end
  player.testTo = { x = spot.x, y = spot.y, z = spot.z, heading = heading or -1,
    validTo = System.GetTime() + Config.placeEdit.loadTime }
  CnR.send(player, "cnr:test:load", spot.x, spot.y, spot.z)
  return true
end

CnR.on("cnr:test:ready", {}, {}, function(player)
  local to = player.testTo
  player.testTo = nil
  if not to or player.dead or CnR.jailed(player) or System.GetTime() > to.validTo then return end
  CnR.allowTeleport(player, to.x, to.y, to.z)
  CnR.send(player, "cnr:test:go", to.x, to.y, to.z, to.heading)
end)

local function markIndex(value)
  local id = whole(value, 1, math.maxinteger)
  for i, mark in ipairs(marks) do
    if mark.id == id then return i end
  end
end

-- akcja(admin, cel, wartość, kierunek admina) -> true, gdy się udało
local actions = {}

function actions.money(_, p, value) -- 0 zeruje
  local n = whole(value, -10000000, 10000000)
  return n and CnR.addMoney(p, n == 0 and -p.money or n)
end

function actions.cash(_, p, value)
  local n = whole(value, 0, 10000000)
  if not n then return false end
  p.loot = n == 0 and 0 or p.loot + n
  CnR.sendState(p)
  return true
end

function actions.xp(_, p, value) -- zwykła droga, z awansem i nagrodą
  local n = whole(value, 1, 100000)
  if n then CnR.addXp(p, n, true) end
  return n ~= nil
end

function actions.level(_, p, value)
  local n = whole(value, 1, Config.maxLevel)
  return n and CnR.setXp(p, CnR.xpFor(n))
end

function actions.stars(_, p, value)
  local n = whole(value, 0, #Config.wanted.levels)
  if not n or p.role ~= "civ" or p.noWanted then return false end
  CnR.clearStars(p, true)
  if n > 0 then CnR.addCrime(p, { stars = { n, n } }, true) end
  return true
end

function actions.role(_, p, value)
  if not Config.roles[value] or p.dead or CnR.jailed(p) then return false end
  if p.stars > 0 then CnR.clearStars(p, true) end
  CnR.setRole(p, value)
  return true
end

function actions.heal(_, p)
  if p.dead then CnR.revive(p) else CnR.send(p, "cnr:test:do", "heal", true) end
  return true
end

function actions.kill(_, p)
  if p.dead or CnR.jailed(p) then return false end -- serwer nie przyjmuje śmierci w więzieniu
  CnR.send(p, "cnr:test:do", "kill", true)
  return true
end

-- do wyjścia z serwera: gwiazdki znikają i nie przybywają, gotówka z ręki zostaje
function actions.nowanted(_, p)
  p.noWanted = not p.noWanted
  if p.noWanted and p.stars > 0 then CnR.clearStars(p, true) end
  return true
end

function actions.god(_, p)
  p.god = not p.god
  CnR.send(p, "cnr:test:do", "god", p.god)
  return true
end

-- wypuszcza z więzienia i zeruje przerwy, także limity nagród za tę samą parę; wyciszenie zostaje
function actions.reset(_, p)
  for key in pairs(p.cooldowns) do
    if key ~= "mute" then p.cooldowns[key] = nil end
  end
  CnR.clearPairs()
  CnR.send(p, "cnr:test:do", "free", true)
  return true
end

function actions.car(_, p, value)
  local car = Config.cars[value]
  if car then CnR.send(p, "cnr:car:spawn", car.model, -2, "") end
  return car ~= nil
end

function actions.weapon(_, p, value)
  local given = false
  for key, weapon in pairs(Config.weapons) do
    if value == key or value == "all" then
      CnR.send(p, "cnr:weapon:give", weapon.id, weapon.ammo)
      given = true
    end
  end
  return given
end

function actions.goods(_, p, value)
  if Config.goods[value] then CnR.send(p, "cnr:goods:give", value) end
  return Config.goods[value] ~= nil
end

function actions.event(_, _, value) return CnR.startActivity(value) end
function actions.stop() return CnR.stopActivity() end

actions["goto"] = function(admin, p) return p ~= admin and travel(admin, CnR.position(p)) end
function actions.bring(admin, p) return p ~= admin and travel(p, CnR.position(admin)) end

function actions.coords(admin, _, value)
  local spot, coord = {}, CnR.num(-Config.pos.limit, Config.pos.limit)
  spot.x, spot.y, spot.z = value:match("^(%S+) (%S+) (%S+)$")
  for _, axis in ipairs({ "x", "y", "z" }) do
    spot[axis] = coord(tonumber(spot[axis]))
    if not spot[axis] then return false end
  end
  return travel(admin, spot)
end

function actions.mark(admin, _, text, heading)
  local pos = CnR.position(admin)
  if not pos then return false end
  text = CnR.cleanChat(text)
  if text == "" then text = "point" end
  local mark = { text = text, x = pos.x, y = pos.y, z = pos.z, heading = heading }
  mark.id = Database.Insert("INSERT INTO test_marks (text, x, y, z, heading, author) VALUES (?, ?, ?, ?, ?, ?)",
    { text, pos.x, pos.y, pos.z, heading, admin.name })
  marks[#marks + 1] = mark
  Console.Log(("[TEST] znacznik %d: { kind = %q, x = %.1f, y = %.1f, z = %.1f, heading = %.1f },")
    :format(mark.id, text, pos.x, pos.y, pos.z, heading))
  return true
end

function actions.unmark(_, _, value)
  local i = markIndex(value)
  if not i or Database.Execute("DELETE FROM test_marks WHERE id = ?", { marks[i].id }) ~= 1 then return false end
  table.remove(marks, i)
  return true
end

function actions.tomark(admin, _, value)
  local mark = marks[markIndex(value)]
  return mark and travel(admin, mark, mark.heading)
end

local names = {}
for name in pairs(actions) do names[#names + 1] = name end
local function short(v)
  if type(v) == "string" and #v <= 240 and not v:find("%c") then return v end
end

CnR.on("cnr:test", { CnR.oneOf(names), CnR.int(0), short, CnR.num(0, Config.placeEdit.headingMax) }, { cooldown = 100 },
  function(admin, action, id, value, heading)
    if not CnR.isAdmin(admin) then return CnR.say(admin, "admin_no") end
    local target = CnR.players[id]
    if not target or not target.account then return CnR.say(admin, "test_no_player") end
    local done = actions[action](admin, target, value, heading)
    Console.Log(("[TEST] %s: %s %s %s = %s"):format(admin.name, action, target.name, value, done and "ok" or "odmowa"))
    CnR.say(admin, done and "test_done" or "test_failed")
    CnR.pushTest()
  end)
