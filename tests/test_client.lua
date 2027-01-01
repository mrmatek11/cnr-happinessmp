-- client/main.lua i client/dev.lua na udawanym API (tests/mock_client.lua).
dofile(ROOT .. "/tests/mock_client.lua")

local me
local function fresh(dev)
  Client.reset()
  me = { x = 0.0, y = 0.0, z = 0.0, heading = 0.0, health = 200, dead = false, model = 0, canRise = true }
  local n = Client.natives
  n.IsCharModel = function(_, model) return me.model == model end
  n.ChangePlayerModel = function(_, model) me.model = model end
  n.ResurrectNetworkPlayer = function(_, x, y, z, heading)
    me.x, me.y, me.z, me.heading = x, y, z, heading
    if me.canRise then me.dead = false end
  end
  n.SetCharHealth = function(_, health) me.health, me.dead = health, health < 100 or (me.dead and not me.canRise) end
  n.GetCharHealth = function() return me.health end
  n.IsPlayerDead = function() return me.dead end
  n.IsCharDead = function() return me.dead end
  n.GetCharCoordinates = function() return me.x, me.y, me.z end
  Mock.load("shared/config")
  Config.dev = dev
  Mock.load("shared/util", "shared/locale", "shared/text_dev", "client/main", "client/dev")
end

