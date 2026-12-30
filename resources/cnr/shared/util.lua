CnR = {}

-- Te same obiekty po poprawkach z bazy. Punkt odrodzenia jest niezależny.
for _, place in ipairs(Config.places or {}) do
  if place.kind == "docks" then Config.export.docks = place end
  if place.kind == "base" then Config.base = place end
end

-- Parkowanie i trasa korzystają z tych samych czynnych punktów, także po /place set.
function CnR.nearestGarage(pos)
  local nearest, distance
  for _, place in ipairs(Config.places) do
    if not place.disabled and Config.garage.places[place.kind] then
      local d = CnR.distance(pos, place)
      if not distance or d < distance then nearest, distance = place, d end
    end
  end
  return nearest, distance
end

function CnR.byGarage(pos)
  for _, place in ipairs(Config.places) do
    if not place.disabled and Config.garage.places[place.kind]
      and CnR.distance(pos, place) <= (place.kind == "base" and Config.baseRadius or Config.robbery.radius) then return true end
  end
  return false
end

-- Sam warsztat: w odróżnieniu od CnR.atPlace baza go nie zastępuje.
function CnR.atWorkshop(pos)
  for _, place in ipairs(Config.places) do
    if place.kind == "garage" and not place.disabled and CnR.distance(pos, place) <= Config.robbery.radius then return true end
  end
  return false
end

-- ile XP trzeba na ten poziom; step = Config.rankXp dla poziomu służby
function CnR.xpFor(level, step)
  return (step or Config.levelXp) * level * (level - 1)
end

-- Miejsce radiowozu z mapy wisi nawet 4 m nad ziemią, więc liczy się odległość w poziomie.
function CnR.byBay(pos, bay)
  local d = math.sqrt((pos.x - bay.x) ^ 2 + (pos.y - bay.y) ^ 2)
  if d <= Config.patrol.take and math.abs(pos.z - bay.z) <= Config.patrol.height then return d end
end

function CnR.distance(a, b)
  return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
end

-- Ta sama oferta w sklepie i na serwerze. Brak stanu oznacza pierwszy zakup.
function CnR.weaponOffer(w, stock, market)
  local count, price = w.ammo, w.price
  if stock then
    if w.melee then return 0, 0, "weapon_owned" end
    count = math.min(count, w.ammo * Config.ammo.packs - stock)
    if count <= 0 then return 0, 0, "ammo_full" end
    price = math.floor(price * Config.ammo.price)
  end
  if market then price = math.floor(price * Config.market.price) end
  return count, math.max(1, math.floor(price * count / w.ammo))
end
