CnR.lang = Config.lang
CnR.spawned = false -- true po pierwszym postawieniu na mapie
CnR.state = { role = "", money = 0, xp = 0, level = 1, stars = 0, loot = 0 }

local commands, markers = {}, {}

-- Błąd skryptu idzie do logu gry i raz na sesję do logu serwera; bez tego nikt by się o nim nie dowiedział.
local reported, reports = {}, 0
function CnR.report(err)
  local text = tostring(err):gsub("[^\32-\126]", "?"):sub(1, Config.errors.length)
  if text == "" or reported[text] then return end
  reported[text] = true
  Console.Log("[cnr] " .. text)
  reports = reports + 1
  if reports <= Config.errors.max then Events.CallRemote("cnr:error", { text }) end
end

-- jak pcall, tylko zgłasza błąd
function CnR.try(fn, ...)
  local out = table.pack(pcall(fn, ...))
  if not out[1] then CnR.report(out[2]) end
  return table.unpack(out, 1, out.n)
end

-- Jednorazowy wątek.
function CnR.thread(fn)
  Thread.Create(function() CnR.try(fn) end)
end

-- Pętla na całą grę: po błędzie rusza od nowa, zamiast zniknąć do końca sesji.
function CnR.loop(fn)
  Thread.Create(function()
    while not CnR.try(fn) do Thread.Pause(Config.errors.pause) end
  end)
end

-- Czat gry; client/chat.lua podmienia obie funkcje na własny czat.
function CnR.chat(text) Chat.AddMessage(text) end
function CnR.chatOpen() return Chat.IsInputActive() end

-- Powiadomienie na ekranie; chat = true: na czat, a przy otwartym menu także w nim.
-- Bez działającej strony wszystko idzie na czat.
local function tell(text, chat, key) -- key wybiera ikonę
  local page = CnR.uiReady and CnR.uiReady()
  if chat or not page then CnR.chat(text) end
  if page and (CnR.menu or not chat) then CnR.ui("toast", { text = text, key = key }) end
end

function CnR.show(key, ...)
  tell(CnR.t(CnR.lang, key, ...), CnR.onChat(key), key)
end

function CnR.me()
  local id = Game.GetPlayerId()
  return id, Game.GetPlayerChar(id)
end

function CnR.here(char)
  if not char then char = select(2, CnR.me()) end
  local x, y, z = Game.GetCharCoordinates(char)
  return { x = x, y = y, z = z }
end

-- CnR.command("/rob", fn): fn dostaje słowa wpisane po komendzie
function CnR.command(name, fn)
  commands[name] = fn
end

-- komenda, która tylko zgłasza zamiar serwerowi
function CnR.sends(command, event, ...)
  local args = { ... }
  CnR.command(command, function() Events.CallRemote(event, args) end)
end

function CnR.hear(name, fn)
  Events.Subscribe(name, function(...) CnR.try(fn, ...) end, true)
end

-- sprzątanie po zatrzymaniu trybu
function CnR.onStop(fn)
  Events.Subscribe("resourceStop", function(name)
    if name == "cnr" then fn() end
  end)
end

-- Napis nad punktem na mapie, na jedną klatkę. key = wpis z Text.AddEntry, offset = ułamek ekranu w górę.
local function project(x, y, z)
  local cam = Game.GetGameCam()
  local cx, cy, cz = Game.GetCamPos(cam)
  local rx, _, rz = Game.GetCamRot(cam)
  local width, height = Game.GetScreenResolution()
  local pitch, yaw, dx, dy, dz = math.rad(rx), math.rad(rz), x - cx, y - cy, z - cz
  local ahead = dy * math.cos(yaw) - dx * math.sin(yaw)
  local depth = ahead * math.cos(pitch) + dz * math.sin(pitch)
  if depth < 0.1 then return end
  local half = depth * math.tan(math.rad(Game.GetCamFov(cam)) / 2) -- fov w pionie
  local side, up = dx * math.cos(yaw) + dy * math.sin(yaw), dz * math.cos(pitch) - ahead * math.sin(pitch)
  return 0.5 + side / (2 * half * width / height), 0.5 - up / (2 * half)
end

