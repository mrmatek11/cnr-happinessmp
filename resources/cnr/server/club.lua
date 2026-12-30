-- Noc w klubie: o stałej porze jeden klub na dobę daje trochę XP za zabawę w środku.
-- Każda runda wymaga nowego tańca albo zakupu przy barze i ruchu, więc stojący nic nie dostaje.
local cfg = Config.club
local club -- dzisiejszy klub, gdy noc trwa

local function inside(player, place) return CnR.near(player, place, cfg.radius) end

local function tonight()
  local hour = os.date("*t").hour
  if hour < cfg.hour or hour >= cfg.hour + cfg.hours then return end
  local clubs = {}
  for _, place in ipairs(Config.places) do
    if place.kind == "club" and not place.disabled then clubs[#clubs + 1] = place end
  end
  return clubs[CnR.today() % math.max(1, #clubs) + 1]
end

local function hideRoute(player)
  if not player.clubRoute then return end
  player.clubRoute = nil
  CnR.send(player, "cnr:club", 0, 0, 0, false)
end

-- taniec albo zakup w klubie (shop.lua)
function CnR.clubAction(player)
  if club and inside(player, club) then player.clubAct = true end
end

local function pay(player)
  local day = CnR.today()
  local round = 1
  for _ in pairs(CnR.claimedDaily(player, day, "club:")) do round = round + 1 end
  if round > cfg.rounds or not CnR.claimDaily(player, day, "club:" .. round) then return end
  local xp = math.floor(cfg.xp * CnR.bonus(player, "club"))
  CnR.addXp(player, xp, true)
  CnR.say(player, round < cfg.rounds and "club_round" or "club_full", xp, round, cfg.rounds)
end

CnR.on("cnr:dance", {}, { alive = true }, function(player)
  local here = false
  for _, place in ipairs(Config.places) do
    here = here or place.kind == "club" and not place.disabled and inside(player, place)
  end
  if not here then return CnR.say(player, "club_where") end
  if not player.onFoot or player.rob then return CnR.say(player, "not_now") end
  if not CnR.ready(player, "dance", cfg.dance) then return CnR.say(player, "wait") end
  CnR.send(player, "cnr:dance")
  CnR.clubAction(player)
end)

CnR.on("cnr:club", {}, {}, function(player)
  if not club then return CnR.say(player, "club_closed", cfg.hour, cfg.hour + cfg.hours) end
  if not CnR.near(player, player, 0) then return CnR.say(player, "work_no_pos") end
  if inside(player, club) then return CnR.say(player, "club_here", cfg.every // Config.minute, cfg.xp) end
  player.clubRoute = true
  CnR.send(player, "cnr:club", club.x, club.y, club.z, true)
  CnR.say(player, "club_far", math.ceil(CnR.distance(player.pos, club) / 10) * 10, cfg.hour + cfg.hours)
end)

CnR.every(1000, function()
  local now, place = System.GetTime(), tonight()
  if place ~= club then
    if not club then CnR.sayAll("club_open", cfg.hour + cfg.hours)
    elseif not place then CnR.sayAll("club_over") end
    club = place
    for _, player in pairs(CnR.players) do
      hideRoute(player) -- także gdy admin wyłączył dzisiejszy klub
      player.clubAct, player.clubTime = nil, nil
    end
  end
  if not club then return end
  for _, player in pairs(CnR.players) do
    if CnR.able(player) and inside(player, club) then
      hideRoute(player)
      if player.clubAct and now - player.movedAt < cfg.every then
        player.clubTime = (player.clubTime or 0) + 1000
        if player.clubTime >= cfg.every then
          player.clubTime, player.clubAct = 0, nil
          pay(player)
        end
      end
    end
  end
end)
