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
  if item.addon == "cnr_auta2" then
    if not settings or not settings:find("<addon>cnr_auta2</addon>", 1, true) then return false end
    local model = "stream/" .. item.model:lower()
    for _, path in ipairs({ "meta.xml", "content.dat", "items.ide", "handling.dat", "carcols.dat", model .. ".wft", model .. ".wtd" }) do
      local file = io.open("addons/cnr_auta2/" .. path, "rb")
      if not file then return false end
      file:close()
    end
    return true
  end
  return not item.addon or not settings or settings:find("<addon>" .. item.addon .. "</addon>", 1, true) ~= nil
end

local ownedCar = CnR.ownedCar
local coord = CnR.num(-Config.pos.limit, Config.pos.limit)
local garageIssue = 0

local function cancelCall(p)
  if not p.carCall then return end
  p.carCall = nil
  if not p.leaving then CnR.send(p, "cnr:car:wait", 0) end
end
CnR.onReset(function(p)
  cancelCall(p)
  p.carRetries, p.parking = nil, nil
  if p.carUndo then p.carUndo.stale = true end -- odmowa odda jeszcze starą ciężarówkę, ale nie ponowi wydania
end)

-- Bez warunku roli: prywatne auto stoi w świecie także wtedy, gdy właściciel jest na służbie.
CnR.on("cnr:car:health", { CnR.int(1), CnR.num() }, {}, function(p, id, health)
  local car = p.garageTruck
  if car and car.issue == id then CnR.damageTruck(p, car, health) end
end)

-- Klient naprawił auto z opłaconej naprawy; 0 = to nie śledzone auto. Jedna opłata, jedno potwierdzenie.
CnR.on("cnr:car:repaired", { CnR.int(0) }, { cooldown = 0 }, function(p, issue)
  if not p.repairPaid then return end
  p.repairPaid = nil
  CnR.fixTruck(p, issue)
end)

-- Ubezpieczalnia zwykłego auta w M > Moje auta. Ciężarówki zostają przy /recover.
CnR.on("cnr:car:insure", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  local car = Config.cars[key]
  if not car then return end
  if car.group == "trucks" then return CnR.say(player, "car_insure_truck") end
  local owned = ownedCar(player, key)
  if not owned then return CnR.say(player, "car_not_owned") end
  if not CnR.carWrecked(owned.health) then return CnR.say(player, "car_insure_good") end
  local fee = CnR.insuranceFee(key)
  if not fee or fee <= 0 or fee >= car.price then return end
  if player.money < fee then return CnR.say(player, "no_money") end
  if not CnR.addMoney(player, -fee, function() return CnR.insureCar(player, key) end) then
    return CnR.say(player, "payment_failed")
  end
  -- Stary wrak w świecie nie może dalej zgłaszać szkód ani stać się drugim autem po wezwaniu.
  local tracked = player.garageTruck
  if tracked and tracked.car_key == key then
    player.garageTruck = nil
    if player.carIssue == tracked.issue then player.carIssue = nil end
  end
  CnR.sendCars(player)
  CnR.say(player, "car_insured", CnR.t(player.lang, "item_" .. key), fee)
end)

-- Auto naprawdę stoi; 0 = wydanie bez numeru. Dopiero teraz liczy się do wyzwań.
CnR.on("cnr:car:ready", { CnR.int(0) }, {}, function(p, issue)
  if p.carPending ~= issue then return end
  p.carPending = nil
  if p.carUndo and p.carUndo.id == issue then p.carUndo = nil end -- spóźniona odmowa nic już nie znaczy
  CnR.did(p, "car")
end)

local colours = {}
for i, colour in ipairs(Config.carColours) do colours[i] = colour[1] end

CnR.on("cnr:car:starter", { CnR.oneOf(Config.starterCars) }, { role = "civ", alive = true }, function(player, key)
  if CnR.starterKey(player) or ownedCar(player, key) then return CnR.say(player, "not_available") end
  if #CnR.carsOf(player) >= CnR.carSlots(player) then return CnR.say(player, "car_slots", CnR.carSlots(player)) end
  if not CnR.claimStarter(player, key) then return CnR.say(player, "payment_failed") end
  CnR.sendCars(player)
  CnR.say(player, "starter_received", CnR.t(player.lang, "item_" .. key))
end)