function CnR.worldText(key, x, y, z, colour, alpha, scale, offset, log)
  local sx, sy = project(x, y, z)
  if not sx then return end
  if log then
    local width, height = Game.GetScreenResolution()
    log("tag x=%.1f y=%.1f ekran=%dx%d", sx * width, sy * height, width, height)
  end
  sy = sy - offset
  if sx < 0 or sx > 1 or sy < 0 or sy > 1 then return end
  Game.SetTextCentre(true)
  Game.SetTextDropshadow(2, 0, 0, 0, 255) -- jasne tło
  Game.SetTextScale(scale, scale)
  Game.SetTextColour(colour[1], colour[2], colour[3], alpha)
  Game.DisplayText(sx, sy, key)
  Game.SetTextCentre(false)
end

-- Napis nad miejscem, na jedną klatkę: nazwa, a pod nią co tu zrobić (klawisz i komenda).
local labels, entries, hints = {}, 0, true
CnR.command("/hints", function() hints = not hints end)

local function entry(text)
  if not labels[text] then
    entries = entries + 1
    labels[text] = "CNRL" .. entries
    Text.AddEntry(labels[text], text)
  end
  return labels[text]
end

function CnR.placeLabel(place, kind, hint, colour)
  if not hints then return end
  local cfg, x, y, z = Config.markers, place.x + 0.0, place.y + 0.0, place.z + Config.markers.height
  CnR.worldText(entry(CnR.t(CnR.lang, "place_" .. kind)), x, y, z, colour, 255, cfg.scale, cfg.line)
  if hint then CnR.worldText(entry(hint), x, y, z, { 255, 255, 255 }, 255, cfg.hintScale, 0) end
end

-- "E: rozmowa", a na padzie "LB: rozmowa"
function CnR.keyHint(text)
  return (Game.IsUsingController() and Config.pad.use.name or Config.keys.use.name) .. ": " .. CnR.t(CnR.lang, text)
end

-- Stała ikona miejsca. Legenda mapy bierze tekst ASCII, więc bez polskich liter. text = gotowa nazwa zamiast place_kind.
local ascii = { ["ą"] = "a", ["ć"] = "c", ["ę"] = "e", ["ł"] = "l", ["ń"] = "n", ["ó"] = "o", ["ś"] = "s", ["ź"] = "z", ["ż"] = "z", ["Ś"] = "S", ["Ż"] = "Z" }
function CnR.placeBlip(place, sprite, kind, text)
  local blip = Game.AddBlipForCoord(place.x + 0.0, place.y + 0.0, place.z + 0.0)
  Game.ChangeBlipSprite(blip, sprite)
  Game.ChangeBlipNameFromAscii(blip, ((text or CnR.t(CnR.lang, "place_" .. kind)):gsub(utf8.charpattern, ascii)))
  Game.SetBlipAsShortRange(blip, true)
  return blip
end

local routed = {} -- klucze znaczników z trasą GPS

-- Znacznik na mapie; ten sam klucz przesuwa istniejący. sprite: https://happinessmp.net/docs/game/blips
function CnR.marker(key, x, y, z, sprite, route, colour)
  local blip = markers[key]
  if blip then
    Game.SetBlipCoordinates(blip, x + 0.0, y + 0.0, z + 0.0)
    if colour then Game.ChangeBlipColour(blip, colour) end
    return
  end
  blip = Game.AddBlipForCoord(x + 0.0, y + 0.0, z + 0.0)
  Game.ChangeBlipSprite(blip, sprite)
  if route then Game.SetRoute(blip, true) end
  routed[key] = route or nil
  if colour then Game.ChangeBlipColour(blip, colour) end
  markers[key] = blip
end

function CnR.routeTo(key, enabled)
  if not markers[key] then return end
  Game.SetRoute(markers[key], enabled)
  routed[key] = enabled or nil
end

-- Czy GPS prowadzi już do czegoś innego niż `key`. Gra pokazuje jedną trasę, więc nowa zabrałaby starą.
function CnR.hasRoute(key)
  for other in pairs(routed) do if other ~= key then return true end end
  return false
end

function CnR.unmark(key)
  if markers[key] then Game.RemoveBlip(markers[key]) end
  markers[key], routed[key] = nil, nil
end

