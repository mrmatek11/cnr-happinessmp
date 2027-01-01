-- Most między grą a stroną ui/index.html: HUD, menu, podpowiedzi i klawisze.
-- Strona tylko wyświetla i zgłasza zamiary; o wszystkim decyduje serwer.
CnR.menu = nil          -- nazwa otwartego menu albo nil

local page, ready, account, greeted
local kept = {}         -- ostatnie dane dla strony: po jej przeładowaniu idą jeszcze raz
local once = { loginKey = true, adminPassword = true, toast = true, levelup = true, pad = true, tasks = true, driftEnd = true, wheel = true }
local actions, handlers, timers = {}, {}, {}
local inviteEnds = {}
local keys, pad = Config.keys, Config.pad
local bound = { medkit = keys.medkit.name, vest = keys.vest.name } -- wybór z Ustawień, tylko u klienta
local arresting = false
local vests = {} -- zapas kamizelek z cnr:ui "vests"

-- klawisz i "Użyj" w Ekwipunku; przy pełnym zdrowiu sztuka zostaje
local function useMedkit()
  local _, char = CnR.me()
  if Game.GetCharHealth(char) >= Config.medic.health then return CnR.show("ui_medkit_full") end
  Events.CallRemote("cnr:medkit:use", {})
end

local function blocked()
  return arresting or CnR.spawned and Game.IsPlayerDead(Game.GetPlayerId())
end

function CnR.uiReady() return ready end
CnR.onStop(function()
  ready = false -- strona znika pierwsza, a inni jeszcze sprzątają
  if page and WebUI.GetFocus() == page then WebUI.SetFocus(-1) end -- otwarte menu nie zostawia przejętej myszy
end)

-- CnR.ui("job", { text = "..." }): dane dla strony; nazwy i kształt są w kontrakcie
function CnR.ui(name, data)
  if name == "tasks" and blocked() then return end
  if name == "invite" or name == "ganginvite" then
    inviteEnds[name] = data.ms and System.GetTime() + data.ms or nil
  end
  if not once[name] and name ~= "timer" then kept[name] = data end
  if ready then WebUI.CallEvent(page, "cnr", { name, data }) end
end

-- zdarzenie ze strony: Events.Call("cnr:ui:page", ["nazwa", ...])
function CnR.onPage(name, fn) handlers[name] = fn end

