-- Ludzie w miejscach i przy celach zadań, znaczniki miejsc, napad przez celowanie, podgląd auta w salonie.
-- Wszystko lokalne: serwer o tych postaciach i autach nie wie.

-- sprite'y: https://happinessmp.net/docs/game/blips
local sprites = { food = 57, shop = 78, clothes = 50, bar = 47, club = 51, garage = 75, dealer = 68, guns = 59,
  bank = 72, hospital = 62, police = 60, base = 94, docks = 79 }
local menus = { base = true, dealer = true, guns = true, clothes = true, bank = true, food = true, shop = true,
  bar = true, club = true, hospital = true, police = true, garage = true }
local hysteresis, turnDistance, aimPause = 10, 6, 2000

local peds = {}       -- ID miejsca albo "job" -> { place, model, ped (nil, póki model się ładuje) }
local job             -- cel zadania: { kind, x, y, z }
local handsUp = {}    -- placeId -> koniec; tylko na słowo serwera
local defense         -- obrona na tym kliencie do końca naszego udziału
local robUntil = 0    -- koniec naszego napadu
local nextRob = 0
local blips, stopped, started, near = {}, false, false, nil

---------------------------------------------------------------- ludzie

local function exists(entry) return entry.ped and Game.DoesCharExist(entry.ped) end

local function remove(slot)
  local entry = peds[slot]
  peds[slot] = nil
  if entry and exists(entry) then Game.DeleteChar(entry.ped) end
end

local function stand(entry)
  if entry.place.kind == "patient" then Game.TaskCower(entry.ped) else Game.TaskStandStill(entry.ped, -1) end
end

