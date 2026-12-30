-- Komendy konta i roli, model i broń roli, HUD.

local function auth(command, action)
  CnR.command(command, function(password, access, extra)
    if not password or extra or access and action ~= "register" then return CnR.show("auth_usage", command) end
    if access then Events.CallRemote("cnr:access", { access }) end
    Events.CallRemote("cnr:auth", { action, password })
  end)
end
auth("/register", "register")
auth("/login", "login")

local roles = { civ = "civ", cywil = "civ", cop = "cop", policjant = "cop", med = "med", medyk = "med",
  mech = "mech", mechanik = "mech", mechanic = "mech" }

CnR.command("/role", function(word)
  local role = roles[word]
  if not role then return CnR.show("role_usage") end
  CnR.reportAmmo()
  Events.CallRemote("cnr:role:pick", { role })
end)

CnR.sends("/gear", "cnr:gear")

CnR.command("/skin", function(word)
  local id = math.tointeger(tonumber(word))
  if not id then return CnR.show("skin_usage") end
  CnR.reportAmmo()
  Events.CallRemote("cnr:skin", { id })
end)

local function hudLine()
  local s = CnR.state
  local role = CnR.t(CnR.lang, s.role == "" and "role_none" or "role_" .. s.role)
  return CnR.t(CnR.lang, "hud", s.money, s.level, s.xp, role, s.stars, s.loot)
end

CnR.sends("/bank", "cnr:bank")

CnR.command("/stats", function()
  CnR.chat(hudLine())
end)

local look, parts, saved = Config.look, {}, ""

local function packLook()
  local out = {}
  for i, p in ipairs(parts) do out[i] = p.id .. ":" .. p.drawable .. ":" .. p.texture end
  return table.concat(out, ",")
end

local function showLook()
  CnR.ui("look", { parts = parts, price = look.price })
end

local function wear(p, option, texture)
  local _, char = CnR.me()
  p.drawable, p.texture = option.id, math.min(texture, option.count - 1)
  Game.SetCharComponentVariation(char, p.id, p.drawable, p.texture)
end

local function applyLook(value)
  for c, d, t in value:gmatch("(%d+):(%d+):(%d+)") do
    for _, p in ipairs(parts) do
      if p.id == tonumber(c) then
        local chosen = p.options[1]
        for _, option in ipairs(p.options) do
          if option.id <= tonumber(d) then chosen = option end
        end
        wear(p, chosen, tonumber(t))
      end
    end
  end
  saved = packLook()
  showLook()
end

