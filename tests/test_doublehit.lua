Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police",
  "shared/text_medic", "shared/text_work", "shared/text_party", "shared/text_progress", "shared/text_achievements", "server/core",
  "server/sha256", "server/data", "server/role", "server/account", "server/progress", "server/achievements", "server/party", "server/police", "server/robbery", "server/medic",
  "server/case", "server/director", "server/work",
  "server/doublehit")

Config.daily.first = {} -- bez kursu na start
local cfg = Config.doubleHit
local shops = {}
for id, place in ipairs(Config.places) do
  local kind = Config.robbery.kinds[place.kind]
  if kind and not kind.eventOnly then shops[#shops + 1] = id end
end
local function enter(n)
  Mock.fire(n, "cnr:join", "rs" .. n, "pl")
  Mock.fire(n, "cnr:auth", "register", "tajne123")
  local p = CnR.players[n]
  assert(p.account)
  p.role = "civ"
  return p
end
local function invite(a, b)
  Mock.fire(a.id, "cnr:party:invite", b.id)
  Mock.fire(b.id, "cnr:party:accept")
  assert(CnR.sameParty(a, b))
end
local where = {}
local function run(ms)
  repeat
    for p, id in pairs(where) do
      local place = Config.places[id]
      CnR.allowTeleport(p, place.x, place.y, place.z)
    end
    local step = math.min(ms, 1000)
    Mock.run(step)
    ms = ms - step
  until ms <= 0
end
local used = 0
local function place() used = used + 1 return assert(shops[used]) end
local function rob(p, id)
  where[p] = id
  local at = Config.places[id]
  CnR.allowTeleport(p, at.x, at.y, at.z)
  p.cooldowns.rob = 0
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(p.id, "cnr:rob:start", id)
  assert(p.rob, "napad nie ruszył")
  return p.rob.kind.time
end
local function leave(p) where[p] = nil CnR.allowTeleport(p, 0, 0, 0) run(Config.tick) assert(not p.rob) end
local function reset(...)
  for _, p in ipairs({ ... }) do CnR.clearStars(p, false) p.doubleRob, where[p] = nil, nil end
end
local function bonuses()
  local n = 0
  for _, c in ipairs(Mock.chat) do
    if c.text:find("Podwójne") then n = n + 1 end
  end
  return n
end

local a, b, c = enter(1), enter(2), enter(3)

-- bez ekipy
rob(a, place()) local t = rob(b, place())
run(t + 1000)
assert(a.loot > 0 and b.loot > 0 and bonuses() == 0)
reset(a, b)
invite(a, b)

-- to samo miejsce
local id = place()
rob(a, id) t = rob(b, id)
run(t + 1000)
assert(bonuses() == 0)
reset(a, b)

-- jeden po drugim
t = rob(a, place()) run(t + 1000)
where[a] = nil
t = rob(b, place()) run(t + 1000)
assert(bonuses() == 0)
reset(a, b)

-- jeden porzuca przed połową
t = rob(a, place()) rob(b, place())
run(t // 4)
leave(b)
run(t)
assert(bonuses() == 0)
reset(a, b)

-- areszt w czasie napadu po połowie: nikt nie dostaje premii
t = rob(a, place()) rob(b, place())
run(t * 3 // 4)
CnR.reset(b) CnR.clearStars(b, false) where[b] = nil
run(t)
assert(bonuses() == 0 and b.loot == 0)
reset(a, b)

-- wpadka po pierwszym napadzie, gdy wspólnik jeszcze rabuje
t = rob(a, place())
run(t // 2)
local u = rob(b, place())
run(t // 2 + 500)
assert(not a.rob and b.rob and a.doubleRob)
CnR.reset(a) CnR.clearStars(a, false) where[a] = nil
run(u)
assert(bonuses() == 0)
reset(a, b)

-- udane: obaj raz
t = rob(a, place())
run(t // 2)
u = rob(b, place())
run(u + 1000)
assert(bonuses() == 2)
local x, y = a.loot, b.loot
-- ta sama para napadów nie płaci drugi raz
run(2000)
assert(a.loot == x and b.loot == y, "raz na parę napadów")
local paid
for i = #Mock.chat, 1, -1 do
  if Mock.chat[i].id == 1 and Mock.chat[i].text:find("Podwójne") then paid = tonumber(Mock.chat[i].text:match("%$(%d+)")) break end
end
assert(paid == math.floor((x - paid) * cfg.bonus))

-- przerwa: także z trzecim w ekipie
invite(a, c)
rob(a, place()) t = rob(c, place())
run(t + 1000)
assert(bonuses() == 2 and not a.doubleRob and not c.doubleRob)
reset(a, b, c)

-- po przerwie znowu; premia tylko za połowę i więcej
Mock.now = a.cooldowns.double
t = rob(a, place()) rob(b, place())
run(t // 2 + 1000)
leave(a) leave(b)
run(1000)
assert(bonuses() == 4)
