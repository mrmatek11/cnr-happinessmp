-- Firma jest niezależna od gangu. Stan odczytujemy z bazy również po zmianie szefa poza grą.
local cfg, invites = Config.company, {}
Database.Execute([[CREATE TABLE IF NOT EXISTS companies (
  id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, folded TEXT NOT NULL UNIQUE,
  owner INTEGER NOT NULL, share INTEGER NOT NULL, bank INTEGER NOT NULL DEFAULT 0 CHECK(bank >= 0),
  xp INTEGER NOT NULL DEFAULT 0
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS company_members (
  account_id INTEGER PRIMARY KEY, company_id INTEGER NOT NULL
)]], {})
Database.Execute([[CREATE TABLE IF NOT EXISTS company_log (
  id INTEGER PRIMARY KEY, company_id INTEGER NOT NULL, name TEXT NOT NULL, kind TEXT NOT NULL, amount INTEGER NOT NULL
)]], {})
Database.Execute("CREATE INDEX IF NOT EXISTS company_history ON company_log(company_id, id)", {})
Database.Execute("CREATE INDEX IF NOT EXISTS company_roster ON company_members(company_id)", {})

-- NOCASE SQLite pomija litery z ogonkami. Zakres dopuszczony przez groupName.
local function fold(name)
  return (name:gsub("[A-Z]", string.lower):gsub("[\xC3-\xC5][\x80-\xBF]", function(ch)
    local n = utf8.codepoint(ch)
    if n <= 222 and n ~= 215 then return utf8.char(n + 32) end
    if n == 376 then return "ÿ" end
    if n >= 256 and n <= 303 or n >= 306 and n <= 311 or n >= 330 and n <= 375 then
      return utf8.char(n | 1)
    end
    if n >= 313 and n <= 328 or n >= 377 and n <= 382 then return utf8.char(n + n % 2) end
    return ch
  end))
end

function CnR.company(p)
  local c = Database.Select([[SELECT c.* FROM companies c JOIN company_members m ON c.id = m.company_id
    WHERE m.account_id = ?]], { p.account })[1]
  if c then
    c.level = 1
    for i, tier in ipairs(cfg.levels) do if c.xp >= tier.xp then c.level = i end end
    c.boss = c.owner == p.account
  end
  return c
end

local function roster(c)
  return Database.Select([[SELECT a.name, a.id FROM company_members m JOIN accounts a ON m.account_id = a.id
    WHERE company_id = ? ORDER BY a.name]], { c.id })
end

local function invitation(p)
  local v = invites[p]
  if v and v.ends > System.GetTime() then return v end
  invites[p] = nil
end

function CnR.companyPanel(p, c)
  local d = { top = Database.Select("SELECT name, xp FROM companies ORDER BY xp DESC, id LIMIT ?", { cfg.top }) }
  if not c then
    local v = invitation(p)
    d.invite = v and v.name
    return d
  end
  d.name, d.bank, d.share, d.level, d.xp, d.boss = c.name, c.bank, c.share, c.level, c.xp, c.boss
  d.members = roster(c)
  for _, m in ipairs(d.members) do m.boss, m.id = m.id == c.owner, nil end
  d.log = Database.Select("SELECT name, kind, amount FROM company_log WHERE company_id = ? ORDER BY id DESC LIMIT ?",
    { c.id, cfg.history })
  return d
end

local function book(p, c, change, xp, kind, net)
  return CnR.addMoney(p, net or -change, function()
    return Database.Execute("UPDATE companies SET bank = bank + ?, xp = xp + ? WHERE id = ? AND bank + ? >= 0",
      { change, xp, c.id, change }) == 1
      and Database.Execute("INSERT INTO company_log(company_id,name,kind,amount) VALUES(?,?,?,?)",
        { c.id, p.name, kind, change }) == 1
      and Database.Execute([[DELETE FROM company_log WHERE company_id = ? AND id NOT IN
        (SELECT id FROM company_log WHERE company_id = ? ORDER BY id DESC LIMIT ?)]], { c.id, c.id, cfg.history }) >= 0
  end)
end

function CnR.companyPay(p, j, gross)
  -- Zlecenie należy do firmy z chwili przyjęcia, także po zmianie pracy.
  local cut = gross * (j.share or 0) // 100
  local c = j.company and Database.Select("SELECT id FROM companies WHERE id = ?", { j.company })[1]
  if not c then
    -- Zamknięcie firmy nie zwraca kierowcy jej udziału.
    CnR.pay(p, gross - cut)
    return gross - cut
  end
  if book(p, c, cut, j.xp, "order", gross - cut) then return gross - cut end
  CnR.say(p, "payment_failed")
end

local function create(p, name)
  if not CnR.canChat(p) then return end
  if p.level < cfg.level then return CnR.say(p, "ui_need_level", cfg.level) end
  name = CnR.groupName(name)
  if not name then return CnR.say(p, "co_bad", Config.gang.nameMin, Config.gang.nameMax) end
  if p.money < cfg.cost then return CnR.say(p, "no_money") end
  local key = fold(name)
  if Database.Select("SELECT id FROM companies WHERE folded = ?", { key })[1] then return CnR.say(p, "co_taken") end
  return CnR.addMoney(p, -cfg.cost, function()
    return Database.Execute("INSERT INTO companies(name,folded,owner,share) VALUES(?,?,?,?)",
      { name, key, p.account, cfg.share }) == 1
      and Database.Execute("INSERT INTO company_members SELECT ?,id FROM companies WHERE folded = ?", { p.account, key }) == 1
  end)
end

local function clear(p)
  invites[p] = nil
  for target, v in pairs(invites) do if v.from == p then invites[target] = nil end end
end
CnR.onLeave(clear)

local function manage(p, c, action, arg)
  local n = arg:match("^%d+$") and tonumber(arg)
  if not c then
    if action == "create" then return create(p, arg) end
    local v = invitation(p)
    if action ~= "accept" or not v then return false end
    c = CnR.company(v.from)
    if not c or not c.boss or c.id ~= v.id or #roster(c) >= cfg.levels[c.level].size then return false end
    return Database.Execute("INSERT OR IGNORE INTO company_members VALUES(?,?)", { p.account, c.id }) == 1
  end
  if action == "deposit" or action == "withdraw" and c.boss then
    if not CnR.int(1, cfg.transferMax)(n) then return false end
    return book(p, c, action == "deposit" and n or -n, 0, action)
  end
  if action == "leave" and not c.boss then
    return Database.Execute("DELETE FROM company_members WHERE account_id = ? AND company_id = ?", { p.account, c.id }) == 1
  end
  if not c.boss then return false end
  if action == "share" and CnR.int(cfg.min, cfg.max)(n) then
    return Database.Execute("UPDATE companies SET share = ? WHERE id = ?", { n, c.id }) == 1
  elseif action == "invite" then
    local target = CnR.players[n]
    if not target or not target.account or CnR.company(target) or #roster(c) >= cfg.levels[c.level].size then return false end
    local ms = Config.gang.inviteTime
    if not CnR.ready(p, "company:" .. target.account, ms // 4) then return false end
    invites[target] = { from = p, id = c.id, name = c.name, ends = System.GetTime() + ms }
    CnR.say(target, "co_invite", c.name)
    return true
  elseif action == "close" and arg == c.name then
    return CnR.addMoney(p, c.bank, function()
      return Database.Execute("DELETE FROM company_log WHERE company_id = ?", { c.id }) >= 0
        and Database.Execute("DELETE FROM company_members WHERE company_id = ?", { c.id }) >= 1
        and Database.Execute("DELETE FROM companies WHERE id = ? AND owner = ? AND bank = ?", { c.id, p.account, c.bank }) == 1
    end)
  elseif action == "boss" or action == "kick" then
    for _, m in ipairs(roster(c)) do
      if m.name == arg and m.id ~= p.account then
        if action == "boss" then
          return Database.Execute("UPDATE companies SET owner = ? WHERE id = ? AND owner = ?", { m.id, c.id, p.account }) == 1
        end
        return Database.Execute("DELETE FROM company_members WHERE account_id = ? AND company_id = ?", { m.id, c.id }) == 1
      end
    end
  end
  return false
end

local actions = { "info", "top", "create", "invite", "accept", "leave", "kick", "boss", "close", "share", "deposit", "withdraw" }
-- %c w CnR.str przy polskich ustawieniach Windows odrzuca m.in. drugi bajt Ł.
local function argument(v)
  if type(v) == "string" and #v > 0 and #v <= Config.company.argBytes and not v:find("[%z\1-\31\127]") then return v end
end
CnR.on("cnr:company", { CnR.oneOf(actions), argument }, {}, function(p, action, arg)
  local c = CnR.company(p)
  if action == "top" then
    for _, r in ipairs(CnR.companyPanel(p).top) do CnR.say(p, "co_score_line", r.name, r.xp) end
    return
  elseif action == "info" then
    CnR.say(p, "help_company")
    if c then
      CnR.say(p, "co_info_line", c.name, c.level, c.xp, c.bank, c.share)
      local d = CnR.companyPanel(p, c)
      for _, m in ipairs(d.members) do CnR.say(p, "co_member_line", m.name) end
      for _, entry in ipairs(d.log) do CnR.say(p, "co_log_line", entry.name, entry.amount) end
    end
    return
  end
  local ok = manage(p, c, action, arg)
  if ok and (action == "boss" or action == "close" or not c) then clear(p) end
  if ok ~= nil then CnR.say(p, ok and "co_ok" or "co_fail") end
end)