local function readLook(value)
  local _, char = CnR.me()
  parts = {}
  for c = 0, look.lastPart do
    local count = Game.GetNumberOfCharDrawableVariations(char, c)
    local options = {}
    -- Numeracja plików może mieć dziury. Brakujący wariant ma zero tekstur.
    for d = 0, look.lastDrawable do
      if #options == count then break end
      local n = Game.GetNumberOfCharTextureVariations(char, c, d)
      if n > 0 then options[#options + 1] = { id = d, count = math.min(n, look.lastTexture + 1) } end
    end
    if #options > 1 or options[1] and options[1].count > 1 then
      parts[#parts + 1] = { id = c, options = options, drawable = Game.GetCharDrawableVariation(char, c),
        texture = Game.GetCharTextureVariation(char, c) }
    end
  end
  applyLook(value or "")
end

function CnR.cancelLook()
  if packLook() ~= saved then applyLook(saved) end
end

CnR.hear("cnr:look:saved", applyLook)

local function changeLook(action, id, step, texture)
  if action == "cancel" then return CnR.cancelLook() end
  if CnR.state.role ~= "civ" then return CnR.show("ui_need_civ") end
  if action == "save" then
    local value = packLook()
    if value == saved then return CnR.show("look_usage") end
    CnR.cancelLook() -- strażnik może odrzucić zakup bez odpowiedzi
    return Events.CallRemote("cnr:look", { value })
  end
  for _, p in ipairs(parts) do
    if p.id == id then
      for i, option in ipairs(p.options) do
        if action == "set" and option.id == step and texture and texture >= 0 and texture < option.count then
          wear(p, option, texture)
          return showLook()
        elseif p.drawable == option.id and (step == 1 or step == -1) then
          if action == "drawable" then
            wear(p, p.options[(i - 1 + step) % #p.options + 1], 0)
            return showLook()
          elseif action == "texture" then
            wear(p, option, (p.texture + step) % option.count)
            return showLook()
          end
        end
      end
    end
  end
  CnR.show("look_usage")
end

CnR.onPage("look", function(action, id, step)
  if action ~= "set" then changeLook(action, id, step) end
end)

CnR.command("/look", function(c, d, t, extra)
  if c == "save" and not d then return changeLook("save") end
  if extra or not t or not c:match("^%d+$") or not d:match("^%d+$") or not t:match("^%d+$") then
    return CnR.show("look_usage")
  end
  changeLook("set", tonumber(c), tonumber(d), tonumber(t))
end)

local dressing, lastRole, restoring
local bought, slots, loading = {}, {}, {}

local function offers()
  local data = {}
  for _, gun in pairs(bought) do
    if gun.issue then
      local w = Config.weapons[gun.key]
      local count, price, reason = CnR.weaponOffer(w, gun.ammo)
      local _, market = CnR.weaponOffer(w, gun.ammo, true)
      data[gun.key] = { count = count, price = price, market = market, reason = reason }
    end
  end
  CnR.ui("ammo", data)
end

function CnR.privateGun(id)
  local gun = bought[id]
  if gun and gun.issue then return gun end
end

-- NIESPRAWDZONE w grze: odczyt tylko z faktycznie zajętego slotu po wydaniu modelu.
function CnR.reportAmmo()
  if dressing or restoring or CnR.waiting or lastRole ~= "civ" or not next(slots) then return end
  local player, char = CnR.me()
  if not Game.DoesCharExist(char) or Game.IsPlayerDead(player) or Game.IsCharDead(char) then return end
  local changed
  for slot, gun in pairs(slots) do
    local w = Config.weapons[gun.key]
    if not w.melee and Game.GetCharWeaponInSlot(char, slot) == w.id and Game.HasCharGotWeapon(char, w.id) then
      local ammo = Game.GetAmmoInCharWeapon(char, w.id)
      if ammo >= 0 and ammo < gun.ammo and math.tointeger(ammo) then
        gun.ammo, changed = ammo, true
        Events.CallRemote("cnr:weapon:ammo", { gun.key, gun.issue, ammo })
      end
    end
  end
  if changed then offers() end
end

local function equip(id, gun, hold)
  if dressing or restoring then return end
  local slot = Game.GetWeapontypeSlot(id)
  loading[slot] = gun
  CnR.thread(function()
    local hash = Game.GetWeapontypeModel(id)
    local model = CnR.loadModel(gun.key .. " (" .. hash .. ")", hash)
    if not model then return end
    if loading[slot] == gun and not dressing and not restoring then
      if slots[slot] then CnR.reportAmmo() end
      local _, char = CnR.me()
      -- Dokupienie dodaje do tego, co jest w broni teraz: nie zabiera podniesionych i nie oddaje wystrzelonych.
      local old, total = slots[slot], gun.ammo
      if old and gun.count and old.key == gun.key and Game.GetCharWeaponInSlot(char, slot) == id then
        total = Game.GetAmmoInCharWeapon(char, id) + gun.count
      end
      gun.count = nil
      -- Broń czasowa i służbowa nie zgłasza zużycia. GTA może sumować naboje w slocie.
      slots[slot] = nil
      Game.GiveWeaponToChar(char, id, gun.ammo, false)
      if gun.issue then
        if not Config.weapons[gun.key].melee then Game.SetCharAmmo(char, id, total) end
        slots[slot] = gun
      end
      if hold then
        Game.SetCurrentCharWeapon(char, id, true)
        CnR.ui("inventory", CnR.inventoryState())
      end
    end
    Game.MarkModelAsNoLongerNeeded(model)
  end)
end

function CnR.giveWeapon(id, ammo, issue, count)
  for key, w in pairs(Config.weapons) do
    if w.id == id then
      local gun = { key = key, ammo = ammo, issue = issue, count = count }
      -- Wydanie bez numeru u cywila jest jednorazowe, nawet dla tego samego modelu.
      if issue or lastRole ~= "civ" or (dressing and not bought[id]) then bought[id] = gun end
      if issue then offers() end
      equip(id, gun)
      return
    end
  end
end

function CnR.equipPrivate(id)
  local gun = CnR.privateGun(id)
  if not gun then return end
  local slot = Game.GetWeapontypeSlot(id)
  local _, char = CnR.me()
  if slots[slot] ~= gun or Game.GetCharWeaponInSlot(char, slot) ~= id then
    equip(id, gun, true)
    return true
  end
end

local vest -- zmiana modelu zdejmuje kamizelkę, więc zakładamy ją dopiero po niej
local function wearVest()
  if not vest or dressing then return end
  local _, char = CnR.me()
  local now = Game.GetCharArmour(char)
  -- NIESPRAWDZONE w grze: ujemna wartość zdejmuje kamizelkę po odejściu z policji
  Game.AddArmourToChar(char, vest == 0 and -now or math.max(0, vest - now))
  vest = nil
end

CnR.hear("cnr:vest", function(armour)
  vest = armour
  wearVest()
end)

local function rearm()
  local _, char = CnR.me()
  Game.RemoveAllCharWeapons(char) -- inaczej broń służbowa zostałaby po zmianie roli
  slots, loading = {}, {}
  for id, gun in pairs(bought) do
    equip(id, gun)
    if lastRole == "civ" and not gun.issue then bought[id] = nil end
  end
  wearVest()
end

CnR.hear("cnr:role", function(name, model, value)
  local role = Config.roles[name]
  if not role then return end
  local same = name == lastRole
  bought, slots, loading = {}, {}, {}
  lastRole = name
  offers()
  parts, saved = {}, ""
  showLook()
  local busy = dressing
  dressing = { model = model, look = value, same = same and (not busy or busy.same) }
  for _, weapon in ipairs(role.weapons) do CnR.giveWeapon(weapon.id, weapon.ammo) end
  if busy then return end
  CnR.thread(function()
    while not CnR.spawned do Thread.Pause(100) end -- spawn ustawia własny model
    local request, ready, armour
    repeat
      request = dressing
      armour = armour or Game.GetCharArmour(select(2, CnR.me())) -- zmiana modelu zdejmuje kamizelkę
      ready = CnR.setModel(request.model) -- podczas ładowania gracz mógł wybrać kolejny strój
      if request ~= dressing then Thread.Pause(0) end
    until request == dressing
    dressing = nil
    if request.same and not vest then vest = armour end -- samo przebranie oddaje tę, którą gracz miał
    if ready and lastRole == "civ" then readLook(request.look) end
    rearm()
  end)
end)

local function restore()
  restoring, slots, loading = true, {}, {}
  CnR.thread(function()
    Thread.Pause(500) -- najpierw medic.lua stawia gracza na nogi
    restoring = nil
    if dressing then return end
    if lastRole == "civ" then readLook(saved) end
    rearm()
  end)
end
CnR.hear("cnr:jailed", restore)
CnR.hear("cnr:med:hospital", restore)
CnR.hear("cnr:med:revived", restore) -- medyk też stawia na nogi przez odrodzenie

local beforeLogin = CnR.state -- main.lua podmienia tabelę przy pierwszym cnr:state

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while true do
      Thread.Pause(Config.ammo.report)
      CnR.reportAmmo()
    end
  end)
  CnR.loop(function()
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
