-- Zaginiona walizka: zdarzenie "case". Położenie zna tylko serwer, klient dostaje koła z przesuniętym
-- środkiem, a dokładny punkt dopiero w ostatnim etapie. Start i koniec zdarzenia robi server/work.lua,
-- który ustawia CnR.case.

local cfg = Config.event.case

-- x, y, z, promień aktualnej wskazówki; promień 0 = dokładny punkt. Środek losowany raz na etap,
-- bo świeży przy każdym wysłaniu dałby się uśrednić. Wysokość też zdradzałaby miejsce, więc 0.
-- ponytail: lista miejsc jest w kliencie, więc małe koło może zawierać tylko jedno; przesunąć walizkę
-- poza miejsce, gdy będą sprawdzone w grze punkty do chowania
function CnR.caseHint(event)
  local elapsed = System.GetTime() - (event.endsAt - Config.event.duration)
  local stage = math.min(#cfg.radii + 1, 1 + math.floor(elapsed * (#cfg.radii + 1) / Config.event.duration))
  local radius = cfg.radii[stage]
  if not radius then return event.x, event.y, event.z, 0 end
  if not event.hint or event.hint.radius ~= radius then
    local angle, far = math.random() * 2 * math.pi, radius * cfg.shift * math.sqrt(math.random())
    event.hint = { x = event.x + far * math.cos(angle), y = event.y + far * math.sin(angle), radius = radius }
  end
  return event.hint.x, event.hint.y, 0.0, radius
end

-- pierwszy przy walizce według pozycji serwera; przy remisie w jednym takcie najbliższy
function CnR.caseFinder(event)
  local finder, best = nil, Config.event.radius
  for _, player in pairs(CnR.players) do
    if player.account and player.role and not player.dead and not CnR.jailed(player)
        and not player.job and not player.rob and CnR.near(player, event, best) then
      finder, best = player, CnR.distance(player.pos, event)
    end
  end
  return finder
end

-- cywil bierze gotówkę do ręki i robi się poszukiwany; policjant i medyk oddają walizkę za mniejszą nagrodę
function CnR.takeCase(player)
  local bonus = CnR.bonus(player, "case") * CnR.crowd()
  if player.role == "civ" then
    local cash = math.floor(math.random(cfg.cashMin, cfg.cashMax) * bonus)
    player.loot = player.loot + cash
    CnR.addCrime(player, Config.crimes.case, true)
    CnR.addXp(player, math.floor(cfg.xp * bonus))
    CnR.sayAll("case_found", player.name)
    CnR.say(player, "convoy_loot", cash)
  else
    local cash = math.floor(cfg.secureReward * bonus)
    CnR.addMoney(player, cash)
    CnR.addXp(player, math.floor(cfg.secureXp * bonus))
    CnR.sayAll("case_secured", player.name)
    CnR.say(player, "case_reward", cash)
  end
end

CnR.on("cnr:case", {}, {}, function(player)
  local event = CnR.case
  if not event or System.GetTime() >= event.endsAt then return CnR.say(player, "case_none") end
  local pos = CnR.position(player)
  if not pos then return CnR.say(player, "work_no_pos") end
  local x, y, _, radius = CnR.caseHint(event)
  -- odległość tylko do środka koła: odległość do celu z trzech miejsc zdradziłaby punkt
  local far = math.floor(math.sqrt((pos.x - x) ^ 2 + (pos.y - y) ^ 2))
  local left = math.ceil((event.endsAt - System.GetTime()) / Config.minute)
  if radius == 0 then return CnR.say(player, "case_point", far, left) end
  CnR.say(player, "case_circle", radius, far, left)
end)
