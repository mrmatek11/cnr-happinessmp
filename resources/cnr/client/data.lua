-- Komendy konta i roli, model i broń roli, HUD.

local function auth(command, action)
  CnR.command(command, function(password, extra)
    if not password or extra then return CnR.show("auth_usage", command) end
    Events.CallRemote("cnr:auth", { action, password })
  end)
end
auth("/register", "register")
auth("/login", "login")

local roles = { civ = "civ", cywil = "civ", cop = "cop", policjant = "cop", med = "med", medyk = "med" }

CnR.command("/role", function(word)
  local role = roles[word]
  if not role then return CnR.show("role_usage") end
  Events.CallRemote("cnr:role:pick", { role })
end)

CnR.command("/gear", function() Events.CallRemote("cnr:gear", {}) end)

CnR.command("/skin", function(word)
  local id = math.tointeger(tonumber(word))
  if not id then return CnR.show("skin_usage") end
  Events.CallRemote("cnr:skin", { id })
end)

local function hudLine()
  local s = CnR.state
  local role = CnR.t(CnR.lang, s.role == "" and "role_none" or "role_" .. s.role)
  return CnR.t(CnR.lang, "hud", s.money, s.level, s.xp, role, s.stars, s.loot)
end

CnR.command("/bank", function() Events.CallRemote("cnr:bank", {}) end)

CnR.command("/stats", function()
  Chat.AddMessage(hudLine())
end)

local bought = {} -- id -> ammo; zmiana stroju i szpital zabierają broń, więc oddajemy ją

function CnR.giveWeapon(id, ammo)
  bought[id] = ammo
  Thread.Create(function()
    local model = Game.GetWeapontypeModel(id)
    Game.RequestModel(model)
    while not Game.HasModelLoaded(model) do Thread.Pause(0) end
    local _, char = CnR.me()
    Game.GiveWeaponToChar(char, id, ammo, false)
    Game.MarkModelAsNoLongerNeeded(model)
  end)
end

local function rearm()
  local _, char = CnR.me()
  Game.RemoveAllCharWeapons(char) -- inaczej broń służbowa zostałaby po zmianie roli
  for id, ammo in pairs(bought) do CnR.giveWeapon(id, ammo) end
end

local lastRole
CnR.hear("cnr:role", function(name, model)
  local role = Config.roles[name]
  if not role then return end
  if name ~= lastRole then bought = {} end
  lastRole = name
  for _, weapon in ipairs(role.weapons) do
    if CnR.state.level >= weapon.level then bought[weapon.id] = weapon.ammo end
  end
  local weapons = bought
  Thread.Create(function()
    while not CnR.spawned do Thread.Pause(100) end -- spawn ustawia własny model
    CnR.setModel(model) -- przed bronią, bo zmiana modelu ją zabiera
    if weapons ~= bought then return end -- w czasie ładowania rola zmieniła się jeszcze raz
    rearm()
  end)
end)

CnR.hear("cnr:levelup", function(level)
  for _, weapon in ipairs(Config.roles[CnR.state.role].weapons) do
    if weapon.level == level then CnR.giveWeapon(weapon.id, weapon.ammo) end
  end
end)

CnR.hear("cnr:med:hospital", function()
  Thread.Create(function()
    Thread.Pause(500) -- najpierw medic.lua stawia gracza na nogi
    rearm()
  end)
end)

local beforeLogin = CnR.state -- main.lua podmienia tabelę przy pierwszym cnr:state

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while true do
      if CnR.state ~= beforeLogin and not CnR.uiReady() then -- zapas, gdy strona GUI się nie wczyta
        -- ustawienia tekstu gra kasuje po każdym rysowaniu
        Game.SetTextScale(0.2, 0.35)
        Game.SetTextFont(0)
        Game.SetTextProportional(true)
        Game.SetTextColour(255, 255, 255, 255)
        Game.SetTextDropshadow(1, 0, 0, 0, 255)
        Game.DisplayTextWithLiteralString(0.02, 0.02, "STRING", hudLine())
      end
      Thread.Pause(0)
    end
  end)
end)
