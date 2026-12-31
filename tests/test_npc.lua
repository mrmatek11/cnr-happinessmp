-- client/npc.lua na udawanym świecie: zbiory żywych pedów i aut.
dofile(ROOT .. "/tests/mock_client.lua")

local me, peds, cars, cams, loaded, weapon, aimed, menus, actions, pages, nextHandle

local function count(set)
  local n = 0
  for _ in pairs(set) do n = n + 1 end
  return n
end
local function only(set) local k, v = next(set); assert(k and not next(set, k)); return v, k end

local function fresh()
  Client.reset()
  me = { x = 5000.0, y = 0.0, z = 0.0, inCar = false, dead = false }
  peds, cars, cams, loaded, weapon, aimed, nextHandle = {}, {}, { active = false }, true, 0, nil, 100
  menus, actions, pages = {}, {}, {}
  local n = Client.natives
  local function handle() nextHandle = nextHandle + 1; return nextHandle end
  n.GetCharCoordinates = function(h)
    local p = peds[h] or me
    return p.x, p.y, p.z
  end
  n.IsCharInAnyCar = function() return me.inCar end
  n.IsPlayerDead = function() return me.dead end
  n.HasModelLoaded = function() return loaded end
  n.CreateChar = function(_, model, x, y, z, networked)
    assert(not networked)
    local h = handle()
    peds[h] = { model = model, x = x, y = y, z = z }
    return h
  end
  n.DeleteChar = function(h) assert(peds[h], "drugi raz kasowany ped"); peds[h] = nil; return 0 end
  n.DoesCharExist = function(h) return peds[h] ~= nil end
  n.TaskHandsUp = function(h, ms) peds[h].hands = ms end
  n.TaskStandStill = function(h) peds[h].hands = nil end
  n.TaskCower = function(h) peds[h].cower = true end
  n.SetCharHeading = function(h, heading) peds[h].heading = heading end
  n.GetCurrentCharWeapon = function() return true, weapon end
  n.IsPlayerFreeAimingAtChar = function(_, h) return h == aimed end
  n.CreateCar = function(model, x, y, z, networked)
    assert(not networked)
    local h = handle()
    cars[h] = { model = model, x = x, y = y, z = z }
    return h
  end
  n.DeleteCar = function(h) assert(cars[h]); cars[h] = nil; return 0 end
  n.DoesVehicleExist = function(h) return cars[h] ~= nil end
  n.ChangeCarColour = function(h, a) cars[h].colour = a end
  n.FreezeCarPosition = function(h, on) cars[h].frozen = on end
  n.GetClosestCarNodeWithHeading = function(x, y, z) return true, x + 8.0, y, z, 90.0 end
  n.CreateCam = function() local h = handle(); cams[h] = {}; return h end
  n.DestroyCam = function(h) assert(cams[h]); cams[h] = nil end
  n.SetCamPos = function(h, x, y) cams[h].x, cams[h].y = x, y end
  n.PointCamAtCoord = function(h, x, y, z) cams[h].tx, cams[h].ty, cams[h].tz = x, y, z end
  n.SetCamFov = function(h, fov) cams[h].fov = fov end
  n.ActivateScriptedCams = function(on) cams.active = on end

  Mock.load("shared/config", "shared/util", "shared/locale", "client/main")
  CnR.addTexts({ ui_talk = { pl = "Porozmawiaj: %s", en = "Talk: %s" }, ui_rob_hint = { pl = "celuj", en = "aim" },
    ui_rob_wanted = { pl = "Obrabuj: %s", en = "Rob: %s" }, hint_talk = { pl = "rozmowa", en = "talk" } })
  for kind in pairs(Config.npc.models) do CnR.addTexts({ ["place_" .. kind] = { pl = kind, en = kind } }) end
  CnR.addAction = function(fn) actions[#actions + 1] = fn end
  CnR.onPage = function(name, fn) pages[name] = fn end
  CnR.openMenu = function(name) menus[#menus + 1] = name; CnR.menu = name end
  CnR.ui = CnR.ui or function() end
  Mock.load("client/preview", "client/npc")
  Mock.builtin("scriptInit")
  CnR.spawned = true
  Mock.run(1000)
end

local function placeOf(kind)
  for id, p in ipairs(Config.places) do if p.kind == kind then return id, p end end
end
local function go(p, dx) me.x, me.y, me.z = p.x + (dx or 0.0), p.y, p.z; Mock.run(600) end
local function pedAt(p)
  local found, handle = nil, nil
  for h, ped in pairs(peds) do
    if ped.x == p.x and ped.y == p.y then assert(not found, "dwa pedy w jednym miejscu"); found, handle = ped, h end
  end
  return found, handle
end
local function sent(name) return Client.count(Client.sent, name) end
local function prompt() return actions[1]() end

-- znaczniki: każde miejsce ze sprite'em, krótki zasięg
fresh()
local shops = 0
for _, p in ipairs(Config.places) do if p.kind ~= "point" and p.kind ~= "yard" then shops = shops + 1 end end
assert(Client.count(Client.calls, "Game.AddBlipForCoord") == shops)
assert(Client.count(Client.calls, "Game.SetBlipAsShortRange") == shops)
assert(count(peds) == 0 and Client.count(Client.calls, "Game.DrawCheckpoint") == 0)

-- postacie się ruszają: animacje i telefon są w danych gry, a gra nie zaczyna tej samej w kółko
do
  local known = io.open(ROOT .. "/docs/ANIMACJE.md", "rb"):read("a")
  for kind, list in pairs(Config.npc.idles) do
    for _, a in ipairs(list) do
      local row = a == "phone" or known:match("| `" .. a[1]:gsub("%p", "%%%0") .. "` | ([^\n]+)")
      assert(row == true or row and (", " .. row):find(", " .. a[2] .. "[, ]"), kind .. ": nieznana animacja")
    end
  end
  local barId, bar = placeOf("bar")
  Client.natives.HaveAnimsLoaded = function() return true end
  go(bar)
  local n, call = Client.count(Client.calls, "Game.TaskPlayAnim")
  assert(barId and n == 1, "od razu jedna animacja")
  Mock.run(Config.npc.idle * 2 + 1000)
  assert(Client.count(Client.calls, "Game.TaskPlayAnim") > 1)
end
fresh()

-- jeden ped na miejsce, histereza, stały model, heading
local marketId = Config.market.spots[1].id
local market = Config.places[marketId]
go(market)
Mock.subs["cnr:market"][1].fn(marketId)
Mock.run(600)
assert(pedAt(market) and Client.count(Client.calls, "Game.AddBlipForCoord") == shops)
Mock.subs["cnr:market"][1].fn(0)
assert(not pedAt(market))

do -- podpowiedź napadu: z bronią o celowaniu, bez broni o /rob, policjant bez niej
  local _, shop = placeOf("shop")
  CnR.addTexts({ hint_rob = { pl = "rob", en = "rob" }, hint_rob_aim = { pl = "wyceluj", en = "aim" } })
  local old, role, held, label = CnR.placeLabel, CnR.state.role, weapon, nil
  CnR.placeLabel = function(place, _, hint) if place == shop then label = hint end end
  local function shown(text) return (label or ""):find(CnR.t(CnR.lang, text), 1, true) ~= nil end
  CnR.state.role, weapon = "civ", 7
  go(shop)
  assert(shown("hint_rob_aim"))
  weapon = 0
  go(shop)
  assert(shown("hint_rob") and not shown("hint_rob_aim"))
  CnR.state.role = "cop"
  go(shop)
  assert(not shown("hint_rob"))
  CnR.placeLabel, CnR.state.role, weapon = old, role, held
  fresh()
end
local id, shop = placeOf("shop")
shop.heading, shop.inside = nil, nil -- obracanie do gracza dotyczy miejsc na zewnątrz
go(shop, 30.0)
local ped, h = pedAt(shop)
assert(ped and ped.heading == nil, "daleko się nie obraca")
local model = ped.model
Mock.run(2000)
local _, h2 = pedAt(shop)
assert(h2 == h)
go(shop, Config.npc.distance + 5.0)
assert(pedAt(shop), "histereza")
go(shop, Config.npc.distance + 15.0)
assert(not pedAt(shop))
go(shop, 2.0)
ped = assert(pedAt(shop))
assert(ped.model == model and math.abs(ped.heading - 270.0) < 1, "twarzą do gracza na wschodzie")
assert(Client.count(Client.calls, "Game.DrawCheckpoint") > 0)
-- koła: każde miejsce w zasięgu, także bez postaci, w kolorze swojego typu; napis z podpowiedzią z bliska
do
  fresh()
  loaded = false
  local drawn = {}
  Client.natives.DrawCheckpoint = function(x, y, _, _, r, g, b) drawn[x .. " " .. y] = r .. " " .. g .. " " .. b end
  Client.natives.GetCamPos = function() return Config.spawn.x, Config.spawn.y - 50.0, Config.spawn.z end
  Client.natives.GetCamRot = function() return 0.0, 0.0, 0.0 end
  Client.natives.GetCamFov = function() return 90.0 end
  local function texts() return Client.count(Client.calls, "Game.DisplayText") end
  local function circle(p) return drawn[(p.x + 0.0) .. " " .. (p.y + 0.0)] end
  local function look(p, dx) drawn = {} go(p, dx) drawn = {} Mock.run(300) end
  local baseId, base = placeOf("base")
  local workshop
  for _, p in ipairs(Config.places) do if p.atBase then workshop = p end end
  local workshopNpc = workshop.npc or workshop
  look(Config.spawn)
  assert(not circle(base) and circle(base.npc) == table.concat(Config.markers.colours.base, " "), "koło bazy od razu")
  assert(circle(workshopNpc) == table.concat(Config.markers.colours.garage, " ") and circle(workshopNpc) ~= circle(base.npc))
  assert(circle(Config.discord) and count(drawn) == 3 and texts() > 0, "baza, warsztat i Discord")
  assert(Client.count(Client.calls, "Game.GetViewportPositionOfCoord") == 0, "zbędna projekcja")
  assert(Client.count(Client.sent, "cnr:error") == 0, "pomiar w logu błędów")
  local said = {}
  for _, c in ipairs(Client.calls) do if c.name == "Text.AddEntry" then said[c.args[2]] = true end end
  assert(said["base"] and said["E: talk"], "nazwa i klawisz nad bazą")
  -- gra nie podaje pozycji: liczy ją kamera (10 m na południe od bazy, patrzy na północ)
  local n, shown = Client.natives, nil
  n.GetCamPos = function() return base.npc.x + 0.0, base.npc.y - 10.0, base.npc.z + Config.markers.height end
  n.GetCamFov = function() return 45.0 end
  n.DisplayText = function(x, y) shown = shown or { x, y } end
  n.GetCamRot = function() return 0.0, 0.0, 0.0 end
  Mock.run(300)
  assert(shown and math.abs(shown[1] - 0.5) < 0.01 and math.abs(shown[2] - 0.5) < 0.1, "napis na środku ekranu")
  shown = nil
  n.GetCamRot = function() return 0.0, 0.0, 10.0 end
  Mock.run(300)
  assert(shown[1] > 0.55, "kamera w lewo, napis w prawo")
  shown = nil
  n.GetCamRot = function() return 0.0, 0.0, 180.0 end
  Mock.run(300)
  assert(not shown, "za kamerą bez napisu")
  n.GetCamPos, n.GetCamFov, n.GetCamRot, n.DisplayText = nil, nil, nil, nil
  -- od warsztatu w stronę przeciwną do bazy, żeby oba napisy były za daleko
  local away = (Config.markers.text + 2) / CnR.distance(base, workshopNpc)
  look({ x = workshopNpc.x + (workshopNpc.x - base.x) * away, y = workshopNpc.y + (workshopNpc.y - base.y) * away, z = workshopNpc.z })
  local seen = texts()
  Mock.run(300)
  assert(circle(workshopNpc) and texts() == seen, "napis tylko z bliska")
  base.disabled = true
  CnR.refreshPlace(baseId)
  look(Config.spawn)
  assert(not circle(base.npc) and circle(workshopNpc), "wyłączone miejsce bez koła")
  base.disabled = nil
  look({ x = 5000.0, y = 0.0, z = 0.0 })
  assert(not next(drawn))
  for _, p in ipairs(Config.places) do
    assert(p.kind == "point" or p.kind == "docks" or p.kind == "yard" or Config.markers.colours[p.kind], "koło dla " .. p.kind)
  end
  loaded = true
end
fresh()
id, shop = placeOf("shop")
shop.heading, shop.inside = nil, nil
go(shop, 2.0)
-- zniknął w grze: wraca
local _, gone = pedAt(shop)
peds[gone] = nil
Mock.run(600)
assert(pedAt(shop))

-- wyjście w czasie ładowania i powrót: nigdy dwóch
go({ x = 5000.0, y = 0.0, z = 0.0 })
assert(count(peds) == 0)
loaded = false
go(shop)
go({ x = 5000.0, y = 0.0, z = 0.0 })
loaded = true
Mock.run(1000)
assert(count(peds) == 0, "ped dla miejsca poza zasięgiem")
loaded = false
go(shop); go({ x = 5000.0, y = 0.0, z = 0.0 }); go(shop)
loaded = true
Mock.run(1000)
assert(pedAt(shop))

-- rozmowa
assert(prompt().text == "Talk: shop", "bez roli cywila nie ma napadu")
CnR.state.role = "civ"
local a = assert(prompt())
assert(a.text == "Talk: shop · aim", a.text)
a.run()
assert(menus[1] == "shop")
CnR.menu = nil
CnR.state.stars = 1
assert(prompt(), "poszukiwany kupi w sklepie")
shop.kind = "bank"
assert(prompt().text == CnR.t(CnR.lang, "ui_need_clean"), "poszukiwanego bank nie obsłuży i mówi dlaczego")
CnR.bankUntil = Mock.now + 5000
assert(prompt().text == "Rob: bank", "w czasie zdarzenia można obrabować")
CnR.bankUntil = nil
shop.kind = "clothes"
a = assert(prompt())
assert(a.text == "Rob: clothes")
a.run()
assert(Client.sent[#Client.sent].name == "cnr:rob:start" and Client.sent[#Client.sent].args[1] == id)
Client.sent[#Client.sent] = nil
shop.kind = "shop"
CnR.state.stars = 0
-- przepchnięty wraca na miejsce, ale nie co chwilę
do
  local moved, old = pedAt(shop)
  Mock.run(Config.npc.back)
  moved.x = shop.x + 3.0
  Mock.run(1000)
  local again, new = pedAt(shop)
  assert(again and new ~= old and not peds[old], "przepchnięty")
  again.x = shop.x + 3.0
  Mock.run(1000)
  assert(peds[new], "przerwa")
  Mock.run(Config.npc.back)
  assert(pedAt(shop) and not peds[new])
end
me.inCar = true
assert(not prompt())
me.inCar = false
go(shop, 4.0)
assert(not prompt(), "za daleko")
go(shop, 2.0)

-- napad: tylko cywil z bronią, który celuje
local _, target = pedAt(shop)
CnR.state.role = "civ"
aimed = target
Mock.run(1000)
assert(sent("cnr:rob:start") == 0, "pięści")
weapon, aimed = 7, nil
Mock.run(1000)
assert(sent("cnr:rob:start") == 0, "bez celowania")
assert(prompt().text == "Talk: shop · aim")
CnR.state.role = "cop"
aimed = target
Mock.run(1000)
assert(sent("cnr:rob:start") == 0, "policjant")
CnR.state.role = "civ"
Mock.run(500)
local n, last = sent("cnr:rob:start")
assert(n == 1 and last.args[1] == id)
assert(not peds[target].hands, "ręce dopiero na słowo serwera")
Mock.run(1000)
assert(sent("cnr:rob:start") == 1, "limit 2 s")
Mock.run(1500)
assert(sent("cnr:rob:start") == 2)
Mock.fire(0, "cnr:rob", id, 30000)
assert(peds[target].hands == 30000 and not prompt())
Mock.run(5000)
assert(sent("cnr:rob:start") == 2, "nie w czasie napadu")
aimed = nil
Mock.fire(0, "cnr:rob", id, 0)
assert(not peds[target].hands and prompt())
-- bank tylko w czasie zdarzenia, tak jak na serwerze
shop.kind, aimed = "bank", target
Mock.run(2500)
assert(sent("cnr:rob:start") == 2, "bank zamknięty, a klient zgłasza napad")
CnR.bankUntil = Mock.now + 5000
Mock.run(1000)
assert(sent("cnr:rob:start") == 3, "bank otwarty")
shop.kind, aimed, CnR.bankUntil = "shop", nil, nil

-- ped przy celu zadania
CnR.state.role = "cop"
go({ x = 5000.0, y = 0.0, z = 0.0 })
CnR.npcAt("patrol", 5010, 0, 0)
Mock.run(600)
assert(count(peds) == 1)
CnR.npcAt("patrol", 5010, 0, 0)
Mock.run(600)
assert(count(peds) == 1)
local suspect, handle = only(peds)
aimed = handle
go(suspect)
assert(suspect.hands and prompt())
prompt().run()
Mock.run(600)
assert(select(2, Client.count(Client.sent, "cnr:patrol")).args[1] == "arrest")
CnR.npcAt(nil)
aimed = nil
CnR.npcAt("patrol", 5010, 0, 0)
Client.natives.IsCharDead = function() return true end
Mock.run(1000)
assert(select(2, Client.count(Client.sent, "cnr:patrol")).args[1] == "force")
Client.natives.IsCharDead = nil
CnR.npcAt("patient", 5020, 0, 0)
Mock.run(600)
assert(only(peds).cower and only(peds).x == 5020.0 and not prompt())
CnR.npcAt(nil)
assert(count(peds) == 0)

-- podgląd auta
local colour, other = Config.carColours[5][1], Config.carColours[2][1]
local function clean() return count(cars) == 0 and count(cams) == 1 and not cams.active end -- 1 = pole active
pages.preview("futo", colour)
Mock.run(500)
assert(clean(), "bez menu")
CnR.menu = "dealer"
pages.preview("tank", colour)
pages.preview("futo", 999)
pages.preview("futo", "x")
Mock.run(500)
assert(clean(), "zły klucz albo kolor")
loaded = false
local keys = { "futo", "comet" }
for i = 1, 10 do pages.preview(keys[i % 2 + 1], colour); Mock.run(50) end
loaded = true
Mock.run(500)
assert(count(cars) == 1 and count(cams) == 2 and cams.active)
local car = only(cars)
assert(car.model == Game.GetHashKey("FUTO") and car.colour == colour and car.frozen)
-- auto po prawej stronie kadru: (auto - punkt patrzenia) zgodne z prawą stroną kamery
local cam
for k, v in pairs(cams) do if k ~= "active" then cam = v end end
local vx, vy = cam.tx - cam.x, cam.ty - cam.y
assert((car.x - cam.tx) * vy - (car.y - cam.ty) * vx > 0, "auto po lewej")
local made = Client.count(Client.calls, "Game.CreateCar")
pages.preview("futo", other)
Mock.run(500)
assert(only(cars).colour == other and Client.count(Client.calls, "Game.CreateCar") == made, "sam kolor bez nowego auta")
for i = 1, 10 do pages.preview(keys[i % 2 + 1], colour) end
Mock.run(500)
assert(count(cars) == 1 and count(cams) == 2)
pages.preview()
assert(clean())
pages.preview("comet", colour); Mock.run(500)
CnR.menu = nil
Mock.run(500)
assert(clean(), "zamknięte menu")
CnR.menu = "base"
loaded = false
pages.preview("comet", colour); Mock.run(100)
pages.preview()
loaded = true
Mock.run(500)
assert(clean(), "zamknięty w czasie ładowania")
pages.preview("comet", colour); Mock.run(500)
me.dead = true
Mock.run(500)
assert(clean(), "śmierć")
me.dead = false
Config.preview = false
pages.preview("comet", colour); Mock.run(500)
assert(clean())
Config.preview = true

-- resourceStop
go(shop, 2.0)
pages.preview("comet", colour); Mock.run(500)
assert(count(peds) > 0 and count(cars) == 1)
Mock.builtin("resourceStop", "inny")
assert(count(cars) == 1)
Mock.builtin("resourceStop", "cnr")
Mock.run(2000)
assert(count(peds) == 0 and clean() and Client.count(Client.calls, "Game.RemoveBlip") == shops)

-- Po dobyciu broni sprzedawca walczy w miejscu, a po śmierci czeka na koniec napadu.
fresh()
go(shop)
local _, clerk = pedAt(shop)
local function calls(name) return Client.count(Client.calls, "Game." .. name) end
Mock.fire(0, "cnr:rob", id, 30000, 7, Config.clerk.delay, false)
Mock.run(Config.clerk.delay - 100)
assert(peds[clerk].hands and calls("GiveWeaponToChar") == 0)
Mock.run(500)
local attacks, attack = calls("TaskCombatTimed")
local _, drop = calls("SetCharDropsWeaponsWhenDead")
local _, freeze = calls("FreezeCharPosition")
assert(attacks == 1 and attack.args[1] == clerk and attack.args[2] == 1)
assert(drop.args[2] == false and freeze.args[2] and calls("GiveWeaponToChar") == 1)
Client.natives.IsCharDead = function(h) return h == clerk end
Mock.run(900)
local reports, report = sent("cnr:clerk:dead")
assert(reports == 1 and report.args[1] == 7)
Mock.fire(0, "cnr:clerk:down", 7)
Mock.run(600)
assert(not pedAt(shop))
Mock.fire(0, "cnr:rob", id, 0)
Mock.run(600)
local restored, replacement = pedAt(shop)
assert(restored and not restored.hands and replacement ~= clerk)

-- Koniec napadu podczas ładowania broni.
loaded = false
Mock.fire(0, "cnr:rob", id, 30000, 8, 0, false)
Mock.run(500)
Mock.fire(0, "cnr:rob", id, 0)
loaded = true
Mock.run(600)
assert(calls("TaskCombatTimed") == 1 and pedAt(shop))

-- Ta sama kamera dla auta i żywej postaci, także przy spóźnionym wczytaniu auta.
fresh()
local cfg, n = Config.camera, Client.natives
local focus, custody, health, armour = true, false, 200, 50
CnR.menuFocused = function() return focus end
CnR.inCustody = function() return custody end
CnR.closeMenu = function() CnR.closePreview(); CnR.menu = nil end
CnR.logged = true
n.GetCharHealth = function() return health end
n.GetCharArmour = function() return armour end
n.GetCharHeading = function(ped) assert(ped == 1); return 0.0 end
local function current()
  Mock.run(300)
  assert(count(cams) == 2 and cams.active and not next(cars))
  for k, v in pairs(cams) do if k ~= "active" then return v end end
end
for _, menu in ipairs({"main", "dealer", "bank"}) do
  CnR.menu = menu
  pages.camera("outfits")
  Mock.run(300)
  assert(clean())
end
CnR.menu, loaded = "base", false
pages.preview("comet", colour)
Mock.run(100)
pages.camera("outfits")
loaded = true
local person = current()
assert(person.fov == cfg.full.fov and person.tx > me.x)
local offset = person.tx - me.x
n.GetScreenResolution = function() return 2520, 1080 end
assert(math.abs((current().tx - me.x) / offset - 2520 / 1920) < 0.001)
for part, name in pairs({[0]="face", [1]="torso", [2]="legs", [5]="feet", [7]="face"}) do
  pages.camera("look", part)
  assert(current() == person and person.tz == me.z + cfg[name].z and person.fov == cfg[name].fov)
end
local x = person.x
pages.camera("drag", 0/0)
pages.camera("drag", math.huge)
pages.camera("look", 999)
assert(current().x == x)
pages.camera("drag", 50)
assert(current().x ~= x)
for _, action in ipairs({"in", "out"}) do
  for i = 1, 100 do pages.camera(action) end
  assert(current().fov == (action == "in" and cfg.minFov or cfg.maxFov))
end
pages.camera("off")
assert(clean())
for _, interrupt in ipairs({
  function() focus = false end, function() custody = true end,
  function() me.dead = true end, function() me.inCar = true end,
  function() CnR.state.stars = 1 end,
}) do
  CnR.menu = "police"
  pages.camera("outfits")
  current()
  interrupt()
  Mock.run(300)
  assert(clean() and not CnR.menu)
  CnR.menu = "clothes"
  pages.camera("look", 1)
  Mock.run(300)
  assert(clean())
  focus, custody, me.dead, me.inCar, CnR.state.stars = true, false, false, false, 0
end
for i = 1, 2 do
  CnR.menu = "clothes"
  pages.camera("outfits")
  current()
  if i == 1 then armour = armour - 1 else health = health - 1 end
  Mock.run(300)
  assert(clean() and not CnR.menu)
end
Mock.builtin("chatCommand", "/camera look 5")
assert(current().fov == cfg.feet.fov)
Mock.builtin("resourceStop", "cnr")
assert(clean())

-- Klawisz dodaje most GUI, ped podaje tylko opis bazy.
fresh()
do -- trasa z łupem: najbliższy z bankomatu, banku i bazy; znika po wpłacie, a trasa do napadu wtedy nie
  fresh()
  local marks, gone, old, un, atm, show = {}, 0, CnR.marker, CnR.unmark, CnR.nearestAtm, CnR.show
  CnR.marker = function(key, x, y) if key == "guide" then marks[#marks + 1] = { x, y } end end
  CnR.unmark = function(key) if key == "guide" then gone = gone + 1 end end
  CnR.show = function() end
  local _, bank = placeOf("bank")
  go(bank, 100.0)
  CnR.nearestAtm = nil
  Mock.fire(0, "cnr:loot:route")
  assert(marks[1][1] == bank.x and marks[1][2] == bank.y)
  CnR.nearestAtm = function() return { x = bank.x + 60, y = bank.y, z = bank.z } end
  CnR.state.loot = 500
  Mock.fire(0, "cnr:loot:route")
  assert(marks[2][1] == bank.x + 60, "bankomat bliżej")
  gone = 0
  Mock.run(1000); assert(gone == 0, "z łupem trasa zostaje")
  CnR.state.loot = 0
  Mock.run(1000); assert(gone == 1, "po wpłacie znika")
  CnR.closeMenu = CnR.closeMenu or function() end
  pages.guide()
  gone = 0
  Mock.run(1000); assert(gone == 0, "trasa do napadu nie zależy od łupu")
  CnR.marker, CnR.unmark, CnR.nearestAtm, CnR.show = old, un, atm, show
end

Mock.load("shared/text_ui")
local _, base = placeOf("base")
go(base.npc)
for _, lang in ipairs({ "pl", "en" }) do
  CnR.lang = lang
  assert(prompt().text == CnR.t(lang, "ui_base"))
end
CnR.state.stars = 1
assert(prompt().text == CnR.t(CnR.lang, "ui_need_clean"))

-- Poprawka podczas gry usuwa stary znacznik i peda również bez komend dev.
fresh()
Config.dev = false
Mock.load("client/places")
local first, other = Config.places[1], Config.places[26]
go(first)
assert(pedAt(first))
Mock.fire(0, "cnr:place:update", 1, other.x, other.y, other.z, 42, false)
assert(count(peds) == 0 and Client.count(Client.calls, "Game.RemoveBlip") == 1)
go(other)
assert(pedAt(first).heading == 42)
Mock.fire(0, "cnr:place:update", 1, other.x, other.y, other.z, 42, true)
Mock.run(1000)
assert(not pedAt(first) and Client.count(Client.calls, "Game.RemoveBlip") == 2)
assert(Client.count(Client.calls, "Game.AddBlipForCoord") == shops + 1)

fresh()
local store = Config.places[1]
local native = Client.natives
native.GetInteriorAtCoords = function() return 42 end
native.GetInteriorFromChar = function() return 42 end
native.GetKeyForCharInRoom = function(h) return h == 1 and 123 or peds[h].key or 0 end
native.SetRoomForCharByKey = function(h, key) peds[h].key = key end
go(store)
assert(pedAt(store).key == Game.GetHashKey("C_RETAIL_14x10_Room01"))
go(store, 60)
store.room = nil
go(store, 8)
assert(not pedAt(store).key)
native.GetInteriorFromChar = function() return 43 end
go(store)
assert(not pedAt(store).key)
native.GetInteriorFromChar = function() return 42 end
me.z = store.z + 3
Mock.run(750)
assert(not pedAt(store).key)
go(store)
assert(pedAt(store).key == 123)
