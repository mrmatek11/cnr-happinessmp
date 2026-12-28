-- Reżyser: kto jest online i co z tego można teraz uruchomić.
local activities = {}

-- aktywni gracze według ról; kto stoi dłużej niż police.afk, ten się nie liczy
function CnR.online()
  local now, n = System.GetTime(), { civ = 0, cop = 0, med = 0, total = 0 }
  for _, player in pairs(CnR.players) do
    if player.account and player.role and now - player.movedAt < Config.police.afk then
      n[player.role], n.total = n[player.role] + 1, n.total + 1
    end
  end
  return n
end

-- fits(online) -> czy ma sens przy takim składzie; start(now) -> true, gdy ruszyło; running() -> czy trwa
function CnR.addActivity(kind, fits, start, running)
  activities[#activities + 1] = { kind = kind, fits = fits, start = start, running = running }
end
