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

local function hudLine()
  local s = CnR.state
  local role = CnR.t(CnR.lang, s.role == "" and "role_none" or "role_" .. s.role)
  return CnR.t(CnR.lang, "hud", s.money, s.level, s.xp, role, s.stars, s.loot)
end

CnR.command("/bank", function() Events.CallRemote("cnr:bank", {}) end)

CnR.command("/stats", function()
  Chat.AddMessage(hudLine())
end)

function CnR.giveWeapon(id, ammo)
  Thread.Create(function()
    local model = Game.GetWeapontypeModel(id)
    Game.RequestModel(model)
    while not Game.HasModelLoaded(model) do Thread.Pause(0) end
    local _, char = CnR.me()
    Game.GiveWeaponToChar(char, id, ammo, false)
    Game.MarkModelAsNoLongerNeeded(model)
  end)
end

CnR.hear("cnr:role", function(name)
  local role = Config.roles[name]
  if not role then return end
  Thread.Create(function()
    while not CnR.spawned do Thread.Pause(100) end -- spawn ustawia własny model
    CnR.setModel(role.model) -- przed bronią, bo zmiana modelu ją zabiera
    for _, weapon in ipairs(role.weapons) do CnR.giveWeapon(weapon.id, weapon.ammo) end
  end)
end)

local beforeLogin = CnR.state -- main.lua podmienia tabelę przy pierwszym cnr:state

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while true do
      if CnR.state ~= beforeLogin then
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
