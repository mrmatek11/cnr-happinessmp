-- Testy działają bez połączenia z usługą zainstalowaną przez administratora.
local fileOpen = io.open
io.open = function(path, ...)
  if path ~= "cnr-auth.key" then return fileOpen(path, ...) end
end
-- Udawane API serwera HappinessMP. Baza to prawdziwy SQLite w pamięci (funkcje SQL_* daje run.py).
Mock = { now = 100000, source = nil, subs = {}, sent = {}, chat = {}, kicked = {}, threads = {}, canceled = false }

Events = {}
function Events.Subscribe(name, fn, remote)
  Mock.subs[name] = Mock.subs[name] or {}
  table.insert(Mock.subs[name], { fn = fn, remote = remote })
end
function Events.GetSource() return Mock.source end
-- prawdziwy serwer 2.6.1 też rzuca błędem, gdy gracza już nie ma
local function connected(id) assert(not Mock.kicked[id], "Client with ID " .. id .. " doesn't exist.") end
function Events.CallRemote(name, id, args)
  connected(id)
  if name == "cnr:say" then Mock.chat[#Mock.chat + 1] = { id = id, text = args[1] } return end
  Mock.sent[#Mock.sent + 1] = { name = name, id = id, args = args }
end
function Events.Cancel() Mock.canceled = true end

Console = { Log = function(text) Mock.log = text end }
Player = {
  GetName = function(id) return "nick" .. id end,
  GetIP = function(id) return "10.0.0." .. id end,
  GetPing = function(id) return 20 + id end,
  IsConnected = function(id) return not Mock.kicked[id] end,
  Kick = function(id, reason) Mock.kicked[id] = reason or true end,
}
-- zegar w testach stoi na godzinie Mock.hour, żeby godzina zdarzeń nie zmieniała kwot
Mock.hour = 12
local date = os.date
os.date = function(format, time)
  local t = date(format, time)
  if format == "*t" and not time then t.hour = Mock.hour end
  return t
end
System = { GetTime = function() return Mock.now end }
Thread = {
  Create = function(fn) table.insert(Mock.threads, { co = coroutine.create(fn), at = Mock.now }) end,
  Pause = function(ms) coroutine.yield(ms) end,
}
Database = {
  Connect = function() end,
  Execute = function(sql, params) return SQL_execute(sql, params) end,
  Insert = function(sql, params) return SQL_insert(sql, params) end,
  Select = function(sql, params)
    local rows = {}
    for i, row in ipairs(SQL_select(sql, params)) do rows[i] = row end
    return rows
  end,
}

-- upływ czasu: wątki budzą się co 50 ms
function Mock.run(ms)
  local stop = Mock.now + ms
  while Mock.now < stop do
    Mock.now = math.min(Mock.now + 50, stop)
    for _, t in ipairs({ table.unpack(Mock.threads) }) do
      if coroutine.status(t.co) ~= "dead" and Mock.now >= t.at then
        local ok, pause = coroutine.resume(t.co)
        assert(ok, pause)
        t.at = Mock.now + (pause or 0)
      end
    end
  end
end

-- zdarzenie od klienta: działa tylko dla subskrypcji zdalnej
function Mock.fire(source, name, ...)
  local found = false
  Mock.kicked[source] = nil
  for _, sub in ipairs(Mock.subs[name] or {}) do
    if sub.remote then
      found = true
      Mock.source = source
      sub.fn(...)
      Mock.source = nil
    end
  end
  assert(found, "brak zdalnej subskrypcji: " .. name)
end

-- zdarzenie wbudowane: nie może być zdalne; source tylko dla playerDamage
function Mock.builtin(name, ...)
  assert(Mock.subs[name], "brak subskrypcji: " .. name)
  if name == "playerDisconnect" then Mock.kicked[...] = true end
  for _, sub in ipairs(Mock.subs[name]) do
    assert(not sub.remote, "zdarzenie wbudowane nie może być zdalne: " .. name)
    sub.fn(...)
  end
end

-- ostatnie zdarzenie o tej nazwie wysłane do gracza, albo nil
function Mock.last(id, name)
  for i = #Mock.sent, 1, -1 do
    if Mock.sent[i].id == id and Mock.sent[i].name == name then return Mock.sent[i].args end
  end
end

-- ostatnie dane dla strony GUI gracza: Mock.ui(1, "daily") -> tabela albo nil
function Mock.ui(id, name)
  for i = #Mock.sent, 1, -1 do
    local e = Mock.sent[i]
    if e.id == id and e.name == "cnr:ui" and e.args[1] == name then return e.args[2] end
  end
end

function Mock.load(...)
  for _, file in ipairs({ ... }) do
    dofile(ROOT .. "/resources/cnr/" .. file .. ".lua")
    if file == "server/core" then
      CnR.banned = function() return false end -- prawdziwe daje server/admin
      CnR.recordFight = function() end -- te i dwa następne: server/data
      CnR.fights = function() return { kills = 0, deaths = 0 } end
      CnR.truckStats = function() return { runs = 0 } end
    end
  end
end

-- gracz gotowy do gry bez przechodzenia przez logowanie
function Mock.join(id, role, x)
  Mock.fire(id, "cnr:join", "rs" .. id, "pl")
  local p = CnR.players[id]
  p.account, p.role = id, role
  p.money, p.xp, p.level = 0, 0, 1
  if x then Mock.fire(id, "cnr:pos", x, 0.0, 0.0, true) end
  return p
end

-- Przeskok do wydania, z aktualną pozycją gracza.
function Mock.waitCar(p)
  Mock.now = assert(p.carCall, Mock.log).due
  p.pos.at = Mock.now
  Mock.run(Config.tick)
end

-- Testy samych liczników, bez modułu server/data.
function Mock.claimReward(player, cash, points, claim)
  if not claim() then return false end
  CnR.pay(player, cash)
  CnR.addXp(player, points, true)
  return true
end