CnR.on("cnr:car:buy", { CnR.str(16), CnR.oneOf(colours) }, { role = "civ", alive = true }, function(player, key, colour)
  local car = Config.cars[key]
  if not car then return end
  if not CnR.atPlace(player, "dealer") and not (car.group == "trucks" and CnR.truckDesk(player)) then return CnR.say(player, "car_where") end
  if not available(car) then return CnR.say(player, "not_available") end
  if not enoughLevel(player, car.level) then return end
  local cars, slots = CnR.garageList(player), CnR.carSlots(player)
  for _, owned in ipairs(cars) do
    if owned.key == key then return CnR.say(player, "car_owned") end
  end
  if #cars >= slots then return CnR.say(player, "car_slots", slots) end
  if player.money < car.price then return CnR.say(player, "no_money") end
  if not CnR.addMoney(player, -car.price, function() return CnR.addCar(player, key, colour) end) then
    return CnR.say(player, "payment_failed")
  end
  cars[#cars + 1] = { key = key, colour = colour, health = -1 }
  CnR.sendCars(player, cars)
  CnR.say(player, "car_bought", CnR.t(player.lang, "item_" .. key), car.price)
end)

-- Sprzedaż i potwierdzony zwrot kończą tylko wydanie tego egzemplarza.
local function forgetCar(p, key)
  if p.parking == key then p.parking = nil end
  if p.garageTruck and p.garageTruck.car_key == key then p.garageTruck = nil end
  if p.carUndo and p.carUndo.key == key then p.carUndo, p.carPending = nil, nil end
end

CnR.on("cnr:car:sell", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  local car = Config.cars[key]
  if not car then return end
  if not CnR.atPlace(player, "dealer") then return CnR.say(player, "car_where") end
  if not ownedCar(player, key) then return CnR.say(player, "car_not_owned") end
  if CnR.starterKey(player) == key then return CnR.say(player, "starter_locked") end
  if player.job and player.job.own == key then return CnR.say(player, "not_now") end
  local price = math.floor(car.price * Config.carSell)
  if not CnR.addMoney(player, price, function() return CnR.removeCar(player, key) end) then
    return CnR.say(player, "payment_failed")
  end
  if player.carCall and player.carCall.key == key then cancelCall(player) end
  forgetCar(player, key)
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
  local name = CnR.t(player.lang, "item_" .. key)
  if goods.armour then -- kamizelka idzie do ekwipunku, zakłada ją dopiero cnr:vest:wear
    if select(2, CnR.vestsOf(player)) >= Config.vestLimit then return CnR.say(player, "vest_full", Config.vestLimit) end
    if not CnR.addMoney(player, -goods.price, function() return CnR.addVest(player, key) end) then return CnR.say(player, "payment_failed") end
    CnR.sendVests(player)
    CnR.say(player, "vest_bought", name, goods.price)
  elseif goods.kit then -- zestaw naprawczy także idzie do ekwipunku, użycie z M > Ekwipunek
    if (CnR.kitsOf(player).repairkit or 0) >= Config.kitLimit then return CnR.say(player, "kit_full", Config.kitLimit) end
    if not CnR.addMoney(player, -goods.price, function() return CnR.addKit(player, key) end) then return CnR.say(player, "payment_failed") end
    CnR.sendKits(player)
    CnR.say(player, "kit_bought", name, goods.price)
  elseif goods.medkit then -- apteczka idzie do ekwipunku, użycie z M > Ekwipunek albo klawiszem
    if (CnR.kitsOf(player).medkit or 0) >= Config.medkitLimit then return CnR.say(player, "medkit_full", Config.medkitLimit) end
    if not CnR.addMoney(player, -goods.price, function() return CnR.addKit(player, key) end) then return CnR.say(player, "payment_failed") end
    CnR.sendKits(player)
    CnR.say(player, "medkit_bought", name, goods.price)
  else
    if not CnR.addMoney(player, -goods.price) then return CnR.say(player, "payment_failed") end
    if goods.repair then player.repairPaid = true end -- które auto, powie klient w cnr:car:repaired
    CnR.send(player, "cnr:goods:give", key)
    CnR.say(player, "goods_bought", name, goods.price)
  end
  if CnR.clubAction then CnR.clubAction(player) end
end)

CnR.on("cnr:vest:wear", { CnR.str(16) }, { alive = true, cooldown = 2000 }, function(player, key)
  local goods = Config.goods[key]
  if not goods or not goods.armour or not CnR.useVest(player, key) then return CnR.say(player, "not_available") end
  CnR.send(player, "cnr:goods:give", key)
  CnR.sendVests(player)
end)

-- Apteczka z ekwipunku: sztuka schodzi w jednym zapytaniu, potem klient leczy jak po zakupie.
CnR.on("cnr:medkit:use", {}, { alive = true }, function(player)
  if CnR.arrested and CnR.arrested(player) then return CnR.say(player, "not_now") end
  if (CnR.kitsOf(player).medkit or 0) <= 0 then return CnR.say(player, "not_available") end
  if not CnR.ready(player, "medkit", Config.medkitCooldown) then return CnR.say(player, "wait") end
  if not CnR.takeKit(player, "medkit") then return CnR.say(player, "not_available") end
  CnR.send(player, "cnr:goods:give", "medkit")
  CnR.sendKits(player)
end)

local kitCfg = Config.carHealth
local function kitCancel(p)
  local kit = p.kit
  if not kit then return end
  p.kit = nil
  CnR.send(p, "cnr:kit:cancel", kit.issue)
end
CnR.onReset(kitCancel)

-- Zestaw naprawczy: 8 s przy własnym przywołanym aucie; czas i stan liczy serwer, sztuka schodzi przy końcu.
-- NIESPRAWDZONE w grze: serwer nie widzi auta, wierzy numerowi wydania i pozycji auta od klienta.
local function kitBlocked(p, kit)
  if p.dead or not p.onFoot or (CnR.arrested and CnR.arrested(p)) or (CnR.inRedzone and CnR.inRedzone(p)) then return true end
  local car = p.garageTruck
  if not car or car ~= kit.car or car.issue ~= kit.issue or p.job and p.job.own == car.car_key then return true end
  return not CnR.near(p, kit, kitCfg.kitDistance)
end

CnR.on("cnr:kit:use", { CnR.int(1), coord, coord, coord }, { alive = true }, function(player, issue, x, y, z)
  if player.kit then return end
  if (CnR.kitsOf(player).repairkit or 0) <= 0 then return CnR.say(player, "not_available") end
  if not player.onFoot then return CnR.say(player, "kit_no_car") end
  if (CnR.arrested and CnR.arrested(player)) or (CnR.inRedzone and CnR.inRedzone(player)) then return CnR.say(player, "not_now") end
  local car = player.garageTruck
  if not car or car.issue ~= issue or player.job and player.job.own == car.car_key then
    return CnR.say(player, "kit_no_car")
  end
  if not CnR.near(player, { x = x, y = y, z = z }, kitCfg.kitDistance) then return CnR.say(player, "too_far") end
  local full = CnR.carFull(car.car_key)
  if CnR.carWrecked(car.health) then return CnR.say(player, "kit_wreck") end
  local health = car.health < 0 and full or car.health
  if health >= kitCfg.kitHealth then return CnR.say(player, "kit_good", math.floor(kitCfg.kitHealth * 100 / full)) end
  player.kit = { car = car, issue = issue, x = x, y = y, z = z, due = System.GetTime() + kitCfg.kitTime }
  CnR.send(player, "cnr:kit:start", issue, kitCfg.kitTime)
end)

CnR.on("cnr:kit:cancel", { CnR.int(1) }, { cooldown = 0 }, function(player, issue)
  if player.kit and player.kit.issue == issue then kitCancel(player) end
end)

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, p in pairs(CnR.players) do
    local kit = p.kit
    if kit and kitBlocked(p, kit) then
      kitCancel(p)
    elseif kit and now >= kit.due then
      p.kit = nil
      local car = kit.car
      local full = CnR.carFull(car.car_key)
      local health = car.health < 0 and full or car.health
      local pct = math.floor(kitCfg.kitHealth * 100 / full)
      if CnR.carWrecked(car.health) then
        CnR.send(p, "cnr:kit:cancel", kit.issue)
        CnR.say(p, "kit_wreck")
      elseif health >= kitCfg.kitHealth then
        CnR.send(p, "cnr:kit:cancel", kit.issue)
        CnR.say(p, "kit_good", pct)
      elseif CnR.useKit(p, "repairkit", car.car_key, kitCfg.kitHealth) then
        car.health = kitCfg.kitHealth
        CnR.send(p, "cnr:kit:done", kit.issue, kitCfg.kitHealth)
        CnR.sendKits(p)
        CnR.sendCars(p)
        CnR.say(p, "kit_done", pct)
      else
        CnR.send(p, "cnr:kit:cancel", kit.issue)
        CnR.say(p, "payment_failed")
      end
    end
  end
end)

