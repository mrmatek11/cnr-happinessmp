-- Drift: kąt i prędkość zna tylko klient. Serwer sam mierzy czas i drogę combo, tnie z nich punkty, płaci i pilnuje limitów.
local cfg = Config.drift
Database.Execute("CREATE TABLE IF NOT EXISTS drift_records (account_id INTEGER PRIMARY KEY, score INTEGER NOT NULL)", {})

local hours = {} -- id konta -> { endsAt, left }; po koncie, żeby ponowne wejście nie zerowało limitu
local contest    -- { endsAt, scores = { [id konta] = punkty } }

-- droga liczona z przyjętych pozycji, a nie ze zgłoszenia
local function follow(player)
  local d, pos = player.drift, player.pos
  if pos == d.pos then return end
  if player.prev then d.metres = d.metres + CnR.distance(d.pos, pos) end -- po teleporcie prev = nil
  d.pos = pos
end

CnR.on("cnr:drift:start", {}, { alive = true }, function(player)
  if player.onFoot or not CnR.near(player, player, 0) then return end
  player.drift = { at = System.GetTime(), pos = player.pos, metres = 0 }
end)

-- $, XP i ewentualnie powód braku nagrody
local function pay(player, score, now)
  local hour = hours[player.account]
  if not hour or now >= hour.endsAt then
    hour = { endsAt = now + 60 * Config.minute, left = cfg.hourMoney }
    hours[player.account] = hour
  end
  if hour.left <= 0 then return 0, 0, "limit" end
  if not CnR.ready(player, "drift", cfg.cooldown) then return 0, 0, "wait" end
  local money = math.floor(math.min(score * cfg.money, cfg.maxMoney) * CnR.bonus(player, "drift"))
  money = math.min(money, hour.left)
  hour.left = hour.left - money
  local xp = math.floor(money * cfg.xp)
  CnR.pay(player, money)
  CnR.addXp(player, xp, true)
  if score >= cfg.goalScore then CnR.did(player, "drift") end
  return money, xp
end

CnR.on("cnr:drift:stop", { CnR.int(cfg.minScore, 1000000000) }, { alive = true }, function(player, points)
  local d, now = player.drift, System.GetTime()
  if not d then return end
  follow(player)
  player.drift = nil
  local time = now - d.at
  if player.onFoot or not CnR.near(player, player, 0) or time < cfg.minTime
    or d.metres < cfg.minPath * time / 1000 then return end
  time = math.min(time, cfg.maxTime)
  local score = math.min(points, cfg.rate * time * math.min(cfg.maxMult, 1 + time // cfg.step) // 1000)
  if score < cfg.minScore then return end

  local best = Database.Execute([[INSERT INTO drift_records (account_id, score) VALUES (?, ?)
    ON CONFLICT (account_id) DO UPDATE SET score = excluded.score WHERE excluded.score > drift_records.score]],
    { player.account, score }) == 1
  if contest then contest.scores[player.account] = math.max(score, contest.scores[player.account] or 0) end
  local money, xp, note = pay(player, score, now)
  CnR.sendUi(player, "driftEnd", { score = score, money = money, xp = xp, note = note, best = best })
end)

local function drop(player) player.drift = nil end
CnR.on("cnr:drift:cancel", {}, {}, drop) -- combo bez wyniku: za słabe, zderzenie albo wyjście z auta
CnR.onReset(drop)

-- własny rekord i najlepsi na serwerze; menu dostaje to razem z cnr:events
function CnR.driftBoard(player)
  local own = Database.Select("SELECT score FROM drift_records WHERE account_id = ?", { player.account })[1]
  return { best = own and own.score or 0, top = Database.Select([[SELECT a.name, d.score FROM drift_records d
    JOIN accounts a ON a.id = d.account_id ORDER BY d.score DESC, d.account_id LIMIT ?]], { cfg.top }) }
end

CnR.on("cnr:drift:info", {}, {}, function(player)
  local board = CnR.driftBoard(player)
  if board.best > 0 then CnR.say(player, "drift_best_line", board.best) else CnR.say(player, "drift_none_line") end
  for i, row in ipairs(board.top) do CnR.say(player, "drift_top_line", i, row.name, row.score) end
end)

-- Konkurs: liczą się te same, już przycięte wyniki. Nagroda tylko, gdy startował ktoś niepowiązany ze zwycięzcą.
local function timer(ms)
  for _, player in pairs(CnR.players) do
    if player.account then CnR.sendUi(player, "timer", { key = "drift", ms = ms }) end
  end
end

local function finish()
  local scores, drivers = contest.scores, {}
  contest = nil
  timer(0)
  for account in pairs(scores) do drivers[#drivers + 1] = CnR.byAccount(account) end
  table.sort(drivers, function(a, b) return scores[a.account] > scores[b.account] end)
  local winner, rival = drivers[1], false
  for i = 2, #drivers do rival = rival or not CnR.linked(winner, drivers[i]) end
  if not rival then return CnR.sayAll("drift_nobody") end
  local crowd = CnR.crowd()
  local money, xp = math.floor(cfg.contest.money * crowd), math.floor(cfg.contest.xp * crowd)
  CnR.sayAll("drift_winner", winner.name, scores[winner.account])
  CnR.pay(winner, money)
  CnR.addXp(winner, xp, true)
  CnR.say(winner, "drift_prize", money, xp)
end

CnR.addActivity("drift", function(online) return online.total >= cfg.contest.players end, function(now)
  contest = { endsAt = now + cfg.contest.time, scores = {} }
  CnR.sayAll("drift_contest", cfg.contest.time // Config.minute)
  timer(cfg.contest.time)
  return true
end, function()
  return contest ~= nil, contest and contest.endsAt - System.GetTime()
end, finish)

CnR.every(Config.tick, function()
  for _, player in pairs(CnR.players) do
    if player.drift then
      if player.onFoot then player.drift = nil else follow(player) end
    end
  end
  if contest and System.GetTime() >= contest.endsAt then finish() end
end)
