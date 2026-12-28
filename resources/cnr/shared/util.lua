CnR = {}

-- ile XP trzeba na ten poziom
function CnR.xpFor(level)
  return Config.levelXp * level * (level - 1)
end

function CnR.distance(a, b)
  return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
end