local cfg = Config.carCall

local function blocked(p, role)
  -- Zwykłe zadanie nie blokuje, bo bez auta nie da się go skończyć. Kurs ciężarówką ma własny pojazd.
  if p.role ~= role or not CnR.able(p) or p.bike or p.rob or p.race or p.mission or p.waves or p.drift or p.interior
    or p.job and p.job.cargo then return "car_blocked" end
end

-- walka tylko odsuwa wydanie; zwraca chwilę, od której jest spokój
local function calm(p)
  return math.max(p.lastShotAt or -cfg.combat, p.hitBy and p.hitBy.at or -cfg.combat) + cfg.combat
end

local function order(p, car, key)
  local reason = blocked(p, p.role)
  if reason then return CnR.say(p, reason) end
  local now = System.GetTime()
  if p.carCall then return CnR.say(p, "wait") end
  p.carRetries = nil -- nowe zamówienie liczy ponowienia od zera
  local due = math.max(now + cfg.wait, p.cooldowns.carWreck or 0, p.cooldowns.car or 0)
  p.carCall = { role = p.role, car = car, key = key, due = due }
  CnR.send(p, "cnr:car:wait", due - now)
end

CnR.on("cnr:car:call", { CnR.str(16) }, { role = "civ", alive = true }, function(p, key)
  local car = Config.cars[key]
  if not car then return end
  local owned = ownedCar(p, key)
  if not owned then return CnR.say(p, "car_not_owned") end
  -- Zwykłe zniszczone auto można wezwać (przyjedzie ledwo jeżdżące); ciężarówka wraca przez /recover.
  if car.group == "trucks" and owned.health == 0 then return CnR.say(p, "truck_wreck", key, car.recovery) end
  order(p, car, key)
end)

