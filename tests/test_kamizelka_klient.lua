-- Przebranie w tej samej roli oddaje kamizelkę, zmiana roli nie; medyk i szpital oddają broń.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
local n = Client.natives
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "shared/text_ui", "client/main", "client/ui", "client/data")
local armour, given = 0, 0
n.HasModelLoaded = function() return true end
n.GetCharArmour = function() return armour end
n.AddArmourToChar = function(_, value) armour = armour + value end
n.ChangePlayerModel = function() armour = 0 end
n.GiveWeaponToChar = function() given = given + 1 end
CnR.spawned = true
local function role(name, skin) Mock.fire(0, "cnr:role", name, Config.skins[name][skin].model, "") Mock.run(1000) end
role("cop", 1)
Mock.fire(0, "cnr:vest", 50)
assert(armour == 50)
armour = 30
role("cop", 2)
assert(armour == 30, "przebranie zostawia tyle, ile było: " .. armour)
CnR.giveWeapon(Config.weapons.pistol.id, 50)
Mock.run(500)
for _, event in ipairs({ "cnr:med:revived", "cnr:med:hospital" }) do
  given = 0
  Mock.fire(0, event, 0.0, 0.0, 0.0, 0.0)
  Mock.run(1500)
  assert(given > 0, event)
end
armour = 30
role("civ", 1)
assert(armour == 0, "nowa rola bez starej kamizelki")
