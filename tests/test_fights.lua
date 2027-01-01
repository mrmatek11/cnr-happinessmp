-- Zabójstwa i zgony w tabeli graczy: jedna śmierć to jedno zabójstwo, także przy strzałach do leżącego.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_police", "shared/text_medic",
  "shared/text_party", "server/core", "server/data", "server/director", "server/police", "server/medic", "server/party")
function CnR.bonus() return 1 end
local cop, civ = Mock.join(1, "cop", 0.0), Mock.join(2, "civ", 5.0)
local function hit(by, target)
  Mock.source = by.id
  Mock.builtin("playerDamage", target.id, 7, 0, false, 0)
  Mock.source = nil
end
local function score(p)
  local f = CnR.fights(p)
  return f.kills .. "/" .. f.deaths
end
assert(score(cop) == "0/0")

-- poszukiwany z listem gończym: po śmierci dalej można do niego strzelać
CnR.runner, civ.stars = civ, Config.hunt and Config.hunt.stars or 5
hit(cop, civ)
CnR.setDead(civ, true)
hit(cop, civ)
hit(cop, civ)
assert(score(cop) == "1/0" and score(civ) == "0/1", score(cop) .. " " .. score(civ))

-- śmierć bez zabójcy liczy się tylko jako zgon, a następne zabójstwo znowu się liczy
CnR.setDead(civ, false)
CnR.runner = nil
Mock.now = Mock.now + Config.wanted.killWindow + 1
civ.hitBy = nil
CnR.setDead(civ, true)
assert(score(cop) == "1/0" and score(civ) == "0/2")
CnR.setDead(civ, false)
hit(civ, cop)
CnR.setDead(cop, true)
assert(score(civ) == "1/2" and score(cop) == "1/1")
Mock.run(5000)
local row = Mock.ui(1, "players")[2]
assert(row.kills == 1 and row.deaths == 2 and row.runs == 0)
