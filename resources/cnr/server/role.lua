-- Rola, strój, wygląd i broń służbowa.

-- służba zaczyna się i przebiera w bazie, mechanik także w warsztacie, a policja na komisariacie
local function atStation(player, role)
  if role == "med" then return CnR.inBase(player) end
  return CnR.atPlace(player, role == "mech" and "garage" or "police")
end

-- model i broń roli, w ostatnim stroju
function CnR.dress(player)
  local row = Database.Select("SELECT skin FROM skins WHERE account_id = ? AND role = ?", { player.account, player.role })[1]
  local skins = Config.skins[player.role]
  player.skin = row and skins[row.skin] and row.skin or 1
  local look = player.role == "civ" and Database.Select("SELECT parts FROM looks WHERE account_id = ? AND skin = ?",
    { player.account, player.skin })[1]
  CnR.send(player, "cnr:role", player.role, skins[player.skin].model, look and look.parts or "")
  CnR.sendUi(player, "skin", { role = player.role, id = player.skin })
  if player.role == "cop" then -- nóż i pistolet daje klient z Config.roles
    for _, arm in ipairs(Config.police.arms) do
      local weapon = Config.weapons[arm.key]
      if CnR.rankOf(player) >= arm.rank then CnR.send(player, "cnr:weapon:give", weapon.id, weapon.ammo) end
    end
  end
  if player.role ~= "civ" then return end -- kupiona broń jest prywatna i czeka na powrót do cywila
  if not player.guns then
    player.guns = {}
    for _, row in ipairs(Database.Select("SELECT weapon, ammo FROM weapons WHERE account_id = ?", { player.account })) do
      if Config.weapons[row.weapon] then player.guns[row.weapon] = { ammo = row.ammo } end
    end
  end
  for key, gun in pairs(player.guns) do
    CnR.issueWeapon(player, key, gun)
  end
end

local look = Config.look
CnR.on("cnr:look", { CnR.str(look.maxLength) }, { role = "civ", alive = true }, function(player, parts)
  local seen = {}
  for part in (parts .. ","):gmatch("(.-),") do
    local c, d, t = part:match("^(%d+):(%d+):(%d+)$")
    c, d, t = tonumber(c), tonumber(d), tonumber(t)
    if not c or c > look.lastPart or d > look.lastDrawable or t > look.lastTexture or seen[c] then return end
    if part ~= c .. ":" .. d .. ":" .. t then return end
    seen[c] = true
  end
  if player.stars > 0 then return CnR.say(player, "skin_wanted") end
  if not CnR.atPlace(player, "clothes") then return CnR.say(player, "skin_where") end
  if player.money < look.price then return CnR.say(player, "no_money") end
  if not CnR.addMoney(player, -look.price, function()
    return Database.Execute("INSERT OR REPLACE INTO looks (account_id, skin, parts) VALUES (?, ?, ?)",
      { player.account, player.skin, parts }) == 1
  end) then return CnR.say(player, "payment_failed") end
  CnR.send(player, "cnr:look:saved", parts)
  CnR.say(player, "skin_done", look.price)
end)

CnR.on("cnr:skin", { CnR.int(1) }, { alive = true }, function(player, id)
  local skin = player.role and Config.skins[player.role][id]
  if not skin or id == player.skin then return end
  if player.role == "civ" and not CnR.atPlace(player, "clothes") then return CnR.say(player, "skin_where") end
  if player.role ~= "civ" and not atStation(player, player.role) then return CnR.say(player, "not_in_base") end
  if player.stars > 0 then return CnR.say(player, "skin_wanted") end
  if CnR.rankOf(player) < skin.level then return CnR.say(player, player.role == "civ" and "low_level" or "low_rank", skin.level) end
  if player.money < skin.price then return CnR.say(player, "no_money") end
  if not CnR.addMoney(player, -skin.price, function()
    return Database.Execute("INSERT OR REPLACE INTO skins (account_id, role, skin) VALUES (?, ?, ?)",
      { player.account, player.role, id }) == 1
  end) then return CnR.say(player, "payment_failed") end
  CnR.dress(player)
  CnR.say(player, "skin_done", skin.price)
end)

-- kamizelka służbowa; osobno od stroju, żeby przebieranie jej nie odnawiało
function CnR.giveVest(player)
  local armour = 0
  for _, v in ipairs(Config.police.vests) do
    if CnR.rankOf(player) >= v.rank then armour = v.armour end
  end
  CnR.send(player, "cnr:vest", armour)
end

function CnR.setRole(player, role)
  local wasCop = player.role == "cop"
  CnR.reset(player)
  player.role = role
  CnR.loadRank(player)
  CnR.dress(player)
  if role == "cop" then CnR.giveVest(player) elseif wasCop then CnR.send(player, "cnr:vest", 0) end
  CnR.sendState(player)
  CnR.say(player, "role_now", CnR.t(player.lang, "role_" .. role))
end

-- czy jest miejsce w roli; limit ma tylko policja
function CnR.roleFree(role)
  if role ~= "cop" then return true end
  local cops, total = 0, 0
  for _, other in pairs(CnR.players) do
    if other.account then
      total = total + 1
      if other.role == "cop" and CnR.active(other) then cops = cops + 1 end
    end
  end
  return CnR.canBeCop(cops, total)
end

CnR.on("cnr:role:pick", { CnR.oneOf({ "civ", "cop", "med", "mech" }) }, { alive = true }, function(player, role)
  local name = CnR.t(player.lang, "role_" .. role)
  if player.role == role then return CnR.say(player, "role_same", name) end
  if not atStation(player, role) then return CnR.say(player, "not_in_base") end
  if player.stars > 0 then return CnR.say(player, "role_wanted") end
  if CnR.inChase(player) then return CnR.say(player, "role_chase") end
  if player.job then return CnR.say(player, "role_job") end
  if not CnR.roleFree(role) then return CnR.say(player, "role_cop_full") end
  CnR.setRole(player, role)
end)

-- broń służbowa i amunicja od nowa
CnR.on("cnr:gear", {}, { role = "cop", alive = true }, function(player)
  if not atStation(player, "cop") then return CnR.say(player, "not_in_base") end
  if not CnR.ready(player, "gear", Config.police.gearCooldown) then return CnR.say(player, "wait") end
  CnR.dress(player)
  CnR.giveVest(player)
  CnR.say(player, "gear_done")
end)
