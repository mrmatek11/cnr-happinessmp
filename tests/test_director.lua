-- Reżyser: jedna rzecz naraz, przerwa, bez powtórek, tylko dla aktywnych graczy.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_director", "server/core", "server/director")
local pause = Config.director.pause

local log, running, fits, refuses = {}, nil, { a = true, b = true, c = false }, {}
for _, kind in ipairs({ "a", "b", "c" }) do
  CnR.addActivity(kind, function() return fits[kind] end, function()
    if refuses[kind] then return false end
    assert(not running, "dwa naraz")
    running, log[#log + 1] = kind, kind
    return true
  end, function() return running == kind, running == kind and 120000 or nil end)
end

local function wait(ms)
  for _ = 1, ms // 1000 do
    for _, p in pairs(CnR.players) do p.movedAt = Mock.now end
    Mock.run(1000)
  end
end
local function events()
  Mock.now = Mock.now + Config.defaultCooldown
  Mock.fire(1, "cnr:events", "chat")
  return Mock.chat[#Mock.chat].text
end

-- pusty serwer i sami stojący: nic
Mock.run(pause * 3)
local p = Mock.join(1, "civ")
p.movedAt = Mock.now - Config.police.afk
Mock.run(pause * 2)
assert(#log == 0 and CnR.online().total == 0)
p.role = nil
p.movedAt = Mock.now
assert(CnR.online().total == 0, "bez roli się nie liczy")
p.role = "civ"

wait(pause - 2000)
assert(#log == 0, "najpierw przerwa")
assert(events() == CnR.t("pl", "events_next", 1))
wait(3000)
assert(#log == 1 and log[1] ~= "c", "c nie pasuje")
assert(events() == CnR.t("pl", "events_now", "activity_" .. log[1], 2))
Mock.now = Mock.now + Config.defaultCooldown
Mock.fire(1, "cnr:events", "menu")
local ui = Mock.last(1, "cnr:ui")
assert(ui[1] == "events" and ui[2].kind == log[1] and ui[2].ms > 0)
wait(pause * 3)
assert(#log == 1, "tylko jedno naraz")

for i = 2, 20 do
  running = nil
  wait(pause - 2000)
  assert(#log == i - 1, "przerwa po zdarzeniu")
  wait(4000)
  assert(#log == i and log[i] ~= log[i - 1], "nie to samo dwa razy")
end

-- jedyne pasujące może się powtórzyć
running, fits.b = nil, false
wait(pause + 2000)
running = nil
wait(pause + 2000)
assert(log[#log] == "a" and log[#log - 1] == "a")

-- start się nie udał: bierze inne, także poprzednie
running, fits.b, refuses.b = nil, true, true
wait(pause + 2000)
assert(log[#log] == "a")

-- zaproszenie bez odpowiedzi: od razu co innego
running, refuses.b = nil, false
wait(pause + 2000)
assert(log[#log] == "b")
running = nil
CnR.skipActivity()
wait(2000)
assert(log[#log] == "a", "od razu inne")

-- premia za frekwencję: do freePlayers bez zmian, potem po perPlayer, z limitem
local cfg = Config.director
for id = 2, cfg.freePlayers do Mock.join(id, "civ") end
assert(CnR.crowd() == 1)
Mock.join(20, "cop")
assert(CnR.crowd() == 1 + cfg.perPlayer)
for id = 21, 60 do Mock.join(id, "med") end
assert(CnR.crowd() == 1 + cfg.maxBonus)

-- każda aktywność ma nazwę dla /events
for _, file in ipairs({ "work", "waves", "race", "hill", "manhunt" }) do
  for kind in assert(io.open("resources/cnr/server/" .. file .. ".lua")):read("a"):gmatch('addActivity%("(%w+)"') do
    assert(CnR.t("pl", "activity_" .. kind) ~= "activity_" .. kind, kind)
  end
end
