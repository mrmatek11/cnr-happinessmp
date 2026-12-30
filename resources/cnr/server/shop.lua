-- Zakupy na serwerze: auta, ich podstawianie, towary i broń.

local function enoughLevel(player, level)
  if player.level >= level then return true end
  CnR.say(player, "purchase_level_chat", level, CnR.xpFor(level) - player.xp)
end

-- Towar z dodatku, którego nie ma w settings.xml: klient nie miałby modelu, a pieniądze by przepadły.
local settings
do
  local file = io.open("settings.xml", "r")
  if file then
    settings = file:read("a"):gsub("<!%-%-.-%-%->", "")
    file:close()
  end
end
local function available(item)
  return not item.addon or not settings or settings:find("<addon>" .. item.addon .. "</addon>", 1, true) ~= nil
end

local ownedCar = CnR.ownedCar
local garageIssue = 0

CnR.on("cnr:car:health", { CnR.int(1), CnR.num() }, { role = "civ" }, function(p, id, health)
  local car = p.garageTruck
  if car and car.issue == id then CnR.damageTruck(p, car, health) end
end)

local colours = {}
for i, colour in ipairs(Config.carColours) do colours[i] = colour[1] end

CnR.on("cnr:car:buy", { CnR.str(16), CnR.oneOf(colours) }, { role = "civ", alive = true }, function(player, key, colour)
  local car = Config.cars[key]
  if not car then return end
  if not CnR.atPlace(player, "dealer") and not (car.group == "trucks" and CnR.truckDesk(player)) then return CnR.say(player, "car_where") end
  if not available(car) then return CnR.say(player, "not_available") end
  if not enoughLevel(player, car.level) then return end
  if ownedCar(player, key) then return CnR.say(player, "car_owned") end
  if #CnR.carsOf(player) >= CnR.carSlots(player) then return CnR.say(player, "car_slots", CnR.carSlots(player)) end
  if player.money < car.price then return CnR.say(player, "no_money") end
  if not CnR.addMoney(player, -car.price, function() return CnR.addCar(player, key, colour) end) then
    return CnR.say(player, "payment_failed")
  end
  CnR.sendCars(player)
  CnR.say(player, "car_bought", CnR.t(player.lang, "item_" .. key), car.price)
end)

CnR.on("cnr:car:sell", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  local car = Config.cars[key]
  if not car then return end
  if not CnR.atPlace(player, "dealer") then return CnR.say(player, "car_where") end
  if not ownedCar(player, key) then return CnR.say(player, "car_not_owned") end
  if player.job and player.job.own == key then return CnR.say(player, "not_now") end
  local price = math.floor(car.price * Config.carSell)
  if not CnR.addMoney(player, price, function() return CnR.removeCar(player, key) end) then
    return CnR.say(player, "payment_failed")
  end
  if player.garageTruck and player.garageTruck.car_key == key then player.garageTruck = nil end
  CnR.send(player, "cnr:car:sold", key)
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
  if player.money < goods.price then return CnR.say(player, "no_money") end
  if not CnR.addMoney(player, -goods.price) then return CnR.say(player, "payment_failed") end
  if goods.repair then CnR.fixTruck(player) end
  CnR.send(player, "cnr:goods:give", key)
  CnR.say(player, "goods_bought", CnR.t(player.lang, "item_" .. key), goods.price)
  if CnR.clubAction then CnR.clubAction(player) end
end)

CnR.on("cnr:car:call", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  local car = Config.cars[key]
  if not car then return end
  local owned = ownedCar(player, key)
  if not owned then return CnR.say(player, "car_not_owned") end
  if player.job and player.job.cargo then return CnR.say(player, "not_now") end
  if owned.health == 0 then return CnR.say(player, "truck_wreck", key, car.recovery) end
  if CnR.inChase(player) then return CnR.say(player, "car_chase") end
  if not CnR.ready(player, "car", Config.carCooldown) then return CnR.say(player, "wait") end
  player.garageTruck, player.parking = nil, nil
  if car.group == "trucks" then
    garageIssue = garageIssue + 1
    owned.issue, player.garageTruck = garageIssue, owned
  end
  CnR.send(player, "cnr:car:spawn", car.model, owned.colour, key, owned.colour2, owned.gloss, owned.livery, owned.extras, owned.health, owned.issue)
  CnR.did(player, "car")
end)

-- Własność i kolor są już w cars. Schowanie usuwa tylko egzemplarz w świecie.
CnR.on("cnr:car:park", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  if not Config.cars[key] or not ownedCar(player, key) then return CnR.say(player, "car_not_owned") end
  if player.job and player.job.own == key then return CnR.say(player, "not_now") end
  if player.stars > 0 or player.race or player.rob then return CnR.say(player, "not_now") end
  local pos = CnR.position(player)
  if not pos or not CnR.byGarage(pos) then return CnR.say(player, "garage_where") end
  player.parking = key
  CnR.send(player, "cnr:car:park", key)
end)

-- Klient może odmówić (auto za daleko albo zajęte), więc ciężarówkę przestajemy śledzić dopiero po schowaniu.
CnR.on("cnr:car:parked", { CnR.str(16) }, { role = "civ" }, function(player, key)
  if player.parking ~= key then return end -- tylko po zgodzie serwera na schowanie
  player.parking = nil
  if player.garageTruck and player.garageTruck.car_key == key then player.garageTruck = nil end
end)