CnR.onStop(function()
  for key in pairs(markers) do CnR.unmark(key) end
end)

-- Stawia gracza na nogi w podanym miejscu; działa dla żywego i dla martwego.
function CnR.raise(x, y, z, heading)
  local id = Game.GetPlayerId()
  CnR.raisedAt = System.GetTime()
  Game.ResurrectNetworkPlayer(id, x + 0.0, y + 0.0, z + 0.0, heading + 0.0)
  local char = Game.GetPlayerChar(id)
  Game.ClearCharTasksImmediately(char)
  Game.SetCharHealth(char, Config.medic.health)
  -- Po śmierci gra nie oddaje sterowania sama.
  Game.FreezeCharPosition(char, false)
  Game.SetPlayerControlForNetwork(id, true, false)
end

-- losowy punkt na drodze co najmniej cfg.minSpawn od `me`; fits(spot, odległość) może go odrzucić
function CnR.roadSpot(me, cfg, fits)
  for _ = 1, cfg.attempts do
    local angle = math.random() * 2 * math.pi
    local r = math.random(cfg.minSpawn, cfg.maxSpawn)
    local ok, x, y, z, heading = Game.GetClosestCarNodeWithHeading(
      me.x + r * math.cos(angle), me.y + r * math.sin(angle), me.z + 0.0)
    if ok then
      local spot = { x = x, y = y, z = z }
      local d = CnR.distance(me, spot)
      if d >= cfg.minSpawn and (not fits or fits(spot, d)) then return x, y, z, heading end
    end
  end
end

-- NIESPRAWDZONE w grze: pokój postaci może być lokalny. Wywołanie przy tworzeniu i co 250 ms.
-- Czekamy na wnętrze, a po pierwszym zapisie sprawdzamy tylko raz, czy klucz się utrzymał.
function CnR.pedRoom(ped, entry, at)
  if entry.roomDone or not (at.room or at.inside) then return end
  local now = System.GetTime()
  if now < (entry.roomAt or 0) then return end
  entry.roomAt = now + 500
  if Game.GetKeyForCharInRoom(ped) ~= 0 then
    entry.roomDone = true
    return
  end
  local interior = Game.GetInteriorAtCoords(at.x + 0.0, at.y + 0.0, at.z + (at.inside and 0.0 or 1.0))
  if interior <= 0 then return end
  local key
  if at.room then
    key = Game.GetHashKey(at.room)
  else
    local _, char = CnR.me()
    local me = CnR.here()
    local x, y, z = Game.GetCharCoordinates(ped)
    if math.abs(me.z - z) > 1.5 or CnR.distance(me, { x = x, y = y, z = z }) > 5 then return end
    if Game.GetInteriorFromChar(char) ~= interior or Game.GetInteriorAtCoords(x, y, z) ~= interior then return end
    key = Game.GetKeyForCharInRoom(char)
    if key == 0 then return end
  end
  Game.SetRoomForCharByKey(ped, key)
  if entry.roomTried then entry.roomDone = true else entry.roomTried = true end
end

-- Tylko z wątku. Zmiana modelu zabiera broń.
function CnR.loadModel(name, hash)
  local model = hash or Game.GetHashKey(name)
  if Game.IsModelInCdimage(model) then
    local untilAt = System.GetTime() + Config.modelTimeout
    Game.RequestModel(model)
    while System.GetTime() < untilAt do
      if Game.HasModelLoaded(model) then return model end
      Thread.Pause(0)
    end
    Game.MarkModelAsNoLongerNeeded(model)
  end
  Console.Log("[cnr] Nie wczytano modelu: " .. name)
  return nil
end

function CnR.setModel(name)
  local id, char = CnR.me()
  if Game.IsCharModel(char, Game.GetHashKey(name)) then return true end
  local model = CnR.loadModel(name)
  if not model then return false end
  Game.ChangePlayerModel(id, model)
  Game.MarkModelAsNoLongerNeeded(model)
  return true
end

