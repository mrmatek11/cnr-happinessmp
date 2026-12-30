-- Administracja: wyrzucenie, ban, wyciszenie, reset hasła.
-- Kto jest administratorem: plik admins.txt obok cnr.db, jeden nick w wierszu, czytany przy każdej komendzie.
Database.Execute([[CREATE TABLE IF NOT EXISTS bans (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL COLLATE NOCASE,
  account_id INTEGER NOT NULL, rockstar_id TEXT NOT NULL,
  until INTEGER NOT NULL,
  reason TEXT NOT NULL, admin TEXT NOT NULL, created_at INTEGER NOT NULL
)]], {})
Database.Execute([[CREATE TRIGGER IF NOT EXISTS revoke_banned AFTER INSERT ON bans BEGIN
  DELETE FROM login_keys WHERE account_id = NEW.account_id;
END]], {})
Database.Execute("DELETE FROM bans WHERE until > 0 AND until <= ?", { os.time() }) -- until = 0: na zawsze

local PUSH_EVERY, BANS_SHOWN = 5000, 100

local function admins()
  local list, count = {}, 0
  local file = io.open("admins.txt", "r")
  if not file then return list, 0 end
  for line in file:lines() do
    local nick = line:gsub("^\239\187\191", ""):match("^%s*(.-)%s*$") -- Notatnik dopisuje na początku BOM
    if nick ~= "" then list[nick:lower()], count = true, count + 1 end
  end
  file:close()
  return list, count
end
CnR.admins = admins
Console.Log(("[cnr] administratorzy w admins.txt: %d"):format(select(2, admins())))

-- list = już wczytany admins.txt, żeby nie czytać go drugi raz
function CnR.isAdmin(player, list)
  return player.account ~= nil and (list or admins())[player.name:lower()] == true
end

-- Rockstar ID podaje klient, więc ban po nim zatrzyma zwykłego gracza, ale nie kogoś z przerobionym klientem
local function banOf(player)
  return Database.Select("SELECT until, reason FROM bans WHERE (until = 0 OR until > ?) AND "
    .. "(rockstar_id = ? OR account_id = (SELECT id FROM accounts WHERE name = ?)) ORDER BY until = 0 DESC, until DESC",
    { os.time(), player.rockstarId, player.name })[1]
end

local function why(player, reason)
  return reason ~= "" and reason or CnR.t(player.lang, "admin_no_reason")
end

-- wyrzuca zbanowanego i zwraca true; woła też core przy wejściu
function CnR.banned(player)
  local ban = banOf(player)
  if not ban then return false end
  local reason = why(player, ban.reason)
  Player.Kick(player.id, ban["until"] == 0 and CnR.t(player.lang, "admin_banned_ever", reason)
    or CnR.t(player.lang, "admin_banned", os.date("%Y-%m-%d %H:%M", ban["until"]), reason))
  return true
end

