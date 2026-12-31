-- Stałe gangi: członkowie, bank, czat, poziom i tereny. Wzór zaproszeń i czatu: party.lua (ekipa żyje tylko w pamięci).
-- player.gang = wspólny wpis z `gangs`, player.gangRank = ranga; oba zmieniają się dopiero po udanym zapisie.
local cfg = Config.gang
local BOSS, OFFICER, MEMBER = 3, 2, 1

Database.Execute([[CREATE TABLE IF NOT EXISTS gangs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE COLLATE NOCASE,
  tag TEXT NOT NULL UNIQUE COLLATE NOCASE,
  colour TEXT NOT NULL,
  bank INTEGER NOT NULL DEFAULT 0 CHECK (bank >= 0),
  xp INTEGER NOT NULL DEFAULT 0,
  created INTEGER NOT NULL
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS gang_members (
  account_id INTEGER PRIMARY KEY, gang_id INTEGER NOT NULL, rank INTEGER NOT NULL
)]], {})
Database.Execute("CREATE TABLE IF NOT EXISTS turfs (place INTEGER PRIMARY KEY, gang_id INTEGER NOT NULL, since INTEGER NOT NULL)", {})

local gangs = {}   -- id -> wiersz z bazy + level
local turfs = {}   -- numer miejsca -> { owner, by, ms, hotUntil, sent }
local sendTurf    -- wyżej, bo join i drop wysyłają tereny po zmianie składu
local invites = {} -- zapraszany -> { from, gang, endsAt }
local colours, keys = {}, {}
for i, c in ipairs(cfg.colours) do colours[c.key], keys[i] = c, c.key end

local function xpFor(level) return cfg.levelXp * level * (level - 1) // 2 end

local function levelOf(xp)
  local level = 1
  while level < cfg.maxLevel and xp >= xpFor(level + 1) do level = level + 1 end
  return level
end

local function load(id)
  for _, gang in ipairs(Database.Select("SELECT id, name, tag, colour, bank, xp FROM gangs WHERE id = ? OR ? = 0", { id, id })) do
    gang.level = levelOf(gang.xp)
    gangs[gang.id] = gang
  end
  return gangs[id]
end

load(0)
for _, id in ipairs(cfg.turf.places) do turfs[id] = { ms = 0, hotUntil = 0 } end
for _, row in ipairs(Database.Select("SELECT place, gang_id FROM turfs", {})) do
  if turfs[row.place] then turfs[row.place].owner = gangs[row.gang_id] end
end

---------------------------------------------------------------- pomocnicze

-- policjant z gangu dalej robi swoje, więc nie jest tu "swój"
function CnR.sameGang(a, b)
  return a ~= b and a.gang ~= nil and a.gang == b.gang and a.role ~= "cop" and b.role ~= "cop"
end