local function command(text) Mock.builtin("chatCommand", text) end
local function sent(name) return Client.count(Client.sent, name) end
local function called(name) return Client.count(Client.calls, "Game." .. name) end
local function lastChat() return Client.chat[#Client.chat] end

-- Brak modelu w archiwum i brak odpowiedzi po RequestModel.
fresh(false)
Client.natives.IsModelInCdimage = function(hash) return hash == Game.GetHashKey(Config.fallbackModel) end
Mock.builtin("sessionInit")
Mock.run(200)
assert(CnR.spawned and me.model == Game.GetHashKey(Config.fallbackModel))
assert(called("RequestModel") == 1 and Client.log[1]:find(Config.spawn.model, 1, true))
fresh(false)
Client.natives.HasModelLoaded = function() return false end
Mock.builtin("sessionInit")
Mock.run(Config.modelTimeout * 2 + 300)
assert(CnR.spawned and called("ChangePlayerModel") == 0 and called("MarkModelAsNoLongerNeeded") == 2)
assert(called("SetDeadPedsDropWeapons") == 1, "broń po zabitych wywala grę hosta")

-- Strona dostaje aktualne nazwy klawiszy.
fresh(false)
Config.keys.menu.name, Config.keys.use.name, Config.keys.tasks.name = "F6", "F7", "F8"
Mock.load("client/ui")
Mock.builtin("scriptInit")
Client.ready()
command("/lang pl"); assert(Client.shown("texts").lang == "pl", "komenda zmienia też stronę")
command("/lang en"); assert(Client.shown("texts").lang == "en")
command("/lang pl")
local catalog = Client.shown("catalog")
assert(catalog.menuKey == "F6" and catalog.useKey == "F7" and catalog.tasksKey == "F8" and catalog.padMenuKey == Config.pad.menuName)
-- pad: przytrzymany Select otwiera menu raz, krzyżak powtarza, A nie
CnR.logged, CnR.spawned = true, true
local down, seen = {}, 0
Client.natives.IsButtonPressed = function(_, button) return down[button] or false end
Client.natives.IsUsingController = function() return true end
local function keysFor(button, ms)
  down[button] = true; Mock.run(ms); down[button] = nil; Mock.run(50)
  local total = Client.count(Client.page, "pad")
  seen, total = total, total - seen
  return total
end
assert(keysFor(16, 100) == 0 and not CnR.menu, "bez menu pad nic nie wysyła")
keysFor(Config.pad.menu, Config.pad.hold - 100)
assert(not CnR.menu, "krótki Select to kamera")
keysFor(Config.pad.menu, Config.pad.hold + 200)
assert(CnR.menu == "main" and Client.shown("open").pad)
assert(keysFor(9, 100) == 1 and keysFor(16, 2000) == 1, "jedno naciśnięcie, jeden klawisz")
assert(keysFor(9, Config.pad.delay + Config.pad.step * 3 + 50) >= 3, "krzyżak powtarza")
CnR.closeMenu()
assert(Client.count(Client.calls, "Game.SetPlayerControlForTextChat") == 0, "menu nie rusza sterowania postacią")
-- podpowiedź menu na HUD zna pada, także gdy nie ma akcji; zmiana na klawiaturę wysyła ją jeszcze raz
assert(Client.shown("prompt").pad == true and not Client.shown("prompt").text)
Client.natives.IsUsingController = function() return false end
Mock.run(300)
assert(Client.shown("prompt").pad == false and Client.shown("prompt").key == "F7")
-- panel zadań: klawisz działa tylko przy zamkniętym menu i czacie, po przeładowaniu strony się nie powtarza
local function toggles() Client.key = Config.keys.tasks.id; Mock.run(50); Client.key = nil; return Client.count(Client.page, "tasks") end
assert(toggles() == 1)
Client.natives.IsButtonPressed = nil
Chat.IsInputActive = function() return true end
assert(toggles() == 1, "pisanie na czacie")
Chat.IsInputActive = nil
CnR.openMenu("main")
assert(toggles() == 1, "otwarte menu")
CnR.closeMenu()
command("/tasks")
assert(Client.count(Client.page, "tasks") == 2)
Client.ready()
assert(Client.count(Client.page, "tasks") == 2)
local uses, enabled = 0, true
CnR.addAction(function()
  if enabled then return { text = "test", run = function() uses = uses + 1 end } end
end)
for _, arrest in ipairs({ true, false }) do
  CnR.openMenu("main")
  if arrest then CnR.timer("arrest", 2000) else me.dead = true end
  Mock.run(300)
  command("/menu")
  command("/tasks")
  Client.key = Config.keys.use.id
  Mock.run(50)
  assert(not CnR.menu and toggles() == 2 and uses == 0)
  CnR.timer("arrest", 0)
  me.dead = false
end
Mock.run(300)
Client.key = Config.keys.use.id
Mock.run(50)
assert(uses == 1)
enabled = false
do
  Mock.fire(0, "cnr:state", "cop", 100, 250, 2, 3, 40, 1, 0)
  local sent = Client.count(Client.page, "state")
  Mock.fire(0, "cnr:state", "cop", 100, 250, 2, 3, 40, 1, 0)
  assert(Client.count(Client.page, "state") == sent, "powtórka nie odświeża strony")
  Mock.fire(0, "cnr:state", "cop", 100, 250, 2, 3, 40, 1, 5)
  assert(Client.shown("state").rankXp == 5)
  for _, name in ipairs({ "invite", "ganginvite" }) do
    Mock.fire(0, "cnr:ui", name, { name = "Marek", ms = 1000 })
  end
  Mock.run(300)
  Client.ready()
  assert(Client.count(Client.page, "state") == sent + 2, "przeładowanie odtwarza stan")
  assert(Client.shown("invite").ms == 700 and Client.shown("ganginvite").ms == 700)
  Mock.run(800)
  Client.ready()
  assert(Client.count(Client.page, "invite") == 2 and Client.count(Client.page, "ganginvite") == 2,
    "przeładowanie nie wznawia wygasłych zaproszeń")
end
-- tabela graczy: tylko dopóki klawisz jest trzymany, nie w menu ani na czacie
local held
Client.natives.IsGameKeyboardKeyPressed = function(key) return held == key end
local function shows(key) held = key; Mock.run(50); return (Client.shown("board") or {}).on or false end
assert(catalog.boardKey == "Z" and shows(Config.keys.board.id) and not shows(nil), "trzymany i puszczony")
Chat.IsInputActive = function() return true end
assert(not shows(Config.keys.board.id), "pisanie litery na czacie")
Chat.IsInputActive = nil
assert(shows(Config.keys.board.id))
CnR.openMenu("main")
assert(not shows(Config.keys.board.id), "menu chowa tabelę")
CnR.closeMenu()
shows(nil)
Client.natives.IsGameKeyboardKeyPressed = nil
CnR.logged = nil

for _, mode in ipairs({ "achievements", "top" }) do
  command("/" .. mode)
  local _, last = sent("cnr:achievements")
  assert(last.args[1] == mode)
end

-- sam mock: liczba, nil i typ argumentu
fresh(true)
assert(not pcall(Game.RemoveBlip), "brak argumentu")
assert(not pcall(Game.RemoveBlip, nil), "nil")
assert(not pcall(Game.RemoveBlip, 1.0), "float zamiast integer")
assert(not pcall(Game.SetBlipCoordinates, 1, 1, 2.0, 3.0), "integer zamiast float")

-- wejście: pozycje dopiero po spawnie
Mock.builtin("scriptInit")
Mock.run(3000)
local n, join = sent("cnr:join")
assert(n == 1 and join.args[1] == "7" and join.args[2] == Config.lang)
assert(Client.said(CnR.t(CnR.lang, "welcome")) and not Client.said("Rockstar ID"))
assert(sent("cnr:pos") == 0, "pozycja przed spawnem")

Mock.builtin("sessionInit")
Mock.run(3000)
local s = Config.spawn
assert(CnR.spawned and called("ResurrectNetworkPlayer") == 1)
assert(me.x == s.x and me.y == s.y and me.z == s.z and me.heading == s.heading, "spawn nie w Config.spawn")
assert(me.model == Game.GetHashKey(s.model), "model po spawnie")
local positions, pos = sent("cnr:pos")
assert(positions > 0 and pos.args[1] == s.x and pos.args[2] == s.y and pos.args[3] == s.z and pos.args[4] == true)

-- dziennik śmierci: trzy zakończenia
local function die()
  me.dead, me.health = true, 0
  Mock.run(1000)
end
local controls = called("SetPlayerControlForNetwork")
CnR.raise(1.0, 2.0, 3.0, 0.0)
local control = Client.calls[#Client.calls]
assert(called("SetPlayerControlForNetwork") == controls + 1 and control.args[2] == true, "po wstaniu gracz ma sterowanie")
local OK, SELF, STUCK = "OK: podniesiony przez skrypt", "gra odrodzila sama", "BLAD: ResurrectNetworkPlayer"

die()
assert(Client.said("smierc wykryta"))
CnR.raise(1.0, 2.0, 3.0, 0.0)
Mock.run(1000)
assert(Client.said(OK) and not Client.said(SELF) and not Client.said(STUCK))

Client.chat = {}
die()
me.dead, me.health = false, 200
Mock.run(1000)
assert(Client.said(SELF) and not Client.said(OK) and not Client.said(STUCK))

Client.chat = {}
die()
Mock.run(15000)
assert(Client.said("nadal lezy") and not Client.said(STUCK), "bez podnoszenia to nie błąd")
me.canRise = false
CnR.raise(1.0, 2.0, 3.0, 0.0)
Mock.run(15000)
assert(Client.said(STUCK) and not Client.said(OK) and not Client.said(SELF))
me.canRise, me.dead, me.health = true, false, 200
Mock.run(1000)

-- komendy testowe
Client.chat = {}
command("/kill")
Mock.run(1000)
assert(me.health < 100 and Client.said("smierc wykryta"), "/kill zabija")
command("/self")
local selfs, last = sent("cnr:dev:self")
assert(selfs == 1 and #last.args == 0)
me.dead, me.health = false, 200
command("/id")
assert(Client.said("ID 1, RockstarID 7"))
local raises = called("ResurrectNetworkPlayer")
command("/spawn")
Mock.run(1000)
assert(called("ResurrectNetworkPlayer") == raises + 1)

me.x, me.y, me.z = -12.34, 56.78, 9.0
command("/mark clothes")
local line = assert(Client.log[#Client.log]:match("^%[TEST%] (.*)$"))
local chunk = assert(load("return {" .. line .. "}", "mark", "t", {}), "linia /mark to nie Lua: " .. line)
local place = chunk()[1]
assert(place.kind == "clothes" and place.x == -12.3 and place.y == 56.8 and place.z == 9.0, line)

-- znaczniki: tworzy raz, potem przesuwa
CnR.marker("job", 1, 2, 3, 5, true)
local _, added = called("AddBlipForCoord")
assert(called("AddBlipForCoord") == 1 and added.args[1] == 1.0 and called("ChangeBlipSprite") == 1
  and called("SetRoute") == 1)
CnR.marker("job", 4, 5, 6, 5, true)
local moved, move = called("SetBlipCoordinates")
assert(called("AddBlipForCoord") == 1 and moved == 1 and move.args[2] == 4.0 and move.args[4] == 6.0)
local blip = move.args[1]
CnR.unmark("job")
local removed, remove = called("RemoveBlip")
assert(removed == 1 and remove.args[1] == blip)
CnR.unmark("job")
assert(called("RemoveBlip") == 1, "drugie unmark nic nie robi")
CnR.marker("job", 1, 2, 3, 5)
assert(called("AddBlipForCoord") == 2 and called("SetRoute") == 1, "po unmark od nowa, bez trasy")

Mock.fire(0, "cnr:state", "cop", 100, 250, 2, 3, 40, 1, 0)
local st = CnR.state
assert(st.role == "cop" and st.money == 100 and st.xp == 250 and st.level == 2 and st.stars == 3 and st.loot == 40)

-- język
command("/lang de")
assert(lastChat() == CnR.t(CnR.lang, "lang_usage") and sent("cnr:lang") == 0)
command("/nic")
assert(lastChat() == CnR.t(CnR.lang, "unknown_command"))
command("/lang en")
local langs, lang = sent("cnr:lang")
assert(langs == 1 and lang.args[1] == "en" and CnR.lang == "en" and lastChat() == CnR.t("en", "lang_set"))
command("/nic")
assert(lastChat() == CnR.t("en", "unknown_command"))

-- bez Config.dev nie ma komend testowych ani dziennika
fresh(false)
Mock.builtin("scriptInit")
Mock.builtin("sessionInit")
Mock.run(1000)
die()
for _, text in ipairs { "/kill", "/self", "/id", "/spawn", "/obj x", "/tag 6" } do
  command(text)
  assert(lastChat() == CnR.t(CnR.lang, "unknown_command"), text .. " działa bez Config.dev")
end
assert(sent("cnr:dev:self") == 0 and not Client.said("[TEST]") and #Client.log == 0)

-- dym: wszystkie pliki klienta z meta.xml, start i dziesięć sekund
Client.reset()
local meta = assert(io.open(ROOT .. "/resources/cnr/meta.xml", "rb"))
for kind, src in meta:read("a"):gmatch('<script type="(%a+)" src="([^"]+)"') do
  if kind ~= "server" then
    local f = io.open(ROOT .. "/resources/cnr/" .. src, "rb")
    if f then
      f:close()
      dofile(ROOT .. "/resources/cnr/" .. src)
    else
      print("     test_client: pomijam brakujący " .. src)
    end
  end
end
meta:close()
Mock.builtin("scriptInit")
Mock.builtin("sessionInit")
Mock.run(10000)
assert(CnR.spawned)

-- administracja: komendy, wyciszenie na czacie
do
  Mock.builtin("webUIReady", 78) -- czat
  local lines, calls = #Client.chat, #Client.sent
  command("/admin car adder")
  command("/admin car")
  assert(#Client.chat == lines and #Client.sent == calls)
  Mock.fire(0, "cnr:ui", "admin", { players = {}, bans = {} })
  for _, cmd in ipairs({ "/admin car", "/admin car xyz", "/admin car comet 2" }) do
    command(cmd)
    local list = table.concat(Client.chat, " ", lines + 1)
    for key in pairs(Config.cars) do assert(list:find("%f[%w_]" .. key .. "%f[^%w_]"), key) end
    lines = #Client.chat
    assert(#Client.sent == calls)
  end
  command("/admin car ADDER")
  local sent = Client.sent[#Client.sent]
  assert(sent.name == "cnr:test" and table.concat(sent.args, "|") == "car|1|adder|0")
end
command("/admin ban Troll 7 za dużo krzyku")
local call = Client.sent[#Client.sent]
assert(call.name == "cnr:admin" and table.concat(call.args, "|") == "ban|Troll|7|za dużo krzyku")
command("/admin kick 3")
assert(table.concat(Client.sent[#Client.sent].args, "|") == "kick|3|0|")
local before = #Client.sent
command("/admin") command("/admin ban Troll dużo") command("/password jedno")
assert(#Client.sent == before)
command("/password stare nowe")
assert(table.concat(Client.sent[#Client.sent].args, "|") == "stare|nowe")
local function says(text)
  Mock.canceled = false
  Mock.builtin("chatSubmit", text)
  return not Mock.canceled
end
assert(says("hej"))

-- Po upływie limitu stara prośba nie może już dać broni ani postawić auta.
local shots, cars = called("GiveWeaponToChar"), called("CreateCar")
Client.natives.HasModelLoaded = function() return false end
Mock.fire(0, "cnr:weapon:give", Config.weapons.pistol.id, Config.weapons.pistol.ammo)
Mock.fire(0, "cnr:car:spawn", Config.cars.comet.model, -1)
Mock.run(Config.modelTimeout + 300)
Client.natives.HasModelLoaded = nil
Mock.run(200)
assert(called("GiveWeaponToChar") == shots and called("CreateCar") == cars)

-- Ubrania: brak wariantu 1, jedna część bez wyboru, reszta bez plików.
Client.ready()
command("/heist")
assert(Client.sent[#Client.sent].name == "cnr:heist")
for _, stage in ipairs({ "vault", "delivery" }) do
  local place = Config.places[1]
  Mock.fire(0, "cnr:job", stage, place.x, place.y, place.z, Config.heist.delivery)
  assert(Client.shown("job").kind == stage and Client.shown("timer").key == stage)
  assert(Client.shown("toast").text == CnR.t(CnR.lang, "job_new_vault"), "powiadomienie tylko przy pierwszym etapie")
end
Mock.fire(0, "cnr:job", "", 0, 0, 0)
assert(not Client.shown("job").kind and Client.shown("timer").ms == 0)
local draw, texture = 0, 0
local natives = Client.natives
natives.GetNumberOfCharDrawableVariations = function(_, c) return c == 2 and 2 or c == 3 and 1 or 0 end
natives.GetNumberOfCharTextureVariations = function(_, c, d) return d == 0 and 1 or d == 2 and 2 or 0 end
natives.GetCharDrawableVariation = function() return draw end
natives.GetCharTextureVariation = function() return texture end
natives.SetCharComponentVariation = function(char, c, d, t)
  assert(char == 1 and c == 2 and d ~= 1)
  draw, texture = d, t
end
Mock.fire(0, "cnr:state", "civ", 100, 0, 1, 0, 0, 0, 0)
local loaded = false
natives.HasModelLoaded = function() return loaded end
local armed = called("GiveWeaponToChar")
Mock.fire(0, "cnr:role", "civ", Config.skins.civ[1].model, "2:15:25,9:1:1")
Mock.fire(0, "cnr:weapon:give", Config.weapons.uzi.id, Config.weapons.uzi.ammo)
Mock.run(100)
assert(draw == 0 and called("GiveWeaponToChar") == armed)
loaded = true
natives.GiveWeaponToChar = function() assert(draw == 2 and texture == 1, "ubrania przed bronią") end
Mock.run(100)
assert(called("GiveWeaponToChar") > armed)
natives.GiveWeaponToChar = nil
assert(draw == 2 and texture == 1 and #Client.shown("look").parts == 1)
CnR.openMenu("clothes")
Client.fromPage("look", "drawable", 2, 1)
assert(draw == 0 and texture == 0)
CnR.closeMenu()
assert(draw == 2 and texture == 1)
Client.fromPage("look", "texture", 2, -1)
assert(texture == 0)
Client.fromPage("look", "cancel")
assert(texture == 1)
command("/look 2 1 0")
assert(draw == 2 and Client.shown("toast").text == CnR.t(CnR.lang, "look_usage"))
command("/look 2 0 0")
assert(draw == 0 and sent("cnr:look") == 0)
command("/look save")
local purchases, purchase = sent("cnr:look")
assert(purchases == 1 and #purchase.args == 1 and purchase.args[1] == "2:0:0")
assert(draw == 2 and texture == 1, "bez potwierdzenia wraca zapisany wygląd")
Mock.fire(0, "cnr:look:saved", purchase.args[1])
assert(draw == 0 and texture == 0)
draw = 2
Mock.fire(0, "cnr:med:hospital", 1, 2, 3, 0)
Mock.run(600)
assert(draw == 0)
Mock.fire(0, "cnr:mute", 600000)
assert(not says("hej") and says("/help"))
Mock.fire(0, "cnr:mute", 0)
assert(says("hej"))

-- /place czeka na zgodę serwera, przenosi raz i puszcza dopiero na gruncie.
fresh(true)
Mock.load("client/places")
command("/place 1")
assert(sent("cnr:place") == 1)
local ground = false
Client.natives.GetGroundZFor3dCoord = function() return ground, Config.places[1].z end
local frozen
Client.natives.FreezeCharPosition = function(_, on) frozen = on end
Mock.fire(0, "cnr:place:load", 1)
assert(sent("cnr:place:ready") == 1 and called("SetCharCoordinates") == 0)
Mock.fire(0, "cnr:place:go", 1)
Mock.fire(0, "cnr:place:go", 1)
Mock.run(500)
assert(called("SetCharCoordinates") == 1 and frozen == true, "czeka na grunt")
ground = true
Mock.run(200)
assert(frozen == false)
ground = false
Mock.fire(0, "cnr:place:load", 1)
Mock.fire(0, "cnr:place:go", 1)
Mock.run(Config.placeEdit.loadTime + 200)
assert(frozen == false and lastChat() == CnR.t(CnR.lang, "places_timeout"), "bez gruntu też puszcza")
ground = true
Client.natives.DoesVehicleExist = function() return true end
Client.natives.IsCharInAnyCar = function() return true end
Mock.fire(0, "cnr:place:load", 2)
Mock.run(100)
Mock.fire(0, "cnr:place:go", 2)
Mock.run(200)
assert(called("SetCarCoordinates") == 1 and called("SetCarOnGroundProperly") == 1)

-- panel testowy: znaczniki na mapie, teleport po wczytaniu terenu, punkt z mapy przez drogę
fresh(true)
Mock.load("client/places")
Client.natives.GetCharHeading = function() return -90.0 end
command("/test stars 3 5")
local tests, asked = sent("cnr:test")
assert(tests == 1 and asked.args[1] == "stars" and asked.args[2] == 5 and asked.args[3] == "3" and asked.args[4] == 270.0)
Mock.fire(0, "cnr:ui", "test", { marks = { { id = 4, text = "a", x = 1, y = 2, z = 3 }, { id = 9, text = "b", x = 5, y = 2, z = 3 } } })
assert(called("AddBlipForCoord") == 2)
Mock.fire(0, "cnr:ui", "test", { marks = { { id = 9, text = "b", x = 5, y = 2, z = 3 } } })
assert(called("AddBlipForCoord") == 2 and called("RemoveBlip") == 1)
Client.natives.GetGroundZFor3dCoord = function() return true, 3.0 end
Mock.fire(0, "cnr:test:go", 1, 2, 3, -1)
assert(called("SetCharCoordinates") == 0, "bez prośby nie przenosi")
Mock.fire(0, "cnr:test:load", 1, 2, 3)
Mock.run(100)
assert(sent("cnr:test:ready") == 1)
Mock.fire(0, "cnr:test:go", 1, 2, 3, 90)
assert(called("SetCharCoordinates") == 1 and called("SetCharHeading") == 1)
Client.natives.DoesBlipExist = function() return false end
command("/test waypoint")
assert(lastChat() == CnR.t(CnR.lang, "test_no_waypoint"))
Client.natives.DoesBlipExist = function() return true end
Client.natives.GetBlipCoords = function() return 500.0, 600.0, 0.0 end
Client.natives.GetClosestCarNodeWithHeading = function() return true, 510.0, 600.0, 7.5, 0.0 end
command("/test waypoint")
Mock.run(300)
tests, asked = sent("cnr:test")
assert(asked.args[1] == "coords" and asked.args[3] == "510.00 600.00 8.50")
Mock.fire(0, "cnr:test:do", "god", true)
assert(called("SetPlayerInvincible") == 1)

-- zatrzymanie trybu zabiera znaczniki i przywołane auto
fresh(true)
CnR.addAction = CnR.addAction or function() end
Mock.load("client/work")
Client.natives.IsCharInCar = function() return false end
CnR.marker("a", 1, 2, 3, 1)
CnR.marker("b", 1, 2, 3, 1)
Mock.fire(0, "cnr:car:spawn", Config.cars.comet.model, -1)
Mock.run(500)
assert(called("CreateCar") == 1)
local gone = {}
Client.natives.DeleteCar = function(h) gone[h] = true end
Client.natives.DoesVehicleExist = function(h) return not gone[h] end
Client.natives.GetCarCoordinates = function() return 5.0, 6.0, 7.0 end
CnR.spawned = true
Mock.builtin("scriptInit")
local marks, rings, inCar = called("AddBlipForCoord"), called("DrawCheckpoint"), false
Client.natives.IsCharInCar = function() return inCar end
Mock.run(1000)
assert(called("AddBlipForCoord") == marks + 1 and called("DrawCheckpoint") > rings, "odebrane auto ma znacznik")
local removed = called("RemoveBlip")
inCar = true
Mock.run(1000)
assert(called("RemoveBlip") == removed + 1, "w aucie znacznik znika")
inCar = false
local blipsBefore = called("RemoveBlip")
Mock.builtin("resourceStop", "inny")
assert(called("RemoveBlip") == blipsBefore and called("DeleteCar") == 0)
Mock.builtin("resourceStop", "cnr")
assert(called("RemoveBlip") == blipsBefore + 2 and called("DeleteCar") == 1)

-- auto przywołane w bazie staje na pierwszym wolnym miejscu parkingu
fresh(true)
CnR.addAction = CnR.addAction or function() end
Mock.load("client/work")
local first, second = Config.parking[1], Config.parking[2]
Client.natives.IsAreaOccupied = function(x, y, _, u, v)
  assert(u - x > 4 and v - y > 4, "pełny obrys po obrocie")
  return math.abs((x + u) / 2 - first.x) < 0.01
end
me.x, me.y, me.z = Config.spawn.x, Config.spawn.y, Config.spawn.z
local put
Client.natives.CreateCar = function(_, x, y) put = { x = x, y = y } return 77 end
Mock.fire(0, "cnr:car:spawn", Config.cars.comet.model, -1)
Mock.run(500)
assert(put and put.x == second.x and put.y == second.y, "pierwsze wolne miejsce")
Client.natives.IsAreaOccupied, Client.natives.CreateCar = nil, nil

-- powiadomienia: bez strony wszystko na czat, ze stroną tylko rozmowy i listy
Client.chat = {}
Mock.fire(0, "cnr:say", "kupione", false)
assert(Client.said("kupione"))
Client.chat = {}
local shownToast
CnR.uiReady, CnR.ui = function() return true end, function(_, data) shownToast = data.text end
Mock.fire(0, "cnr:say", "kupione", false)
assert(shownToast == "kupione" and #Client.chat == 0)
shownToast = nil
Mock.fire(0, "cnr:say", "[Ekipa] hej", true)
assert(Client.said("hej") and not shownToast)
assert(CnR.onChat("party_chat") and CnR.onChat("help_work") and CnR.onChat("work_line") and not CnR.onChat("bank_done"))

-- Ekwipunek: tylko posiadana broń, w kolejności id; wybór broni sprawdza posiadanie.
fresh(false)
Mock.load("client/ui")
Mock.builtin("scriptInit")
Client.ready()
local owned = { [Config.weapons.bat.id] = 1, [Config.weapons.pistol.id] = 34 }
local heldId = Config.weapons.pistol.id
Client.natives.HasCharGotWeapon = function(_, id) return owned[id] ~= nil end
Client.natives.GetAmmoInCharWeapon = function(_, id) return owned[id] or 0 end
Client.natives.GetCurrentCharWeapon = function() return heldId ~= nil, heldId end
Client.natives.GetCharArmour = function() return 50 end
Client.natives.SetCurrentCharWeapon = function(char, id, force)
  assert(char == 1 and force == true)
  heldId = id
end
Client.fromPage("inventory")
local inv = Client.shown("inventory")
assert(inv.armour == 50 and #inv.weapons == 2, "tylko posiadana broń")
assert(inv.weapons[1].key == "bat" and inv.weapons[1].ammo == 1 and not inv.weapons[1].held)
assert(inv.weapons[2].key == "pistol" and inv.weapons[2].ammo == 34 and inv.weapons[2].held == true)
local sets = Client.count(Client.calls, "Game.SetCurrentCharWeapon")
Client.fromPage("hold", "sniper")
Client.fromPage("hold", "nie_ma")
assert(Client.count(Client.calls, "Game.SetCurrentCharWeapon") == sets, "bez broni nie przełącza")
Client.fromPage("hold", "bat")
assert(Client.count(Client.calls, "Game.SetCurrentCharWeapon") == sets + 1 and heldId == Config.weapons.bat.id)
assert(Client.shown("inventory").weapons[1].held == true and not Client.shown("inventory").weapons[2].held, "stan po zmianie")

-- Warsztat mechanika: postać ma model, warsztat obejmuje stanowisko, a nie środek bazy.
local workshop = Config.places[44]
assert(workshop.kind == "garage" and workshop.atBase and Config.npc.models[workshop.npc.kind])
assert(CnR.atWorkshop(workshop.npc) and not CnR.atWorkshop(Config.base), "mechanik przy warsztacie, nie w bazie")
