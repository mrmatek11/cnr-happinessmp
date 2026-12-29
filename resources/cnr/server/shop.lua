-- Zakupy na serwerze: auta, ich podstawianie, towary i broń.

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
  local price = math.floor(car.price * Config.carSell)
  if not CnR.addMoney(player, price, function() return CnR.removeCar(player, key) end) then
    return CnR.say(player, "payment_failed")
  end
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
  CnR.send(player, "cnr:goods:give", key)
  CnR.say(player, "goods_bought", CnR.t(player.lang, "item_" .. key), goods.price)
  if CnR.clubAction then CnR.clubAction(player) end
end)

CnR.on("cnr:car:call", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  local car = Config.cars[key]
  if not car then return end
  local owned = ownedCar(player, key)
  if not owned then return CnR.say(player, "car_not_owned") end
  if CnR.inChase(player) then return CnR.say(player, "car_chase") end
  if not CnR.ready(player, "car", Config.carCooldown) then return CnR.say(player, "wait") end
  CnR.send(player, "cnr:car:spawn", car.model, owned.colour, key)
  CnR.did(player, "car")
end)

-- Własność i kolor są już w cars. Schowanie usuwa tylko egzemplarz w świecie.
CnR.on("cnr:car:park", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  if not Config.cars[key] or not ownedCar(player, key) then return CnR.say(player, "car_not_owned") end
  if player.stars > 0 or player.race or player.rob then return CnR.say(player, "not_now") end
  local pos = CnR.position(player)
  if not pos or not CnR.byGarage(pos) then return CnR.say(player, "garage_where") end
  CnR.send(player, "cnr:car:park", key)
end)

local garages = { cop = "police", med = "hospital", mech = "garage" }

CnR.on("cnr:car:service", {}, { alive = true }, function(player)
  local task = player.job and player.job.task
  local list = Config.serviceCars[task] or Config.serviceCars[player.role]
  if not list then return CnR.say(player, "work_no_role") end
  if player.role == "civ" then
    if task ~= "taxi" and not (player.job and player.job.kind == "courier") then return CnR.say(player, "car_no_courier") end
  elseif not CnR.atPlace(player, garages[player.role]) then
    return CnR.say(player, "car_service_where")
  end
  local best
  for _, car in ipairs(list) do
    if CnR.rankOf(player) >= car.level and (not best or car.level > best.level) then best = car end
  end
  if not best then return CnR.say(player, "low_level", list[1].level) end
  if not CnR.ready(player, "car", Config.carCooldown) then return CnR.say(player, "wait") end
  CnR.send(player, "cnr:car:spawn", best.model, -1, "")
  CnR.did(player, "car")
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
  if player.money < price then return CnR.say(player, "no_money") end
  if not CnR.addMoney(player, -price, function() return CnR.addWeapon(player, key) end) then
    return CnR.say(player, "payment_failed")
  end
  CnR.send(player, "cnr:weapon:give", weapon.id, weapon.ammo)
  CnR.say(player, "weapon_bought", CnR.t(player.lang, "item_" .. key), price)
end)
