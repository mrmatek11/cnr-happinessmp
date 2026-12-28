-- Klient na udawanym API. Liczbę argumentów natyw sprawdzamy z definicjami HappinessMP.
local defs = {}
local file = assert(io.open(DEFS, "rb"))
assert(load(file:read("a"), "@definitions", "t", defs))() -- puste środowisko: obcy kod nic nie widzi
file:close()

local now, threads, subs, sent, chat = 100000, {}, {}, {}, {}
local me = { x = 0.0, y = 0.0, z = 0.0, heading = 0.0, health = 200, dead = false, model = 0 }
local raised = {} -- wywołania ResurrectNetworkPlayer

local natives = {
  GetPlayerId = function() return 0 end,
  GetPlayerChar = function() return 1 end,
  GetHashKey = function() return 42 end,
  IsCharModel = function(_, model) return me.model == model end,
  HasModelLoaded = function() return true end,
  ChangePlayerModel = function(_, model) me.model = model end,
  ResurrectNetworkPlayer = function(_, x, y, z, heading)
    raised[#raised + 1] = { x, y, z, heading }
    me.x, me.y, me.z, me.heading, me.dead = x, y, z, heading, false
  end,
  SetCharHealth = function(_, health) me.health, me.dead = health, health < 100 end,
  GetCharHealth = function() return me.health end,
  IsPlayerDead = function() return me.dead end,
  IsCharDead = function() return me.dead end,
  IsCharInAnyCar = function() return false end,
  GetCharCoordinates = function() return me.x, me.y, me.z end,
  GetCharHeading = function() return me.heading end,
  HowLongHasNetworkPlayerBeenDeadFor = function() return 0 end,
}

Game = setmetatable({}, { __index = function(_, name)
  local def = assert(defs.Game[name], "nie ma takiej natywy: " .. name)
  return function(...)
    local want, got = debug.getinfo(def, "u").nparams, select("#", ...)
    assert(got == want, ("Game.%s: %d argumentów zamiast %d"):format(name, got, want))
    for i = 1, got do
      assert(select(i, ...) ~= nil, ("Game.%s: argument %d to nil"):format(name, i))
    end
    if natives[name] then return natives[name](...) end
  end
end })

Events = {
  Subscribe = function(name, fn, remote)
    subs[name] = subs[name] or {}
    table.insert(subs[name], { fn = fn, remote = remote })
  end,
  CallRemote = function(name, args) sent[#sent + 1] = { name = name, args = args } end,
}
Chat = { AddMessage = function(text) chat[#chat + 1] = text end }
Console = { Log = function() end }
Player = { GetRockstarID = function() return 7 end, GetServerID = function() return 1 end }
System = { GetTime = function() return now end }
Thread = {
  Create = function(fn) threads[#threads + 1] = { co = coroutine.create(fn), at = now } end,
  Pause = function(ms) coroutine.yield(ms) end,
}

local function fire(name, remote, ...)
  assert(subs[name], "brak subskrypcji: " .. name)
  for _, sub in ipairs(subs[name]) do
    assert(not remote or sub.remote, "brak zdalnej subskrypcji: " .. name)
    sub.fn(...)
  end
end
local function command(text) fire("chatCommand", false, text) end

local function run(ms)
  for _ = 1, ms // 100 do
    now = now + 100
    for _, t in ipairs(threads) do
      if coroutine.status(t.co) == "suspended" and now >= t.at then
        local ok, pause = coroutine.resume(t.co)
        assert(ok, pause)
        t.at = now + (pause or 0)
      end
    end
  end
end

local function count(name)
  local n, last = 0, nil
  for _, e in ipairs(sent) do
    if e.name == name then n, last = n + 1, e end
  end
  return n, last
end
local function said(part)
  for _, text in ipairs(chat) do
    if text:find(part, 1, true) then return true end
  end
  return false
end

for _, f in ipairs { "shared/config", "shared/locale", "client/main", "client/probe" } do
  dofile(ROOT .. "/resources/cnr/" .. f .. ".lua")
end

fire("scriptInit")
run(3000)
assert(count("cnr:join") == 1)
assert(count("cnr:pos") == 0, "pozycja przed spawnem")

fire("sessionInit")
run(3000)
local s = Config.spawn
assert(#raised == 1 and me.x == s.x and me.y == s.y and me.z == s.z and me.heading == s.heading,
  "spawn nie w Config.spawn")
local n, pos = count("cnr:pos")
assert(n > 0 and pos.args[1] == s.x and pos.args[2] == s.y and pos.args[3] == s.z and pos.args[4] == true)

local function die()
  me.dead, me.health = true, 0
  run(2000)
end

me.x, me.y, me.z, me.heading = 10.0, 20.0, 30.0, 90.0
die()
assert(count("cnr:med:down") == 1, "śmierć zgłaszamy raz")
fire("cnr:med:revived", true)
run(1000)
local r = raised[#raised]
assert(#raised == 2 and r[1] == 10.0 and r[2] == 20.0 and r[3] == 30.0 and r[4] == 90.0,
  "podniesienie nie tam, gdzie leży")
assert(count("cnr:med:up") == 1 and said("OK: podniesiony"))

die()
assert(count("cnr:med:down") == 2, "druga śmierć")
me.dead, me.health = false, 200
run(1000)
assert(said("gra odrodzila sama"))
assert(count("cnr:med:up") == 2 and #raised == 2)

command("/revive 5")
local revives, last = count("cnr:med:revive")
assert(revives == 1 and last.args[1] == 5 and math.type(last.args[1]) == "integer")
command("/revive abc")
assert(count("cnr:med:revive") == 1, "/revive abc nic nie wysyła")

-- reszta komend: przejdź przez ich natywy
command("/pos")
command("/id")
command("/self")
command("/spawn")
run(1000)
command("/kill")
run(1000)
assert(count("cnr:med:down") == 3, "/kill zabija")