-- Gra sama nie stawia gracza na mapie, musi to zrobić skrypt. Tylko z wątku.
function CnR.spawn()
  local s = Config.spawn
  if not CnR.setModel(s.model) then CnR.setModel(Config.fallbackModel) end
  Game.RequestCollisionAtPosn(s.x, s.y, s.z)
  CnR.raise(s.x, s.y, s.z, s.heading)
  -- Lokalna postać nie ma numeru sieciowego, a gra czyta go u hosta przy broni upuszczanej po śmierci: GTAIV.exe+0x8D7B0.
  Game.SetDeadPedsDropWeapons(false)

  local _, char = CnR.me()
  Game.SetCharVisible(char, true)
  Game.SetCharCollision(char, true)
  Game.CamRestoreJumpcut()
  Game.ForceLoadingScreen(false)
  Game.DoScreenFadeIn(500)
  CnR.spawned = true
  if CnR.menu == "login" and CnR.openLoginCam then CnR.openLoginCam() end -- okno logowania bywa otwarte przed spawnem
end

Events.Subscribe("sessionInit", function()
  if Config.dev then Console.Log("[TEST] cnr sessionInit") end
  CnR.thread(CnR.spawn)
end)

Events.Subscribe("scriptInit", function()
  if Config.dev then Console.Log("[TEST] cnr scriptInit") end
  Events.CallRemote("cnr:join", { tostring(Player.GetRockstarID()), CnR.lang })
  CnR.show("welcome")

  CnR.loop(function()
    while true do
      if CnR.spawned then
        local _, char = CnR.me()
        local x, y, z = Game.GetCharCoordinates(char)
        local foot = not Game.IsCharInAnyCar(char)
        -- NIESPRAWDZONE w grze: poza wnętrzem indeks powinien być zerem.
        if Game.GetInteriorFromChar(char) ~= 0 then foot = foot and "insideFoot" or "insideCar" end
        Events.CallRemote("cnr:pos", { x, y, z, foot })
      end
      Thread.Pause(Config.pos.interval)
    end
  end)
end)

CnR.hear("cnr:say", tell)

CnR.hear("cnr:state", function(role, money, xp, level, stars, loot, rank)
  CnR.state = { role = role, money = money, xp = xp, level = level, stars = stars, loot = loot, rank = rank }
end)

