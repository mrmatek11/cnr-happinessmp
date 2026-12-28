-- Bandyci fal: lokalni jak patrole z bots.lua, inni gracze ich nie widzą.
-- Ile i kiedy decyduje serwer; cisza od serwera sprząta wszystko.
local cfg = Config.waves
local peds = {} -- uchwyt -> true, tylko utworzone tutaj
local run, stopped

local function removePed(ped)
  peds[ped] = nil
  if Game.DoesCharExist(ped) then Game.DeleteChar(ped) end
end

local function clear()
  for ped in pairs(peds) do removePed(ped) end
  if run and run.model then
    Game.MarkModelAsNoLongerNeeded(run.model)
    run.model = nil
  end
end

local function stop()
  if not run then return end
  clear()
  run = nil
  CnR.unmark("waves")
  CnR.timer("waves", 0)
end

local function road(me)
  for _ = 1, cfg.attempts do
    local angle = math.random() * 2 * math.pi
    local r = math.random(cfg.minSpawn, cfg.maxSpawn)
    local ok, x, y, z = Game.GetClosestCarNodeWithHeading(
      me.x + r * math.cos(angle), me.y + r * math.sin(angle), me.z + 0.0)
    if ok and CnR.distance(me, { x = x, y = y, z = z }) >= cfg.minSpawn then return x, y, z end
  end
end

local function spawn(target)
  local current, wave = run, run.wave
  local level = cfg.levels[wave]
  if not current.model then
    local model = CnR.loadModel(level.model)
    if not model then return end
    -- w czasie ładowania fala mogła się skończyć
    if run ~= current or run.wave ~= wave or run.left == 0 then return Game.MarkModelAsNoLongerNeeded(model) end
    run.model = model
  end
  local me, weapon = CnR.here(), Config.weapons[level.weapon]
  for _ = 1, run.left do
    local x, y, z = road(me)
    if not x then break end
    local ped = Game.CreateChar(cfg.charType, run.model, x, y, z, false)
    if ped and ped ~= 0 and Game.DoesCharExist(ped) then
      peds[ped], run.left = true, run.left - 1
      Game.SetCharDefaultComponentVariation(ped)
      Game.SetBlockingOfNonTemporaryEvents(ped, true)
      Game.SetCharDropsWeaponsWhenDead(ped, false)
      Game.SetCharHealth(ped, level.health)
      Game.SetCharAccuracy(ped, level.accuracy)
      Game.GiveWeaponToChar(ped, weapon.id, weapon.ammo, true)
      Game.TaskCombat(ped, target)
    end
  end
  if run.left == 0 then
    Game.MarkModelAsNoLongerNeeded(run.model)
    run.model = nil
  end
end

local function tick()
  local id, target = CnR.me()
  if System.GetTime() >= run.expires or Game.IsPlayerDead(id) or not Game.DoesCharExist(target) then return stop() end
  local me = CnR.here()
  for ped in pairs(peds) do
    if not Game.DoesCharExist(ped) or Game.IsCharDead(ped) then
      removePed(ped)
    else
      local x, y, z = Game.GetCharCoordinates(ped)
      if CnR.distance(me, { x = x, y = y, z = z }) > cfg.remove then removePed(ped) end
    end
  end
  if run.left > 0 then
    spawn(target)
  elseif run.count > 0 and not run.sent and not next(peds) then
    run.sent = true
    Events.CallRemote("cnr:waves:clear", { run.wave })
  end
end

CnR.hear("cnr:waves", function(wave, count, x, y, z, msLeft)
  if stopped or wave == 0 then return stop() end
  if not run then
    run = {}
    CnR.marker("waves", x, y, z, 3)
  end
  run.expires = System.GetTime() + cfg.expiry
  if run.wave == wave and run.count == count then return end
  clear()
  run.wave, run.count, run.left, run.sent = wave, count, count, false
  CnR.timer("waves", msLeft)
end)

CnR.hear("cnr:waves:site", function(x, y, z, msLeft)
  if stopped or msLeft <= 0 then return CnR.unmark("waves_site") end
  CnR.marker("waves_site", x, y, z, 3)
end)

CnR.sends("/waves", "cnr:waves")

Events.Subscribe("resourceStop", function(name)
  if name ~= "cnr" then return end
  stopped = true
  stop()
  CnR.unmark("waves_site")
end)

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while not stopped do
      if run then tick() end
      Thread.Pause(Config.tick)
    end
  end)
end)
