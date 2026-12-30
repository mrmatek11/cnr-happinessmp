-- Udawane API klienta HappinessMP, ładowane po mock.lua (stamtąd: wątki, czas, Mock.run/builtin/fire/load).
-- Każda funkcja z definicji ma atrapę, która sprawdza liczbę i typy argumentów.
-- Test podmienia pojedyncze: Client.natives.GetCharHealth = function(char) return 50 end
Client = { natives = {}, sent = {}, chat = {}, log = {}, calls = {}, page = {} }
local PAGE = 77 -- numer strony GUI

local file = assert(io.open(DEFS, "rb"))
local source = file:read("a")
file:close()
local defs = {}
assert(load(source, "@definitions", "t", defs))() -- puste środowisko: obcy kod nic nie widzi

-- adnotacje nad każdą funkcją: notes.Game.SetRoute = { param = { blipIndex = "integer" }, returns = {} }
local notes, tableName, param, returns = {}, nil, {}, {}
for line in source:gmatch("[^\n]+") do
  local t, pname, ptype = line:match("^(%a+) = %{"), line:match("^%-%-%-@param ([%w_]+%??) ([%w_]+)")
  local rtype, fname = line:match("^%-%-%-@return ([%w_]+)"), line:match("^([%w_]+) = function")
  if t then tableName, notes[t] = t, {}
  elseif pname then param[pname] = ptype
  elseif rtype then returns[#returns + 1] = rtype
  elseif fname and tableName then
    notes[tableName][fname] = { param = param, returns = returns }
    param, returns = {}, {}
  end
end

local function fits(kind, v)
  if kind == "integer" then return math.type(v) == "integer" end
  if kind == "number" then return math.type(v) == "float" end -- kontrakt 1.10: klient dodaje + 0.0
  if kind == "string" or kind == "boolean" then return type(v) == kind end
  return true
end

local handles = 0
local function plausible(kind, name)
  if kind == "integer" then handles = handles + 1; return handles end
  if kind == "number" then return 0.0 end
  if kind == "boolean" then return name:find("^Has.*Loaded") ~= nil or name:find("^Does.*Exist") ~= nil end
  if kind == "string" then return "" end
  if kind == "table" then return {} end
end

local function stubs(tname, overrides)
  return setmetatable({}, { __index = function(_, name)
    local full = tname .. "." .. name
    local def = assert(defs[tname][name], "nie ma takiej funkcji: " .. full)
    local note = notes[tname][name]
    local info = debug.getinfo(def, "uS")
    local names = {}
    for i = 1, info.nparams do names[i] = debug.getlocal(def, i) end
    return function(...)
      local got, args = select("#", ...), { ... }
      assert(got <= #names or info.isvararg, ("%s: %d argumentów zamiast %d"):format(full, got, #names))
      for i, pname in ipairs(names) do
        local kind, optional = note.param[pname], false
        if not kind then kind, optional = note.param[pname .. "?"], note.param[pname .. "?"] ~= nil end
        if i > got then
          assert(optional, ("%s: %d argumentów zamiast %d"):format(full, got, #names))
        else
          assert(args[i] ~= nil, ("%s: argument %d to nil"):format(full, i))
          assert(fits(kind, args[i]),
            ("%s: argument %d (%s) ma być %s, a jest %s"):format(full, i, pname, kind, tostring(args[i])))
        end
      end
      Client.calls[#Client.calls + 1] = { name = full, args = args }
      if overrides[name] then return overrides[name](...) end
      local out = {}
      for i, kind in ipairs(note.returns) do out[i] = plausible(kind, name) end
      return table.unpack(out, 1, #note.returns)
    end
  end })
end

Game = stubs("Game", Client.natives)
local hashes, nextHash = {}, 1000
local function defaults()
  local n = Client.natives
  for name in pairs(n) do n[name] = nil end
  n.IsModelInCdimage = function() return true end
  n.GetPlayerId = function() return 0 end
  n.GetPlayerChar = function() return 1 end
  n.GetClosestCarNodeWithHeading = function(x, y, z) return true, x, y, z, 0.0 end
  n.GetNthClosestCarNodeWithHeading = function(x, y, z, i) return true, x + i * 6.0, y, z, 0.0 end
  n.GetInteriorFromChar = function() return 0 end
  local removed = {}
  n.DeleteCar = function(car) removed[car] = true end
  n.DoesVehicleExist = function(car) return not removed[car] end
  n.SetCarOnGroundProperly = function() return true end
  n.GetModelDimensions = function() return -1.0, -2.0, -0.5, 1.0, 2.0, 1.5 end
  n.GetDriverOfCar = function() return 0 end
  n.GetNumberOfPassengers = function() return 0 end
  n.GetHashKey = function(s)
    if not hashes[s] then nextHash = nextHash + 1; hashes[s] = nextHash end
    return hashes[s]
  end
  n.GetScreenResolution = function() return 1920, 1080 end
  n.IsGameKeyboardKeyJustPressed = function(key)
    local down = Client.key == key
    if down then Client.key = nil end
    return down
  end
end
defaults()

Chat = stubs("Chat", { AddMessage = function(text) Client.chat[#Client.chat + 1] = text end })
Player = stubs("Player", { GetRockstarID = function() return 7 end, GetServerID = function() return 1 end })
Text, Gizmo, Resource = stubs("Text", {}), stubs("Gizmo", {}), stubs("Resource", {})
WebUI = stubs("WebUI", {
  Create = function(url) return url:find("chat.html", 1, true) and PAGE + 1 or PAGE end,
  GetEventSource = function() return Client.source or PAGE end,
  CallEvent = function(page, name, args)
    if page == PAGE + 1 then -- czat: wiersze tam, gdzie wiersze czatu gry
      assert(name == "chat")
      if args[1] == "line" then Client.chat[#Client.chat + 1] = args[2].text end
      Client.chatPage = args[1] == "line" and Client.chatPage or { name = args[1], data = args[2] }
      return
    end
    assert(name == "cnr" and type(args[1]) == "string" and type(args[2]) == "table", "WebUI: cnr, {nazwa, tabela}")
    Client.page[#Client.page + 1] = { name = args[1], data = args[2] }
  end,
})
-- ponytail: Timer nie odpala funkcji; dopisać, gdy któryś plik klienta zacznie go używać
Timer = stubs("Timer", {})
JSON = stubs("JSON", {})
Console = { Log = function(text) Client.log[#Client.log + 1] = text end }

function Events.CallRemote(name, args)
  assert(type(name) == "string" and (args == nil or type(args) == "table"), "CallRemote(nazwa, {argumenty})")
  local n = 0
  for _, v in pairs(args or {}) do
    n = n + 1
    local t = type(v)
    assert(t == "number" or t == "string" or t == "boolean", name .. ": argument typu " .. t)
  end
  assert(n == #(args or {}), name .. ": dziura w argumentach")
  -- tryb łapie własne błędy, więc bez tego przeszłyby przez testy po cichu
  if name == "cnr:error" and not args[1]:find("^pomiar") and not Client.errorsAllowed then error("błąd u klienta: " .. args[1], 0) end
  Client.sent[#Client.sent + 1] = { name = name, args = args or {} }
end
function Events.Call(name, args)
  for _, sub in ipairs(Mock.subs[name] or {}) do sub.fn(table.unpack(args or {})) end
  return true
end

function Thread.WaitUntil(fn)
  while not fn() do Thread.Pause(0) end
end

-- świeży klient: bez subskrypcji, wątków, historii, podmian i tabel zasobu
function Client.reset()
  defaults()
  Mock.subs, Mock.threads, CnR, Config = {}, {}, nil, nil
  Client.sent, Client.chat, Client.log, Client.calls, Client.page, Client.key = {}, {}, {}, {}, {}, nil
  Client.errorsAllowed = nil
end

-- strona GUI się wczytała
function Client.ready() Mock.builtin("webUIReady", PAGE) end

-- zdarzenie ze strony: Client.fromPage("send", "cnr:bank")
function Client.fromPage(...) Events.Call("cnr:ui:page", { ... }) end

-- ostatnie dane wysłane do strony pod tą nazwą, albo nil
function Client.shown(name)
  for i = #Client.page, 1, -1 do
    if Client.page[i].name == name then return Client.page[i].data end
  end
end

-- ile razy, i ostatni wpis o tej nazwie (Client.sent albo Client.calls)
function Client.count(list, name)
  local n, last = 0, nil
  for _, e in ipairs(list) do
    if e.name == name then n, last = n + 1, e end
  end
  return n, last
end

function Client.said(part)
  for _, text in ipairs(Client.chat) do
    if text:find(part, 1, true) then return true end
  end
  return false
end
