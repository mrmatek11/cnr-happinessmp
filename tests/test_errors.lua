-- Błąd u gracza nie może zabić pętli ani zniknąć bez śladu.
if DEFS then
  dofile(ROOT .. "/tests/mock_client.lua")
  Client.reset()
  Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "client/main", "client/ui")
  Client.errorsAllowed = true
  local laps, good, pressed = 0, 0, 0
  CnR.loop(function()
    while true do
      laps = laps + 1
      if laps == 3 then error("raz") end
      Thread.Pause(100)
    end
  end)
  CnR.addAction(function() good = good + 1; error("zła podpowiedź") end)
  CnR.addAction(function() return { text = "Otwórz", run = function() pressed = pressed + 1; error("zły klawisz") end } end)
  CnR.hear("cnr:zly", function() error("złe zdarzenie") end)
  CnR.command("/zla", function() error("zła komenda") end)

  Mock.builtin("scriptInit")
  Client.ready()
  CnR.spawned = true
  Mock.run(3000)
  assert(laps > 10, "pętla nie ruszyła po błędzie: " .. laps)
  assert(good > 5 and Client.shown("prompt").text == "Otwórz", "zła podpowiedź zabrała klawisz innym")
  Client.key = Config.keys.use.id
  Mock.run(200)
  Client.key = Config.keys.use.id
  Mock.run(200)
  assert(pressed == 2, "klawisz działa dalej po błędzie: " .. pressed)
  Mock.fire(0, "cnr:zly")
  Mock.builtin("chatCommand", "/zla")
  Client.fromPage("error", "ui: {FF0000}\nzażółć")

  local n = Client.count(Client.sent, "cnr:error")
  assert(n == 6, "każdy błąd raz: " .. n)
  for i = 1, 2 * Config.errors.max do CnR.report("inny " .. i) end
  assert(Client.count(Client.sent, "cnr:error") == Config.errors.max, "limit zgłoszeń")
  for _, e in ipairs(Client.sent) do
    if e.name == "cnr:error" then assert(#e.args[1] <= Config.errors.length and not e.args[1]:find("[^\32-\126]"), e.args[1]) end
  end
end

-- serwer zapisuje zgłoszenie, także od niezalogowanego, i nie daje się zasypać
dofile(ROOT .. "/tests/mock.lua")
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_admin",
  "server/core", "server/sha256", "server/data", "server/account")
local lines = {}
Console.Log = function(text) if text:find("BLAD U GRACZA", 1, true) then lines[#lines + 1] = text end end
Mock.fire(1, "cnr:join", "rs", "pl")
for i = 1, 3 * Config.errors.max do
  Mock.now = Mock.now + 100
  Mock.fire(1, "cnr:error", "client/x.lua:" .. i .. ": {FF0000}bum")
end
Mock.now = Mock.now + 100
assert(#lines == Config.errors.max and lines[1]:find("client/x.lua:1: FF0000bum", 1, true), lines[1])
