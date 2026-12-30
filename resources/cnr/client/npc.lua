-- Ludzie w miejscach i przy celach zadań, znaczniki miejsc, napad przez celowanie.
-- Wszystko lokalne: serwer o tych postaciach nie wie.

-- sprite'y: https://happinessmp.net/docs/game/blips; 68 i 94 to w grze blade kropki, 129 tylko w TBoGT
local sprites = { food = 57, shop = 129, clothes = 50, bar = 47, club = 51, garage = 75, dealer = 79, guns = 59,
  bank = 72, hospital = 62, police = 60, base = 29, docks = 48 } -- place ciężarówek oznacza client/trucker.lua
local menus = { base = true, dealer = true, guns = true, clothes = true, bank = true, food = true, shop = true,
  bar = true, club = true, hospital = true, police = true, garage = true }
local cleanOnly = { base = true, dealer = true, guns = true, clothes = true, bank = true, police = true } -- nie dla poszukiwanych
local hysteresis, turnDistance, aimPause = 10, 6, 2000

local peds = {}       -- ID miejsca albo "job" -> { place, model, ped (nil, póki model się ładuje) }
local job             -- cel zadania: { kind, x, y, z }
local handsUp = {}    -- placeId -> koniec; tylko na słowo serwera
local defense         -- obrona na tym kliencie do końca naszego udziału
local robUntil = 0    -- koniec naszego napadu
local nextRob = 0
local blips, stopped, started = {}, false, false
local nearby = {}      -- miejsca z kołem w tej chwili: { place, colour, near, hint }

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

local function create(slot, entry, model, z)
  local place = entry.place
  local ped = Game.CreateChar(1, model, place.x + 0.0, place.y + 0.0, z + 0.0, false)
  entry.ped, entry.at = ped, System.GetTime()
  Game.SetCharDefaultComponentVariation(ped)
  Game.SetBlockingOfNonTemporaryEvents(ped, true)
  -- NIESPRAWDZONE w grze: napastnik przy bankomacie pozostaje przy znaczniku.
  if place.kind == "patrol" then
    entry.fighting = true
    Game.SetCharDropsWeaponsWhenDead(ped, false)
    Game.SetCharHealth(ped, Config.jobs.patrol.health)
    Game.SetCharAccuracy(ped, Config.jobs.patrol.accuracy)
    Game.FreezeCharPosition(ped, true)
  else
    Game.SetCharInvincible(ped, true)
  end
  if place.heading then Game.SetCharHeading(ped, place.heading + 0.0) end
  local left = (handsUp[slot] or 0) - System.GetTime()
  if left > 0 then Game.TaskHandsUp(ped, math.floor(left)) else stand(entry) end
end

