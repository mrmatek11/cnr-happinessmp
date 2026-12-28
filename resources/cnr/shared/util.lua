CnR = {}

-- Te same obiekty po poprawkach z bazy. Punkt odrodzenia jest niezależny.
for _, place in ipairs(Config.places or {}) do
  if place.kind == "docks" then Config.export.docks = place end
  if place.kind == "base" then Config.base = place end
end

-- ile XP trzeba na ten poziom
function CnR.xpFor(level)
  return Config.levelXp * level * (level - 1)
end

function CnR.distance(a, b)
  return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
end
