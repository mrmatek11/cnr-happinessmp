-- Atrapa GTA: pistolet i deagle dzielą slot i licznik nabojów.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "client/main", "client/ui", "client/data")
local n, id, ammo, dead = Client.natives, 0, 0, false
n.GetWeapontypeSlot = function() return 2 end
n.GetCharWeaponInSlot = function() return id end
n.HasCharGotWeapon = function(_, w) return w == id end
n.GetAmmoInCharWeapon = function() return ammo end
n.GiveWeaponToChar = function(_, w, count) id, ammo = w, ammo + count end
n.SetCharAmmo = function(_, w, count) assert(id == w) ammo = count end
n.IsPlayerDead = function() return dead end
Mock.builtin("scriptInit")
CnR.spawned = true
Client.ready()
local function role(name)
  Mock.fire(0, "cnr:role", name, Config.skins[name][1].model, "")
  Mock.run(500)
end
local function reports() return Client.count(Client.sent, "cnr:weapon:ammo") end
role("civ")
CnR.giveWeapon(7, 120, 1)
Mock.run(200)
assert(ammo == 120)
-- podniesione naboje: widać je w kole, a dokupienie ich nie zabiera
ammo = 152
CnR.reportAmmo()
assert(Client.count(Client.sent, "cnr:weapon:ammo") == 0 and CnR.inventoryState().weapons[1].ammo == 152)
CnR.giveWeapon(7, 240, 1, 120)
Mock.run(200)
assert(ammo == 272)
-- strzały między zakupem a wydaniem nie wracają, serwer dostaje stan z nowym numerem
ammo = 100
CnR.giveWeapon(7, 220, 2, 120)
ammo = 90
Mock.run(200)
assert(ammo == 210)
CnR.reportAmmo()
local _, fresh = Client.count(Client.sent, "cnr:weapon:ammo")
assert(fresh.args[2] == 2 and fresh.args[3] == 210)
Client.sent = {}
id, ammo = 0, 0
role("civ")
CnR.giveWeapon(7, 120, 1)
Mock.run(200)
assert(ammo == 120)
local offer = Client.shown("ammo").pistol
assert(offer.count == 120 and offer.price == 60 and offer.market == 45)
ammo = 33
Mock.run(Config.ammo.report)
CnR.reportAmmo()
local count, last = reports()
assert(count == 1 and last.args[1] == "pistol" and last.args[2] == 1 and last.args[3] == 33)
id, ammo = 9, 0 -- GTA wyparło pistolet bez wydania nowej broni przez skrypt
CnR.reportAmmo()
assert(reports() == 1 and CnR.privateGun(7).ammo == 33)
id, dead, ammo = 7, true, 0
CnR.reportAmmo()
Mock.fire(0, "cnr:med:hospital")
dead = false
CnR.reportAmmo()
Mock.run(800)
assert(ammo == 33 and reports() == 1)
CnR.giveWeapon(9, 80, 2)
Mock.run(200)
assert(id == 9 and ammo == 80)
ammo = 0
CnR.reportAmmo()
assert(reports() == 2 and CnR.privateGun(7).ammo == 33)
local inv = CnR.inventoryState()
assert(#inv.weapons == 2 and inv.weapons[2].ammo == 0)
assert(CnR.holdWeapon("pistol"))
Mock.run(200)
assert(id == 7 and ammo == 33)
CnR.giveWeapon(7, 120) -- redzone
Mock.run(200)
ammo = 0
CnR.reportAmmo()
assert(reports() == 2 and CnR.privateGun(7).ammo == 33)
Mock.fire(0, "cnr:jailed")
Mock.run(800)
assert(CnR.privateGun(7).ammo == 33)
n.HasModelLoaded = function() return false end
CnR.giveWeapon(7, 153, 3)
Mock.run(100)
assert(CnR.privateGun(7).ammo == 153)
role("cop")
n.HasModelLoaded = function() return true end
Mock.run(500)
assert(id == 7 and not CnR.privateGun(7))
ammo = 0
CnR.reportAmmo()
assert(reports() == 2 and not CnR.privateGun(7))
