-- NIESPRAWDZONE w grze: sieć, wolny pas, wysiadanie i stan auta.
local cfg = Config.trucker
local draw, action = CnR.starts("trucker", cfg)
local truck, loading, stopped, private
local pending, issue, tipped, latest = {}, nil, nil, 0
local mine -- zarezerwowane stanowisko, zanim wyjedzie z niego auto

-- Usunięcie sieciowe może nie dojść od razu. Nie wydawaj drugiego auta w tym czasie.
local function remove(car)
  CnR.removeRide(car, pending, stopped)
  if not stopped and Game.DoesVehicleExist(car) then pending[car] = true end
end

CnR.command("/company", function(action, ...)
  local arg = table.concat({ ... }, " ")
  Events.CallRemote("cnr:company", { action or "info", arg ~= "" and arg or "-" })
end)

CnR.sends("/kurier", "cnr:trucker")
CnR.sends("/courier", "cnr:trucker")
CnR.command("/recover", function(key)
  if key then Events.CallRemote("cnr:trucker:recover", { key:lower() }) end
end)
CnR.command("/load", function(id, mode)
  if not tonumber(id) then return end
  if mode == "own" then Events.CallRemote("cnr:trucker:own", { tonumber(id) })
  elseif not mode then Events.CallRemote("cnr:trucker:load", { tonumber(id) }) end
end)
CnR.addAction(function()
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) then return end
  -- Drzwi pozostają zablokowane dla wszystkich. Tylko właściciel ma akcję wejścia.
  if truck and Game.DoesVehicleExist(truck) and not Game.IsCharInAnyCar(char) and Game.GetDriverOfCar(truck) == 0 then
    local x, y, z = Game.GetCarCoordinates(truck)
    if CnR.distance(CnR.here(), { x = x, y = y, z = z }) <= cfg.enter then
      local car = truck
      return { text = CnR.t(CnR.lang, "truck_enter"), run = function()
        if car == truck and Game.DoesVehicleExist(car) and Game.GetDriverOfCar(car) == 0 then
          Game.WarpCharIntoCar(char, car)
        end
      end }
    end
  end
  local offer = action(char)
  if offer and truck then offer.text = CnR.t(CnR.lang, "truck_new") end -- utknęło albo zostało daleko
  return offer
end)

function CnR.truckBusy()
  return truck or loading or next(pending)
end

function CnR.clearTruck()
  loading, tipped = nil, nil
  if CnR.menu == "trucker" then CnR.closeMenu() end
  local car = truck
  if mine then CnR.unmark("trucker") mine = nil end
  if private then CnR.dispatchCar(nil) end
  truck, private = nil, nil
  if not car or not Game.DoesVehicleExist(car) then return end
  local _, char = CnR.me()
  if Game.IsCharInCar(char, car) then
    local p = CnR.here()
    Game.WarpCharFromCarToCoord(char, p.x + 0.0, p.y + 0.0, p.z + 0.0)
  end
  remove(car)
end

CnR.onStop(function()
  stopped = true
  CnR.clearTruck()
  for car in pairs(pending) do CnR.removeRide(car, pending, true) end
end)

-- NIESPRAWDZONE w grze: na obu pasach oś długa leży na X (90 lub 270 stopni).
local function create(model, slot, from)
  local spot, l, w = from.lane[slot], cfg.halfLength, cfg.halfWidth
  if not spot or next(pending) then return end
  local x, y = spot[1] + 0.0, spot[2] + 0.0
  local ok, z = Game.GetGroundZFor3dCoord(x, y, from.z + Config.scenery.probe)
  if not ok or math.abs(z - from.z) > Config.scenery.drop then return end
  local a, b, low, c, d, high = Game.GetModelDimensions(model)
  if a >= c or b >= d or math.max(-a, c) + cfg.margin > w then return end
  l = math.max(l, math.max(-b, d) + cfg.margin) -- dłuższe auto sprawdza dłuższy pas, zamiast nie wyjechać nigdy
  if Game.IsAreaOccupied(x-l, y-w, z+Config.scenery.floor, x+l, y+w, z+high-low+cfg.margin,
    false, true, true, false, false) then return end -- bez obiektów: słupki i krawężniki mapy blokowałyby pas na stałe
  local car = Game.CreateCar(model, x, y, z-low+0.0, true)
  if not car or car == 0 or not Game.DoesVehicleExist(car) then return end
  Game.SetCarHeading(car, (spot[3] or cfg.heading) + 0.0)
  if Game.SetCarOnGroundProperly(car) == false then remove(car) return end
  Game.LockCarDoors(car, Config.scenery.lock)
  return car
end

