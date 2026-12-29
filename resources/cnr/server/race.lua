-- Wyścig uliczny: start i punkty to włączone miejsca z Config.places, przejazd sprawdza serwer sam z cnr:pos.
-- Jeden wyścig naraz. Wpisowe leży w tabeli `owed` (server/data.lua), więc awaria serwera go nie zje.
local cfg = Config.race
local race -- {phase = join|gather|count|go, route, racers, stakes = {konto = wpisowe}, finished, passed, ...}

-- najbliższe włączone miejsce, nie dalej niż startMax
local function startNear(pos)
  local best, bestAt = nil, cfg.startMax
  for _, place in ipairs(CnR.placesWhere(function() return true end)) do
    local d = CnR.distance(pos, place)
    if d <= bestAt then best, bestAt = place, d end
  end
  return best
end

local ids = {}
for id, place in ipairs(Config.places) do ids[place] = id end

-- start, 3-5 punktów i meta; nil, gdy z miejsc nie da się tego ułożyć.
-- Losowanie zaczyna się od numeru startu, więc z danego miejsca trasa jest zawsze ta sama i ma swój rekord.
local function makeRoute(start)
  local seed = ids[start]
  local function pick(n)
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed // 65536 % n + 1
  end
  local size = cfg.checkpointsMin + pick(cfg.checkpointsMax - cfg.checkpointsMin + 1) + 1
  for _ = 1, 20 do
    local route, track, used, length = { start }, { ids[start] }, { [start] = true }, 0
    while #route < size do
      local last = route[#route]
      local list = CnR.placesWhere(function(p)
        local d = CnR.distance(last, p)
        return not used[p] and d >= cfg.legMin and d <= cfg.legMax
      end)
      if #list == 0 then break end
      local next = list[pick(#list)]
      route[#route + 1], track[#track + 1] = next, ids[next]
      used[next], length = true, length + CnR.distance(last, next)
    end
    if #route == size then return route, length, table.concat(track, "-") .. ":" .. math.floor(length) end
  end
end

-- rekord trasy z najbliższego startu dla menu; nil bez trasy, puste name bez rekordu
function CnR.nearRecord(player)
  local pos = CnR.position(player)
  local start = pos and startNear(pos)
  if not start then return end
  local _, _, track = makeRoute(start)
  if not track then return end
  local best = CnR.raceRecord(track)
  return { name = best and best.name or "", time = best and ("%.1f"):format(best.ms / 1000) or "" }
end

local function point(player, kind, place, endsAt)
  CnR.send(player, "cnr:race", kind, place.x, place.y, place.z, math.max(0, math.floor(endsAt - System.GetTime())))
end

local function clear(player)
  player.race = nil
  CnR.sendUi(player, "race", {})
  CnR.send(player, "cnr:race", "", 0, 0, 0, 0)
end

-- wypada z wyścigu; przed startem wpisowe wraca od razu, po starcie zostaje w puli
local function out(player, key)
  player.race = nil -- najpierw: onReset może zawołać drugi raz
  for i, other in ipairs(race.racers) do
    if other == player then table.remove(race.racers, i) break end
  end
  if race.phase ~= "go" and race.stakes[player.account] then
    race.stakes[player.account] = nil
    CnR.collect(player)
  end
  clear(player)
  CnR.say(player, key)
end

-- kwoty dla zwycięzców; wpisowe: suma puli co do dolara, reszta z zaokrągleń i wolnych miejsc dla pierwszego
local function prizes(r)
  local pay, done = {}, r.finished
  if #done == 0 then return pay end
  local rival -- pierwszy na mecie z innego IP; kolega stojący na starcie nie daje nagrody serwera
  for i = 2, #done do
    if done[i].raceIp ~= done[1].raceIp then rival = done[i] break end
  end
  if r.starters == 1 or r.server and not rival then
    if CnR.ready(done[1], "race:solo", cfg.soloCooldown) then pay[done[1]] = cfg.solo end
    return pay
  end
  local pot = r.prize or 0
  for _, fee in pairs(r.stakes) do pot = pot + fee end
  local shares, rest = cfg.shares[math.min(r.starters - 1, #cfg.shares)], pot
  for i = 2, math.min(#shares, #done) do
    local money = pot * shares[i] // 100
    rest = rest - money
    -- nagroda serwera ma limity przeciw farmieniu; pula graczy to ich własne pieniądze
    if not r.server or CnR.ready(done[i], "reward:race", Config.rewardCooldown) then pay[done[i]] = money end
  end
  if not r.server or CnR.pairReady("race", done[1], rival) then
    pay[done[1]] = rest
  end
  return pay
end

-- Po błędzie ponawiamy ten sam podział, bez nowego losowania ani naliczania limitów.
local pending
local function settle()
  local batch = pending
  batch.retryAt = System.GetTime() + cfg.retry
  if not CnR.settleRace(batch.owed, batch.stakes) then return end
  pending = nil
  for _, player in pairs(CnR.players) do
    local amount = batch.owed[player.account]
    if amount and amount > 0 and CnR.collect(player) and batch.prizes[player.account] then
      CnR.say(player, "race_prize", amount)
    end
  end
end

-- cancel = true albo nikt nie dojechał: każde wpisowe wraca, także tych, którzy odpadli
local function finish(cancel)
  local r = race
  race = nil -- najpierw: wypłata tylko raz
  if cancel then r.finished = {} end
  local owed, winners = {}, {}
  if #r.finished == 0 then
    for account, fee in pairs(r.stakes) do owed[account] = fee end
  else
    for account in pairs(r.stakes) do owed[account] = 0 end
    local pay = prizes(r)
    for player, money in pairs(pay) do
      owed[player.account] = money
      winners[player.account] = true
    end
    -- nagroda serwera odrzucona przez limit
    if (r.server or r.starters == 1) and not pay[r.finished[1]] then CnR.say(r.finished[1], "race_no_reward") end
  end
  for _, player in ipairs(r.racers) do
    clear(player)
    CnR.say(player, #r.finished == 0 and "race_cancelled" or "race_over")
  end
  pending = { owed = owed, stakes = r.stakes, prizes = winners }
  settle()
end

local function open(route, length, track, fee, server)
  local now = System.GetTime()
  -- ustalona przy otwarciu, żeby wypłata zgadzała się z ogłoszeniem
  local prize = server and math.floor(cfg.prize * CnR.crowd()) or nil
  race = { phase = "join", route = route, track = track, fee = fee, server = server, prize = prize, racers = {}, stakes = {}, finished = {},
    passed = {}, joinEnds = now + cfg.join, gatherEnds = now + cfg.join + cfg.gather,
    limit = math.floor(cfg.time + length / cfg.speed * 1000) }
  CnR.sayRole("civ", server and "race_open_free" or "race_open", prize or fee, cfg.join // 1000)
end

local function join(player)
  local fee = race.fee
  if fee > 0 then
    if player.money < fee then return CnR.say(player, "no_money") end
    if not CnR.addMoney(player, -fee, function() return CnR.setOwed(player.account, fee) end) then
      return CnR.say(player, "payment_failed")
    end
    race.stakes[player.account] = fee
  end
  player.race = { next = 2 } -- numer następnego punktu w race.route
  player.raceIp = Player.GetIP(player.id) -- przy wypłacie gracza może już nie być
  race.racers[#race.racers + 1] = player
  point(player, "start", race.route[1], race.gatherEnds)
  CnR.say(player, "race_joined", #race.racers)
  local best = CnR.raceRecord(race.track)
  if best then CnR.say(player, "race_record", best.name, best.ms / 1000) end
end

CnR.on("cnr:race", {}, { role = "civ", alive = true }, function(player)
  if pending then return CnR.say(player, "payment_failed") end
  if CnR.occupied(player) then return end
  if race then
    -- stakes: kto już zapłacił, nie wraca do tego samego wyścigu (także po wyjściu z gry)
    if race.phase ~= "join" or race.stakes[player.account] then return CnR.say(player, "race_late") end
    if not CnR.collect(player) then return end
    return join(player)
  end
  if not CnR.collect(player) then return end
  if player.money < cfg.fee then return CnR.say(player, "no_money") end
  local start = startNear(player.pos)
  if not start then return CnR.say(player, "race_no_start") end
  local route, length, track = makeRoute(start)
  if not route then return CnR.say(player, "not_now") end
  if not CnR.ready(player, "race", cfg.cooldown) then return CnR.say(player, "wait") end
  open(route, length, track, cfg.fee, false)
  join(player)
  if not player.race then
    race, player.cooldowns.race = nil, nil
    CnR.sayRole("civ", "race_cancelled")
  end
end)

CnR.on("cnr:race:quit", {}, {}, function(player)
  if not player.race then return CnR.say(player, "race_none") end
  out(player, "race_quit")
end)

-- śmierć, areszt, zmiana roli, wyjście
CnR.onReset(function(player)
  if player.race then out(player, "race_out") end
end)

-- poprawka miejsca przez admina (server/places.lua przez work.lua): stara trasa nie obowiązuje
function CnR.stopPlaceRace(place)
  if not race then return end
  for _, p in ipairs(race.route) do
    if p == place then return finish(true) end
  end
end

-- przy logowaniu: zaległe wpisowe albo nagroda; w trakcie wyścigu z naszym wpisowym czekamy na rozliczenie
function CnR.collectRace(player)
  if pending and pending.owed[player.account] then return end
  if not (race and race.stakes[player.account]) then CnR.collect(player) end
end

local function atStart(player)
  return player.onFoot == false and CnR.near(player, race.route[1], cfg.radius)
end

-- Miejsca w trakcie jazdy: więcej punktów, potem bliżej następnego. Strona dostaje tylko zmiany.
local function standings(now)
  local order = {}
  for i, p in ipairs(race.racers) do
    order[i] = { p = p, next = p.race.next, left = p.pos and CnR.distance(p.pos, race.route[p.race.next]) or math.huge }
  end
  table.sort(order, function(a, b)
    if a.next ~= b.next then return a.next > b.next end
    return a.left < b.left
  end)
  for i, o in ipairs(order) do
    local place, entry = #race.finished + i, o.p.race
    if entry.place ~= place or entry.shown ~= o.next then
      entry.place, entry.shown = place, o.next
      CnR.sendUi(o.p, "race", { place = place, of = race.starters, cp = o.next - 2, cps = #race.route - 1,
        ms = math.floor(now - (race.endsAt - race.limit)) })
    end
  end
end

local function go(now)
  for i = #race.racers, 1, -1 do
    if not atStart(race.racers[i]) then out(race.racers[i], "race_missed") end
  end
  race.phase, race.starters, race.endsAt = "go", #race.racers, now + race.limit
  race.closeAt = race.endsAt
  local first = race.racers[1]
  if race.starters == 1 and race.stakes[first.account] then -- czasówka solo: bez puli
    race.stakes = {}
    CnR.collect(first)
    CnR.say(first, "race_solo")
  end
  for _, player in ipairs(race.racers) do
    player.race.at = now
    point(player, "cp", race.route[2], race.endsAt)
    CnR.say(player, "race_go")
  end
end

local function reached(player, now)
  local entry, route = player.race, race.route
  local i, at = entry.next, player.pos.at
  -- od krawędzi do krawędzi, więc zapas na promień obu punktów
  local minTime = (CnR.distance(route[i - 1], route[i]) - 2 * cfg.radius) / Config.job.maxSpeed * 1000
  if at - entry.at < minTime then return out(player, "race_too_fast") end
  race.passed[i] = (race.passed[i] or 0) + 1
  if i < #route then
    entry.next, entry.at = i + 1, at
    point(player, i + 1 < #route and "cp" or "finish", route[i + 1], race.closeAt)
    return CnR.say(player, "race_checkpoint", i - 1, #route - 2, race.passed[i], race.starters)
  end
  race.finished[#race.finished + 1] = player
  for k, other in ipairs(race.racers) do
    if other == player then table.remove(race.racers, k) break end
  end
  clear(player)
  if #race.finished == 1 then -- kto stoi, nie blokuje wypłaty ani następnego wyścigu
    race.closeAt = math.min(race.endsAt, now + cfg.overtime)
    for _, p in ipairs(race.racers) do
      point(p, p.race.next < #route and "cp" or "finish", route[p.race.next], race.closeAt)
    end
  end
  local ms = math.floor(at - (race.endsAt - race.limit))
  local time, best = ms / 1000, CnR.raceRecord(race.track)
  if not best or ms < best.ms then
    CnR.setRaceRecord(race.track, player, ms)
    -- pierwszy przejazd trasy to nie wieść dla całego serwera
    if best then CnR.sayAll("race_new_record", player.name, time, best.ms / 1000) else CnR.say(player, "race_first_record", time) end
  end
  for _, list in ipairs({ race.finished, race.racers }) do
    for _, p in ipairs(list) do CnR.say(p, "race_result", player.name, #race.finished, race.starters, time) end
  end
end

-- pozycja przychodzi co sekundę, więc liczy się odcinek od poprzedniej: szybkie auto przeskoczyłoby punkt
local function crossed(player, spot)
  local b = CnR.position(player)
  if not b then return false end
  local a = player.prev and b.at - player.prev.at <= 2 * Config.pos.interval and player.prev or b
  local dx, dy = b.x - a.x, b.y - a.y
  local len = dx * dx + dy * dy
  local t = len > 0 and math.max(0, math.min(1, ((spot.x - a.x) * dx + (spot.y - a.y) * dy) / len)) or 0
  return CnR.distance({ x = a.x + t * dx, y = a.y + t * dy, z = a.z + t * (b.z - a.z) }, spot) <= cfg.radius
end

CnR.every(Config.tick, function()
  if pending and System.GetTime() >= pending.retryAt then settle() end
  if not race then return end
  local now = System.GetTime()
  for i = #race.racers, 1, -1 do
    local p = race.racers[i]
    if p.dead or CnR.jailed(p) or p.job or p.rob or p.role ~= "civ" then out(p, "race_out") end
  end

  if race.phase == "join" then
    if now >= race.joinEnds then race.phase = "gather"
    elseif #race.racers > 0 or race.server then return end
  end
  if #race.racers == 0 then return finish() end

  if race.phase == "gather" then
    local all = true
    for _, p in ipairs(race.racers) do all = all and atStart(p) end
    if all or now >= race.gatherEnds then race.phase, race.goAt, race.counted = "count", now + cfg.countdown, nil end
  end
  if race.phase == "count" then
    local left = math.ceil((race.goAt - now) / 1000)
    if left <= 0 then
      go(now)
      if #race.racers == 0 then finish() end
    elseif left ~= race.counted then
      race.counted = left
      for _, p in ipairs(race.racers) do CnR.say(p, "race_count", left) end
    end
    return
  end

  if race.phase == "go" then
    local arrived = {}
    for _, p in ipairs(race.racers) do
      if p.onFoot == false and crossed(p, race.route[p.race.next]) then arrived[#arrived + 1] = p end
    end
    -- w jednym takcie pierwszy ten, czyja pozycja przyszła wcześniej
    table.sort(arrived, function(a, b) return a.pos.at < b.pos.at end)
    for _, p in ipairs(arrived) do reached(p, now) end
    standings(now)
    if #race.racers == 0 or now >= race.closeAt then finish() end
  end
end)

if CnR.addActivity then
  CnR.addActivity("race", function(online) return online.civ >= 2 end, function(now)
    if race or pending then return false end
    local starts = {}
    for _, p in pairs(CnR.players) do
      if p.role == "civ" and CnR.able(p) and CnR.active(p) then
        local pos = CnR.position(p)
        starts[#starts + 1] = pos and startNear(pos)
      end
    end
    if #starts == 0 then return false end
    local route, length, track = makeRoute(starts[math.random(#starts)])
    if not route then return false end
    open(route, length, track, 0, true)
    return true
  end, function()
    return race ~= nil, race and math.max(0, (race.endsAt or race.gatherEnds + race.limit) - System.GetTime())
  end, function() finish(true) end)
end
