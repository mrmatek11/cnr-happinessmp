-- Brzegi redzone u klienta: koło, odliczanie i sprzątanie po zatrzymaniu zasobu.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_redzone", "client/main", "client/ui", "client/redzone")
local cfg = Config.redzone
local function count(name) return Client.count(Client.calls, "Game." .. name) end
Mock.builtin("scriptInit")
Mock.run(1000)
assert(count("AddBlipForRadius") == 0 and count("AddBlipForCoord") == 0, "przed spawnem bez znaczników")
local c = Config.places[cfg.places[1]]
Client.ready()
CnR.spawned = true
Mock.run(1000)
assert(count("AddBlipForRadius") == #cfg.always and count("AddBlipForCoord") == #cfg.always, "stałe strefy")
local left = cfg.broadcast
-- nowa strefa: koło powstaje, wejście do środka ustawia odliczanie
Mock.fire(0, "cnr:redzone", c.x, c.y, c.z, cfg.radius, left, true)
assert(count("AddBlipForRadius") == #cfg.always + 1 and Client.shown("timer").key == "redzone" and Client.shown("timer").ms == left)
-- ta sama strefa bez wejścia: odliczanie zdejmowane, koło zostaje
Mock.fire(0, "cnr:redzone", c.x, c.y, c.z, cfg.radius, left, false)
assert(count("AddBlipForRadius") == #cfg.always + 1 and Client.shown("timer").ms == 0)
-- przeniesienie strefy: stare koło znika, powstaje nowe
Mock.fire(0, "cnr:redzone", c.x + 1.0, c.y, c.z, cfg.radius, left, true)
assert(count("AddBlipForRadius") == #cfg.always + 2 and count("RemoveBlip") == 2 and Client.shown("timer").ms == left)
-- msLeft == 0 chowa koło i czyści odliczanie
Mock.fire(0, "cnr:redzone", c.x + 1.0, c.y, c.z, cfg.radius, 0, true)
assert(count("AddBlipForRadius") == #cfg.always + 2 and count("RemoveBlip") == 4 and Client.shown("timer").ms == 0)
-- zatrzymanie zasobu: usuwa ruchome koło i wszystkie stałe blipy
Mock.fire(0, "cnr:redzone", c.x, c.y, c.z, cfg.radius, left, true)
Mock.builtin("resourceStop", "cnr")
assert(count("RemoveBlip") == 6 + 3 * #cfg.always and count("AddBlipForRadius") == #cfg.always + 3)
assert(count("AddBlipForGangTerritory") == count("AddBlipForRadius"), "pole także na dużą mapę")
do -- gra chce lewego górnego rogu, szerokości i wysokości; dwa narożniki dawały prostokąt na pół mapy
  local p, found = cfg.always[1], false
  for _, call in ipairs(Client.calls) do
    local a = call.args
    if call.name == "Game.AddBlipForGangTerritory" and a[1] == p.x - p.radius then
      found = a[2] == p.y + p.radius and a[3] == 2 * p.radius and a[4] == 2 * p.radius
    end
  end
  assert(found, "pole ma rozmiar strefy")
end
assert(count("ChangeBlipColour") == 2 * count("AddBlipForRadius"), "każde pole strefy ma kolor")