local function add(slot, place, number)
  local models = Config.npc.models[place.kind]
  local entry = { place = place, model = models[(number - 1) % #models + 1] }
  peds[slot] = entry
  CnR.thread(function()
    local model = CnR.loadModel(entry.model)
    if not model then
      if place.kind == "patrol" and peds[slot] == entry then CnR.show("patrol_failed") end
      return -- ponowna próba po wyjściu z zasięgu
    end
    -- w czasie ładowania miejsce mogło wyjść z zasięgu
    if peds[slot] == entry then
      create(slot, entry, model, place.z)
    end
    Game.MarkModelAsNoLongerNeeded(model)
  end)
end

-- NIESPRAWDZONE w grze: celowanie przerywa atak, kajdanki wymagają podejścia pieszo.
local patrol = Config.jobs.patrol
local function canCuff()
  if not job or job.kind ~= "patrol" or job.result then return end
  local entry = peds.job
  local _, char = CnR.me()
  return entry and entry.hands and exists(entry)
    and not Game.IsCharDead(entry.ped) and not Game.IsCharInAnyCar(char)
    and CnR.distance(CnR.here(), job) <= Config.police.arrestDistance
end

local function cuff()
  if canCuff() then job.result = "arrest" else CnR.show("patrol_aim") end
end
CnR.command("/cuff", cuff)

local function suspect(me, now)
  local entry, d = peds.job, CnR.distance(me, job)
  local id, char = CnR.me()
  if entry and exists(entry) then
    local ped = entry.ped
    if Game.IsCharDead(ped) then
      job.result = "force"
    elseif not job.result and not entry.hands and d <= patrol.engage then
      if Game.IsPlayerFreeAimingAtChar(id, ped) or Game.IsPlayerTargettingChar(id, ped) then
        entry.hands = true
        Game.ClearCharTasks(ped)
        Game.RemoveAllCharWeapons(ped)
        Game.TaskHandsUp(ped, patrol.limit)
        CnR.show("patrol_cuff")
      elseif not entry.attack then
        entry.attack = true
        local gun = Config.weapons.pistol
        Game.ClearCharTasks(ped)
        Game.GiveWeaponToChar(ped, gun.id, gun.ammo, true)
        Game.TaskCombat(ped, char)
        CnR.show("patrol_aim")
      end
    end
  end
  if job.result then
    if not job.report then job.report = now; CnR.show("patrol_hold") end
    if now >= job.report and d <= patrol.radius and not Game.IsCharInAnyCar(char) then
      job.report = now + Config.pos.interval
      Events.CallRemote("cnr:patrol", { job.result })
    end
  end
end

local function update(slot, place, number, me)
  if peds[slot] and peds[slot].ped and not exists(peds[slot]) then peds[slot] = nil end
  local d, shown = CnR.distance(me, place), place.inside and Config.npc.inside or Config.npc.distance
  if defense and defense.slot == slot and defense.dead then return end
  local entry = peds[slot]
  if entry and entry.ped and not entry.fighting then
    local x, y, z = Game.GetCharCoordinates(entry.ped)
    local fell = place.inside and place.z - z > Config.npc.fall -- wnętrze wczytało się za późno i wpadł pod podłogę
    -- przepchnięty wraca na miejsce; przerwa, bo coś może tam stać na stałe
    local pushed = CnR.distance({ x = x, y = y, z = 0 }, { x = place.x, y = place.y, z = 0 }) > Config.npc.push
      and System.GetTime() >= (entry.at or 0) + Config.npc.back
    if fell or pushed then remove(slot) end
  end
  if not peds[slot] then
    if d <= shown then
      if place.idle then return true end -- model ładuje kolejka scenerii
      add(slot, place, number)
    end
  elseif d > shown + hysteresis then
    remove(slot)
  end
end

-- NIESPRAWDZONE w grze. Slot tekstowy bez miejsca, znacznika i rozmowy.
function CnR.updateCrew(slot, place, me, model, z)
  if stopped or not update(slot, place, nil, me) then return false, peds[slot] ~= nil end
  if not model then return true end
  local entry = { place = place }
  peds[slot] = entry
  create(slot, entry, model, z)
  return true
end

-- bez heading w configu obraca się do gracza, który podszedł
local function turn(slot, entry, me)
  local place = entry.place
  if entry.fighting or place.heading or place.kind == "patient" or (handsUp[slot] or 0) > System.GetTime()
    or CnR.distance(me, place) > turnDistance then return end
  local heading = math.deg(math.atan(place.x - me.x, me.y - place.y)) % 360.0
  if entry.heading and math.abs((heading - entry.heading + 180) % 360 - 180) < 10 then return end
  entry.heading = heading
  Game.SetCharHeading(entry.ped, heading)
end

-- Stojący co jakiś czas coś robi: raz odtworzona animacja albo rozmowa przez telefon.
-- ponytail: zestawów nie zwalniamy, jest ich kilka i są małe
local function idle(slot, entry, now)
  if entry.place.kind == "patient" or entry.fighting or entry.drawing or (handsUp[slot] or 0) > now or now < (entry.idleAt or 0) then return end
  local cfg = Config.npc
  local list = cfg.idles[entry.place.idle or entry.place.kind] or Game.IsCharMale(entry.ped) and cfg.idles.male or cfg.idles.female
  entry.anim = entry.anim or list[math.random(#list)]
  local anim = entry.anim
  if anim == "phone" then
    Game.TaskUseMobilePhoneTimed(entry.ped, cfg.idle)
  else
    Game.RequestAnims(anim[1])
    if not Game.HaveAnimsLoaded(anim[1]) then return end
    Game.TaskPlayAnim(entry.ped, anim[2], anim[1], 4.0, false, false, false, false, -1)
  end
  entry.anim, entry.idleAt = nil, now + math.random(cfg.idle, cfg.idle * 2)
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
  return math.type(slot) == "integer" and not Config.places[slot].atBase and Config.robbery.kinds[Config.places[slot].kind] ~= nil
end

-- Trasa do najbliższego pasującego miejsca; znika na miejscu. first = bankomat, którego nie ma w Config.places jako celu.
local guide, guideCash
local function lead(fits, key, first)
  local me = CnR.here()
  local to, name = first, "atm"
  local best = first and CnR.distance(me, first) or math.huge
  for id, place in ipairs(Config.places) do
    local at = place.npc or place
    local d = not place.disabled and fits(id, place) and CnR.distance(me, at) or math.huge
    if d < best then to, name, best = at, place.kind, d end
  end
  if not to then return end
  guide = to
  CnR.unmark("guide") -- nowy znacznik, żeby GPS przeliczył trasę
  CnR.marker("guide", to.x, to.y, to.z, 0, true)
  CnR.show(key, CnR.t(CnR.lang, "place_" .. name), math.floor(best))
  return true
end
local menuPlace
CnR.onPage("station", function()
  if CnR.menu == "police" and menuPlace then Events.CallRemote("cnr:station", { menuPlace }) end
end)

CnR.onPage("guide", function()
  if lead(function(id, place) return robbable(id) and place.kind ~= "bank" end, "guide_rob") then
    guideCash = false
    CnR.closeMenu()
  end
end)
-- Po ucieczce z łupem: gdzie go wpłacić.
CnR.hear("cnr:loot:route", function()
  if lead(function(_, place) return place.kind == "bank" or place.kind == "base" end, "guide_cash", CnR.nearestAtm and CnR.nearestAtm()) then
    guideCash = true
  end
end)

local function robNow(slot)
  return CnR.state.role == "civ" and robbable(slot)
    and (Config.places[slot].kind ~= "bank" or System.GetTime() < (CnR.bankUntil or 0)) -- bank tylko w czasie zdarzenia
end

local function robHint(slot, char)
  return robNow(slot) and CnR.t(CnR.lang, armed(char) and "hint_rob_aim" or "hint_rob") or nil
end

-- Tylko to, co ten gracz może tu zrobić teraz.
local function hint(id, place, char)
  if Game.IsCharInAnyCar(char) then return place.kind == "garage" and CnR.t(CnR.lang, "hint_stop") or nil end
  local list = {}
  if CnR.state.stars ~= 0 and cleanOnly[place.kind] then list[1] = CnR.t(CnR.lang, "ui_need_clean")
  elseif menus[place.kind] then list[1] = CnR.keyHint("hint_talk") end
  list[#list + 1] = robHint(id, char)
  return list[1] and table.concat(list, "   ")
end

CnR.addAction(function()
  local id, char = CnR.me()
  if System.GetTime() < robUntil or Game.IsCharInAnyCar(char) or Game.IsPlayerDead(id) then
    return
  end
  local door, spot = Config.station.door, CnR.here()
  local atDoor = spot.y >= door.y and CnR.distance(spot, door) <= Config.station.radius
  if CnR.inStation or atDoor then -- przy drzwiach także bez zapamiętanego wejścia
    if atDoor then
      return { text = CnR.t(CnR.lang, "station_exit"), run = function() Events.CallRemote("cnr:station", { 0 }) end }
    end
    return
  end
  if canCuff() then return { text = CnR.t(CnR.lang, "patrol_action"), run = cuff } end
  local me, best, bestDist = CnR.here(), nil, Config.npc.talk
  for slot, entry in pairs(peds) do
    if math.type(slot) == "integer" and menus[entry.place.kind] and not entry.place.disabled and exists(entry) then
      local x, y, z = Game.GetCharCoordinates(entry.ped) -- przepchnięty też ma odpowiadać
      local d = math.min(CnR.distance(me, entry.place), CnR.distance(me, { x = x, y = y, z = z }))
      if d <= bestDist then best, bestDist = slot, d end
    end
  end
  if not best then return end
  local kind = Config.places[best].kind
  local canRob = robNow(best)
  if CnR.state.stars ~= 0 and cleanOnly[kind] then -- poszukiwanego nie obsłużą, ale obrabować może
    if not canRob then -- bez tego klawisz milczał i wyglądało to na błąd
      return { text = CnR.t(CnR.lang, "ui_need_clean"), run = function() CnR.show("bank_wanted") end }
    end
    return { text = CnR.t(CnR.lang, "ui_rob_wanted", CnR.t(CnR.lang, "place_" .. kind)),
      run = function() Events.CallRemote("cnr:rob:start", { best }) end }
  end
  local text = kind == "police" and CnR.t(CnR.lang, "station_hint")
    or kind == "base" and CnR.t(CnR.lang, "ui_base")
    or CnR.t(CnR.lang, "ui_talk", CnR.t(CnR.lang, "place_" .. kind))
  if canRob then
    text = text .. " · " .. CnR.t(CnR.lang, "ui_rob_hint")
  end
  return { text = text, run = function()
    local ped, _, char = peds[best] and peds[best].ped, CnR.me()
    if ped and Game.DoesCharExist(ped) then -- spojrzenie i powitanie głosem z gry
      Game.TaskLookAtChar(ped, char, 5000, 0)
      Game.SayAmbientSpeech(ped, "GENERIC_HI", true, true, 0)
    end
    menuPlace = best
    CnR.openMenu(kind)
  end }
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
  CnR.thread(function()
    local spec = Config.clerk.kinds[entry.place.kind]
    local weapon = Config.weapons[spec.weapon]
    local model = CnR.loadModel(spec.weapon, Game.GetWeapontypeModel(weapon.id))
    if not model then
      entry.drawing = nil
      return
    end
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

---------------------------------------------------------------- koła na ziemi

-- Koło nie czeka na postać, więc widać je od razu po wejściu do gry.
local shownCommand
local function findNearby(me)
  nearby = {}
  local command
  local markers = Config.markers
  local _, char = CnR.me()
  for id, spot in ipairs(Config.places) do
    local place = spot.npc or spot
    local colour, d = markers.colours[place.kind], CnR.distance(me, place)
    if colour and not spot.disabled and d <= (place.inside and Config.npc.inside or markers.distance) then
      local near = d <= markers.text
      nearby[#nearby + 1] = { place = place, colour = colour, near = near, hint = near and hint(id, place, char) or nil }
      if d <= Config.discord.command then command = robHint(id, char) or command end
    end
  end
  local invite = Config.discord
  local d = CnR.distance(me, invite)
  if d <= markers.distance then
    nearby[#nearby + 1] = { place = invite, colour = invite.colour, near = d <= markers.text, hint = "/discord" }
  end
  if command ~= shownCommand then
    shownCommand = command
    CnR.ui("command", { text = command })
  end
end

CnR.addAction(function()
  if CnR.distance(CnR.here(), Config.discord) > 2 then return end
  return { text = CnR.t(CnR.lang, "ui_discord_action"), run = function() CnR.show("discord_line", Config.discord.link) end }
end)

local function drawNearby()
  if CnR.menu then return end -- kamera podglądu stoi w kole
  for _, mark in ipairs(nearby) do
    local p, c = mark.place, mark.colour
    -- z - 1: pozycja postaci jest ok. metr nad ziemią
    Game.DrawCheckpoint(p.x + 0.0, p.y + 0.0, p.z - 1.0, 1.5, c[1], c[2], c[3])
    if mark.near then CnR.placeLabel(p, p.kind, mark.hint, c) end
  end
end

---------------------------------------------------------------- pętla i sprzątanie

function CnR.refreshPlace(id)
  local spot = Config.places[id]
  nearby = {}
  remove(id)
  if blips[id] then Game.RemoveBlip(blips[id]) blips[id] = nil end
  if started and not stopped and not spot.disabled and sprites[spot.kind] then
    blips[id] = CnR.placeBlip(spot.npc or spot, sprites[spot.kind], spot.kind)
  end
end

CnR.onStop(function()
  stopped = true
  for slot in pairs(peds) do remove(slot) end
  for _, blip in pairs(blips) do Game.RemoveBlip(blip) end
  blips = {}
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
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
          if not spot.disabled and Config.npc.models[spot.kind] then update(id, spot.npc or spot, id, me) end
        end
        if CnR.market then update("market", CnR.market, 1, me) end
        if job and not job.result then update("job", job, math.floor(math.abs(job.x + job.y)) + 1, me) end
        if job and job.kind == "patrol" then suspect(me, now) end

        for slot, entry in pairs(peds) do
          if exists(entry) then turn(slot, entry, me); idle(slot, entry, now) end
        end
        findNearby(me)
        if guide and (CnR.distance(me, guide) < 20 or guideCash and CnR.state.loot == 0) then
          guide = nil
          CnR.unmark("guide")
        end
        defend(me, now)
        aim(me)
        CnR.checkPreview()
      end

      drawNearby()
      if CnR.characterView() then CnR.updateCharacter() end
      Thread.Pause((nearby[1] or CnR.characterView()) and 0 or 250)
    end
  end)
end)