function CnR.carIssue(p)
  garageIssue = garageIssue + 1
  p.carUndo = nil
  p.carIssue, p.carPending = garageIssue, garageIssue
  return garageIssue
end

CnR.on("cnr:car:wreck", { CnR.int(1) }, {}, function(p, issue)
  if p.carIssue ~= issue then return end
  p.carIssue = nil
  local now = System.GetTime()
  local due = math.max(now + cfg.wreck, p.cooldowns.carWreck or 0)
  p.cooldowns.carWreck = due
  if p.carCall and due > p.carCall.due then
    p.carCall.due = due
    CnR.send(p, "cnr:car:wait", due - now)
  end
end)

-- Klient nie wystawił auta: poprzednia ciężarówka dalej stoi i dalej zgłasza szkody.
-- Powód z zamkniętej listy idzie do logu (numer gracza, powód, zaokrąglona pozycja, bez nicku i IP).
CnR.on("cnr:car:failed", { CnR.int(1), CnR.oneOf({ "garage_failed", "car_blocked", "garage_busy", "cancelled" }) }, {}, function(p, issue, reason)
  local undo = p.carUndo
  if not undo or undo.id ~= issue then return end
  p.carUndo = nil
  local truck = undo.truck
  if truck and CnR.ownedCar(p, truck.car_key) then
    truck.issue, p.garageTruck = undo.issue, truck
  end
  local pos = CnR.position(p)
  local where = pos and ("%d,%d,%d"):format(math.floor(pos.x + 0.5), math.floor(pos.y + 0.5), math.floor(pos.z + 0.5)) or "-"
  Console.Log(("[cnr] car:failed #%d reason=%s pos=%s tries=%d"):format(p.id, reason, where, p.carRetries or 0))
  if undo.stale or undo.role ~= p.role then return end
  if reason == "cancelled" then return end -- wyparł je nowszy rozkaz, nie ponawiamy
  if p.carCall then return end -- nowe wezwanie już czeka, nie psuć go
  p.carRetries = (p.carRetries or 0) + 1
  if p.carRetries > cfg.retries then
    p.carRetries = nil
    return CnR.say(p, reason)
  end
  local now = System.GetTime()
  local due = math.max(now + cfg.retryDelay, p.cooldowns.carWreck or 0)
  p.carCall = { role = undo.role, car = undo.car, key = undo.key, due = due }
  CnR.send(p, "cnr:car:wait", due - now)
end)

