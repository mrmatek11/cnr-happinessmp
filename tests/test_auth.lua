-- Spóźniona odpowiedź Argon2id nie zmienia konta następnego gracza.
local fileOpen = io.open
io.open = function(path, ...)
  if path ~= "cnr-auth.key" then return fileOpen(path, ...) end
  return { read = function() return ("a"):rep(64) end, close = function() end }
end
local reply, body
HTTP = { RequestAsync = function(host, method, data, mime, headers, callback)
  assert(host == "http://127.0.0.1:19471/v1" and method == "post" and mime == "text/plain")
  assert(headers["X-CnR-Key"] == ("a"):rep(64))
  body, reply = data, callback
end }
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_admin",
  "server/core", "server/sha256", "server/data", "server/account")
CnR.enterProgress, CnR.dress = function() end, function() end
local function join()
  if CnR.players[1] then Mock.builtin("playerDisconnect", 1) end
  Mock.fire(1, "cnr:join", "rs", "pl")
  return CnR.players[1]
end
local function fire(event, ...)
  Mock.now = Mock.now + 1000
  Mock.fire(1, event, ...)
end
local function auth(action)
  fire("cnr:auth", action, "test-password")
end
local function row() return CnR.findAccount("nick1") end
local hash = "$argon2id$v=19$m=65536,t=3,p=1$c2FsdA$dGVzdA"
join()
auth("register")
local p = join()
reply(200, hash)
assert(not row() and not p.account)
auth("register")
assert(#body == 64 and not body:find("test-password", 1, true))
local old = reply
auth("register")
assert(reply == old)
reply(503, "")
assert(not row())
auth("register")
Mock.now = Mock.now + Config.account.timeout
reply(200, hash)
assert(not row())
auth("register")
reply(200, hash)
assert(p.account and row().hash == hash)
p = join()
auth("login")
assert(body:sub(66) == hash)
reply(200, "wrong")
assert(not p.account)
auth("login")
reply(200, "ok")
assert(p.account)
fire("cnr:password", "test-password", "changed-password")
reply(200, "ok")
reply(200, hash .. "A")
assert(row().hash == hash .. "A")
-- Stare konto przechodzi na Argon2id dopiero po udanym logowaniu.
p = join()
local legacy = row().salt .. "test-password"
for i = 1, Config.account.hashRounds do legacy = CnR.sha256(legacy) end
Database.Execute("UPDATE accounts SET hash = ?", { legacy })
auth("login")
reply(500, "")
assert(not p.account and row().hash == legacy)
auth("login")
reply(200, hash)
assert(p.account and row().hash == hash)
p = join()
auth("login")
Database.Execute("UPDATE accounts SET hash = ?", { hash .. "B" })
reply(200, "ok")
assert(not p.account, "zmiana hasła w trakcie sprawdzania")
