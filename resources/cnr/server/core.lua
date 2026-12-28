CnR = CnR or {}
CnR.players = {}

local leaveCallbacks = {}

-- Predykaty: zwracają oczyszczoną wartość albo nil (false to poprawna wartość).
local function finite(v)
  return type(v) == "number" and v > -math.huge and v < math.huge -- NaN nie przechodzi porównań
end

function CnR.num(min, max)
  return function(v)
    if finite(v) and v >= (min or v) and v <= (max or v) then return v end
  end
end

function CnR.int(min, max)
  local num = CnR.num(min, max)
  return function(v)
    if num(v) then return math.tointeger(v) end -- sieć może zamienić 3 na 3.0
  end
end

function CnR.str(maxLen)
  return function(v)
    if type(v) == "string" and #v > 0 and #v <= maxLen and not v:find("%c") then return v end
  end
end

function CnR.oneOf(list)
  return function(v)
    for _, option in ipairs(list) do
      if v == option then return option end
    end
  end
end

function CnR.on(name, checks, opts, fn)
  Events.Subscribe(name, function(...)
    local source = Events.GetSource() -- najpierw, zanim cokolwiek je nadpisze
    local player = CnR.players[source]
    if not player then
      if not opts.join then return end
      player = { id = source, cooldowns = {} }
    end

    -- cooldown przed sprawdzaniem argumentów, żeby spam śmieciami też go zużywał
    local now = System.GetTime()
    if now < (player.cooldowns[name] or 0) then return end
    player.cooldowns[name] = now + (opts.cooldown or Config.defaultCooldown)

    local n = select("#", ...)
    if n ~= #checks then return end
    local args = { ... }
    for i = 1, n do
      local value = checks[i](args[i])
      if value == nil then return end
      args[i] = value
    end

    if not opts.guest and not player.account then return end
    if opts.role and player.role ~= opts.role then return end
    if opts.alive and player.dead then return end

    local ok, err = pcall(fn, player, table.unpack(args, 1, n))
    if not ok then Console.Log(("[cnr] %s: %s"):format(name, tostring(err))) end
  end, true)
end

-- wołać przy każdym przeniesieniu przez serwer: następna pozycja musi być blisko celu
function CnR.allowTeleport(player, x, y, z)
  player.pos = { x = x, y = y, z = z, at = System.GetTime() }
end

-- pozycja punktu albo gracza; nil, gdy gracz nie ma świeżej
local function position(t)
  if t.x then return t end
  local pos = t.pos
  if pos and System.GetTime() - pos.at <= Config.pos.maxAge then return pos end
end

local function distance(a, b)
  return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
end

function CnR.near(a, b, dist)
  local p, q = position(a), position(b)
  return p ~= nil and q ~= nil and distance(p, q) <= dist
end

function CnR.send(player, name, ...)
  Events.CallRemote(name, player.id, { ... })
end

function CnR.say(player, key, ...)
  Chat.SendMessage(player.id, CnR.t(player.lang, key, ...))
end

function CnR.onLeave(fn)
  leaveCallbacks[#leaveCallbacks + 1] = fn
end

-- wbudowane zdarzenie: bez `true`, klient nie może go udać
Events.Subscribe("playerDisconnect", function(serverID)
  local player = CnR.players[serverID]
  if not player then return end
  for _, fn in ipairs(leaveCallbacks) do
    local ok, err = pcall(fn, player)
    if not ok then Console.Log("[cnr] onLeave: " .. tostring(err)) end
  end
  CnR.players[serverID] = nil
end)

local function toLang(v)
  return v == "pl" and "pl" or "en"
end

CnR.on("cnr:join", { CnR.str(64), toLang }, { guest = true, join = true }, function(player, rockstarId, lang)
  if CnR.players[player.id] then return end
  player.name = Player.GetName(player.id):gsub("[{}]", "") -- bez kodów kolorów {RRGGBB} w cudzym czacie
  player.rockstarId, player.lang = rockstarId, lang
  player.stars, player.loot, player.dead = 0, 0, false
  CnR.players[player.id] = player
end)

local coord = CnR.num(-Config.pos.limit, Config.pos.limit)

-- domyślny cooldown zostaje: bez niego spam dodawałby `slack` metrów na każde wywołanie
CnR.on("cnr:pos", { coord, coord, coord, CnR.oneOf({ true, false }) }, { guest = true }, function(player, x, y, z, onFoot)
  local now = System.GetTime()
  local new = { x = x, y = y, z = z, at = now }
  local old = player.pos
  -- czas liczony od ostatniej PRZYJĘTEJ pozycji, więc uczciwy gracz po teleporcie sam wraca
  if old and distance(old, new) > Config.pos.maxSpeed * (now - old.at) / 1000 + Config.pos.slack then return end
  player.pos, player.onFoot = new, onFoot
end)