local function push(to)
  local list, players, bans = admins(), {}, {}
  local viewers = {}
  for _, p in pairs(CnR.players) do
    players[#players + 1] = { id = p.id, name = p.name, guest = p.account == nil, muted = CnR.muted(p) }
    if (not to or p == to) and CnR.isAdmin(p, list) then viewers[#viewers + 1] = p end
  end
  if #viewers == 0 then return end
  table.sort(players, function(a, b) return a.id < b.id end)
  local now = os.time()
  for i, ban in ipairs(Database.Select("SELECT name, until, reason FROM bans WHERE until = 0 OR until > ? "
    .. "ORDER BY id DESC LIMIT ?", { now, BANS_SHOWN })) do
    bans[i] = { name = ban.name, reason = ban.reason, left = ban["until"] == 0 and 0 or ban["until"] - now }
  end
  for _, p in ipairs(viewers) do CnR.sendUi(p, "admin", { players = players, bans = bans }) end
end
CnR.every(PUSH_EVERY, push)

-- numer = gracz na serwerze o tym ID, reszta = nick. Zwraca gracza (może być gościem) i konto.
local function find(who)
  local player = who:match("^%d+$") and CnR.players[math.tointeger(tonumber(who))]
  if player then return player, player.account and CnR.findAccount(player.name) or nil end
  for _, p in pairs(CnR.players) do
    if p.name:lower() == who:lower() and (not player or p.account) then player = p end
  end
  return player or nil, CnR.findAccount(who)
end

local actions = {}

function actions.kick(admin, player, _, _, reason)
  if not player then return "admin_not_found" end
  Player.Kick(player.id, CnR.t(player.lang, "admin_kicked", why(player, reason)))
  return "admin_kick_done", player.name
end

-- amount = minuty, 0 zdejmuje
function actions.mute(admin, player, _, minutes)
  if not player then return "admin_not_found" end
  local ms = minutes * 60000
  player.cooldowns.mute = System.GetTime() + ms
  CnR.send(player, "cnr:mute", ms)
  if minutes == 0 then
    CnR.say(player, "unmuted")
    return "admin_unmute_done", player.name
  end
  CnR.say(player, "muted", minutes)
  return "admin_mute_done", player.name, minutes
end

-- amount = dni, 0 = na zawsze
function actions.ban(admin, player, row, days, reason)
  if not player and not row then return "admin_not_found" end
  -- gość tylko podaje czyjś nick, więc jego Rockstar ID nie należy do tego konta
  local owner = player and (player.account or not row)
  local rockstar = owner and player.rockstarId or row and row.rockstar_id
  -- drugi klient z F1 ma to samo ID co Ty; "0" = gra nie podała ID
  if not rockstar or rockstar == admin.rockstarId or rockstar == "0" then rockstar = "" end
  if not row and rockstar == "" then return "admin_ban_nothing" end
  local name = row and row.name or player.name
  -- najpierw nowy wpis: gdy zapis się nie uda, stary ban zostaje
  local ok, added = pcall(Database.Execute, "INSERT INTO bans (name, account_id, rockstar_id, until, reason, admin, created_at) "
    .. "VALUES (?, ?, ?, ?, ?, ?, ?)",
    { name, row and row.id or 0, rockstar, days == 0 and 0 or os.time() + days * 86400, reason, admin.name, os.time() })
  if not ok or added ~= 1 then
    Console.Log("[cnr] Błąd zapisu bana: " .. tostring(added))
    return "admin_ban_fail", name
  end
  Database.Execute("DELETE FROM bans WHERE name = ? AND id < (SELECT MAX(id) FROM bans WHERE name = ?)", { name, name })
  for _, p in pairs(CnR.players) do CnR.banned(p) end
  if days == 0 then return "admin_ban_ever_done", name end
  return "admin_ban_done", name, days
end

function actions.reset(admin, player, row)
  row = row or player and CnR.findAccount(player.name)
  if not row then return "admin_not_found" end
  if row.id == admin.account then return "admin_reset_self" end
  CnR.resetPassword(admin, row, function(password)
    local online = CnR.byAccount(row.id)
    if online then Player.Kick(online.id, CnR.t(online.lang, "admin_reset_kick")) end
    CnR.say(admin, "admin_reset_done", row.name, password)
  end)
end

local function reasonText(v)
  if type(v) == "string" and #v <= 200 and not v:find("%c") then return (v:gsub("[{}]", "")) end
end

CnR.on("cnr:admin", { CnR.oneOf({ "kick", "mute", "ban", "unban", "reset" }), CnR.str(64), CnR.int(0, 3650), reasonText }, {},
  function(admin, action, who, amount, reason)
    local list = admins()
    if not CnR.isAdmin(admin, list) then return CnR.say(admin, "admin_no") end
    Console.Log(("[cnr] admin %s: %s %s %d %s"):format(admin.name, action, who, amount, reason))
    if action == "unban" then
      local removed = Database.Execute("DELETE FROM bans WHERE name = ?", { who })
      CnR.say(admin, removed > 0 and "admin_unban_done" or "admin_unban_none", who)
      return push(admin)
    end
    local player, row = find(who)
    -- administratorów usuwa się z pliku, nie banuje; reset hasła wolno, bo ratuje zgubione konto
    if action ~= "reset" and row and list[row.name:lower()] then return CnR.say(admin, "admin_protected") end
    local message, a, b = actions[action](admin, player, row, amount, reason)
    if message then CnR.say(admin, message, a, b) end
    push(admin)
  end)
