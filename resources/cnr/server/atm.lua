-- Bankomaty z mapy gry. Stałe to miejsca typu point z configu. Następne zbiera klient administratora, gdy jeździ po mieście.
Database.Execute([[CREATE TABLE IF NOT EXISTS atms (
  id INTEGER PRIMARY KEY AUTOINCREMENT, x REAL NOT NULL, y REAL NOT NULL, z REAL NOT NULL
)]], {})
local cfg, atms = Config.atm, Database.Select("SELECT x, y, z FROM atms ORDER BY id", {})

function CnR.syncAtms(player)
  if #atms > 0 then CnR.send(player, "cnr:atms", atms) end
end

local function known(spot, radius)
  for _, list in ipairs({ atms, CnR.placesWhere(function(p) return p.kind == "point" end) }) do
    for _, atm in ipairs(list) do
      if CnR.near(spot, atm, radius) then return true end
    end
  end
  return false
end

function CnR.atAtm(player) return known(player, cfg.radius) end

local coord = CnR.num(-Config.pos.limit, Config.pos.limit)
CnR.on("cnr:atm:found", { coord, coord, coord }, { cooldown = 500 }, function(player, x, y, z)
  local spot = { x = x, y = y, z = z }
  if not CnR.isAdmin(player) or #atms >= cfg.max or not CnR.near(player, spot, cfg.range * 3) or known(spot, cfg.range) then return end
  if Database.Execute("INSERT INTO atms (x, y, z) VALUES (?, ?, ?)", { x, y, z }) ~= 1 then return end
  atms[#atms + 1] = spot
  for _, p in pairs(CnR.players) do CnR.send(p, "cnr:atms", { spot }) end
  CnR.say(player, "atm_added", #atms)
end)
