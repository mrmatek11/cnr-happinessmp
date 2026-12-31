CnR.players = {}

local leaveCallbacks, resetCallbacks = {}, {}
local pairTimes = {}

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

function CnR.muted(player)
  return System.GetTime() < (player.cooldowns.mute or 0)
end

function CnR.canChat(player)
  if not CnR.muted(player) then return true end
  CnR.say(player, "muted", CnR.minutesLeft(player.cooldowns.mute))
  return false
end

-- NOCASE SQLite pomija litery z ogonkami. Zakres dopuszczony przez groupName.
function CnR.fold(name)
  return (name:gsub("[A-Z]", string.lower):gsub("[\xC3-\xC5][\x80-\xBF]", function(ch)
    local n = utf8.codepoint(ch)
    if n <= 222 and n ~= 215 then return utf8.char(n + 32) end
    if n == 376 then return "ÿ" end
    if n >= 256 and n <= 303 or n >= 306 and n <= 311 or n >= 330 and n <= 375 then
      return utf8.char(n | 1)
    end
    if n >= 313 and n <= 328 or n >= 377 and n <= 382 then return utf8.char(n + n % 2) end
    return ch
  end))
end

function CnR.groupName(name)
  local cfg = Config.gang
  name = name:match("^ *(.-) *$"):gsub(" +", " ")
  -- litera z ogonkiem (U+00C0-U+017F) to dwa bajty; po zamianie zostaje samo ASCII, a długość jest w znakach.
  -- Bez %w i %s, bo przy polskich ustawieniach systemu łapią też bajty spoza ASCII.
  local plain = name:gsub("[\xC3-\xC5][\x80-\xBF]", "x")
  if #plain < cfg.nameMin or #plain > cfg.nameMax or not plain:find("^[A-Za-z0-9][A-Za-z0-9 %-'.!&]*$") then
    return nil
  end
  return name
end

function CnR.cleanChat(text)
  return text:gsub("[{}]", ""):match("^%s*(.-)%s*$")
end

-- Tekst na czat ekipy albo gangu: wyczyszczony i przycięty do chatLength znaków. nil = gracz już wie czemu.
function CnR.chatText(player, text, usage)
  if not CnR.canChat(player) then return end
  text = CnR.cleanChat(text)
  if text == "" then return CnR.say(player, usage) end
  local cut = utf8.offset(text, Config.party.chatLength + 1)
  return cut and text:sub(1, cut - 1) or text
end

-- gra swoją rolą: zalogowany, na nogach
function CnR.able(player)
  return player.account ~= nil and player.role ~= nil and not player.dead
end

-- i bez zajęcia: może wejść w zdarzenie
-- Stare klucze w daily i achievements.
function CnR.progressKey(key)
  return key == "truck" and "courier" or key
end

function CnR.free(player)
  return CnR.able(player) and not player.bike and not player.job and not player.rob and not player.race
    and not player.mission
end

-- ruszał się niedawno; stojący nie liczą się do składu
function CnR.active(player)
  return System.GetTime() - player.movedAt < Config.police.afk
end

-- zalogowany gracz z tym kontem albo nil
function CnR.byAccount(id)
  for _, player in pairs(CnR.players) do
    if player.account == id then return player end
  end
end

-- swoi: ekipa albo gang
function CnR.allies(a, b)
  return CnR.sameParty(a, b) or CnR.sameGang ~= nil and CnR.sameGang(a, b)
end

-- swoi albo ten sam adres: nagroda jednego za drugiego byłaby farmieniem
function CnR.linked(a, b)
  return CnR.allies(a, b) or Player.GetIP(a.id) == Player.GetIP(b.id)
end

function CnR.minutesLeft(endsAt)
  return math.ceil((endsAt - System.GetTime()) / Config.minute)
end

-- włączone miejsca na zewnątrz (za ladą i w punktach bazy nic się nie dzieje), dla których fits(place) jest prawdą
function CnR.placesWhere(fits)
  local list = {}
  for _, place in ipairs(Config.places) do
    if not place.disabled and not place.inside and not place.atBase and fits(place) then list[#list + 1] = place end
  end
  return list
end

-- losowy element albo nil
function CnR.pick(list)
  if #list > 0 then return list[math.random(#list)] end
end

local function refuse(player, key)
  if CnR.ready(player, "refused", 2000) then CnR.say(player, key) end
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

    if not opts.guest and not player.account then return refuse(player, "login_first") end
    if opts.role and player.role ~= opts.role then return refuse(player, "wrong_role") end
    if opts.alive and player.dead then return refuse(player, "not_now") end

    local ok, err = pcall(fn, player, table.unpack(args, 1, n))
    if not ok then Console.Log(("[cnr] %s: %s"):format(name, tostring(err))) end
  end, true)