Events.Subscribe("chatCommand", function(text)
  local words = {}
  for word in text:gmatch("%S+") do words[#words + 1] = word end
  local fn = commands[words[1]]
  if fn then CnR.try(fn, table.unpack(words, 2)) else CnR.show("unknown_command") end
end)

local help = { "help", "help_basics", "help_data", "help_police", "help_medic", "help_mech", "help_work", "help_workshop", "help_freeroam", "help_drift", "help_party", "help_gang", "help_company", "help_race", "help_progress", "help_waves", "help_redzone", "help_club", "help_meet", "help_tips", "help_discord" }

CnR.command("/help", function()
  for _, key in ipairs(help) do CnR.show(key) end
end)

CnR.command("/discord", function() CnR.show("discord_line", Config.discord.link) end)

-- Podpowiedzi na czacie wyjęte z tekstów /help: { name = "/ticket", text = "[ID]" }, po alfabecie.
function CnR.commandHints()
  local found, list = {}, {}
  for _, key in ipairs(help) do
    for name, rest in CnR.t(CnR.lang, key):gmatch("(/[a-z]+)([^/]*)") do
      local text = rest:match("^ *([^,.]*)"):gsub(" +$", "")
      if #text >= #(found[name] or "") then found[name] = text end
    end
  end
  for name, text in pairs(found) do
    if commands[name] then list[#list + 1] = { name = name, text = text } end
  end
  table.sort(list, function(a, b) return a.name < b.name end)
  return list
end

function CnR.setLang(lang)
  if lang ~= "pl" and lang ~= "en" then return CnR.show("lang_usage") end
  CnR.lang = lang
  Events.CallRemote("cnr:lang", { lang })
  if CnR.sendTexts then CnR.sendTexts() end
  CnR.show("lang_set")
end
CnR.command("/lang", CnR.setLang)

-- Wspólny start skoku i toru. NIESPRAWDZONE w grze.
function CnR.starts(kind, cfg)
  local event, blips, nearest, slow = "cnr:" .. kind, {}, nil, 0
  CnR.sends("/" .. kind, event)
  CnR.hear(event .. ":route", function(id)
    local spot = cfg.spots[id]
    CnR.unmark(kind)
    if spot then CnR.marker(kind, spot.x, spot.y, spot.z, cfg.sprite, true) end
  end)
  CnR.onStop(function()
    for _, blip in pairs(blips) do Game.RemoveBlip(blip) end
  end)
  -- char, here i now liczone raz na obieg pętli klienta; bez nich wylicza sam (bike, meet, misje).
  local function draw(char, here, now)
    if not blips[1] then
      for i, spot in ipairs(cfg.spots) do blips[i] = CnR.placeBlip(spot, cfg.sprite, spot.name or kind) end
    end
    if now == nil then now = System.GetTime() end
    if now >= slow then
      slow, nearest = now + 500, nil
      local me, best = here or CnR.here(), Config.markers.distance
      for i, spot in ipairs(cfg.spots) do
        local d = CnR.distance(me, spot)
        if d <= best then nearest, best = i, d end
      end
    end
    local mark = cfg.spots[nearest]
    if mark and not CnR.menu then
      Game.DrawCheckpoint(mark.x + 0.0, mark.y + 0.0, mark.z - 1.0, 1.5, 230, 60, 160)
      char = char or select(2, CnR.me())
      if CnR.distance(here or CnR.here(char), mark) <= Config.markers.text and not Game.IsCharInAnyCar(char) then
        CnR.placeLabel(mark, mark.name or kind, CnR.keyHint(kind .. "_action"), { 255, 120, 200 })
      end
    end
    return nearest
  end
  local function action(char)
    local id = nearest
    if not id or Game.IsCharInAnyCar(char) or CnR.distance(CnR.here(), cfg.spots[id]) > cfg.talk then return end
    return { text = CnR.t(CnR.lang, kind .. "_action"), run = function() Events.CallRemote(event .. ":start", { id }) end }
  end
  return draw, action
end

-- NIESPRAWDZONE w grze: obrys po obrocie. Flaga budynków blokowała cały plac.
function CnR.carBlocked(spot, ground, x1, y1, x2, y2, height)
  local scenery = Config.scenery
  local angle = math.rad(spot.heading)
  local c, s = math.cos(angle), math.sin(angle)
  local x = spot.x + (c * (x1 + x2) - s * (y1 + y2)) / 2
  local y = spot.y + (s * (x1 + x2) + c * (y1 + y2)) / 2
  local w = (math.abs(c) * (x2 - x1) + math.abs(s) * (y2 - y1)) / 2
  local h = (math.abs(s) * (x2 - x1) + math.abs(c) * (y2 - y1)) / 2
  return Game.IsAreaOccupied(x - w, y - h, ground + scenery.floor, x + w, y + h,
    ground + math.max(height, scenery.height) + 0.0, false, true, true, false, false)
end

function CnR.rideBusy(car)
  local _, char = CnR.me()
  if Game.IsCharInCar(char, car) then return true end
  local driver = Game.GetDriverOfCar(car)
  -- GetDriverOfCar bywa -1 albo nil dla pustego auta; liczy się tylko istniejący, żywy kierowca
  if driver and driver ~= 0 and Game.DoesCharExist(driver) and not Game.IsCharDead(driver) then return true end
  return Game.GetNumberOfPassengers(car) > 0
end

-- Po wysadzeniu gra może jeszcze przez chwilę zgłaszać kierowcę.
function CnR.removeRide(car, pending, stopped)
  if not Game.DoesVehicleExist(car) then pending[car] = nil; return end
  if CnR.rideBusy(car) and not Game.IsCarDead(car) then
    if stopped then Game.MarkCarAsNoLongerNeeded(car) else pending[car] = true end
  else
    Game.DeleteCar(car)
    if not Game.DoesVehicleExist(car) then pending[car] = nil; return end
    -- Gra odmówiła: próbujemy dalej, ale nie w nieskończoność, bo czekające auto blokuje następne wezwania.
    local since = type(pending[car]) == "number" and pending[car] or System.GetTime()
    local quit = stopped or System.GetTime() - since >= Config.carCall.giveUp
    if quit then Game.MarkCarAsNoLongerNeeded(car) end
    pending[car] = not quit and since or nil
  end
end
