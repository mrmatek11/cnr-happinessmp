-- Własny czat: strona ui/chat.html. Osobna od HUD-u, więc błąd jednej nie zabiera drugiej.
-- Wymaga <chat>false</chat> w settings.xml. Config.chat.own = false wraca do czatu gry (z <chat>true</chat>).
if not Config.chat.own then return end

local page, ready, open
local waiting = {} -- wiersze sprzed wczytania strony

local function push(name, data) WebUI.CallEvent(page, "chat", { name, data }) end

local function line(data)
  if ready then return push("line", data) end
  waiting[#waiting + 1] = data
end

function CnR.chat(text) line({ text = text }) end

function CnR.chatOpen() return open end

local function close()
  if not open then return end
  open = false
  push("close", {})
  if WebUI.GetFocus() == page then WebUI.SetFocus(-1) end
end
CnR.onStop(close)

local function show(text)
  open = true
  push("open", { text = text, hints = CnR.commandHints(), max = Config.party.chatLength })
  WebUI.SetFocus(page) -- zabiera grze klawiaturę, tak jak menu
end

-- cywil bez plakietki, bo to większość graczy
CnR.hear("cnr:chat", function(text, badge)
  local shown = badge and badge ~= "civ"
  line({ text = text, kind = shown and badge or nil, badge = shown and CnR.t(CnR.lang, "role_" .. badge) or nil })
end)

local handlers = { cancel = close, error = CnR.report }
function handlers.send(text)
  close()
  if type(text) ~= "string" or text == "" then return end
  -- bez czatu gry nikt inny nie zgłosi komendy
  if text:sub(1, 1) == "/" then return Events.Call("chatCommand", { text }) end
  Events.CallRemote("cnr:chat", { text })
end

Events.Subscribe("cnr:chat:page", function(name, ...)
  if WebUI.GetEventSource() == page and handlers[name] then CnR.try(handlers[name], ...) end
end)

Events.Subscribe("webUIReady", function(id)
  if id ~= page then return end
  ready = true
  close() -- przeładowana strona nie wie, że czat był otwarty, i nie oddałaby klawiatury
  for _, data in ipairs(waiting) do line(data) end
  waiting = {}
end)

Events.Subscribe("scriptInit", function()
  local width, height = Game.GetScreenResolution()
  page = WebUI.Create("resource://cnr/ui/chat.html", width, height, true)

  CnR.loop(function()
    local nextSize = 0
    while true do
      local now = System.GetTime()
      if open then
        if CnR.menu or WebUI.GetFocus() ~= page then close() end -- menu otwarte przez serwer, np. areszt
      elseif ready and CnR.logged and not CnR.menu and not CnR.wheelOpen and not Game.IsPauseMenuActive() then
        if Game.IsGameKeyboardKeyJustPressed(Config.keys.chat.id) then show("")
        elseif Game.IsGameKeyboardKeyJustPressed(Config.keys.command.id) then show("/") end
      end
      if now >= nextSize then
        nextSize = now + 1000
        local w, h = Game.GetScreenResolution()
        if w ~= width or h ~= height then
          width, height = w, h
          WebUI.SetSize(page, w, h)
        end
      end
      Thread.Pause(0)
    end
  end)
end)