end

-- wołać przy każdym przeniesieniu przez serwer: następna pozycja musi być blisko celu
function CnR.allowTeleport(player, x, y, z)
  player.prev, player.pos = nil, { x = x, y = y, z = z, at = System.GetTime() }
end

-- pozycja punktu albo gracza; nil, gdy gracz nie ma świeżej
function CnR.position(t)
  if t.x then return t end
  local pos = t.pos
  if pos and System.GetTime() - pos.at <= Config.pos.maxAge then return pos end
end

function CnR.near(a, b, dist)
  local p, q = CnR.position(a), CnR.position(b)
  return p ~= nil and q ~= nil and CnR.distance(p, q) <= dist
end

-- IsConnected: przy wyjściu gracza kończymy jego napad czy zadanie, a jego już nie ma
function CnR.send(player, name, ...)
  if Player.IsConnected(player.id) then Events.CallRemote(name, player.id, { ... }) end
end

-- dane prosto dla strony GUI gracza; nazwy i kształt są w kontrakcie
function CnR.sendUi(player, name, data)
  CnR.send(player, "cnr:ui", name, data)
end

function CnR.say(player, key, ...)
  CnR.send(player, "cnr:say", CnR.t(player.lang, key, ...), CnR.onChat(key), key)
end

function CnR.sendRole(role, name, ...)
  for _, player in pairs(CnR.players) do
    if player.role == role then CnR.send(player, name, ...) end
  end
end

function CnR.sayRole(role, key, ...)
  for _, player in pairs(CnR.players) do
    if player.account and player.role == role then CnR.say(player, key, ...) end
  end
end

function CnR.sayAll(key, ...)
  for _, player in pairs(CnR.players) do CnR.say(player, key, ...) end
end

-- Cooldown rozgrywki. Wołać na końcu, po innych warunkach, bo od razu zapisuje czas.
function CnR.ready(player, key, ms)
  local now = System.GetTime()
  if now < (player.cooldowns[key] or 0) then return false end
  player.cooldowns[key] = now + ms
  return true
end

-- Nagroda za gracza `other` dla `earner`: jedna para kont raz na pairCooldown, a jeden zarabiający raz na
-- rewardCooldown. Bez tego opłacałoby się farmić ze znajomym albo na świeżych kontach.
-- ponytail: wpisy znikają dopiero po restarcie serwera; czyścić, gdyby par były dziesiątki tysięcy
local function pairKey(kind, earner, other)
  -- min/max: zamiana ról nie daje parze drugiego limitu
  return ("%s:%d:%d"):format(kind, math.min(earner.account, other.account),
    math.max(earner.account, other.account))
end

function CnR.pairReady(kind, earner, other)
  local key, now = pairKey(kind, earner, other), System.GetTime()
  local window = pairTimes[key]
  if window and now < window.endsAt then return false end
  if not CnR.ready(earner, "reward:" .. kind, Config.rewardCooldown) then return false end
  pairTimes[key] = { endsAt = now + Config.pairCooldown }
  return true
end

-- Zabicie zamyka okno bounty. Tylko areszt może mieć kolejne wypłaty.
function CnR.arrestFactor(cop, target)
  local key = pairKey("bounty", cop, target)
  local now, factors = System.GetTime(), Config.police.repeatFactors
  local window = pairTimes[key]
  if not window or now >= window.endsAt then
    window = { endsAt = now + Config.pairCooldown, count = 0 }
  end
  local factor = window.count and factors[window.count + 1]
  if not factor or not CnR.ready(cop, "reward:bounty", Config.rewardCooldown) then return end
  window.count = window.count + 1
  pairTimes[key] = window
  return factor
end

-- tylko dla panelu testowego: ta sama para znowu dostaje nagrody
function CnR.clearPairs() pairTimes = {} end

local function callAll(list, label, player)
  for _, fn in ipairs(list) do
    local ok, err = pcall(fn, player)
    if not ok then Console.Log(("[cnr] %s: %s"):format(label, tostring(err))) end
  end
end

function CnR.every(ms, fn)
  Thread.Create(function()
    while true do
      callAll({ fn }, "every")
      Thread.Pause(ms)
    end
  end)
end

-- Wypłata nagrody. Nieudany zapis nie przepada: ponawiamy go, a przy wyjściu dopisuje go save w data.lua.
-- ponytail: zaległość jest w pamięci, więc przepadnie, gdy serwer padnie przed udanym zapisem
function CnR.pay(player, amount)
  if not player.account then return end
  amount = math.floor(amount)
  if CnR.addMoney(player, amount) then return end
  player.unpaid = (player.unpaid or 0) + amount
  CnR.say(player, "payment_late")
end

