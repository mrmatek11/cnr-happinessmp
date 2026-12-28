dofile(ROOT .. "/resources/cnr/shared/config.lua")
dofile(ROOT .. "/resources/cnr/shared/locale.lua")
dofile(ROOT .. "/resources/cnr/server/core.lua")
dofile(ROOT .. "/resources/cnr/server/probe.lua")

local function step(ms) Mock.now = Mock.now + ms end
local function revive(source, target)
  step(1500)
  local before = #Mock.sent
  Mock.fire(source, "cnr:med:revive", target)
  return #Mock.sent > before
end

for id = 1, 3 do
  Mock.fire(id, "cnr:join", "rs" .. id, "pl")
end
Mock.fire(1, "cnr:pos", 0.0, 0.0, 0.0, true)
Mock.fire(2, "cnr:pos", 1.0, 0.0, 0.0, true)
Mock.fire(3, "cnr:pos", 50.0, 0.0, 0.0, true)

assert(not revive(1, 2), "żywego nie podnosimy")
Mock.fire(2, "cnr:med:down")
assert(CnR.players[2].dead)
assert(#Mock.chat >= 3, "wszyscy dostają wezwanie")
assert(not revive(3, 2), "za daleko")
assert(not revive(2, 2), "nie siebie")
assert(not revive(1, 99), "nie ma takiego gracza")
assert(not revive(1, "2"), "zły typ")

Mock.fire(1, "cnr:pos", 0.0, 0.0, 0.0, true)
Mock.fire(2, "cnr:pos", 1.0, 0.0, 0.0, true)
assert(revive(1, 2), "blisko i ranny: podnosimy")
local last = Mock.sent[#Mock.sent]
assert(last.name == "cnr:med:revived" and last.id == 2)
assert(CnR.players[2].dead, "ranny, dopóki klient nie potwierdzi, że wstał")
Mock.fire(2, "cnr:med:up")
assert(not CnR.players[2].dead)

Mock.fire(1, "cnr:med:down")
Mock.fire(2, "cnr:med:down")
assert(not revive(1, 2), "ranny nie podnosi innych")

-- druga śmierć zaraz po pierwszej: stan się zmienia, ale czat nie jest zalewany
step(5000)
Mock.fire(3, "cnr:med:down")
local lines = #Mock.chat
step(600); Mock.fire(3, "cnr:med:up")
step(600); Mock.fire(3, "cnr:med:down")
assert(CnR.players[3].dead and #Mock.chat == lines)

-- nick nie może wstrzyknąć kolorów do czatu innych
Player.GetName = function() return "{FF0000}[ADMIN]" end
Mock.fire(4, "cnr:join", "rs4", "pl")
assert(CnR.players[4].name == "FF0000[ADMIN]")