local function online(gang)
  local list = {}
  for _, p in pairs(CnR.players) do
    if p.gang == gang and not p.leaving then list[#list + 1] = p end
  end
  return list
end

local function tell(gang, key, ...)
  for _, p in ipairs(online(gang)) do CnR.say(p, key, ...) end
end

local function hex(gang) return colours[gang.colour] and colours[gang.colour].hex or "FFFFFF" end

local function membersOf(gang)
  return Database.Select("SELECT a.id, a.name, m.rank FROM gang_members m JOIN accounts a ON a.id = m.account_id "
    .. "WHERE m.gang_id = ? ORDER BY m.rank DESC, a.name", { gang.id })
end

local function push(gang)
  local playing = online(gang)
  if #playing == 0 then return end
  local here, list = {}, {}
  for _, p in ipairs(playing) do here[p.account] = true end
  for i, m in ipairs(membersOf(gang)) do list[i] = { name = m.name, rank = m.rank, online = here[m.id] == true } end
  for _, p in ipairs(playing) do
    CnR.sendUi(p, "gang", { name = gang.name, tag = gang.tag, colour = hex(gang), bank = gang.bank, xp = gang.xp,
      level = gang.level, levelXp = xpFor(gang.level), nextXp = gang.level < cfg.maxLevel and xpFor(gang.level + 1) or 0,
      rank = p.gangRank, members = list })
  end
end

local function turfsOf(gang)
  local n = 0
  for id, turf in pairs(turfs) do
    if turf.owner == gang and not Config.places[id].disabled then n = n + 1 end
  end
  return n
end

local function top()
  local count, list = {}, {}
  for _, row in ipairs(Database.Select("SELECT gang_id, COUNT(*) AS n FROM gang_members GROUP BY gang_id", {})) do
    count[row.gang_id] = row.n
  end
  for _, gang in pairs(gangs) do list[#list + 1] = gang end
  table.sort(list, function(a, b) return a.xp > b.xp or a.xp == b.xp and a.id < b.id end)
  for i, gang in ipairs(list) do
    list[i] = i <= cfg.top and { name = gang.name, tag = gang.tag, colour = hex(gang), level = gang.level,
      members = count[gang.id] or 0, turfs = turfsOf(gang) } or nil
  end
  return list
end

local function turfList()
  local list = {}
  for _, id in ipairs(cfg.turf.places) do
    local owner = turfs[id].owner
    if not Config.places[id].disabled then
      list[#list + 1] = { id = id, name = owner and owner.name, tag = owner and owner.tag, colour = owner and hex(owner) }
    end
  end
  return list
end

-- gang gracza, jeśli ma co najmniej tę rangę; nil = gracz już wie czemu
local function gangOf(player, rank)
  if not player.gang then return CnR.say(player, "gang_none") end
  if player.gangRank < rank then return CnR.say(player, "gang_rank_low") end
  return player.gang
end

local function join(player, gang, rank)
  player.gang, player.gangRank = gang, rank
  for id in pairs(turfs) do sendTurf(player, id) end
end

-- po odejściu, wyrzuceniu i rozwiązaniu
local function drop(player)
  join(player, nil, nil)
  CnR.sendUi(player, "gang", {})
end

local function dropInvite(player)
  if not invites[player] then return end
  invites[player] = nil
  CnR.sendUi(player, "ganginvite", {})
end

---------------------------------------------------------------- członkowie

CnR.on("cnr:gang:create", { CnR.str(80), CnR.str(8), CnR.oneOf(keys) }, {}, function(player, name, tag, colour)
  if player.gang then return CnR.say(player, "gang_already") end
  if not CnR.canChat(player) then return end -- nazwę widzą wszyscy, więc wyciszenie obejmuje i ją
  name = CnR.groupName(name)
  if not name then
    return CnR.say(player, "gang_bad_name", cfg.nameMin, cfg.nameMax)
  end
  if #tag < 2 or #tag > 4 or tag:find("[^A-Za-z0-9]") then return CnR.say(player, "gang_bad_tag") end
  tag = tag:upper()
  if player.money < cfg.cost then return CnR.say(player, "no_money") end
  local key = CnR.fold(name)
  for _, row in ipairs(Database.Select("SELECT name, tag FROM gangs", {})) do
    if row.tag == tag or CnR.fold(row.name) == key then return CnR.say(player, "gang_taken") end
  end
  if not CnR.addMoney(player, -cfg.cost, function()
    return Database.Execute("INSERT OR IGNORE INTO gangs (name, tag, colour, created) VALUES (?, ?, ?, ?)",
        { name, tag, colour, os.time() }) == 1
      and Database.Execute("INSERT INTO gang_members (account_id, gang_id, rank) SELECT ?, id, ? FROM gangs WHERE tag = ?",
        { player.account, BOSS, tag }) == 1
  end) then return CnR.say(player, "payment_failed") end
  local id = Database.Select("SELECT gang_id FROM gang_members WHERE account_id = ?", { player.account })[1].gang_id
  dropInvite(player)
  join(player, load(id), BOSS)
  CnR.say(player, "gang_created", name, tag)
  push(player.gang)
end)

local function full(gang)
  return Database.Select("SELECT COUNT(*) AS n FROM gang_members WHERE gang_id = ?", { gang.id })[1].n >= cfg.size
end

CnR.on("cnr:gang:invite", { CnR.int(0) }, {}, function(player, id)
  local gang, target = gangOf(player, OFFICER), CnR.players[id]
  if not gang then return end
  if not target or not target.account or target == player then return CnR.say(player, "no_target") end
  if target.gang then return CnR.say(player, "gang_target_busy", target.name) end
  if full(gang) then return CnR.say(player, "gang_full") end
  if not CnR.ready(player, "gang_invite:" .. target.account, cfg.inviteTime // 4) then return CnR.say(player, "wait") end
  invites[target] = { from = player, gang = gang, endsAt = System.GetTime() + cfg.inviteTime }
  CnR.sendUi(target, "ganginvite", { from = player.name, name = gang.name, tag = gang.tag, ms = cfg.inviteTime })
  CnR.say(target, "gang_invited", player.name, gang.name, cfg.inviteTime // 1000)
  CnR.say(player, "gang_invite_sent", target.name)
end)

CnR.on("cnr:gang:accept", {}, {}, function(player)
  if player.gang then return CnR.say(player, "gang_already") end
  local invite = invites[player]
  dropInvite(player)
  -- zapraszający mógł w międzyczasie wyjść z gry, wylecieć z gangu albo go rozwiązać
  if not invite or System.GetTime() >= invite.endsAt or CnR.players[invite.from.id] ~= invite.from or invite.from.gang ~= invite.gang then
    return CnR.say(player, "gang_no_invite")
  end
  local gang = invite.gang
  if full(gang) then return CnR.say(player, "gang_full") end
  if Database.Execute("INSERT OR IGNORE INTO gang_members (account_id, gang_id, rank) VALUES (?, ?, ?)",
    { player.account, gang.id, MEMBER }) ~= 1 then return CnR.say(player, "gang_already") end
  join(player, gang, MEMBER)
  tell(gang, "gang_joined", player.name)
  push(gang)
end)

local function remove(gang, account)
  return Database.Execute("DELETE FROM gang_members WHERE account_id = ? AND gang_id = ? AND rank < ?",
    { account, gang.id, BOSS }) == 1
end

CnR.on("cnr:gang:leave", {}, {}, function(player)
  local gang = gangOf(player, MEMBER)
  if not gang then return end
  if player.gangRank == BOSS or not remove(gang, player.account) then return CnR.say(player, "gang_boss_stays") end
  drop(player)
  CnR.say(player, "gang_you_left", gang.name)
  tell(gang, "gang_left", player.name)
  push(gang)
end)

-- Po nicku, więc działa też na członków spoza serwera.
CnR.on("cnr:gang:member", { CnR.str(64), CnR.oneOf({ "kick", "promote", "demote", "boss" }) }, {}, function(player, name, action)
  local gang = gangOf(player, action == "kick" and OFFICER or BOSS)
  if not gang then return end
  local row = Database.Select("SELECT a.id, a.name, m.rank FROM gang_members m JOIN accounts a ON a.id = m.account_id "
    .. "WHERE m.gang_id = ? AND a.name = ?", { gang.id, name })[1]
  if not row then return CnR.say(player, "gang_not_member") end
  if row.id == player.account then return CnR.say(player, "gang_no_change") end
  if row.rank >= player.gangRank then return CnR.say(player, "gang_rank_low") end
  local target = CnR.byAccount(row.id)

  if action == "kick" then
    if not remove(gang, row.id) then return CnR.say(player, "gang_not_member") end
    if target then
      drop(target)
      CnR.say(target, "gang_you_kicked", gang.name)
    end
    tell(gang, "gang_kicked", row.name)
  elseif action == "boss" then
    -- jedno zapytanie: nigdy dwóch szefów ani żadnego
    if Database.Execute("UPDATE gang_members SET rank = CASE account_id WHEN ? THEN ? ELSE ? END WHERE gang_id = ? AND account_id IN (?, ?)",
      { row.id, BOSS, OFFICER, gang.id, row.id, player.account }) ~= 2 then return CnR.say(player, "gang_no_change") end
    player.gangRank = OFFICER
    if target then target.gangRank = BOSS end
    tell(gang, "gang_new_boss", row.name)
  else
    local rank = action == "promote" and OFFICER or MEMBER
    if row.rank == rank or Database.Execute("UPDATE gang_members SET rank = ? WHERE account_id = ? AND gang_id = ?",
      { rank, row.id, gang.id }) ~= 1 then return CnR.say(player, "gang_no_change") end
    if target then target.gangRank = rank end
    tell(gang, action == "promote" and "gang_promoted" or "gang_demoted", row.name)
  end
  push(gang)
end)

---------------------------------------------------------------- bank i czat

CnR.on("cnr:gang:bank", { CnR.oneOf({ "deposit", "withdraw" }), CnR.int(1, 1000000000) }, {}, function(player, action, amount)
  local out = action == "withdraw"
  local gang = gangOf(player, out and BOSS or MEMBER)
  if not gang then return end
  if out and gang.bank < amount then return CnR.say(player, "gang_bank_low", gang.bank) end
  if not out and player.money < amount then return CnR.say(player, "no_money") end
  local change = out and -amount or amount
  if not CnR.addMoney(player, -change, function()
    return Database.Execute("UPDATE gangs SET bank = bank + ? WHERE id = ? AND bank + ? >= 0", { change, gang.id, change }) == 1
  end) then return CnR.say(player, "payment_failed") end
  gang.bank = gang.bank + change
  tell(gang, out and "gang_withdrawn" or "gang_deposited", player.name, amount)
  push(gang)
end)

CnR.on("cnr:gang:chat", { CnR.str(Config.party.chatBytes) }, { cooldown = 1000 }, function(player, text)
  local gang = gangOf(player, MEMBER)
  text = gang and CnR.chatText(player, text, "gang_usage_chat")
  if text then tell(gang, "gang_chat", gang.tag, player.name, text) end
end)

---------------------------------------------------------------- poziom

local addXp = CnR.addXp
function CnR.addXp(player, ...)
  local gang, before = player.gang, player.xp
  addXp(player, ...)
  if not gang or player.xp <= before then return end
  local gained = player.xp - before
  if Database.Execute("UPDATE gangs SET xp = xp + ? WHERE id = ?", { gained, gang.id }) ~= 1 then return end
  local level = gang.level
  gang.xp = gang.xp + gained
  gang.level = levelOf(gang.xp)
  if gang.level == level then return end
  tell(gang, "gang_level_up", gang.level)
  push(gang)
end

local bonus = CnR.bonus
function CnR.bonus(player, kind)
  return bonus(player, kind) * (1 + cfg.levelBonus * ((player.gang and player.gang.level or 1) - 1))
end

---------------------------------------------------------------- tereny

local turfCfg = cfg.turf

-- pole na mapie; promień 0 = miejsce wyłączone przez /place; tryb: 0 bez gangu, 1 cudzy albo niczyj, 2 własny
sendTurf = function(player, id)
  if player.leaving then return end
  local p, owner = Config.places[id], turfs[id].owner
  local mode = 0
  if player.gang then mode = owner == player.gang and 2 or 1 end
  CnR.send(player, "cnr:turf", id, p.x, p.y, p.z, p.disabled and 0 or turfCfg.radius,
    owner and colours[owner.colour] and colours[owner.colour].blip or turfCfg.freeColour, mode)
end

local function announce(id)
  for _, p in pairs(CnR.players) do
    if p.account then sendTurf(p, id) end
  end
end

local function tellTurf(gang, key, who, id)
  for _, p in ipairs(online(gang)) do CnR.say(p, key, who, CnR.t(p.lang, "turf_" .. id)) end
end

local function turfAt(player)
  if not player.gang or player.role ~= "civ" then return end
  for id, turf in pairs(turfs) do
    if not Config.places[id].disabled and CnR.near(player, Config.places[id], turfCfg.radius) then return turf, id end
  end
end

-- Walka różnych gangów na tym samym terenie (police.lua). Bez celu: czy gracz stoi na terenie spornym przed chwilą.
function CnR.turfFight(player, target)
  local turf = turfAt(player)
  if not turf then return false end
  if target then return target.gang ~= player.gang and turfAt(target) == turf end
  return System.GetTime() < turf.hotUntil
end

local function capture(id, turf, gang)
  if Database.Execute("INSERT OR REPLACE INTO turfs (place, gang_id, since) VALUES (?, ?, ?)", { id, gang.id, os.time() }) ~= 1 then return end
  local old = turf.owner
  turf.owner = gang
  tellTurf(gang, "turf_taken", gang.name, id)
  if old then tellTurf(old, "turf_taken", gang.name, id) end
  announce(id)
end

-- ile zostało do przejęcia; 0 zdejmuje licznik. Wysyłamy tylko zmiany.
local function timer(player, state, msLeft)
  if player.turfState == state then return end
  if state == "contested" then CnR.say(player, "turf_contested") end
  if msLeft > 0 or player.turfTimer then CnR.send(player, "cnr:turf:timer", msLeft) end
  player.turfState, player.turfTimer = state, msLeft > 0
end

local last = System.GetTime()
CnR.every(turfCfg.tick, function()
  local now, here = System.GetTime(), {}
  local passed = now - last
  last = now
  for _, player in pairs(CnR.players) do
    local id
    if CnR.able(player) and player.onFoot then id = select(2, turfAt(player)) end
    if id then
      here[id] = here[id] or {}
      table.insert(here[id], player)
    else
      timer(player, nil, 0)
    end
  end
  for id, turf in pairs(turfs) do
    local list, p = here[id] or {}, Config.places[id]
    local gang, contested = list[1] and list[1].gang, false
    for _, player in ipairs(list) do contested = contested or player.gang ~= gang end
    if contested then
      turf.hotUntil = now + turfCfg.hot
    elseif not gang or gang == turf.owner then
      turf.by, turf.ms = nil, 0
    elseif turf.by ~= gang then
      turf.by, turf.ms = gang, 0
      if turf.owner and now >= (turf.warnAt or 0) then
        turf.warnAt = now + turfCfg.time
        tellTurf(turf.owner, "turf_attack", gang.name, id)
      end
    else
      turf.ms = turf.ms + passed
      if turf.ms >= turfCfg.time then
        turf.by, turf.ms = nil, 0
        capture(id, turf, gang)
      end
    end
    for _, player in ipairs(list) do
      local taking = not contested and turf.by == player.gang
      timer(player, contested and "contested" or taking and id or nil, taking and math.max(1, turfCfg.time - turf.ms) or 0)
    end
    -- poprawka /place przesuwa albo wyłącza teren
    local spot = ("%s:%s:%s"):format(p.x, p.y, p.disabled == true)
    if turf.spot and turf.spot ~= spot then announce(id) end
    turf.spot = spot
  end
  for player, invite in pairs(invites) do
    if now >= invite.endsAt then dropInvite(player) end
  end
end)

-- wypłata tylko dla gangu, z którego ktoś właśnie gra; stojący nie liczą się tak jak w składzie zdarzeń
CnR.every(turfCfg.payEvery, function()
  for _, gang in pairs(gangs) do
    local active = false
    for _, p in ipairs(online(gang)) do active = active or CnR.active(p) end
    local cash = active and turfCfg.pay * turfsOf(gang) or 0
    if cash > 0 and Database.Execute("UPDATE gangs SET bank = bank + ? WHERE id = ?", { cash, gang.id }) == 1 then
      gang.bank = gang.bank + cash
      tell(gang, "turf_paid", cash)
      push(gang)
    end
  end
end)

---------------------------------------------------------------- rozwiązanie, wejście, wyjście i podgląd

-- Tag potwierdza zamiar, bo tego nie da się cofnąć. Bank wraca do szefa w tej samej transakcji.
CnR.on("cnr:gang:disband", { CnR.str(8) }, {}, function(player, tag)
  local gang = gangOf(player, BOSS)
  if not gang then return end
  if tag:upper() ~= gang.tag then return CnR.say(player, "gang_disband_tag", gang.tag) end
  local bank = gang.bank
  if not CnR.addMoney(player, bank, function()
    Database.Execute("DELETE FROM turfs WHERE gang_id = ?", { gang.id })
    return Database.Execute("DELETE FROM gang_members WHERE gang_id = ?", { gang.id }) >= 1
      and Database.Execute("DELETE FROM gangs WHERE id = ? AND bank = ?", { gang.id, bank }) == 1
  end) then return CnR.say(player, "payment_failed") end
  gangs[gang.id] = nil
  for id, turf in pairs(turfs) do
    if turf.by == gang then turf.by, turf.ms = nil, 0 end
    if turf.owner == gang then
      turf.owner = nil
      announce(id)
    end
  end
  tell(gang, "gang_disbanded", gang.name)
  if bank > 0 then CnR.say(player, "gang_bank_back", bank) end
  for _, p in ipairs(online(gang)) do drop(p) end
end)

-- logowanie i przeładowanie strony
local enterProgress = CnR.enterProgress
function CnR.enterProgress(player)
  enterProgress(player)
  local row = Database.Select("SELECT gang_id, rank FROM gang_members WHERE account_id = ?", { player.account })[1]
  if row and gangs[row.gang_id] then
    join(player, gangs[row.gang_id], row.rank)
    push(player.gang)
  else
    drop(player)
  end
end

CnR.onLeave(function(player)
  invites[player] = nil
  if player.gang then push(player.gang) end
end)

CnR.on("cnr:gang", { CnR.oneOf({ "menu", "chat", "top", "turfs" }) }, {}, function(player, mode)
  if mode == "menu" then
    if player.gang then push(player.gang) end
    return CnR.sendUi(player, "gangs", { top = top(), turfs = turfList() })
  end
  if mode == "top" then
    local list = top()
    if not list[1] then CnR.say(player, "gang_no_gangs_line") end
    for i, g in ipairs(list) do CnR.say(player, "gang_top_line", i, g.name, g.tag, g.level, g.turfs) end
  elseif mode == "turfs" then
    for _, turf in ipairs(turfList()) do
      CnR.say(player, "gang_turf_line", CnR.t(player.lang, "turf_" .. turf.id), turf.name or CnR.t(player.lang, "turf_free"))
    end
  else
    local gang = gangOf(player, MEMBER)
    if not gang then return end
    CnR.say(player, "gang_info_line", gang.name, gang.tag, gang.level, gang.xp, gang.bank, turfsOf(gang))
    for _, m in ipairs(membersOf(gang)) do CnR.say(player, "gang_member_line", m.name, CnR.t(player.lang, "gang_rank_" .. m.rank)) end
  end
end)