-- Podpowiedź przy klawiszu akcji. fn() -> nil albo { text = "...", run = function }.
-- Pierwsza niepusta wygrywa, więc liczy się kolejność ładowania plików.
function CnR.addAction(fn) actions[#actions + 1] = fn end

-- Fokus strony: menu i koło broni (client/wheel.lua). gameKeys = gra nadal widzi klawisze.
function CnR.focusPage(on, gameKeys)
  if on then
    WebUI.SetFocus(page, gameKeys == true)
    WebUI.SetZIndex(page, 1) -- menu i koło nad czatem
  else
    if WebUI.GetFocus() == page then WebUI.SetFocus(-1) end
    WebUI.SetZIndex(page, -1)
  end
end

function CnR.openMenu(name)
  if not ready then return CnR.show("ui_missing") end
  if not CnR.logged then name = "login" end
  if name ~= "login" and blocked() then return end
  if CnR.menu ~= name and CnR.closePreview then CnR.closePreview() end
  if CnR.menu and CnR.menu ~= name and CnR.cancelLook then CnR.cancelLook() end
  if CnR.menu ~= name and CnR.cancelPaint then CnR.cancelPaint() end
  if CnR.reportAmmo and (name == "guns" or name == "base" or name == "market") then CnR.reportAmmo() end
  CnR.menu = name
  if name == "login" and CnR.openLoginCam then CnR.openLoginCam() end
  CnR.focusPage(true)
  -- Fokus strony zabiera grze klawiaturę i mysz, pad steruje postacią dalej.
  -- Nie wołać tu SetPlayerControlForTextChat: po nim gracz w 0.2 zostawał bez sterowania.
  CnR.ui("open", { menu = name, pad = Game.IsUsingController() })
end

function CnR.closeMenu()
  if CnR.closeLoginCam then CnR.closeLoginCam() end
  if CnR.closePreview then CnR.closePreview() end
  if not CnR.menu then return end
  if CnR.cancelLook then CnR.cancelLook() end
  if CnR.cancelPaint then CnR.cancelPaint() end
  CnR.menu = nil
  CnR.ui("open", {})
  CnR.focusPage(false)
end

function CnR.menuFocused()
  return ready and WebUI.GetFocus() == page
end

-- Odliczanie na ekranie; msLeft = 0 kończy.
function CnR.timer(key, msLeft)
  if key == "arrest" then
    arresting = msLeft > 0
    if arresting and CnR.menu ~= "login" then CnR.closeMenu() end
  end
  timers[key] = msLeft > 0 and System.GetTime() + msLeft or nil
  CnR.ui("timer", { key = key, ms = msLeft })
end

function CnR.inCustody()
  return arresting
end

local function sorted(items, kind)
  local list = {}
  for key, item in pairs(items) do
    list[#list + 1] = { key = key, kind = kind, price = item.price, level = item.level, group = item.group,
      places = item.places, episode = item.episode, armour = item.armour, kit = item.kit, medkit = item.medkit }
  end
  table.sort(list, function(a, b)
    if a.level ~= b.level then return a.level < b.level end
    return a.price < b.price
  end)
  return list
end

-- wszystko, co strona musi wiedzieć z configu
local function catalog()
  local skins = {}
  for role, list in pairs(Config.skins) do
    skins[role] = {}
    for i, skin in ipairs(list) do
      skins[role][i] = { id = i, model = skin.model, price = skin.price, level = skin.level }
    end
  end
  local robKinds = {}
  for kind, k in pairs(Config.robbery.kinds) do
    if not k.eventOnly then robKinds[#robKinds + 1] = kind end
  end
  local bindable = {}
  for name in pairs(Config.bindable) do bindable[#bindable + 1] = name end
  table.sort(bindable)
  return {
    cars = sorted(Config.cars, "car"), weapons = sorted(Config.weapons, "weapon"), goods = sorted(Config.goods, "goods"),
    starterCars = Config.starterCars, carGroups = Config.carGroups, skins = skins, serviceCars = Config.serviceCars, colours = Config.carColours, sell = Config.carSell, slots = Config.carSlots, vestLimit = Config.vestLimit, kitLimit = Config.kitLimit, medkitLimit = Config.medkitLimit,
    maxLevel = Config.maxLevel, maxStars = #Config.wanted.levels, partySize = Config.party.size,
    passwordMin = Config.account.minPassword, passwordMax = Config.account.maxPassword,
    market = { stars = Config.market.stars, price = Config.market.price },
    company = Config.company,
    gang = { cost = Config.gang.cost, size = Config.gang.size, nameMax = Config.gang.nameMax, colours = Config.gang.colours,
      bonus = math.floor(Config.gang.levelBonus * 100 + 0.5), hold = Config.gang.turf.time // 1000,
      pay = Config.gang.turf.pay, payMinutes = Config.gang.turf.payEvery // Config.minute },
    workshop = Config.workshop,
    nitro = Config.nitro,
    police = { arms = Config.police.arms, vests = Config.police.vests },
    discord = Config.discord.link, keyDays = Config.account.keyDays,
    version = Config.version, menuKey = keys.menu.name, useKey = keys.use.name,
    padMenuKey = pad.menuName, tasksKey = keys.tasks.name, boardKey = keys.board.name, chatKey = keys.chat.name,
    medkitKey = bound.medkit, vestKey = bound.vest, bindable = bindable,
    wheelKey = keys.wheel.name, robKinds = robKinds,
  }
end

local function inventoryState()
  local _, char = CnR.me()
  local heldOk, heldId = Game.GetCurrentCharWeapon(char)
  local sorted = {}
  for key, weapon in pairs(Config.weapons) do sorted[#sorted + 1] = { key = key, id = weapon.id } end
  table.sort(sorted, function(a, b) return a.id < b.id end)
  local weapons = {}
  for _, w in ipairs(sorted) do
    local gun = CnR.privateGun and CnR.privateGun(w.id)
    local got = Game.HasCharGotWeapon(char, w.id)
    if gun or got then
      weapons[#weapons + 1] = { key = w.key, ammo = got and Game.GetAmmoInCharWeapon(char, w.id) or gun.ammo, held = heldOk and heldId == w.id }
    end
  end
  return { armour = Game.GetCharArmour(char), weapons = weapons }
end

CnR.inventoryState = inventoryState

local function sendInventory() CnR.ui("inventory", inventoryState()) end
CnR.onPage("inventory", sendInventory)
local function holdWeapon(key)
  local weapon = Config.weapons[key]
  if not weapon then return false end
  local _, char = CnR.me()
  if CnR.equipPrivate and CnR.equipPrivate(weapon.id) then return true end
  if not Game.HasCharGotWeapon(char, weapon.id) then return false end
  -- NIESPRAWDZONE w grze: przełączenie broni w ręku z menu i koła.
  Game.SetCurrentCharWeapon(char, weapon.id, true)
  sendInventory()
  return true
end
CnR.holdWeapon = holdWeapon
CnR.onPage("hold", holdWeapon)

function CnR.sendTexts()
  CnR.ui("texts", { lang = CnR.lang, list = CnR.allTexts(CnR.lang) })
end

CnR.hear("cnr:state", function(role, money, xp, level, stars, loot, rank, rankXp)
  CnR.logged = true
  local prev = kept.state
  if rank == 0 then rank, rankXp = nil, nil end
  if not prev or prev.role ~= role or prev.money ~= money or prev.cash ~= loot or prev.xp ~= xp
      or prev.level ~= level or prev.stars ~= stars or prev.rank ~= rank or prev.rankXp ~= rankXp then
    CnR.ui("state", {
      role = role, money = money, cash = loot, xp = xp, level = level, stars = stars,
      levelXp = CnR.xpFor(level), nextXp = CnR.xpFor(level + 1),
      rank = rank, rankXp = rankXp, rankLevelXp = rank and CnR.xpFor(rank, Config.rankXp),
      rankNextXp = rank and CnR.xpFor(rank + 1, Config.rankXp),
    })
  end
  if CnR.menu == "login" then CnR.closeMenu() end
end)

-- serwer pisze prosto do strony (wyzwania, ekipa, lista aut)
CnR.hear("cnr:ui", function(name, data)
  if name == "loginKey" then pcall(CnR.ui, name, data); return end
  if name == "account" then account = data end
  if name == "vests" then vests = data.list or {} end
  if name == "invite" and (not ready or CnR.menu) and data.name then CnR.show("party_invited", data.name, data.ms // 1000) end
  CnR.ui(name, data)
  if name == "trucker" and data.open then
    if ready then return CnR.openMenu("trucker") end
    for _, row in ipairs(data.orders) do
      CnR.show("truck_line", row.id, CnR.t(CnR.lang, "cargo_" .. row.cargo), CnR.t(CnR.lang, "depot_" .. row.to), row.level, row.pay, row.ownPay, row.key)
    end
  end
end)

CnR.hear("cnr:levelup", function(level, reward)
  if not ready or CnR.menu then -- pas awansu nie jest wtedy widoczny
    CnR.show("level_up", level)
    CnR.show("level_reward", reward)
  end
  local new = {}
  for _, list in ipairs({ sorted(Config.cars, "car"), sorted(Config.weapons, "weapon"), sorted(Config.goods, "goods") }) do
    for _, item in ipairs(list) do
      if item.level == level then new[#new + 1] = { key = item.key, kind = item.kind } end
    end
  end
  for _, skin in ipairs(Config.skins.civ) do -- mundury zależą od poziomu służby
    if skin.level == level and CnR.state.role == "civ" then new[#new + 1] = { key = skin.model, kind = "skin" } end
  end
  CnR.ui("levelup", { level = level, reward = reward, new = new })
end)

Events.Subscribe("cnr:ui:page", function(name, ...)
  if WebUI.GetEventSource() ~= page then return end
  if CnR.logged and blocked() and name ~= "ready" and name ~= "close"
    and not (name == "send" and (...) == "cnr:ticket:pay") then return end
  if handlers[name] then CnR.try(handlers[name], ...) end
end)

-- zamiar dla serwera; serwer i tak sprawdza wszystko sam
CnR.onPage("send", function(event, ...)
  if event == "cnr:key" then
    if not CnR.logged and account and account.tryKey then
      account.tryKey = false
      pcall(Events.CallRemote, event, { ... })
    end
    return
  end
  if event == "cnr:medkit:use" then return useMedkit() end
  if event == "cnr:kit:use" then
    if CnR.useKit then CnR.useKit(...) end
    return
  end
  if event == "cnr:weapon:buy" or event == "cnr:role:pick" or event == "cnr:skin" then CnR.reportAmmo() end
  if type(event) == "string" and event:sub(1, 4) == "cnr:" then Events.CallRemote(event, { ... }) end
end)
CnR.onPage("close", CnR.closeMenu)
CnR.onPage("error", CnR.report)
CnR.onPage("lang", CnR.setLang)
CnR.onPage("keys", function(medkit, vest)
  if type(medkit) == "string" and type(vest) == "string" and Config.bindable[medkit] and Config.bindable[vest] and medkit ~= vest then
    bound.medkit, bound.vest = medkit, vest
  end
end)

Events.Subscribe("webUIReady", function(id)
  if id ~= page then return end
  ready = true
  if Config.dev then Console.Log("[TEST] cnr webUIReady") end
  CnR.ui("catalog", catalog())
  CnR.sendTexts()
  local now = System.GetTime()
  for name, data in pairs(kept) do
    if name ~= "catalog" and name ~= "texts" and name ~= "open" then
      local ends = inviteEnds[name]
      if ends then data.ms = math.max(0, ends - now) end
      if not ends or data.ms > 0 then WebUI.CallEvent(page, "cnr", { name, data }) end
    end
  end
  for key, endsAt in pairs(timers) do
    if endsAt > now then CnR.ui("timer", { key = key, ms = endsAt - now }) end
  end
  if kept.open then CnR.ui("open", kept.open) end
  if CnR.menu then CnR.focusPage(true) end -- NIESPRAWDZONE w grze: przeładowana strona mogła stracić fokus
end)

local function pressed(key)
  return key ~= nil and Game.IsGameKeyboardKeyJustPressed(type(key) == "table" and key.id or key)
end

-- klawisz kamizelki (NIESPRAWDZONE w grze)
local function useVest()
  local _, char = CnR.me()
  local best, bestArmour, spare = nil, Game.GetCharArmour(char), false
  for key, goods in pairs(Config.goods) do
    if goods.armour and (vests[key] or 0) > 0 then
      spare = true
      if goods.armour > bestArmour then best, bestArmour = key, goods.armour end
    end
  end
  if best then return Events.CallRemote("cnr:vest:wear", { best }) end
  CnR.show(spare and "ui_vest_worn" or "ui_vest_none")
end

-- Przyciski pada idą do otwartego menu jako klawisze; przytrzymany krzyżak powtarza.
local held = {}
local menuWasOpen
local function padKeys(now)
  if not CnR.menu then menuWasOpen = false return end
  local first = not menuWasOpen
  menuWasOpen = true
  for button, key in pairs(pad.keys) do
    if not Game.IsButtonPressed(0, button) then held[button] = nil
    elseif first then held[button] = now + pad.delay -- trzymany przy otwarciu menu nie strzela od razu
    elseif not held[button] or now >= held[button] and key:sub(1, 5) == "Arrow" then
      held[button] = now + (held[button] and pad.step or pad.delay)
      CnR.ui("pad", { key = key })
    end
  end
end

-- true raz, gdy przycisk menu jest trzymany dość długo
local menuSince
local function padMenu(now)
  if not Game.IsButtonPressed(0, pad.menu) then menuSince = nil return false end
  menuSince = menuSince or now
  if now - menuSince < pad.hold then return false end
  menuSince = math.huge
  return true
end

Events.Subscribe("scriptInit", function()
  local width, height = Game.GetScreenResolution()
  page = WebUI.Create("resource://cnr/ui/index.html", width, height, true)
  WebUI.SetZIndex(page, -1) -- pod czatem

  CnR.loop(function()
    local nextLobby = 0
    local nextScan, nextSlow, action, shown, board = 0, 0, nil, nil, false
    Game.DisplayCash(true)
    while true do
      local now = System.GetTime()
      -- Kasę i gwiazdki rysuje gra (układ i kolory: addon cnr_hud). NIESPRAWDZONE w grze.
      if CnR.logged then Game.SetMultiplayerHudCash(CnR.state.money) end
      if CnR.spawned and ready then
        local locked = blocked()
        if locked and CnR.menu and CnR.menu ~= "login" then CnR.closeMenu() end
        if now >= nextScan or locked and action and not action.allowed then
          nextScan, action = now + 200, nil
          if not CnR.menu then
            for _, fn in ipairs(actions) do
              local ok, found = CnR.try(fn) -- błąd jednej podpowiedzi nie zabiera klawisza innym
              if ok and found and (not locked or found.allowed) then action = found break end
            end
          end
          local text = action and action.text
          local usesPad = Game.IsUsingController()
          local key = usesPad and pad.use.name or keys.use.name
          if key .. (text or "") ~= shown then
            shown = key .. (text or "")
            CnR.ui("prompt", { text = text, key = key, pad = usesPad })
          end
        end
        if account and not CnR.logged and now >= nextLobby then
          nextLobby = now + Config.login.refresh
          Events.CallRemote("cnr:lobby", {})
        end
        if account and not greeted then
          greeted = true
          if not CnR.logged then CnR.openMenu("login") end
        end
        padKeys(now)
        local wantsMenu = padMenu(now)
        local chat, paused
        if not CnR.menu then
          chat, paused = CnR.chatOpen() or CnR.wheelOpen, Game.IsPauseMenuActive() -- przy kole broni klawisze też milczą
          if not chat and not paused then
            if action and (not locked or action.allowed) and (pressed(keys.use) or Game.IsButtonJustPressed(0, pad.use.id)) then
              CnR.try(action.run)
              chat = CnR.chatOpen() -- akcja mogła otworzyć czat
            elseif wantsMenu or pressed(keys.menu) then CnR.openMenu("main")
            elseif pressed(keys.tasks) then CnR.ui("tasks", {})
            elseif CnR.logged and not locked and pressed(Config.bindable[bound.medkit]) then CnR.try(useMedkit)
            elseif CnR.logged and not locked and pressed(Config.bindable[bound.vest]) then CnR.try(useVest) end
          end
        else -- klawisz wybrany w menu nie może od razu użyć apteczki po zamknięciu menu
          pressed(Config.bindable[bound.medkit])
          pressed(Config.bindable[bound.vest])
        end
        local wantsBoard = CnR.logged and not CnR.menu and not chat and not paused
          and Game.IsGameKeyboardKeyPressed(keys.board.id) or false
        if wantsBoard ~= board then
          board = wantsBoard
          CnR.ui("board", { on = board })
        end
      end

      if now >= nextSlow then
        nextSlow = now + 1000
        if ready and not account then Events.CallRemote("cnr:hello", {}) end
        local w, h = Game.GetScreenResolution()
        if w ~= width or h ~= height then
          width, height = w, h
          WebUI.SetSize(page, w, h)
        end
        for key, endsAt in pairs(timers) do
          if now >= endsAt then
            timers[key] = nil
          elseif not ready then -- strona się nie wczytała: zwykły napis z gry
            Game.PrintStringWithLiteralStringNow("STRING",
              ("%s: %d s"):format(CnR.t(CnR.lang, "timer_" .. key), math.ceil((endsAt - now) / 1000)), 1000, 1)
          end
        end
      end
      Thread.Pause(0)
    end
  end)
end)

CnR.command("/menu", function() CnR.openMenu("main") end)
CnR.command("/tasks", function() CnR.ui("tasks", {}) end)
CnR.sends("/achievements", "cnr:achievements", "achievements")
CnR.sends("/top", "cnr:achievements", "top")
