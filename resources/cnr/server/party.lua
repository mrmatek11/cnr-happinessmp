-- Ekipy: tylko w pamięci serwera. player.party = { leader = gracz, members = { gracze } }.
local PLAYERS_EVERY = 5000
local cfg = Config.party
local invites = {} -- zapraszany -> { from = gracz, endsAt }

function CnR.sameParty(a, b)
  return a ~= b and a.party ~= nil and a.party == b.party
end

function CnR.mates(player)
  local list = {}
  for _, other in ipairs(player.party and player.party.members or {}) do
    if other ~= player then list[#list + 1] = other end
  end
  return list
end

-- dane dla strony i pozycje na mapę dla wszystkich członków
local function push(party)
  for _, me in ipairs(party.members) do
    local list = {}
    for i, p in ipairs(party.members) do
      local distance
      if p == me then
        distance = 0
      elseif CnR.near(p, p, 0) then -- "blisko siebie" = świeża pozycja
        CnR.send(me, "cnr:party", p.id, p.name, p.pos.x, p.pos.y, p.pos.z, true)
        if CnR.near(me, me, 0) then distance = math.floor(CnR.distance(me.pos, p.pos)) end
      end
      list[i] = { id = p.id, name = p.name, role = p.role or "", level = p.level, stars = p.stars,
        dead = p.dead, distance = distance }
    end
    CnR.sendUi(me, "party", { me = me.id, leader = party.leader.id, members = list })
  end
end

local function tell(party, key, ...)
  for _, p in ipairs(party.members) do CnR.say(p, key, ...) end
end

local function dropInvite(target)
  if not invites[target] then return end
  invites[target] = nil
  CnR.sendUi(target, "invite", {})
end

local function dropInvitesFrom(player)
  for target, invite in pairs(invites) do
    if invite.from == player then dropInvite(target) end
  end
end

-- active = false w obie strony i pusta ekipa na stronie odchodzącego
local function detach(party, player)
  for i, p in ipairs(party.members) do
    if p == player then table.remove(party.members, i) break end
  end
  player.party = nil
  for _, p in ipairs(party.members) do
    CnR.send(p, "cnr:party", player.id, player.name, 0, 0, 0, false)
    CnR.send(player, "cnr:party", p.id, p.name, 0, 0, 0, false)
  end
  CnR.sendUi(player, "party", {})
end

local function remove(player, key)
  local party = player.party
  detach(party, player)
  tell(party, key, player.name)
  if #party.members == 1 then
    local last = party.members[1]
    detach(party, last)
    return CnR.say(last, "party_disbanded")
  end
  if party.leader == player then
    party.leader = party.members[1]
    tell(party, "party_new_leader", party.leader.name)
  end
  push(party)
end

CnR.on("cnr:party:invite", { CnR.int(0) }, {}, function(player, id)
  local target, party = CnR.players[id], player.party
  if not target or not target.account then return CnR.say(player, "no_target") end
  if target == player then return CnR.say(player, "party_self") end
  if party and party.leader ~= player then return CnR.say(player, "party_not_leader") end
  if party and #party.members >= cfg.size then return CnR.say(player, "party_full") end
  if target.party then return CnR.say(player, "party_target_busy", target.name) end
  if not CnR.ready(player, "party_invite:" .. target.account, cfg.inviteTime // 4) then
    return CnR.say(player, "wait")
  end

  -- ekipa powstaje dopiero po przyjęciu, więc zignorowane zaproszenie nic po sobie nie zostawia
  invites[target] = { from = player, endsAt = System.GetTime() + cfg.inviteTime }
  CnR.sendUi(target, "invite", { id = player.id, name = player.name, ms = cfg.inviteTime })
  CnR.say(target, "party_invited", player.name, cfg.inviteTime // 1000)
  CnR.say(player, "party_invite_sent", target.name)
end)

CnR.on("cnr:party:accept", {}, {}, function(player)
  if player.party then return CnR.say(player, "party_already") end
  local invite = invites[player]
  if not invite or System.GetTime() >= invite.endsAt then
    dropInvite(player)
    return CnR.say(player, "party_no_invite")
  end
  local from = invite.from
  local party = from.party or { leader = from, members = { from } }
  if #party.members >= cfg.size then return CnR.say(player, "party_full") end

  dropInvite(player)
  dropInvitesFrom(player) -- już nie jest samotny ani liderem
  if not from.party then
    from.party = party
    dropInvite(from)
  end
  player.party = party
  party.members[#party.members + 1] = player
  tell(party, "party_joined", player.name)
  push(party)
end)

local function leave(player, key)
  dropInvitesFrom(player)
  remove(player, key)
end

CnR.on("cnr:party:leave", {}, {}, function(player)
  if not player.party then return CnR.say(player, "party_none") end
  CnR.say(player, "party_you_left")
  leave(player, "party_left")
end)

CnR.on("cnr:party:kick", { CnR.int(0) }, {}, function(player, id)
  local party, target = player.party, CnR.players[id]
  if not party then return CnR.say(player, "party_none") end
  if party.leader ~= player then return CnR.say(player, "party_not_leader") end
  if not target or not CnR.sameParty(player, target) then return CnR.say(player, "party_not_member") end
  CnR.say(target, "party_you_kicked")
  remove(target, "party_kicked")
end)

-- zapas bajtów na polskie litery; przycinamy do chatLength znaków
CnR.on("cnr:party:chat", { CnR.str(cfg.chatLength * 4) }, { cooldown = 1000 }, function(player, text)
  if not player.party then return CnR.say(player, "party_none") end
  if CnR.muted(player) then return CnR.say(player, "muted", math.ceil((player.cooldowns.mute - System.GetTime()) / 60000)) end
  text = text:gsub("[{}]", ""):match("^%s*(.-)%s*$")
  if text == "" then return CnR.say(player, "party_usage_chat") end
  local cut = utf8.offset(text, cfg.chatLength + 1)
  if cut then text = text:sub(1, cut - 1) end
  tell(player.party, "party_chat", player.name, text)
end)

CnR.onLeave(function(player)
  dropInvite(player)
  dropInvitesFrom(player)
  if player.party then remove(player, "party_left") end
end)

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for target, invite in pairs(invites) do
    if now >= invite.endsAt then
      dropInvite(target)
      CnR.say(invite.from, "party_expired", target.name)
    end
  end
end)

CnR.every(cfg.broadcast, function()
  local done = {}
  for _, player in pairs(CnR.players) do
    local party = player.party
    if party and not done[party] then
      done[party] = true
      push(party)
    end
  end
end)

CnR.every(PLAYERS_EVERY, function()
  local logged, list = {}, {}
  for _, p in pairs(CnR.players) do
    if p.account then logged[#logged + 1] = p end
  end
  table.sort(logged, function(a, b) return a.id < b.id end)
  for i, p in ipairs(logged) do
    list[i] = { id = p.id, name = p.name, role = p.role or "", level = p.level, party = p.party ~= nil }
  end
  for _, p in ipairs(logged) do CnR.sendUi(p, "players", list) end
end)