local function deliver(p, call)
  local car, key = call.car, call.key
  if not CnR.position(p) then return CnR.say(p, "work_no_pos") end
  if not available(car) then return CnR.say(p, "not_available") end
  if key then
    if p.role ~= "civ" then return CnR.say(p, "car_blocked") end
    local owned = ownedCar(p, key)
    if not owned then return CnR.say(p, "car_not_owned") end
    if car.group == "trucks" and owned.health == 0 then return CnR.say(p, "truck_wreck", key, car.recovery) end
    local old = p.garageTruck
    local undo = { role = call.role, truck = old, issue = old and old.issue, car = car, key = key }
    owned.issue = CnR.carIssue(p)
    undo.id, p.carUndo = owned.issue, undo
    p.garageTruck = owned
    local health = owned.health
    if car.group ~= "trucks" and CnR.carWrecked(health) then health = Config.carHealth.limp end
    CnR.send(p, "cnr:car:spawn", car.model, owned.colour, key, owned.colour2, owned.gloss, owned.livery, owned.extras, health, owned.issue)
  else
    if CnR.rankOf(p) < car.level then return CnR.say(p, "low_rank", car.level) end
    local issue = CnR.carIssue(p)
    p.carUndo = { id = issue, role = call.role, car = car }
    CnR.send(p, "cnr:car:spawn", car.model, -1, "", -1, -1, -1, -1, -1, issue)
  end
  p.parking = nil
  -- Także odbiór z parkingu nie może od razu zastąpić wydanego auta.
  p.cooldowns.car = System.GetTime() + cfg.wait
end

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, p in pairs(CnR.players) do
    local call = p.carCall
    if call then
      local reason = blocked(p, call.role)
      if not reason and now >= call.due and calm(p) > now then
        call.due = calm(p)
        CnR.send(p, "cnr:car:wait", call.due - now)
      elseif reason or now >= call.due then
        cancelCall(p)
        if reason then CnR.say(p, reason) else deliver(p, call) end
      end
    end
  end
end)

-- Własność i kolor są już w cars. Schowanie usuwa tylko egzemplarz w świecie.
CnR.on("cnr:car:park", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  if not Config.cars[key] or not ownedCar(player, key) then return CnR.say(player, "car_not_owned") end
  if player.job and player.job.own == key then return CnR.say(player, "not_now") end
  if player.stars > 0 or player.race or player.rob then return CnR.say(player, "not_now") end
  local pos = CnR.position(player)
  if not pos or not CnR.byGarage(pos) then return CnR.say(player, "garage_where") end
  cancelCall(player)
  player.parking = key
  CnR.send(player, "cnr:car:park", key)
end)

-- Klient może odmówić (auto za daleko albo zajęte), więc ciężarówkę przestajemy śledzić dopiero po schowaniu.
CnR.on("cnr:car:parked", { CnR.str(16) }, { role = "civ" }, function(player, key)
  if player.parking ~= key then return end -- tylko po zgodzie serwera na schowanie
  forgetCar(player, key)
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
  if player.role ~= "civ" and player.role ~= "cop" and not CnR.atPlace(player, garages[player.role]) then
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
  if player.role == "cop" then return order(player, best) end
  if player.carCall or not CnR.ready(player, "car", Config.carCooldown) then return CnR.say(player, "wait") end
  player.carPending = 0
  CnR.send(player, "cnr:car:spawn", best.model, -1, "")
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
  CnR.issueWeapon(player, key, { ammo = ammo }, gun and count)
  if gun then return CnR.say(player, "ammo_bought", count, price) end
  CnR.say(player, "weapon_bought", CnR.t(player.lang, "item_" .. key), price)
end)