-- Warsztat. Klient mówi, co zmienić (-1 = bez zmian), i czy to jego prywatne auto (klucz, a "-" = obce lub służbowe).
-- Auta serwer nie widzi, więc fałszywy klucz zmienia najwyżej zapis własnego auta, i to za pełną opłatą.
local shop = Config.workshop

-- czemu lakier nie zdejmie gwiazdek (klucz tekstu i argument) albo nil
local function cantHide(player)
  if player.stars == 0 then return "workshop_no_stars" end
  if player.stars > shop.stars.max then return "workshop_too_hot", shop.stars.max end
  if player.onFoot then return "workshop_in_car" end
  if player.rob or player.race or player.job and player.job.heist or CnR.runner == player
    or CnR.arrested(player) then return "not_now" end
  if CnR.copNear(player) then return "workshop_cop" end
  local left = (player.cooldowns.respray or 0) - System.GetTime()
  if left > 0 then return "workshop_wait", math.ceil(left / Config.minute) end
end

local paint = CnR.oneOf({ -1, table.unpack(colours) })
CnR.on("cnr:car:paint", { CnR.str(16), paint, paint, paint, CnR.int(-1, 31), CnR.int(-1, 511), CnR.int(0, 1) },
  { alive = true, cooldown = 1000 }, function(player, key, colour, colour2, gloss, livery, extras, hide)
  local pos = CnR.position(player)
  if not pos or not CnR.atWorkshop(pos) then return CnR.say(player, "workshop_where") end
  local owned = key ~= "-" and ownedCar(player, key)
  if key ~= "-" and not owned then return CnR.say(player, "car_not_owned") end
  local painted = colour >= 0 or colour2 >= 0
  local price = (painted and shop.paint or 0) + (gloss >= 0 and shop.gloss or 0)
    + (livery >= 0 and shop.livery or 0) + (extras >= 0 and shop.extras or 0)
  if price == 0 or hide == 1 and not painted then return CnR.say(player, "workshop_nothing") end
  if hide == 1 then
    local why, arg = cantHide(player)
    if why then return CnR.say(player, why, arg) end
    price = price + player.stars * shop.stars.price
  end
  if player.money < price then return CnR.say(player, "no_money") end
  if not CnR.addMoney(player, -price, owned and function()
    return CnR.paintCar(player, owned, colour, colour2, gloss, livery, extras)
  end) then return CnR.say(player, "payment_failed") end
  CnR.send(player, "cnr:car:paint", colour, colour2, gloss, livery, extras)
  if owned then CnR.sendCars(player) end
  CnR.say(player, owned and "workshop_saved" or "workshop_done", price)
  if hide == 1 then
    player.cooldowns.respray = System.GetTime() + shop.stars.cooldown
    CnR.clearStars(player, true)
    CnR.say(player, "workshop_hidden")
  end
end)

local garages = { cop = "police", med = "hospital", mech = "garage" }

-- model z Config.serviceCars albo "best"
CnR.on("cnr:car:service", { CnR.str(16) }, { alive = true }, function(player, model)
  local task = player.job and player.job.task
  local list = Config.serviceCars[task] or Config.serviceCars[player.role]
  if not list then return CnR.say(player, "work_no_role") end
  if player.role ~= "civ" and not CnR.atPlace(player, garages[player.role]) then
    return CnR.say(player, "car_service_where")
  end
  local best
  for _, car in ipairs(list) do
    if car.model == model then
      if not available(car) then return CnR.say(player, "not_available") end
      if CnR.rankOf(player) < car.level then return CnR.say(player, "low_rank", car.level) end
      best = car
      break
    end
    if model == "best" and available(car) and CnR.rankOf(player) >= car.level and (not best or car.level > best.level) then best = car end
  end
  if not best then return end
  if not CnR.ready(player, "car", Config.carCooldown) then return CnR.say(player, "wait") end
  CnR.send(player, "cnr:car:spawn", best.model, -1, "")
  CnR.did(player, "car")
end)

CnR.on("cnr:weapon:buy", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  local weapon = Config.weapons[key]
  if not weapon then return end
  local market = CnR.atMarket(player)
  if market then
    if player.stars > Config.market.stars then return CnR.say(player, "weapon_wanted") end
  else
    if not CnR.atPlace(player, "guns") then return CnR.say(player, "weapon_where") end
    if player.stars > 0 then return CnR.say(player, "weapon_wanted") end
  end
  if not available(weapon) then return CnR.say(player, "not_available") end
  if not enoughLevel(player, weapon.level) then return end
  local gun = player.guns and player.guns[key]
  local count, price, reason = CnR.weaponOffer(weapon, gun and gun.ammo, market)
  if reason then return CnR.say(player, reason) end
  if player.money < price then return CnR.say(player, "no_money") end
  local ammo = (gun and gun.ammo or 0) + count
  if not CnR.addMoney(player, -price, function() return CnR.addWeapon(player, key, ammo) end) then
    return CnR.say(player, "payment_failed")
  end
  CnR.issueWeapon(player, key, { ammo = ammo })
  if gun then return CnR.say(player, "ammo_bought", count, price) end
  CnR.say(player, "weapon_bought", CnR.t(player.lang, "item_" .. key), price)
end)
