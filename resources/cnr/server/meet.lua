-- Zlot w Alderney. NIESPRAWDZONE w grze. Klient podaje tylko klucz auta albo ID właściciela.
local cfg, spots = Config.meet, Config.scenery.meet.people
local entries, votes, usedIP, ends = {}, {}, {}

local function here(p)
  return CnR.able(p) and not p.leaving and CnR.near(p, cfg, cfg.radius)
end

-- Głos dotyczy konkretnego zgłoszenia. Powrót ani ponowne użycie ID nie przywraca głosów.
CnR.onReset(function(p)
  entries[p] = nil
  local vote = votes[p.account]
  if vote then vote.active = false end
end)

local function finish()
  local ips, total, best, tie = {}, 0, nil, false
  local function include(p)
    local ip = Player.GetIP(p.id)
    if ip and ip ~= "" and not ips[ip] then ips[ip], total = true, total + 1 end
  end
  for p, car in pairs(entries) do
    if CnR.ownedCar(p, car.key) then include(p) else entries[p] = nil end
  end
  for _, vote in pairs(votes) do
    local car, voter = vote.car, vote.player
    if vote.active and entries[car.owner] == car and not CnR.linked(voter, car.owner) then
      include(voter)
      car.score = car.score + 1
      -- Stały wybór pary niezależnie od kolejności przejścia po tabeli.
      if not car.voter or voter.id < car.voter.id then car.voter = voter end
    end
  end
  for _, car in pairs(entries) do
    if not best or car.score > best.score then best, tie = car, false
    elseif car.score == best.score then tie = true end
  end
  entries, votes, usedIP, ends = {}, {}, {}, nil
  if not best or tie or not best.voter then
    for _, p in pairs(CnR.players) do
      if here(p) then CnR.say(p, "meet_draw") end
    end
    return
  end
  local p, money = best.owner, 0
  if ips[Player.GetIP(p.id)] and total >= cfg.minimum and System.GetTime() >= (p.cooldowns.meet or 0)
    and CnR.pairReady("meet", p, best.voter) then
    CnR.ready(p, "meet", cfg.cooldown)
    money = cfg.money
    CnR.pay(p, money)
  end
  CnR.sayAll("meet_result", p.name, best.key, best.score, money)
end

local function update()
  if not ends then return end
  for p in pairs(entries) do
    if not here(p) then entries[p] = nil end
  end
  for _, vote in pairs(votes) do
    if vote.active and not here(vote.player) then vote.active = false end
  end
  if System.GetTime() >= ends then finish() end
end
CnR.every(cfg.tick, update)

local function list(p)
  if not here(p) then return CnR.startRoute(p, "meet", spots) end
  update()
  CnR.send(p, "cnr:meet:route", 0)
  CnR.say(p, "help_meet")
  if not ends then return end
  CnR.say(p, "meet_time_chat", CnR.minutesLeft(ends))
  for owner, car in pairs(entries) do CnR.say(p, "meet_line", owner.id, owner.name, car.key) end
end
CnR.on("cnr:meet", {}, {}, list)
CnR.on("cnr:meet:start", { CnR.int(1, #spots) }, { alive = true }, list)

CnR.on("cnr:meet:enter", { CnR.str(16) }, { alive = true }, function(p, key)
  update()
  if not here(p) or not CnR.near(p, spots[1], cfg.talk) then return CnR.say(p, "meet_far") end
  if not Config.cars[key] or not CnR.ownedCar(p, key) then return CnR.say(p, "car_not_owned") end
  local count = 0
  for _ in pairs(entries) do count = count + 1 end
  if entries[p] or count >= cfg.capacity then return CnR.say(p, "meet_busy") end
  entries[p] = { key = key, owner = p, score = 0 }
  ends = ends or System.GetTime() + cfg.duration
  list(p)
end)

CnR.on("cnr:meet:vote", { CnR.int(0) }, { alive = true }, function(p, id)
  update()
  local other, ip = CnR.players[id], Player.GetIP(p.id)
  if not here(p) or not entries[other] or other == p or not ip or ip == ""
    or votes[p.account] or usedIP[ip] or CnR.linked(p, other) then return CnR.say(p, "meet_invalid") end
  votes[p.account] = { player = p, car = entries[other], active = true }
  usedIP[ip] = true
  CnR.say(p, "meet_vote", other.name)
end)