CnR.every(5000, function()
  for _, player in pairs(CnR.players) do
    if player.unpaid and CnR.addMoney(player, player.unpaid) then player.unpaid = nil end
  end
end)

function CnR.onLeave(fn)
  leaveCallbacks[#leaveCallbacks + 1] = fn
end

-- Przerywa bieżące działania gracza (napad, areszt, zadanie): śmierć, areszt, zmiana roli, wyjście.
function CnR.onReset(fn)
  resetCallbacks[#resetCallbacks + 1] = fn
end

function CnR.reset(player)
  callAll(resetCallbacks, "onReset", player)
end

-- wbudowane zdarzenie: bez `true`, klient nie może go udać
Events.Subscribe("playerDisconnect", function(serverID)
  local player = CnR.players[serverID]
  if not player then return end
  player.leaving = true
  CnR.reset(player)
  callAll(leaveCallbacks, "onLeave", player)
  CnR.players[serverID] = nil
end)

local function toLang(v)
  return v == "pl" and "pl" or "en"
end

CnR.on("cnr:join", { CnR.str(64), toLang }, { guest = true, join = true }, function(player, rockstarId, lang)
  if CnR.players[player.id] then return end
  player.name = Player.GetName(player.id):gsub("[{}]", "") -- bez kodów kolorów {RRGGBB} w cudzym czacie
  player.rockstarId, player.lang = rockstarId, lang
  if CnR.banned(player) then return end
  player.stars, player.bounty, player.loot, player.dead, player.speed = 0, 0, 0, false, 0
  player.movedAt = System.GetTime()
  CnR.players[player.id] = player
  if CnR.syncPlaces then CnR.syncPlaces(player) end
  if CnR.syncAtms then CnR.syncAtms(player) end
  if CnR.guestLimit then CnR.guestLimit(player) end
end)

local coord = CnR.num(-Config.pos.limit, Config.pos.limit)

CnR.on("cnr:pos", { coord, coord, coord, CnR.oneOf({ true, false, "insideFoot", "insideCar" }) }, { guest = true }, function(player, x, y, z, onFoot)
  local now = System.GetTime()
  local new = { x = x, y = y, z = z, at = now }
  local old = player.pos
  -- czas liczony od ostatniej PRZYJĘTEJ pozycji, więc uczciwy gracz po teleporcie sam wraca
  local seconds = old and (now - old.at) / 1000
  -- zapas też rośnie z czasem, inaczej częste zgłoszenia podnosiłyby limit prędkości
  if old and CnR.distance(old, new) > Config.pos.maxSpeed * seconds + Config.pos.slack * math.min(1, seconds) then return end
  player.speed = old and now > old.at and CnR.distance(old, new) / seconds or 0
  if player.speed > 1 then player.movedAt = now end
  player.interior = onFoot == "insideFoot" or onFoot == "insideCar"
  player.prev, player.pos, player.onFoot = old, new, onFoot == true or onFoot == "insideFoot"
  if player.bike then CnR.bikePosition(player) end
end)

CnR.on("cnr:lang", { CnR.oneOf({ "pl", "en" }) }, { guest = true }, function(player, lang)
  player.lang = lang
end)

-- pozycja przychodzi co sekundę, więc liczy się odcinek od poprzedniej: szybkie auto przeskoczyłoby punkt
function CnR.crossed(player, spot, radius)
  local b = CnR.position(player)
  if not b then return false end
  local a = player.prev and b.at - player.prev.at <= 2 * Config.pos.interval and player.prev or b
  local dx, dy = b.x - a.x, b.y - a.y
  local len = dx * dx + dy * dy
  local t = len > 0 and math.max(0, math.min(1, ((spot.x - a.x) * dx + (spot.y - a.y) * dy) / len)) or 0
  return CnR.distance({ x = a.x + t * dx, y = a.y + t * dy, z = a.z + t * (b.z - a.z) }, spot) <= radius, t
end

function CnR.startRoute(player, kind, spots)
  if not CnR.position(player) then return CnR.say(player, "work_no_pos") end
  local best, dist
  for id, spot in ipairs(spots) do
    local d = CnR.distance(player.pos, spot)
    if not spot.disabled and (not dist or d < dist) then best, dist = id, d end
  end
  CnR.send(player, "cnr:" .. kind .. ":route", best)
  CnR.say(player, kind .. "_route", math.ceil(dist / 10) * 10)
end

function CnR.checkRecord(track, player, ms)
  local time, best = ms / 1000, CnR.raceRecord(track)
  if not best or ms < best.ms then
    CnR.setRaceRecord(track, player, ms)
    -- pierwszy przejazd trasy to nie wieść dla całego serwera
    if best then CnR.sayAll("race_new_record", player.name, time, best.ms / 1000) else CnR.say(player, "race_first_record", time) end
  end
end
