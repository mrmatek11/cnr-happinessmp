-- Auta, broń, zadania i zdarzenia u klienta: komendy, znaczniki, stawianie auta.

local targets = {} -- "job" i "event" -> {kind, x, y, z, size, model}
local exportCar, offered -- model na eksport; offered = serwer już wie, że w nim siedzimy
local car, privateKey, loadingCar
local garageRoute
local hashes = setmetatable({}, { __index = function(t, name) local h = Game.GetHashKey(name) t[name] = h return h end })

-- sortowane po cenie
local function list(items, header, factor, group)
  local keys = {}
  for key, item in pairs(items) do
    if not group or item.group == group then keys[#keys + 1] = key end
  end
  table.sort(keys, function(a, b) return items[a].price < items[b].price end)
  CnR.show(header)
  for _, key in ipairs(keys) do
    local item = items[key]
    local gun = items == Config.weapons and CnR.privateGun(item.id)
    if gun then
      local count, price, reason = CnR.weaponOffer(item, gun.ammo, factor)
      local label = reason and key .. " " .. CnR.t(CnR.lang, reason) or CnR.t(CnR.lang, "ui_ammo_pack", key, count)
      CnR.show("work_line", label, price, item.level)
    else
      CnR.show("work_line", key, math.floor(item.price * (factor or 1)), item.level)
    end
  end
end

local function choose(command, items, event, usage)
  CnR.command(command, function(key)
    key = key and key:lower()
    if not items[key] then return CnR.show(usage) end
    if items == Config.weapons then CnR.reportAmmo() end
    Events.CallRemote(event, { key })
  end)
end

CnR.command("/cars", function(group)
  group = group and group:lower()
  for _, known in ipairs(Config.carGroups) do
    if known == group then return list(Config.cars, "car_list", nil, group) end
  end
  CnR.show("cars_usage", table.concat(Config.carGroups, ", "))
end)
local function atMarket()
  return CnR.market and CnR.distance(CnR.here(), CnR.market) <= Config.npc.talk
end

local function weapons()
  if atMarket() then return list(Config.weapons, "market_list", Config.market.price) end
  list(Config.weapons, "weapon_list")
end

CnR.addAction(function()
  if CnR.state.role == "civ" and atMarket() then
    return { text = CnR.t(CnR.lang, "market_talk", Config.market.stars), run = function() CnR.openMenu("market") end }
  end
end)

CnR.command("/weapons", weapons)
CnR.sends("/hot", "cnr:hot")
CnR.sends("/case", "cnr:case")
CnR.sends("/events", "cnr:events", "chat")
for _, name in ipairs({ "hill", "manhunt" }) do CnR.sends("/" .. name, "cnr:" .. name) end
CnR.sends("/blackmarket", "cnr:blackmarket")
CnR.command("/buy", function(key, colour)
  key, colour = key and key:lower(), math.tointeger(tonumber(colour or 0))
  if not Config.cars[key] or not colour then return CnR.show("car_buy_usage") end
  Events.CallRemote("cnr:car:buy", { key, colour })
end)
choose("/sell", Config.cars, "cnr:car:sell", "car_sell_usage")
choose("/get", Config.goods, "cnr:goods:buy", "goods_usage")
CnR.command("/shop", function() list(Config.goods, "goods_list") end)
choose("/car", Config.cars, "cnr:car:call", "car_call_usage")
choose("/weapon", Config.weapons, "cnr:weapon:buy", "weapon_usage")
CnR.sends("/service", "cnr:car:service", "best")
CnR.sends("/quit", "cnr:job:quit")
CnR.sends("/heist", "cnr:heist")
for _, kind in ipairs({ "blood", "witness", "taxi" }) do
  CnR.sends("/" .. kind, "cnr:job:start", kind)
end
CnR.sends("/smuggle", "cnr:smuggle")
CnR.command("/job", function()
  if CnR.state.role == "civ" then return Events.CallRemote("cnr:trucker", {}) end
  for kind, job in pairs(Config.jobs) do
    if job.role == CnR.state.role then return Events.CallRemote("cnr:job:start", { kind }) end
  end
  CnR.show("work_no_role")
end)

local stage
CnR.hear("cnr:job", function(kind, x, y, z, msLeft)
  if stage then CnR.timer(stage, 0) end
  if kind == "patrol" then msLeft = Config.jobs.patrol.limit end
  stage = msLeft and kind or nil
  if stage then CnR.timer(stage, msLeft) end
  CnR.unmark("job")
  local first = not targets.job -- kolejne etapy pokazuje już cel na dole ekranu
  targets.job = nil
  CnR.npcAt(kind ~= "" and kind or nil, x, y, z)
  if kind == "" then
    if CnR.clearTruck then CnR.clearTruck() end
    return CnR.ui("job", {})
  end
  CnR.ui("job", { kind = kind, text = CnR.t(CnR.lang, "job_short_" .. kind) })
  targets.job = { x = x + 0.0, y = y + 0.0, z = z + 0.0, size = kind:match("^truck") and Config.trucker.radius + 0.0 or 5.0, model = kind == "export" and exportCar or nil }
  targets.job.truck = kind:match("^truck")
  CnR.marker("job", x, y, z, 0, true)
  if (kind == "truck" or kind == "truckload") and CnR.menu == "trucker" then CnR.closeMenu() end
  if first then CnR.show("job_new_" .. kind) end
end)

-- serwer powtarza model co kilka sekund; komunikat tylko przy zmianie
CnR.hear("cnr:export", function(model)
  if model == exportCar then return end
  exportCar, offered = model, false
  CnR.ui("export", { model = model, reward = Config.export.reward })
  CnR.show("export_car", model, Config.export.reward)
end)

CnR.command("/export", function()
  if CnR.state.role ~= "civ" or not exportCar then return CnR.show("export_none") end
  offered = false -- jeśli siedzimy w tym aucie, zgłosimy je jeszcze raz
  CnR.show("export_car", exportCar, Config.export.reward)
end)

local function inModel(model, char)
  return Game.IsCharInModel(char, hashes[model])
end

-- serwer powtarza zdarzenie co kilka sekund; komunikat tylko przy pierwszym
local district, districtKey
local function clearDistrict()
  if district then Game.RemoveBlip(district) end
  district, districtKey = nil, nil
end

CnR.onStop(clearDistrict)

CnR.hear("cnr:event", function(kind, x, y, z, msLeft, radius)
  if kind == "bank" then CnR.bankUntil = System.GetTime() + msLeft end -- dla podpowiedzi przy okienku banku
  if kind == "hot" then radius = Config.event.hotRadius end
  local ring = kind == "hill" or kind == "battle"
  CnR.timer(kind, math.max(0, msLeft)) -- pasek przez całe zdarzenie: komunikat miga raz, a wejść można w trakcie
  local area = msLeft > 0 and (radius or 0) > 0 and not ring -- koło: gorąca dzielnica i wskazówki walizki
  local key = area and ("%s:%s:%s:%s"):format(kind, x, y, radius)
  if key ~= districtKey then clearDistrict() end
  if area then
    if district then return end
    district, districtKey = Game.AddBlipForRadius(x + 0.0, y + 0.0, z + 0.0, radius), key
    if kind == "hot" then
      CnR.show("event_hot", math.ceil(msLeft / Config.minute), Config.event.hotBonus * 100)
    else
      CnR.show("event_case_area", radius)
    end
    return
  end
  if msLeft <= 0 or not targets.event or targets.event.kind ~= kind then
    CnR.unmark("event")
    if msLeft <= 0 then targets.event = nil; return end
    if kind ~= "manhunt" then CnR.show("event_" .. kind, math.ceil(msLeft / 60000)) end -- obławę ogłasza manhunt_start
  end
  -- uciekający się rusza: sam znacznik, bez koła na ziemi i bez trasy
  local size = kind ~= "manhunt" and (ring and radius or Config.event.radius) + 0.0 or nil
  targets.event = { kind = kind, x = x + 0.0, y = y + 0.0, z = z + 0.0, size = size }
  CnR.marker("event", x, y, z, 1, size ~= nil and not CnR.hasRoute("event")) -- nie zabiera trasy pracy, wyścigu ani garażu
end)

CnR.hear("cnr:weapon:give", function(id, ammo, issue, count)
  CnR.giveWeapon(id, ammo, issue, count)
end)

CnR.hear("cnr:goods:give", function(key)
  local goods, _, char = Config.goods[key], CnR.me()
  if goods.health then
    Game.SetCharHealth(char, math.min(Config.medic.health, Game.GetCharHealth(char) + goods.health))
  elseif goods.armour then
    Game.AddArmourToChar(char, math.max(0, goods.armour - Game.GetCharArmour(char)))
  else
    local used = Game.IsCharInAnyCar(char) and Game.GetCarCharIsUsing(char)
      or CnR.workshopCar and CnR.workshopCar() or car
    if not used or not Game.DoesVehicleExist(used) then return end
    Game.FixCar(used)
    Game.WashVehicleTextures(used, 255)
    Game.SetVehicleDirtLevel(used, 0.0)
    Events.CallRemote("cnr:car:repaired", { CnR.truckIssue(used) })
  end
end)

local garageIssue, lastHealth, wreckIssue, truckIssue
CnR.hear("cnr:car:wait", function(ms) CnR.timer("car", ms) end)
local function setCar(handle, key, issue, health)
  wreckIssue = issue
  garageIssue = key and issue or nil
  lastHealth, truckIssue = health, garageIssue
  car, privateKey = handle, key
  if CnR.ui then CnR.ui("garage", { active = key }) end
end

local function exists()
  return car and Game.DoesVehicleExist(car)
    and (not privateKey or Game.IsCarModel(car, hashes[Config.cars[privateKey].model]))
end

-- klucz prywatnego auta, jeśli to ono
function CnR.privateKey(handle)
  if handle == car and exists() then return privateKey end
end

-- numer wydania prywatnego auta (zwykłego z garażu albo ciężarówki z kursu), 0 = to inne auto
function CnR.truckIssue(handle)
  return handle == car and exists() and truckIssue or 0
end

-- własne auto z garażu z numerem wydania (nie ciężarówka z kursu)
function CnR.kitCar()
  if garageIssue and exists() then return car, garageIssue end
end

local kitIssue
local function kitStop(send)
  if not kitIssue then return end
  local issue = kitIssue
  kitIssue = nil
  CnR.timer("kit", 0)
  if send then Events.CallRemote("cnr:kit:cancel", { issue }) end
end

function CnR.useKit(key)
  local goods = Config.goods[key]
  local handle, issue = CnR.kitCar()
  if not goods or not goods.kit or not handle then return CnR.show("kit_no_car") end
  local x, y, z = Game.GetCarCoordinates(handle)
  Events.CallRemote("cnr:kit:use", { issue, x, y, z })
end

CnR.hear("cnr:kit:start", function(issue, ms)
  kitIssue = issue
  CnR.timer("kit", ms)
end)

CnR.hear("cnr:kit:cancel", function(issue)
  if kitIssue == issue then kitStop(false) end
end)

CnR.hear("cnr:kit:done", function(issue, health)
  if kitIssue ~= issue then return end
  local handle = garageIssue == issue and exists() and car or nil
  kitStop(false)
  if not handle then return end
  -- NIESPRAWDZONE w grze: tylko stan karoserii i silnika, bez FixCar; wgniecenia zostają.
  Game.SetCarHealth(handle, health)
  Game.SetEngineHealth(handle, health + 0.0)
end)

-- własny driftowóz, jeśli stoi w grze (client/drift.lua)
function CnR.driftCar()
  if privateKey and Config.cars[privateKey].group == "drift" and exists() then return car end
end

local pendingCars = {}

-- NIESPRAWDZONE w grze: wspólny znacznik i warsztat także dla auta z pasa.
-- Stan auta z kursu zgłasza client/trucker.lua, więc numer jest tu tylko do naprawy.
function CnR.dispatchCar(handle, key, issue)
  setCar(handle, key)
  truckIssue = issue
end

function CnR.clearGarageTruck(all)
  if loadingCar and (all or loadingCar.key and Config.cars[loadingCar.key].group == "trucks") then loadingCar = nil end
  if privateKey and (all or Config.cars[privateKey].group == "trucks") and exists() then
    CnR.removeRide(car, pendingCars)
    if Game.DoesVehicleExist(car) then pendingCars[car] = true return false end
    setCar(nil)
  end
  return not next(pendingCars)
end

local function dropCar()
  if exists() then
    CnR.removeRide(car, pendingCars)
    if garageIssue and Game.DoesVehicleExist(car) then pendingCars[car] = true end
  end
  setCar(nil)
end
-- NIESPRAWDZONE w grze: po służbie oddaj radiowóz, karetkę albo auto mechanika, także w trakcie ładowania.
local duty
CnR.hear("cnr:role", function(role)
  if loadingCar and loadingCar.key and role ~= "civ" then loadingCar = nil end
  if duty and role ~= duty then
    if loadingCar and not loadingCar.key then loadingCar = nil end
    if car and not privateKey then dropCar() end
  end
  duty = role ~= "civ" and role or nil
end)
CnR.onStop(function()
  loadingCar = nil
  dropCar()
  for handle in pairs(pendingCars) do CnR.removeRide(handle, pendingCars, true) end
end)

local function setGarageRoute(place)
  garageRoute = place
  if not place then return CnR.unmark("garage") end
  CnR.marker("garage", place.x, place.y, place.z, Config.garage.sprite, true)
end

local function routeGarage()
  if garageRoute then setGarageRoute(nil); return CnR.show("garage_cancel") end
  local pos = CnR.here()
  if CnR.byGarage(pos) then return CnR.show("garage_here") end
  local place, distance = CnR.nearestGarage(pos)
  if not place then return CnR.show("garage_closed") end
  setGarageRoute(place)
  CnR.show("garage_route", math.ceil(distance))
end
CnR.command("/garage", routeGarage)

local function park()
  if not privateKey or not exists() then return CnR.show("garage_none") end
  Events.CallRemote("cnr:car:park", { privateKey })
end
CnR.command("/park", park)
if CnR.onPage then
  CnR.onPage("garage", routeGarage)
  CnR.onPage("park", park)
end

CnR.hear("cnr:car:park", function(key)
  if key ~= privateKey or not exists() then return end
  local me = CnR.here()
  local x, y, z = Game.GetCarCoordinates(car)
  if not CnR.byGarage(me) or CnR.distance(me, { x = x, y = y, z = z }) > Config.garage.carDistance then
    return CnR.show("garage_near", Config.garage.carDistance)
  end
  if CnR.rideBusy(car) then return CnR.show("garage_busy") end
  loadingCar = nil -- zamówione w tej chwili też nie wyjeżdża
  Game.DeleteCar(car)
  if garageIssue and Game.DoesVehicleExist(car) then pendingCars[car] = true end
  setCar(nil)
  Events.CallRemote("cnr:car:parked", { key })
  setGarageRoute(nil)
  CnR.show("garage_parked")
end)

CnR.hear("cnr:car:sold", function(key)
  if loadingCar and loadingCar.key == key then loadingCar = nil end
  if key == privateKey then dropCar() end
end)

-- Wspólny obrys auta służbowego, wystawowego i prywatnego. NIESPRAWDZONE w grze.
function CnR.freeCarSpot(p, model, ground)
  local a, b, low, c, d, high = Game.GetModelDimensions(model)
  local margin = Config.trucker.margin
  if not CnR.carBlocked(p, ground or p.z, a-margin, b-margin, c+margin, d+margin, high-low) then
    return p.x+0.0, p.y+0.0, p.z+0.0, p.heading+0.0
  end
end

-- miejsce radiowozu: wysokość ziemi podaje gra, nil, gdy teren się jeszcze nie wczytał
function CnR.baySpot(p, model)
  local found, ground = Game.GetGroundZFor3dCoord(p.x + 0.0, p.y + 0.0, p.z + 0.5)
  if not found or p.z - ground > Config.patrol.height then return end
  return CnR.freeCarSpot({ x = p.x, y = p.y, z = ground + 1.0, heading = p.heading }, model, ground)
end

-- Auto z panelu testowego: przed graczem, a gdy tam stoi przeszkoda albo poprzednie auto, dalej, z boku lub z tyłu.
local testSpots = { { 0.0, 5.0 }, { 0.0, 9.0 }, { 5.0, 0.0 }, { -5.0, 0.0 }, { 0.0, -7.0 }, { 5.0, 7.0 }, { -5.0, 7.0 }, { 0.0, 14.0 } }

local function carSpot(me, test, model, spot)
  if spot then return CnR.baySpot(spot, model) end
  if test then
    local _, char = CnR.me()
    for _, at in ipairs(testSpots) do
      local x, y, z = Game.GetOffsetFromCharInWorldCoords(char, at[1], at[2], 0.0)
      local sx, sy, sz, heading = CnR.freeCarSpot({ x = x, y = y, z = z, heading = Game.GetCharHeading(char) }, model)
      if sx then return sx, sy, sz, heading end
    end
  end
  local cfg = Config.carCall
  local a, b, _, c, d = Game.GetModelDimensions(model)
  local gap = math.max(cfg.clearance, math.sqrt(math.max(a*a, c*c) + math.max(b*b, d*d)) + Config.trucker.margin)
  local function away(x, y)
    return (x - me.x)^2 + (y - me.y)^2 >= gap^2
  end
  if CnR.distance(me, Config.spawn) <= Config.baseRadius then
    for _, p in ipairs(Config.parking) do
      if away(p.x, p.y) then
        local x, y, z, heading = CnR.freeCarSpot(p, model, Config.trucker.z)
        if x then return x, y, z, heading end
      end
    end
    -- parking bazy zajęty: spróbuj węzłów ulicy jak poza bazą. NIESPRAWDZONE w grze.
  end
  -- NIESPRAWDZONE w grze: kolejne węzły na ulicy, bez piętra nad graczem.
  for i = 1, cfg.nodes do
    local found, x, y, z, heading = Game.GetNthClosestCarNodeWithHeading(me.x, me.y, me.z, i)
    if found and math.abs(z - me.z) <= cfg.height then
      local node = { x = x, y = y, z = z, heading = heading }
      if away(x, y) and CnR.distance(me, node) <= cfg.radius then
        local sx, sy, sz, angle = CnR.freeCarSpot(node, model)
        if sx then return sx, sy, sz, angle end
      end
    end
  end
end

-- wygląd auta; nil albo -1 = ta rzecz bez zmian
function CnR.paint(handle, colour, colour2, gloss, livery, extras)
  local function pick(new, old) return new and new >= 0 and new or old end
  local c1, c2 = Game.GetCarColours(handle)
  Game.ChangeCarColour(handle, pick(colour, c1), pick(colour2, c2))
  if gloss and gloss >= 0 then
    local _, c4 = Game.GetExtraCarColours(handle)
    Game.SetExtraCarColours(handle, gloss, c4)
  end
  if livery and livery >= 0 and livery < Game.GetNumCarLiveries(handle) then Game.SetCarLivery(handle, livery) end
  for i = 1, extras and extras >= 0 and 9 or 0 do
    if Game.DoesExtraExist(handle, i) then
      -- zwykłe włączenie dodatku naprawia całe auto
      if extras >> i - 1 & 1 == 1 then Game.TurnOnVehicleExtraNoRepair(handle, i) else Game.TurnOffVehicleExtra(handle, i, true) end
    end
  end
end

CnR.hear("cnr:car:spawn", function(name, colour, key, colour2, gloss, livery, extras, health, issue, station, bay)
  local spot = station and Config.places[station].patrol[bay]
  local request = { key = key ~= "" and key or nil }
  loadingCar = request
  -- Po odmowie stare auto nadal może się rozbić. Serwer przyjmie tylko ostatni numer.
  if issue and wreckIssue then wreckIssue = issue end
  -- auto spod komisariatu nie powstało: serwer oddaje miejsce i przerwę
  local function refuse(text)
    Console.Log(("[cnr] car:spawn model=%s refuse=%s"):format(name, text or "cancelled"))
    if spot then
      Events.CallRemote("cnr:patrol:failed", {})
    elseif issue then
      Events.CallRemote("cnr:car:failed", { issue, text or "cancelled" })
      if garageIssue then lastHealth = -1 end -- szkody z czasu ładowania zgłosi jeszcze raz
    end
    if text and (spot or not issue) then CnR.show(text) end
  end
  CnR.thread(function()
    local model = CnR.loadModel(name)
    if loadingCar == request and spot and (not CnR.spawned or Game.IsPlayerDead((CnR.me())) or Config.places[station].disabled
        or CnR.distance(CnR.here(), spot) > Config.patrol.distance) then loadingCar = nil end
    if loadingCar ~= request then
      if model then Game.MarkModelAsNoLongerNeeded(model) end
      return refuse()
    end
    loadingCar = nil
    if not model then return refuse("garage_failed") end
    -- NIESPRAWDZONE w grze: wnętrze również po wczytaniu modelu.
    local id, char = CnR.me()
    if issue and not spot and (not CnR.spawned or Game.IsPlayerDead(id) or Game.GetInteriorFromChar(char) ~= 0) then
      Game.MarkModelAsNoLongerNeeded(model)
      return refuse("car_blocked")
    end
    -- Wrak nie blokuje nowego auta, nawet z ciałem w środku albo gdy gra nie chce go skasować.
    local wreck = exists() and Game.IsCarDead(car)
    -- Gracz w starym aucie (kierowca albo pasażer) blokuje nowe. Przechodzień, który je ukradł, nie.
    local stolen = false
    if exists() and not Game.IsCharInCar(char, car) and Game.GetNumberOfPassengers(car) == 0 then
      local driver = Game.GetDriverOfCar(car)
      stolen = driver and driver > 0 and driver ~= char and Game.DoesCharExist(driver) and not Game.IsThisPedAPlayer(driver)
    end
    if CnR.truckBusy and CnR.truckBusy() or next(pendingCars)
        or exists() and not wreck and not stolen and CnR.rideBusy(car) then
      Game.MarkModelAsNoLongerNeeded(model)
      return refuse("garage_busy")
    end
    local x, y, z, heading = carSpot(CnR.here(), colour == -2, model, spot)
    -- nie oznaczamy auta jako niepotrzebnego, żeby gra go nie usunęła
    local handle = x and Game.CreateCar(model, x, y, z, true)
    if not handle or handle == 0 then
      Game.MarkModelAsNoLongerNeeded(model)
      return refuse("garage_failed")
    end
    Game.SetCarHeading(handle, heading)
    if Game.SetCarOnGroundProperly(handle) == false then
      CnR.removeRide(handle, pendingCars)
      Game.MarkModelAsNoLongerNeeded(model)
      return refuse("garage_failed")
    end
    -- Stare auto znika dopiero, gdy nowe stoi. Nie da się go usunąć: wycofujemy nowe.
    if exists() then
      Game.DeleteCar(car)
      if Game.DoesVehicleExist(car) and not wreck then
        CnR.removeRide(handle, pendingCars)
        Game.MarkModelAsNoLongerNeeded(model)
        return refuse("garage_busy")
      end
      if Game.DoesVehicleExist(car) then Game.MarkCarAsNoLongerNeeded(car) end
    end
    setCar(handle, request.key, issue, health)
    Events.CallRemote("cnr:car:ready", { issue or 0 })
    if garageIssue and health and health > 0 then -- NIESPRAWDZONE w grze
      local saved = math.floor(health)
      Game.SetCarHealth(handle, saved)
      Game.SetEngineHealth(handle, saved + 0.0) -- uszkodzenie silnika idzie za ogólnym stanem auta
    end
    if colour >= 0 then CnR.paint(car, colour, (colour2 or -1) >= 0 and colour2 or colour, gloss, livery, extras) end
    Game.MarkModelAsNoLongerNeeded(model)
    Thread.Pause(2000)
    Console.Log(("[cnr] car:spawn model=%s ok %d,%d,%d exists=%s"):format(
      name, math.floor(x + 0.5), math.floor(y + 0.5), math.floor(z + 0.5),
      Game.DoesVehicleExist(handle) and "yes" or "no"))
  end)
end)

-- Odebrane auto: ikona na mapie i znacznik nad nim, dopóki gracz w nim nie siedzi. NIESPRAWDZONE w grze.
local function markCar(char)
  if not CnR.spawned or not exists() or Game.IsCharInCar(char, car) then CnR.unmark("car") return end
  local x, y, z = Game.GetCarCoordinates(car)
  CnR.marker("car", x, y, z, Config.garage.sprite, false, 5)
  local at = { x = x, y = y, z = z + 0.5 }
  local d = CnR.distance(CnR.here(char), at)
  if d > Config.garage.carLabel then return end
  if d > 6.5 then Game.DrawCheckpoint(x, y, z - 1.0, 2.5, 255, 200, 0) end -- z bliska koło zalewa ekran
  CnR.placeLabel(at, "car", nil, { 255, 200, 0 })
  return true
end

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    local reportedAt, garageCheck = 0, 0
    while true do
      local id, char
      if CnR.spawned then id, char = CnR.me() end
      if kitIssue and CnR.spawned then
        local handle = garageIssue == kitIssue and exists() and car or nil
        local ok = handle and not Game.IsPlayerDead(id) and not Game.IsCharInAnyCar(char) and not CnR.inCustody()
        if ok then
          local x, y, z = Game.GetCarCoordinates(handle)
          ok = CnR.distance(CnR.here(char), { x = x, y = y, z = z }) <= Config.carHealth.kitDistance
        end
        if not ok then kitStop(true) end
      end
      local drawing = markCar(char)
      if System.GetTime() >= garageCheck then
        garageCheck = System.GetTime() + Config.pos.interval
        for handle in pairs(pendingCars) do CnR.removeRide(handle, pendingCars) end
        if wreckIssue and exists() and Game.IsCarDead(car) then
          Events.CallRemote("cnr:car:wreck", { wreckIssue })
          wreckIssue = nil
        end
        if garageIssue and exists() then -- auto, które samo zniknęło, to nie wrak
          -- NIESPRAWDZONE w grze: zapisany stan prywatnego auta; silnik liczy się jak karoseria.
          local health = 0
          if not Game.IsCarDead(car) then
            health = math.min(Game.GetCarHealth(car), math.floor(Game.GetEngineHealth(car)))
          end
          if health < (lastHealth < 0 and Config.carHealth.full or lastHealth) then
            Events.CallRemote("cnr:car:health", { garageIssue, health })
          end
          lastHealth = health -- rośnie po naprawie
        end
        if car and not exists() then setCar(nil) end
        if garageRoute and CnR.spawned then
          if garageRoute.disabled then setGarageRoute(nil)
          elseif CnR.byGarage(CnR.here(char)) then setGarageRoute(nil); CnR.show("garage_here")
          else setGarageRoute(garageRoute) end
        end
      end
      if CnR.spawned and CnR.state.role == "civ" and exportCar and not targets.job then
        local inside = inModel(exportCar, char)
        if inside and not offered then Events.CallRemote("cnr:export:start", {}) end
        offered = inside
      end
      if CnR.spawned and (targets.job or targets.event) then
        local here = CnR.here(char)
        for key, t in pairs(targets) do
          local d = CnR.distance(here, t)
          if d < 100 and t.size then
            drawing = true
            -- od środka koło zalewa kolorem cały ekran; 4 m to zapas na kamerę za plecami
            if d > t.size + 4 then Game.DrawCheckpoint(t.x, t.y, t.z - 1.0, t.size, 255, 200, 0) end
          end
          if key == "job" and not stage and not t.truck and d <= Config.job.radius and System.GetTime() - reportedAt >= 2000
            and (not t.model or inModel(t.model, char)) then
            reportedAt = System.GetTime()
            Events.CallRemote("cnr:job:reach", {})
          end
        end
      end
      Thread.Pause(drawing and 0 or 500)
    end
  end)
end)