local function add(slot, place, number)
  local models = Config.npc.models[place.kind]
  local entry = { place = place, model = models[(number - 1) % #models + 1] }
  peds[slot] = entry
  Thread.Create(function()
    local model = CnR.loadModel(entry.model)
    if not model then return end -- ponowna próba po wyjściu z zasięgu
    -- w czasie ładowania miejsce mogło wyjść z zasięgu
    if peds[slot] == entry then
      local ped = Game.CreateChar(1, model, place.x + 0.0, place.y + 0.0, place.z + 0.0, false)
      entry.ped = ped
      Game.SetCharDefaultComponentVariation(ped)
      Game.SetBlockingOfNonTemporaryEvents(ped, true)
      Game.SetCharInvincible(ped, true)
      if place.heading then Game.SetCharHeading(ped, place.heading + 0.0) end
      local left = (handsUp[slot] or 0) - System.GetTime()
      if left > 0 then Game.TaskHandsUp(ped, math.floor(left)) else stand(entry) end
    end
    Game.MarkModelAsNoLongerNeeded(model)
  end)
end

local function update(slot, place, number, me)
  if peds[slot] and peds[slot].ped and not exists(peds[slot]) then peds[slot] = nil end
  local d = CnR.distance(me, place)
  if defense and defense.slot == slot and defense.dead then return end
  if not peds[slot] then
    if d <= Config.npc.distance then add(slot, place, number) end
  elseif d > Config.npc.distance + hysteresis then
    remove(slot)
  end
end

-- bez heading w configu obraca się do gracza, który podszedł
local function turn(slot, entry, me)
  local place = entry.place
  if place.heading or place.kind == "patient" or (handsUp[slot] or 0) > System.GetTime()
    or CnR.distance(me, place) > turnDistance then return end
  local heading = math.deg(math.atan(place.x - me.x, me.y - place.y)) % 360.0
  if entry.heading and math.abs((heading - entry.heading + 180) % 360 - 180) < 10 then return end
  entry.heading = heading
  Game.SetCharHeading(entry.ped, heading)
end

function CnR.npcAt(kind, x, y, z)
  if job and job.kind == kind and job.x == x and job.y == y and job.z == z then return end
  remove("job")
  job = Config.npc.models[kind] and { kind = kind, x = x, y = y, z = z } or nil
end

CnR.hear("cnr:market", function(id)
  remove("market")
  local p = Config.places[id]
  CnR.market = p and { kind = "guns", x = p.x, y = p.y, z = p.z }
end)

---------------------------------------------------------------- rozmowa i napad

local function armed(char)
  local usable, weapon = Game.GetCurrentCharWeapon(char)
  return usable and weapon ~= 0
end

local function robbable(slot)
  return math.type(slot) == "integer" and Config.robbery.kinds[Config.places[slot].kind] ~= nil
end

CnR.addAction(function()
  local id, char = CnR.me()
  if CnR.state.stars ~= 0 or System.GetTime() < robUntil or Game.IsCharInAnyCar(char) or Game.IsPlayerDead(id) then
    return
  end
  local me, best, bestDist = CnR.here(), nil, Config.npc.talk
  for slot, entry in pairs(peds) do
    local d = CnR.distance(me, entry.place)
    if math.type(slot) == "integer" and menus[entry.place.kind] and d <= bestDist and exists(entry) then
      best, bestDist = slot, d
    end
  end
  if not best then return end
  local kind = Config.places[best].kind
  local text = kind == "base" and CnR.t(CnR.lang, "ui_base")
    or CnR.t(CnR.lang, "ui_talk", CnR.t(CnR.lang, "place_" .. kind))
  if CnR.state.role == "civ" and robbable(best) and armed(char) then
    text = text .. " · " .. CnR.t(CnR.lang, "ui_rob_hint")
  end
  return { text = text, run = function() CnR.openMenu(kind) end }
end)

local function aim(me)
  local now = System.GetTime()
  if CnR.state.role ~= "civ" or now < nextRob or now < robUntil then return end
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) or not armed(char) then return end
  for slot, entry in pairs(peds) do
    -- z daleka serwer i tak odmówi, więc nie zasypujemy gracza odmowami
    if robbable(slot) and CnR.distance(me, entry.place) <= Config.robbery.radius and exists(entry)
      and (Game.IsPlayerFreeAimingAtChar(id, entry.ped) or Game.IsPlayerTargettingChar(id, entry.ped)) then
      nextRob = now + aimPause
      return Events.CallRemote("cnr:rob:start", { slot })
    end
  end
end

local function defend(me, now)
  local fight = defense
  if not fight or fight.dead then return end
  local entry = peds[fight.slot]
  if now >= robUntil or CnR.distance(me, Config.places[fight.slot]) > Config.robbery.radius then
    defense = nil
    return remove(fight.slot)
  end
  if not entry or not exists(entry) then return end
  local ped = entry.ped
  if entry.fighting then
    if Game.IsCharDead(ped) then
      fight.dead = true
      Events.CallRemote("cnr:clerk:dead", { fight.id })
    end
    return
  end
  if entry.drawing then return end
  entry.drawing = true
  Thread.Create(function()
    local spec = Config.clerk.kinds[entry.place.kind]
    local weapon = Config.weapons[spec.weapon]
    local model = CnR.loadModel(spec.weapon, Game.GetWeapontypeModel(weapon.id))
    if not model then return end
    -- Wczytujemy broń już podczas poddania, ale nie skracamy czasu na reakcję.
    local wait = fight.drawAt - System.GetTime()
    if wait > 0 then Thread.Pause(wait) end
    local left = robUntil - System.GetTime()
    if defense == fight and not fight.dead and peds[fight.slot] == entry and exists(entry)
      and left > 0 and CnR.distance(CnR.here(), entry.place) <= Config.robbery.radius then
      local _, char = CnR.me()
      Game.ClearCharTasks(ped)
      Game.SetCharDropsWeaponsWhenDead(ped, false)
      Game.SetCharHealth(ped, spec.health)
      Game.SetCharAccuracy(ped, spec.accuracy)
      Game.SetCharInvincible(ped, false)
      Game.FreezeCharPosition(ped, true)
      Game.GiveWeaponToChar(ped, weapon.id, weapon.ammo, true)
      Game.TaskCombatTimed(ped, char, math.floor(left))
      entry.fighting = true
    end
    Game.MarkModelAsNoLongerNeeded(model)
  end)
end

CnR.hear("cnr:clerk:down", function(id)
  if defense and defense.id == id then
    defense.dead = true
    remove(defense.slot)
  end
end)

CnR.hear("cnr:rob", function(placeId, msLeft, id, delay, dead)
  if defense then remove(defense.slot); defense = nil end
  if msLeft > 0 and delay and delay >= 0 then
    defense = { slot = placeId, id = id, drawAt = System.GetTime() + delay, dead = dead }
    if dead then remove(placeId) end
  end
  local ends = msLeft > 0 and System.GetTime() + msLeft or 0
  robUntil, handsUp[placeId] = ends, ends
  local entry = peds[placeId]
  if not entry or not exists(entry) then return end
  if msLeft > 0 then
    Game.TaskHandsUp(entry.ped, msLeft)
  else
    Game.ClearCharTasks(entry.ped)
    stand(entry)
  end
end)

---------------------------------------------------------------- podgląd auta

local view     -- { x, y, z, heading, car, model, cam }
local wanted   -- ostatnia prośba strony { model, colour }; tylko ona się liczy

local cfg = Config.camera
local function closePreview()
  wanted = nil
  if not view then return end
  if view.car and Game.DoesVehicleExist(view.car) then Game.DeleteCar(view.car) end
  if view.cam then
    Game.SetCamActive(view.cam, false)
    Game.SetCamPropagate(view.cam, false)
    Game.DestroyCam(view.cam)
    Game.ActivateScriptedCams(false, false)
  end
  view = nil
end
CnR.closePreview = closePreview

-- Jeden uchwyt dla obu podglądów. Przesuwamy cel w lewo prostopadle do osi widoku.
local function camera(x, y, z, tx, ty, tz, offset, fov)
  local dx, dy = tx - x, ty - y
  local scale = offset / math.sqrt(dx * dx + dy * dy)
  local cam = view.cam or Game.CreateCam(cfg.kind)
  Game.SetCamPos(cam, x, y, z)
  Game.PointCamAtCoord(cam, tx - scale * dy, ty + scale * dx, tz)
  if fov then Game.SetCamFov(cam, fov + 0.0) end
  if view.cam then return end
  view.cam = cam
  Game.SetCamActive(cam, true)
  Game.SetCamPropagate(cam, true)
  Game.ActivateScriptedCams(true, true)
end

local function characterAllowed(id, ped, chat)
  return not stopped and Config.preview and CnR.spawned and CnR.logged and CnR.state.stars == 0
    and not CnR.inCustody() and not Game.IsPlayerDead(id) and not Game.IsCharInAnyCar(ped)
    and (chat and not CnR.menu or (CnR.menu == "base" or CnR.menu == "clothes" or CnR.menu == "police")
      and CnR.menuFocused())
end

local function updateCharacter()
  local id, ped = CnR.me()
  local health, armour = Game.GetCharHealth(ped), Game.GetCharArmour(ped)
  if not characterAllowed(id, ped, view.chat) or health < view.health or armour < view.armour then
    return CnR.closeMenu()
  end
  view.health, view.armour = health, armour
  local p, h = CnR.here(), math.rad(Game.GetCharHeading(ped) + view.angle)
  local w, height = Game.GetScreenResolution()
  -- FOV w pionie: ta sama pozycja na ekranie także po zbliżeniu i na 21:9.
  local shift = cfg.distance * math.tan(math.rad(view.fov) / 2) * 2 * cfg.offset * w / height
  local z = p.z + view.frame.z
  camera(p.x - cfg.distance * math.sin(h), p.y + cfg.distance * math.cos(h), z,
    p.x, p.y, z, shift, view.fov)
end

local function character(action, value, chat)
  if action == "off" then
    if view and view.frame then closePreview() end
    return
  end
  if action == "outfits" or action == "look" then
    local frame = cfg.full
    if action == "look" and value ~= nil then
      frame = cfg[cfg.parts[tonumber(value)]]
      if not frame then return end
    end
    local id, ped = CnR.me()
    if not characterAllowed(id, ped, chat) then return end
    if not view or not view.frame then
      closePreview()
      view = { angle = 0, health = Game.GetCharHealth(ped), armour = Game.GetCharArmour(ped), chat = chat }
    end
    if frame ~= view.frame then view.frame, view.fov = frame, frame.fov end
  elseif view and view.frame then
    if action == "left" then view.angle = view.angle - cfg.step
    elseif action == "right" then view.angle = view.angle + cfg.step
    elseif action == "drag" and type(value) == "number" and math.abs(value) <= Game.GetScreenResolution() then
      view.angle = view.angle + value * cfg.drag
    elseif action == "in" then view.fov = math.max(cfg.minFov, view.fov - cfg.zoom)
    elseif action == "out" then view.fov = math.min(cfg.maxFov, view.fov + cfg.zoom) end
  end
end

CnR.onPage("camera", function(action, value) character(action, value, false) end)
CnR.command("/camera", function(action, value) character(action, value, true) end)

local function mayPreview()
  return not stopped and Config.preview and (CnR.menu == "dealer" or CnR.menu == "base")
    and not Game.IsPlayerDead(Game.GetPlayerId())
end

-- kamera z przodu i z boku; patrzy obok auta, żeby było w prawej połowie ekranu (lewą zasłania menu)
local function carCamera()
  local h = math.rad(view.heading)
  local fx, fy = -math.sin(h), math.cos(h)
  local x, y = view.x + 5.0 * fx + 4.0 * fy, view.y + 5.0 * fy - 4.0 * fx
  camera(x, y, view.z + 1.8, view.x, view.y, view.z + 0.5, 2.2)
end

local function place()
  local me = CnR.here()
  local found, x, y, z, heading = Game.GetClosestCarNodeWithHeading(me.x, me.y, me.z)
  if not found then x, y, z, heading = me.x + 5.0, me.y, me.z, 0.0 end
  return { x = x, y = y, z = z, heading = heading }
end

local function show(request)
  local model = CnR.loadModel(request.model)
  if not model then
    if wanted == request then closePreview() end
    return
  end
  if wanted ~= request or not mayPreview() then
    if not wanted or wanted.model ~= request.model then Game.MarkModelAsNoLongerNeeded(model) end
    return
  end
  view = view or place()
  if view.car and Game.DoesVehicleExist(view.car) then Game.DeleteCar(view.car) end
  local car = Game.CreateCar(model, view.x, view.y, view.z, false)
  view.car, view.model = car, request.model
  Game.SetCarHeading(car, view.heading)
  Game.SetCarOnGroundProperly(car)
  Game.FreezeCarPosition(car, true)
  Game.SetCarCanBeDamaged(car, false)
  Game.SetCarProofs(car, true, true, true, true, true)
  Game.ChangeCarColour(car, request.colour, request.colour)
  Game.MarkModelAsNoLongerNeeded(model)
  if not view.cam then carCamera() end
end

CnR.onPage("preview", function(key, colour)
  if key == nil then
    if wanted then closePreview() end
    return
  end
  local car = Config.cars[key]
  colour = math.tointeger(colour)
  local known = false
  for _, c in ipairs(Config.carColours) do
    if c[1] == colour then known = true end
  end
  if not car or not known or not mayPreview() then return end
  if view and view.frame then closePreview() end
  wanted = { model = car.model, colour = colour }
  if view and view.model == car.model and Game.DoesVehicleExist(view.car) then
    return Game.ChangeCarColour(view.car, colour, colour)
  end
  local request = wanted
  Thread.Create(function() show(request) end)
end)

---------------------------------------------------------------- pętla i sprzątanie

function CnR.refreshPlace(id)
  local spot = Config.places[id]
  if near == spot then near = nil end
  remove(id)
  if blips[id] then Game.RemoveBlip(blips[id]) blips[id] = nil end
  if started and not stopped and not spot.disabled and sprites[spot.kind] then
    local blip = Game.AddBlipForCoord(spot.x + 0.0, spot.y + 0.0, spot.z + 0.0)
    Game.ChangeBlipSprite(blip, sprites[spot.kind])
    Game.SetBlipAsShortRange(blip, true)
    blips[id] = blip
  end
end

Events.Subscribe("resourceStop", function(name)
  if name ~= "cnr" then return end
  stopped = true
  if view and view.frame then CnR.closeMenu() else closePreview() end
  for slot in pairs(peds) do remove(slot) end
  for _, blip in pairs(blips) do Game.RemoveBlip(blip) end
  blips = {}
end)

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while not CnR.spawned do Thread.Pause(500) end
    if stopped then return end

    started = true
    for id in ipairs(Config.places) do CnR.refreshPlace(id) end

    local nextSlow = 0
    while not stopped do
      local now = System.GetTime()
      if now >= nextSlow then
        nextSlow = now + 250
        local me = CnR.here()
        for id, spot in ipairs(Config.places) do
          if not spot.disabled and Config.npc.models[spot.kind] then update(id, spot, id, me) end
        end
        if CnR.market then update("market", CnR.market, 1, me) end
        if job then update("job", job, math.floor(math.abs(job.x + job.y)) + 1, me) end

        near = nil
        local best = math.huge
        for slot, entry in pairs(peds) do
          if exists(entry) then
            turn(slot, entry, me)
            local d = CnR.distance(me, entry.place)
            if math.type(slot) == "integer" and d < best then near, best = entry.place, d end
          end
        end
        defend(me, now)
        aim(me)
        if wanted and not mayPreview() then closePreview() end
      end

      -- z - 1: pozycja postaci jest ok. metr nad ziemią
      if near then Game.DrawCheckpoint(near.x + 0.0, near.y + 0.0, near.z - 1.0, 1.5, 255, 170, 0) end
      if view and view.frame then updateCharacter() end
      Thread.Pause((near or view and view.frame) and 0 or 250)
    end
  end)
end)