CnR.hear("cnr:trucker:spawn", function(slot, name, base, id, colour, key, health, second, gloss, livery, extras)
  if stopped or id <= latest then return end
  latest, issue = id, id
  local expires = System.GetTime() + cfg.lease - cfg.retry
  CnR.clearTruck()
  CnR.unmark("trucker")
  local request = {}
  loading = request
  CnR.thread(function()
    while loading == request and not CnR.spawned do Thread.Pause(Config.tick) end
    if loading ~= request then return end
    local model = CnR.loadModel(name)
    if loading ~= request then
      if model then Game.MarkModelAsNoLongerNeeded(model) end
      return
    end
    loading = nil
    if model then
      if System.GetTime() < expires and (not CnR.clearGarageTruck or CnR.clearGarageTruck(key)) then
        truck = create(model, slot, cfg.sites[base])
      end
      Game.MarkModelAsNoLongerNeeded(model)
    end
    if not truck then return Events.CallRemote("cnr:trucker:blocked", { id }) end
    if key then
      private = key
      CnR.dispatchCar(truck, key, id)
      CnR.paint(truck, colour, second >= 0 and second or colour, gloss, livery, extras)
      if health > 0 then -- NIESPRAWDZONE w grze
        local saved = math.floor(health)
        Game.SetCarHealth(truck, saved)
        Game.SetEngineHealth(truck, saved + 0.0) -- uszkodzenie silnika idzie za ogólnym stanem auta
      end
    elseif colour then Game.ChangeCarColour(truck, colour, colour) end -- NIESPRAWDZONE w grze
    local _, char = CnR.me()
    Game.WarpCharIntoCar(char, truck)
  end)
end)

CnR.hear("cnr:trucker:bay", function(id, slot)
  local site = cfg.sites[id]
  mine = site.lane[slot]
  CnR.marker("trucker", mine[1], mine[2], site.z, cfg.sprite, false) -- NIESPRAWDZONE w grze
end)

-- Stanowiska odbioru na ziemi. Koło pod własnym autem zalałoby ekran, a dla innych ról nic tu nie ma.
-- NIESPRAWDZONE w grze: wysokość kół.
local function bays(site, here)
  if not site or CnR.menu or CnR.state.role ~= "civ" then return end
  for _, bay in ipairs(site.lane) do
    local at = { x = bay[1], y = bay[2], z = site.z + 1 }
    if CnR.distance(here, at) > cfg.bay + 4 then
      local r, g = 255, 200
      if bay == mine then r, g = 0, 255 end -- NIESPRAWDZONE w grze: zielone = twoje
      Game.DrawCheckpoint(at.x + 0.0, at.y + 0.0, site.z + 0.0, cfg.bay + 0.0, r, g, 0)
      CnR.placeLabel(at, bay == mine and "bay" or "pickup", nil, { r, g, 0 })
    end
  end
end

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    local poll, report = 0, 0
    while not stopped do
      local now = System.GetTime()
      if CnR.menu == "trucker" and now >= poll then
        poll = now + cfg.poll
        Events.CallRemote("cnr:trucker:poll", {})
      end
      local due = now >= report
      if due then
        for car in pairs(pending) do remove(car) end
        report = now + Config.pos.interval
      end
      if truck and due then
        local gone = not Game.DoesVehicleExist(truck)
        local dead = gone or Game.IsCarDead(truck)
        -- NIESPRAWDZONE w grze: po dachowaniu dajemy czas na powrót na koła.
        if not dead then
          tipped = math.abs(Game.GetCarRoll(truck)) > cfg.roll and (tipped or now) or nil
          dead = Game.IsCarInWater(truck) or tipped and now - tipped >= cfg.overturned
        end
        if dead then
          CnR.clearTruck()
          Events.CallRemote("cnr:trucker:lost", { not gone, issue })
        else
          local _, char = CnR.me()
          local driver = Game.GetDriverOfCar(truck) == char
          Game.FreezeCarPosition(truck, not driver)
          local health = math.min(Game.GetCarHealth(truck), math.floor(Game.GetEngineHealth(truck)))
          Events.CallRemote("cnr:trucker:state", { driver, health, issue })
        end
      end
      local near
      if CnR.spawned then
        local _, char = CnR.me()
        local here = CnR.here(char)
        near = draw(char, here, now)
        if near then bays(cfg.sites[near], here) end
      end
      Thread.Pause(near and 0 or Config.tick)
    end
  end)
end)

-- Propozycja pierwszego kursu; brak reakcji znaczy "nie". Na końcu pliku, więc inne podpowiedzi mają pierwszeństwo.
local offerEnds, offerPay = 0, 0
CnR.hear("cnr:trucker:first", function(ms, pay) offerEnds, offerPay = System.GetTime() + ms, pay end)
CnR.hear("cnr:job", function() offerEnds = 0 end)
CnR.addAction(function()
  if System.GetTime() >= offerEnds or CnR.state.role ~= "civ" then return end
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) or Game.IsCharInAnyCar(char) or CnR.distance(CnR.here(), cfg.spots[1]) > cfg.startRadius then return end
  return { text = CnR.t(CnR.lang, "first_truck_action", offerPay), run = function() Events.CallRemote("cnr:trucker:first", {}) end }
end)
