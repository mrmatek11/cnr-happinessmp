-- Drift u klienta: kąt między autem a kierunkiem jazdy, combo na ekranie i mniejsza przyczepność driftowozów.
-- Punkty są tylko propozycją: serwer tnie je i płaci (server/drift.lua).
local cfg = Config.drift
local combo -- { car, start, last, time, points, health }
local quietUntil, shownAt, tunedAt = 0, 0, 0

-- auto, które gracz prowadzi; motor, łódź i helikopter się nie liczą
local function driven()
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) or not Game.IsCharInAnyCar(char) or Game.IsCharOnAnyBike(char) then return end
  local car = Game.GetCarCharIsUsing(char)
  if Game.GetDriverOfCar(car) == char and Game.IsThisModelACar(Game.GetCarModel(car)) then return car end
end

-- kąt poślizgu w stopniach i prędkość w m/s
local function slip(car)
  local vx, vy = Game.GetCarSpeedVector(car, false)
  local speed = math.sqrt(vx * vx + vy * vy)
  if speed < cfg.minSpeed then return 0, speed end
  local fx, fy = Game.GetCarForwardX(car), Game.GetCarForwardY(car)
  local along = (fx * vx + fy * vy) / (speed * math.sqrt(fx * fx + fy * fy))
  return math.deg(math.acos(math.max(-1, math.min(1, along)))), speed
end

local function close(lost)
  local points = math.floor(combo.points)
  combo = nil
  CnR.ui("drift", {})
  if not lost and points >= cfg.minScore then return Events.CallRemote("cnr:drift:stop", { points }) end
  Events.CallRemote("cnr:drift:cancel", {}) -- inaczej serwer dalej blokuje nitro i zamówienie auta
  if points >= cfg.minScore then CnR.show("drift_lost") end
end

local function step(now, dt)
  local car = driven()
  if combo and car ~= combo.car then close(true) end
  if not car then return false end
  -- co sekundę, więc działa też po przesiadce i po ponownym wejściu do auta
  if now >= tunedAt and CnR.driftCar and CnR.driftCar() == car then
    tunedAt = now + 1000
    Game.SetCarTraction(car, cfg.traction + 0.0)
    Game.SetCarAlwaysCreateSkids(car, true)
  end

  local health = Game.GetCarHealth(car)
  if combo and health < combo.health - cfg.crash then
    close(true)
    quietUntil = now + cfg.link -- ślizg po samym uderzeniu to nie drift
  end
  local angle, speed = slip(car)
  if now >= quietUntil and angle >= cfg.minAngle and angle <= cfg.maxAngle and Game.IsVehicleOnAllWheels(car) then
    if not combo then
      combo = { car = car, start = now, time = 0, points = 0 }
      Events.CallRemote("cnr:drift:start", {})
    end
    combo.last, combo.time = now, combo.time + dt
    combo.mult = math.min(cfg.maxMult, 1 + combo.time // cfg.step)
    combo.points = combo.points + cfg.rate * dt / 1000 * combo.mult
      * math.min(1, angle / cfg.fullAngle) * math.min(1, speed / cfg.fullSpeed)
  end
  if not combo then return true end
  combo.health = health
  if now - combo.last >= cfg.link or now - combo.start >= cfg.maxTime then
    close()
  elseif now >= shownAt then
    shownAt = now + 150
    CnR.ui("drift", { points = math.floor(combo.points), mult = combo.mult,
      left = cfg.link - (now - combo.last), link = cfg.link })
  end
  return true
end

CnR.sends("/drift", "cnr:drift:info")

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    local before = System.GetTime()
    while true do
      local now = System.GetTime()
      local driving = CnR.spawned and step(now, math.min(200, now - before))
      before = now
      Thread.Pause(driving and 50 or 500)
    end
  end)
end)
