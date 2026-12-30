-- Koło broni u klienta: otwarcie, wybór, blokady, fokus i bezpiecznik.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config")
local n = Client.natives
local owned = { [Config.weapons.bat.id] = 1, [Config.weapons.pistol.id] = 34, [Config.weapons.sniper.id] = 5 }
local heldId, heldKey, focused, blocked = Config.weapons.pistol.id, nil, -1, false
local dead, inCar, pause, chatOpen, shooting = false, false, false, false, false
local sets = 0

n.HasCharGotWeapon = function(_, id) return owned[id] ~= nil end
n.GetAmmoInCharWeapon = function(_, id) return owned[id] or 0 end
n.GetCurrentCharWeapon = function() return heldId ~= nil, heldId end
n.GetCharArmour = function() return 50 end
n.SetCurrentCharWeapon = function(char, id, force)
  assert(char == 1 and force == true)
  heldId, sets = id, sets + 1
end
n.IsGameKeyboardKeyPressed = function(key) return heldKey == key end
n.IsPauseMenuActive = function() return pause end
n.IsUsingController = function() return false end
n.IsPlayerDead = function() return dead end
n.IsCharDead = function() return dead end
n.IsCharInAnyCar = function() return inCar end
n.IsCharOnFoot = function() return not inCar end
n.IsCharShooting = function() return shooting end
n.BlockPedWeaponSwitching = function(_, value) blocked = value end

Mock.load("shared/util", "shared/locale", "shared/text_ui", "client/main", "client/ui", "client/wheel")
WebUI.SetFocus = function(id) focused = id end
WebUI.GetFocus = function() return focused end
Mock.builtin("scriptInit")
Client.ready()
CnR.logged, CnR.spawned = true, true
Mock.run(100)

local function opens()
  local total = 0
  for _, e in ipairs(Client.page) do
    if e.name == "wheel" and e.data and e.data.on then total = total + 1 end
  end
  return total
end

local function release() heldKey = nil; Mock.run(100) end
local function open() heldKey = Config.keys.wheel.id; Mock.run(100) end

-- trzymanie TAB otwiera koło z posiadaną bronią, fokusem strony i blokadą zmiany broni
open()
assert(opens() == 1 and focused == 77 and blocked == true, "otwarcie koła")
local data = Client.shown("wheel")
assert(data.on == true and #data.weapons == 3, "lista broni")
assert(data.weapons[1].key == "bat" and data.weapons[2].key == "pistol" and data.weapons[2].held == true, "stan broni")
assert(Client.shown("inventory") == nil, "bez zmiany stanu ekwipunku")

-- wybór ze strony: ta sama logika co hold, fokus wraca do gry
Client.fromPage("wheel", "sniper")
assert(heldId == Config.weapons.sniper.id and sets == 1, "wybór broni")
assert(focused == -1 and blocked == false, "fokus i blokada po zamknięciu")
local closed = Client.shown("wheel")
assert(not closed.on and not closed.release, "koło schowane")
assert(Client.shown("inventory").weapons[3].held == true, "stan po zmianie")
release()

-- bez wyboru i z nieznaną bronią nic się nie zmienia
open()
Client.fromPage("wheel", "")
assert(sets == 1, "pusty wybór nic nie zmienia")
release()
open()
Client.fromPage("wheel", "nie_ma")
assert(sets == 1 and heldId == Config.weapons.sniper.id, "nieznana broń nic nie zmienia")
release()

-- puszczenie widziane przez klienta: strona dostaje prośbę o wybór pod kursorem
open()
assert(Client.shown("wheel").on == true)
Mock.run(300)
heldKey = nil
Mock.run(100)
local ask = Client.shown("wheel")
assert(ask.release == true, "klient prosi stronę o wybór")
Client.fromPage("wheel", "bat")
assert(heldId == Config.weapons.bat.id and sets == 2 and focused == -1 and blocked == false, "wybór po puszczeniu")
Mock.run(100)

-- fokus od razu zabiera grze klawiaturę: koło zostaje, aż strona zgłosi puszczenie
open()
heldKey = nil
Mock.run(400)
assert(Client.shown("wheel").on == true and not Client.shown("wheel").release, "koło bez klawiszy w grze")
Client.fromPage("wheel", "")
assert(focused == -1 and blocked == false)
Mock.run(100)

-- blokady: w aucie, w menu, w czacie, w pauzie, po śmierci, w areszcie i podczas strzału
local function blockedBy(label)
  local before = opens()
  open()
  assert(opens() == before, label)
  release()
end
inCar = true; blockedBy("w aucie"); inCar = false
dead = true; blockedBy("po śmierci"); dead = false
pause = true; blockedBy("w pauzie"); pause = false
Chat.IsInputActive = function() return chatOpen end
chatOpen = true; blockedBy("w czacie"); chatOpen = false
Chat.IsInputActive = nil
shooting = true; blockedBy("podczas strzału"); shooting = false
CnR.openMenu("main")
blockedBy("w menu")
CnR.closeMenu()
CnR.timer("arrest", 10000)
blockedBy("w areszcie")
CnR.timer("arrest", 0)

-- fokus wraca, gdy koło przerwie śmierć, areszt albo wejście do auta
local function forced(label, change, back)
  open()
  assert(Client.shown("wheel").on == true and focused == 77, label)
  change()
  Mock.run(150)
  assert(focused == -1 and blocked == false, label .. ": fokus")
  local d = Client.shown("wheel")
  assert(not d.on and not d.release, label .. ": schowane")
  back()
  release()
end
forced("śmierć", function() dead = true end, function() dead = false end)
forced("areszt", function() CnR.timer("arrest", 10000) end, function() CnR.timer("arrest", 0) end)
forced("auto", function() inCar = true end, function() inCar = false end)

-- wejście do menu w trakcie koła nie zabiera fokusu menu
open()
CnR.openMenu("main")
Mock.run(150)
assert(focused == 77 and Client.shown("wheel").on == nil, "menu zostaje z fokusem")
CnR.closeMenu()
assert(focused == -1, "po zamknięciu menu fokus w grze")
release()

-- bezpiecznik po 10 s zamyka koło nawet przy trzymanym TAB
open()
assert(Client.shown("wheel").on == true and focused == 77)
Mock.run(10100)
assert(Client.shown("wheel").on ~= true and focused == -1 and blocked == false, "bezpiecznik")
release()

-- zatrzymanie zasobu zwalnia fokus i blokadę
open()
Mock.builtin("resourceStop", "cnr")
assert(focused == -1 and blocked == false, "zatrzymanie zasobu")
heldKey = nil
Mock.run(100)
