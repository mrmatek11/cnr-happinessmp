-- Warsztat: podgląd lakieru na aucie, którym gracz przyjechał, zakup i komendy.
-- Podgląd zmienia prawdziwe auto; bez zakupu zamknięcie menu przywraca poprzedni wygląd.
local FIELDS = 5  -- kolor główny, drugi, połysk, malowanie, dodatki (bit i-1 = dodatek i)
local shop        -- { car, before = {5 wartości} } przy otwartej zakładce
local look = {}   -- wybór gracza w zakładce, -1 = bez zmian
local paying      -- auto z ostatniego zamówienia

function CnR.workshopCar()
  local me = CnR.here()
  local car = CnR.atWorkshop(me) and CnR.myCar and CnR.myCar()
  if not car then return end
  local x, y, z = Game.GetCarCoordinates(car)
  if CnR.distance(me, { x = x, y = y, z = z }) <= Config.garage.carDistance then return car end
end

local function read(car)
  local colour, colour2 = Game.GetCarColours(car)
  local gloss = Game.GetExtraCarColours(car)
  local extras = 0
  for i = 1, 9 do
    if Game.DoesExtraExist(car, i) and Game.IsVehicleExtraTurnedOn(car, i) then extras = extras | 1 << i - 1 end
  end
  return { colour, colour2, gloss, Game.GetCarLivery(car), extras }
end

local function reset() for i = 1, FIELDS do look[i] = -1 end end
reset()

local function restore()
  if not shop or not Game.DoesVehicleExist(shop.car) then return end
  CnR.paint(shop.car, table.unpack(shop.before, 1, FIELDS))
  if shop.before[4] < 0 and Game.GetNumCarLiveries(shop.car) > 0 then Game.SetCarLivery(shop.car, shop.before[4]) end
end

function CnR.cancelPaint()
  restore()
  shop = nil
  reset()
end
CnR.onStop(CnR.cancelPaint)

local function open()
  local car = CnR.workshopCar()
  reset()
  shop = car and { car = car, before = read(car) } or nil
  if not shop then return CnR.ui("workshop", {}) end
  local extras = {}
  for i = 1, 9 do if Game.DoesExtraExist(car, i) then extras[#extras + 1] = i end end
  local before = shop.before
  CnR.ui("workshop", { car = CnR.privateKey(car) or "-", look = before, liveries = Game.GetNumCarLiveries(car), extras = extras })
end

local function buy(car, wanted, hide)
  paying = car
  Events.CallRemote("cnr:car:paint", { CnR.privateKey(car) or "-", wanted[1], wanted[2], wanted[3], wanted[4], wanted[5], hide })
end

CnR.hear("cnr:car:paint", function(...)
  if not paying or not Game.DoesVehicleExist(paying) then return end
  local same = shop and shop.car == paying
  if same then restore() end -- podgląd zmieniony już po kliknięciu nie może zostać za darmo
  CnR.paint(paying, ...)
  if same then open() end
end)

CnR.onPage("workshop", function(action, ...)
  if action == "open" then
    CnR.cancelPaint()
    open()
  elseif action == "off" then CnR.cancelPaint()
  elseif not shop or not Game.DoesVehicleExist(shop.car) then CnR.ui("workshop", {})
  elseif action == "look" then
    local wanted = { ... }
    for i = 1, FIELDS do look[i] = math.tointeger(wanted[i]) or -1 end
    local shown = {}
    for i = 1, FIELDS do shown[i] = look[i] >= 0 and look[i] or shop.before[i] end
    CnR.paint(shop.car, table.unpack(shown, 1, FIELDS))
  elseif action == "buy" then buy(shop.car, look, ... == 1 and 1 or 0) end
end)

-- pieszo menu otwiera mechanik (client/npc.lua), w aucie ta podpowiedź
CnR.addAction(function()
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) or not Game.IsCharInAnyCar(char) or not CnR.workshopCar() then return end
  return { text = CnR.t(CnR.lang, "workshop_action"), run = function() CnR.openMenu("garage") end }
end)

---------------------------------------------------------------- komendy

local known, numbers = {}, {}
for i, colour in ipairs(Config.carColours) do known[colour[1]], numbers[i] = true, colour[1] end

-- numer lakieru z czatu; bez argumentu -1, a nil = zły numer
local function colour(arg)
  if not arg then return -1 end
  local n = math.tointeger(tonumber(arg))
  return known[n] and n or nil
end

local function order(wanted, hide)
  local car = CnR.workshopCar()
  if not car then return CnR.show("workshop_no_car", Config.garage.carDistance) end
  buy(car, wanted, hide)
end

CnR.command("/workshop", function()
  local cfg = Config.workshop
  CnR.show("workshop_prices", cfg.paint, cfg.gloss, cfg.livery, cfg.extras, Config.goods.repair.price)
  CnR.show("workshop_stars", cfg.paint, cfg.stars.price, cfg.stars.max)
  CnR.show("workshop_colours", table.concat(numbers, " "))
end)

CnR.command("/paint", function(a, b, c)
  local main, second, gloss = colour(a), colour(b), colour(c)
  if not a or not main or not second or not gloss then return CnR.show("workshop_paint_usage") end
  order({ main, second, gloss, -1, -1 }, 0)
end)

-- bez numeru losowy kolor
CnR.command("/respray", function(a, b)
  local main, second = colour(a or numbers[math.random(#numbers)]), colour(b)
  if not main or not second then return CnR.show("workshop_paint_usage") end
  order({ main, second, -1, -1, -1 }, 1)
end)

CnR.command("/livery", function(arg)
  local car, n = CnR.workshopCar(), math.tointeger(tonumber(arg))
  if car and (not n or n < 1 or n > Game.GetNumCarLiveries(car)) then
    return CnR.show("workshop_livery_usage", Game.GetNumCarLiveries(car))
  end
  order({ -1, -1, -1, n and n - 1 or -1, -1 }, 0)
end)

CnR.command("/extra", function(arg)
  local car, n = CnR.workshopCar(), math.tointeger(tonumber(arg))
  if car and (not n or n < 1 or n > 9 or not Game.DoesExtraExist(car, n)) then
    local have = {}
    for i = 1, 9 do if Game.DoesExtraExist(car, i) then have[#have + 1] = i end end
    return CnR.show("workshop_extra_usage", #have > 0 and table.concat(have, " ") or "-")
  end
  order({ -1, -1, -1, -1, car and read(car)[5] ~ 1 << n - 1 or -1 }, 0)
end)
