-- Auta, broń, zadania i zdarzenia na serwerze.

local function send(player, kind, x, y, z) CnR.send(player, "cnr:job", kind, x, y, z) end

local function enoughLevel(player, level)
  if player.level >= level then return true end
  CnR.say(player, "low_level", level)
end

local function ownedCar(player, key)
  for _, car in ipairs(CnR.carsOf(player)) do
    if car.car_key == key then return car end
  end
end

local colours = {}
for i, colour in ipairs(Config.carColours) do colours[i] = colour[1] end

CnR.on("cnr:car:buy", { CnR.str(16), CnR.oneOf(colours) }, { role = "civ", alive = true }, function(player, key, colour)
  local car = Config.cars[key]
  if not car then return end
  if not CnR.atPlace(player, "dealer") then return CnR.say(player, "car_where") end
  if not enoughLevel(player, car.level) then return end
  if ownedCar(player, key) then return CnR.say(player, "car_owned") end
  if #CnR.carsOf(player) >= CnR.carSlots(player) then return CnR.say(player, "car_slots", CnR.carSlots(player)) end
  if not CnR.addMoney(player, -car.price) then return CnR.say(player, "no_money") end
  if not CnR.addCar(player, key, colour) then return CnR.addMoney(player, car.price) end
  CnR.sendCars(player)
  CnR.say(player, "car_bought", CnR.t(player.lang, "item_" .. key), car.price)
end)

CnR.on("cnr:car:sell", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  local car = Config.cars[key]
  if not car then return end
  if not CnR.atPlace(player, "dealer") then return CnR.say(player, "car_where") end
  -- najpierw usunięcie: drugie zgłoszenie nic już nie sprzeda
  if not CnR.removeCar(player, key) then return CnR.say(player, "car_not_owned") end
  local price = math.floor(car.price * Config.carSell)
  CnR.addMoney(player, price)
  CnR.sendCars(player)
  CnR.say(player, "car_sold", CnR.t(player.lang, "item_" .. key), price)
end)

CnR.on("cnr:goods:buy", { CnR.str(16) }, { alive = true }, function(player, key)
  local goods = Config.goods[key]
  if not goods then return end
  local here = false
  for kind in pairs(goods.places) do here = here or CnR.atPlace(player, kind) end
  if not here then return CnR.say(player, "goods_where") end
  if not enoughLevel(player, goods.level) then return end
  if not CnR.addMoney(player, -goods.price) then return CnR.say(player, "no_money") end
  CnR.send(player, "cnr:goods:give", key)
  CnR.say(player, "goods_bought", CnR.t(player.lang, "item_" .. key), goods.price)
end)

CnR.on("cnr:car:call", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  local car = Config.cars[key]
  if not car then return end
  local owned = ownedCar(player, key)
  if not owned then return CnR.say(player, "car_not_owned") end
  if CnR.inChase(player) then return CnR.say(player, "car_chase") end
  if not CnR.ready(player, "car", Config.carCooldown) then return CnR.say(player, "wait") end
  CnR.send(player, "cnr:car:spawn", car.model, owned.colour)
end)

local garages = { cop = "police", med = "hospital" }

CnR.on("cnr:car:service", {}, { alive = true }, function(player)
  local list = Config.serviceCars[player.role]
  if not list then return CnR.say(player, "work_no_role") end
  if player.role == "civ" then
    if not (player.job and player.job.kind == "courier") then return CnR.say(player, "car_no_courier") end
  elseif not CnR.atPlace(player, garages[player.role]) then
    return CnR.say(player, "car_service_where")
  end
  local best
  for _, car in ipairs(list) do
    if player.level >= car.level and (not best or car.level > best.level) then best = car end
  end
  if not best then return CnR.say(player, "low_level", list[1].level) end
  if not CnR.ready(player, "car", Config.carCooldown) then return CnR.say(player, "wait") end
  CnR.send(player, "cnr:car:spawn", best.model, -1)
end)

CnR.on("cnr:weapon:buy", { CnR.str(16) }, { alive = true }, function(player, key)
  local weapon = Config.weapons[key]
  if not weapon then return end
  local price = weapon.price
  if CnR.atMarket(player) then
    if player.role ~= "civ" then return CnR.say(player, "wrong_role") end
    if player.stars > Config.market.stars then return CnR.say(player, "weapon_wanted") end
    price = math.floor(price * Config.market.price)
  else
    if not CnR.atPlace(player, "guns") then return CnR.say(player, "weapon_where") end
    if player.stars > 0 then return CnR.say(player, "weapon_wanted") end
  end
  if not enoughLevel(player, weapon.level) then return end
  if not CnR.addMoney(player, -price) then return CnR.say(player, "no_money") end
  CnR.addWeapon(player, key)
  CnR.send(player, "cnr:weapon:give", weapon.id, weapon.ammo)
  CnR.say(player, "weapon_bought", CnR.t(player.lang, "item_" .. key), price)
end)

-- Zadania

