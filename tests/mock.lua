-- Udawane API serwera HappinessMP.
Mock = { now = 100000, source = nil, subs = {}, sent = {}, chat = {} }

Events = {}
function Events.Subscribe(name, fn, remote) Mock.subs[name] = { fn = fn, remote = remote } end
function Events.GetSource() return Mock.source end
function Events.CallRemote(name, id, args) Mock.sent[#Mock.sent + 1] = { name = name, id = id, args = args } end

Chat = { SendMessage = function(id, text) Mock.chat[#Mock.chat + 1] = { id = id, text = text } end }
Console = { Log = print }
Player = { GetName = function(id) return "nick" .. id end }
System = { GetTime = function() return Mock.now end }
Thread = { Pause = function() end, Create = function() end }

-- zdarzenie od klienta: działa tylko dla subskrypcji zdalnej
function Mock.fire(source, name, ...)
  local sub = Mock.subs[name]
  assert(sub and sub.remote, "brak zdalnej subskrypcji: " .. name)
  Mock.source = source
  sub.fn(...)
  Mock.source = nil
end

-- zdarzenie wbudowane: nie może być zdalne
function Mock.builtin(name, ...)
  local sub = Mock.subs[name]
  assert(sub and not sub.remote, "zdarzenie wbudowane nie może być zdalne: " .. name)
  sub.fn(...)
end
