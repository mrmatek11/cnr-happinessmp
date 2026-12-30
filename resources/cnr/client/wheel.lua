-- Koło broni pod TAB. Rysuje je strona HUD (ui/wheel.js), dane i wybór są tutaj.
-- Wymaga client/ui.lua: CnR.inventoryState, CnR.holdWeapon i CnR.focusPage.
local keys = Config.keys
local open, openedAt, askedAt, sawDown, asked, untilUp

-- NIESPRAWDZONE w grze: warunki otwarcia i widoczność TAB w grze przy fokusie strony.
local function canOpen()
  if not CnR.uiReady() or not CnR.logged or not CnR.spawned then return false end
  if CnR.menu or CnR.chatOpen() or CnR.inCustody() then return false end
  if Game.IsPauseMenuActive() or Game.IsUsingController() then return false end
  local id, char = CnR.me()
  if Game.IsPlayerDead(id) or Game.IsCharDead(char) then return false end
  if Game.IsCharInAnyCar(char) or not Game.IsCharOnFoot(char) then return false end
  if Game.IsCharShooting(char) then return false end
  return true
end

local function close(key, force)
  if not open then return end
  open, asked, untilUp = false, false, true
  CnR.wheelOpen = false
  local _, char = CnR.me()
  -- NIESPRAWDZONE w grze: oddanie blokady zmiany broni i fokusu do gry.
  Game.BlockPedWeaponSwitching(char, false)
  if type(key) == "string" and key ~= "" then CnR.try(CnR.holdWeapon, key) end
  CnR.ui("wheel", {})
  if not CnR.menu or force then CnR.focusPage(false) end
end
CnR.onStop(function() close("", true) end)

local function openWheel(now)
  local inv = CnR.inventoryState()
  if not inv or #inv.weapons == 0 then untilUp = true return end
  open, openedAt, sawDown, asked = true, now, false, false
  CnR.wheelOpen = true
  local _, char = CnR.me()
  -- NIESPRAWDZONE w grze: blokada zmiany broni i fokus strony na czas koła.
  Game.BlockPedWeaponSwitching(char, true)
  CnR.focusPage(true, true) -- bez klawiszy gra nie zobaczyłaby puszczenia TAB
  CnR.ui("wheel", { on = true, weapons = inv.weapons })
end

CnR.onPage("wheel", function(key) close(key) end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while true do
      local now = System.GetTime()
      local held = Game.IsGameKeyboardKeyPressed(keys.wheel.id)
      if open then
        -- gdyby fokus jednak zabrał grze klawiaturę, TAB znika od razu: wtedy puszczenie zgłasza sama strona
        if held and now - openedAt >= 300 then sawDown = true end
        if not CnR.uiReady() or now - openedAt >= 10000 or not canOpen() then
          close("")
        elseif not held and sawDown and not asked then
          asked, askedAt = true, now
          -- klient widzi puszczenie: strona wybiera broń pod kursorem
          CnR.ui("wheel", { release = true })
        elseif asked and now - askedAt >= 500 then
          close("")
        end
      else
        if not held then untilUp = false end
        if held and not untilUp and canOpen() then openWheel(now) end
      end
      Thread.Pause(0)
    end
  end)
end)