-- losowe miejsce w przedziale odległości, a gdy żadne nie pasuje: najbliższe dalsze niż minimum
local function pickTarget(from)
  local fitting, nearest, nearestAt = {}, nil, math.huge
  for _, place in ipairs(Config.places) do
    local d = CnR.distance(from, place)
    if not place.disabled and d >= Config.job.minDistance then
      if d <= Config.job.maxDistance then fitting[#fitting + 1] = place end
      if d < nearestAt then nearest, nearestAt = place, d end
    end
  end
  if #fitting > 0 then return fitting[math.random(#fitting)] end
  return nearest
end
CnR.pickTarget = pickTarget

local function endJob(player)
  if not player.job then return end
  if player.job.heist then return CnR.quitHeist(player) end
  player.job = nil
  send(player, "", 0, 0, 0)
end

CnR.onReset(endJob)
CnR.endJob = endJob

-- czego nie wolno zaczynać w trakcie innych rzeczy; true = powiedziano graczowi, czemu nie
local function occupied(player)
  local key = player.job and "job_busy" or player.rob and "job_rob"
    or not CnR.near(player, player, 0) and "work_no_pos" -- "blisko siebie" = ma świeżą pozycję
  if key then CnR.say(player, key) end
  return key
end

local function startJob(player, kind, target, pay, xp)
  player.job = {
    target = target, kind = kind, x = target.x, y = target.y, z = target.z,
    startedAt = System.GetTime(),
    minTime = CnR.distance(player.pos, target) / Config.job.maxSpeed * 1000,
    pay = math.floor(pay * CnR.bonus(player, kind)), xp = math.floor(xp * CnR.bonus(player, kind)),
  }
  send(player, kind, target.x, target.y, target.z)
end

CnR.on("cnr:job:start", { CnR.str(16) }, { alive = true }, function(player, kind)
  local job = Config.jobs[kind] or Config.service[kind]
  if not job then return end
  if player.role ~= job.role then return CnR.say(player, "job_wrong_role") end
  if player.stars > 0 then return CnR.say(player, "job_wanted") end
  if occupied(player) then return end
  if Config.service[kind] then return CnR.startService(player, kind) end
  local target = pickTarget(player.pos)
  if not target then return end
  if not CnR.ready(player, "job", Config.job.cooldown) then return CnR.say(player, "wait") end

  local km = CnR.distance(player.pos, target) / 1000
  startJob(player, kind, target, Config.job.base + Config.job.perKm * km, Config.job.xpBase + Config.job.xpPerKm * km)
end)

-- Eksport: jedno poszukiwane auto naraz. Serwer nie widzi modelu auta, więc ufa klientowi; chroni przed tym
-- minimalny czas dojazdu i przerwa po dostawie.
local export, exportCar = Config.export, nil
local exportUntil = 0

local function announceExport()
  CnR.sendRole("civ", "cnr:export", exportCar)
end

local function newExport()
  local others = {}
  for _, model in ipairs(export.models) do
    if model ~= exportCar then others[#others + 1] = model end
  end
  exportCar, exportUntil = others[math.random(#others)], System.GetTime() + export.rotate
  announceExport()
end

CnR.every(export.broadcast, function() -- powtarzane dla tych, którzy weszli później
  if System.GetTime() >= exportUntil then newExport() else announceExport() end
end)

CnR.on("cnr:export:start", {}, { role = "civ", alive = true }, function(player)
  if occupied(player) then return end
  if export.docks.disabled then return CnR.say(player, "not_now") end
  if CnR.near(player, export.docks, export.minDistance) then return CnR.say(player, "export_too_close") end
  if System.GetTime() < (player.cooldowns.export or 0) then return CnR.say(player, "wait") end
  startJob(player, "export", export.docks, export.reward, export.xp)
  local theft = Config.crimes.theft
  if CnR.ready(player, "crime:theft", theft.cooldown) then CnR.addCrime(player, theft, false) end
end)

CnR.on("cnr:job:reach", {}, { alive = true }, function(player)
  local job = player.job
  -- bez komunikatu: klient zgłasza sam, a pozycja na serwerze bywa o sekundę w tyle
  if not job or job.heist or job.service or job.smuggle or not CnR.near(player, job, Config.job.radius) then return end
  local left = job.startedAt + job.minTime - System.GetTime()
  if left > 0 then return CnR.say(player, "job_too_fast", math.ceil(left / 1000)) end
  endJob(player) -- najpierw kasujemy, potem płacimy: wypłata tylko raz
  if job.kind == "export" then
    player.cooldowns.export = System.GetTime() + export.cooldown
    player.loot = player.loot + job.pay
    newExport()
    CnR.say(player, "export_done", job.pay, job.xp)
  else
    CnR.addMoney(player, job.pay)
    CnR.say(player, "job_done", job.pay, job.xp)
  end
  CnR.addXp(player, job.xp)
  CnR.did(player, job.kind)
end)

CnR.on("cnr:job:quit", {}, {}, function(player)
  if not player.job then return CnR.say(player, "job_none") end
  endJob(player)
  CnR.say(player, "job_quit")
end)

-- Zdarzenia na serwerze

local event -- {kind, x, y, z, endsAt, sentAt, since = {[player] = ms}}
local nextAt = System.GetTime() + Config.event.interval

local function loggedIn()
  local list = {}
  for _, player in pairs(CnR.players) do
    if player.account then list[#list + 1] = player end
  end
  return list
end

local function announce(msLeft)
  local x, y, z, radius = event.x, event.y, event.z, 0
  if event.kind == "case" then -- prawdziwego punktu nie wysyłamy, patrz server/case.lua
    if msLeft > 0 then x, y, z, radius = CnR.caseHint(event) else x, y, z = 0.0, 0.0, 0.0 end
  end
  for _, player in ipairs(loggedIn()) do
    CnR.send(player, "cnr:event", event.kind, x, y, z, msLeft, radius)
  end
end

local function hotLeft()
  if event and event.kind == "hot" then return math.max(0, event.endsAt - System.GetTime()) end
  return 0
end

function CnR.hotBonus(placeId, cash)
  if hotLeft() == 0 or not CnR.near(Config.places[placeId], event, Config.event.hotRadius) then return 0 end
  return math.floor(cash * Config.event.hotBonus)
end

CnR.on("cnr:hot", {}, {}, function(player)
  local left = hotLeft()
  if left == 0 then return CnR.say(player, "hot_none") end
  CnR.say(player, "event_hot", math.ceil(left / Config.minute), Config.event.hotBonus * 100)
end)

local function eventPlace(kind)
  local centres = Config.event.hotPlaces
  if kind == "hot" then
    local place = Config.places[centres[math.random(#centres)]]
    return not place.disabled and place or nil
  end
  local places = {}
  for _, place in ipairs(Config.places) do
    local fits = place.kind == "bank"
    if kind == "convoy" then fits = place.kind == "point" or place.kind == "shop" end
    if kind == "case" then fits = place.kind ~= "base" end -- w bazie wchodzi się do gry
    if fits and not place.disabled then places[#places + 1] = place end
  end
  if #places > 0 then return places[math.random(#places)] end
end

local function startEvent(now)
  local kinds = Config.event.kinds
  local kind = kinds[math.random(#kinds)]
  local place = eventPlace(kind)
  if not place then return end
  event = { target = place, kind = kind, x = place.x, y = place.y, z = place.z,
    endsAt = now + Config.event.duration, sentAt = now, since = {} }
  CnR.bankOpen = kind == "bank"
  CnR.case = kind == "case" and event or nil
  announce(Config.event.duration)
end

local function stopEvent()
  announce(0)
  event, CnR.case = nil, nil
  CnR.bankOpen = false
end

-- Po zmianie odległości stary czas i stawka nie obowiązują.
function CnR.stopPlaceWork(place)
  for _, player in pairs(CnR.players) do
    if player.job and player.job.target == place then
      endJob(player)
      CnR.say(player, "job_quit")
    end
  end
  if event and event.target == place then stopEvent() end
end

local function takeConvoy(player)
  local e, bonus = Config.event, CnR.bonus(player, "convoy")
  if player.role == "civ" then
    local cash = math.floor(math.random(e.convoyMin, e.convoyMax) * bonus)
    player.loot = player.loot + cash
    CnR.addCrime(player, Config.crimes.convoy, true)
    CnR.addXp(player, math.floor(e.convoyXp * bonus))
    CnR.sayAll("convoy_robbed", player.name)
    CnR.say(player, "convoy_loot", cash)
  else
    CnR.addMoney(player, math.floor(e.secureReward * bonus))
    CnR.addXp(player, math.floor(e.secureXp * bonus))
    CnR.sayAll("convoy_secured", player.name)
  end
  CnR.did(player, "convoy")
end

-- kto najdłużej stoi przy gotówce co najmniej holdTime; wyjście z kręgu zeruje czas
local function convoyWinner(now)
  local winner, winnerSince
  for _, player in ipairs(loggedIn()) do
    if (player.role == "civ" or player.role == "cop") and not player.dead
        and not CnR.jailed(player) and not player.job and not player.rob
        and CnR.near(player, event, Config.event.radius) then
      local since = event.since[player] or now
      event.since[player] = since
      if now - since >= Config.event.holdTime and (not winner or since < winnerSince) then
        winner, winnerSince = player, since
      end
    else
      event.since[player] = nil
    end
  end
  return winner
end

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    if player.job and now - player.job.startedAt >= Config.job.timeout then
      endJob(player)
      CnR.say(player, "job_timeout")
    end
  end

  if event then
    local winner, take
    if event.kind == "convoy" then
      winner, take = convoyWinner(now), takeConvoy
    elseif event.kind == "case" and now < event.endsAt then
      winner, take = CnR.caseFinder(event), CnR.takeCase
    end
    if winner then
      -- najpierw koniec zdarzenia: błąd przy wypłacie nie da drugiej nagrody
      stopEvent()
      take(winner)
    elseif now >= event.endsAt then
      stopEvent()
    elseif now - event.sentAt >= 5000 then -- dla tych, którzy weszli w trakcie
      event.sentAt = now
      announce(event.endsAt - now)
    end
  end

  if now >= nextAt then
    nextAt = now + Config.event.interval
    if not event and #loggedIn() > 0 then startEvent(now) end
  end
end)
