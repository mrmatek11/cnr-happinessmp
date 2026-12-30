-- Strzelaniny: przeciwników tworzy i prowadzi klient otwierającego. Sam gra z lokalnymi, jak w falach,
-- we dwóch są sieciowi, żeby partner widział tych samych. NIESPRAWDZONE w grze: wnętrza i wersja dla dwóch.
local cfg = Config.missions
local draw, action = CnR.starts("mission", cfg)
local run, stopped

CnR.addAction(function()
  local id, char = CnR.me()
  if not run and not Game.IsPlayerDead(id) then return action(char) end
end)

local function forget(r, ped)
  local e = r.peds[ped]
  r.peds[ped] = nil
  if e.blip and Game.DoesBlipExist(e.blip) then Game.RemoveBlip(e.blip) end
end

local function stop()
  local r = run
  if not r then return end
  run = nil
  for ped in pairs(r.peds) do
    forget(r, ped)
    if r.leads and Game.DoesCharExist(ped) then Game.DeleteChar(ped) end
  end
  for _, model in pairs(r.models) do Game.MarkModelAsNoLongerNeeded(model) end
  CnR.unmark("mission_next")
  CnR.timer("mission", 0)
end

local function place(at, r)
  local _, char = CnR.me()
  Game.RequestCollisionAtPosn(at.x + 0.0, at.y + 0.0, at.z + 0.0)
  Game.SetCharCoordinates(char, at.x + 0.0, at.y + 0.0, at.z + 0.0)
  if at.heading then Game.SetCharHeading(char, at.heading + 0.0) end
  if r then
    -- Tylko w wątku misji. Punkt inside jest na posadzce, pytamy metr nad nią.
    local deadline = System.GetTime() + 3000
    local interior
    repeat
      Thread.Pause(50)
      if run ~= r or stopped then return end
      interior = Game.GetInteriorAtCoords(at.x + 0.0, at.y + 0.0, at.z + 1.0)
    until interior > 0 or System.GetTime() >= deadline
    if interior > 0 then
      local key = Game.GetHashKey(r.spot.room)
      Game.LoadSceneForRoomByKey(interior, key)
      Game.SetRoomForCharByKey(char, key)
      Thread.Pause(0)
      if run ~= r or stopped then return end
    end
    pcall(function() -- sama diagnostyka: jej błąd nie może zatrzymać misji
      local view = Game.GetKeyForViewportInRoom(Game.GetGameViewportId())
      Console.Log(("[cnr] %s interior=%s charInterior=%s room=%s viewport=%s scene=%s"):format(r.spot.name, interior,
        Game.GetInteriorFromChar(char), Game.GetKeyForCharInRoom(char), view, tostring(Game.IsInteriorScene())))
    end)
  else
    Game.ClearRoomForChar(char) -- NIESPRAWDZONE w grze: bez tego na ulicy zostaje pokój wnętrza
  end
end

-- żywa postać partnera albo nil
local function mateChar(r)
  if r.mate == 0 then return end
  local ok, id = pcall(Player.GetIDFromServerID, r.mate)
  if not ok or not id or id < 0 or not Game.IsNetworkPlayerActive(id) then return end
  local char = Game.GetPlayerChar(id)
  if char and char > 0 and Game.DoesCharExist(char) and not Game.IsCharDead(char) then return char end
end

local function position(char)
  local x, y, z = Game.GetCharCoordinates(char)
  return { x = x, y = y, z = z }
end

-- tylko z wątku: wczytanie modelu czeka
local function spawn(r, e)
  local model = r.models[e.model] or CnR.loadModel(e.model)
  if run ~= r then
    if model and not r.models[e.model] then Game.MarkModelAsNoLongerNeeded(model) end
    return
  end
  if not model then return end
  r.models[e.model] = model
  local ped = Game.CreateChar(cfg.charType, model, e.x + 0.0, e.y + 0.0, e.z + 0.0, r.mate ~= 0)
  if not ped or ped == 0 or not Game.DoesCharExist(ped) then return end
  local weapon = Config.weapons[e.weapon]
  Game.SetCharHeading(ped, e.heading + 0.0)
  -- Przeciwnicy stoją na różnych piętrach. Ich pokoje wybiera gra.
  Game.SetCharDefaultComponentVariation(ped)
  Game.SetBlockingOfNonTemporaryEvents(ped, true)
  Game.SetCharDropsWeaponsWhenDead(ped, false)
  Game.SetCharHealth(ped, cfg.health)
  Game.SetCharAccuracy(ped, cfg.accuracy)
  Game.GiveWeaponToChar(ped, weapon.id, weapon.ammo, true)
  r.peds[ped] = { blip = Game.AddBlipForChar(ped) }
  if r.mate ~= 0 then
    local id = Game.GetNetworkIdFromPed(ped)
    Game.SetNetworkIdExistsOnAllMachines(id, true)
    r.ids[#r.ids + 1] = id
  end
  return true
end

-- cel, który przeciwnik widzi, słyszy albo który go trafił; walczący wybiera najbliższego
local function targetFor(ped, awake, targets)
  local at, best, bestDist = position(ped), nil, math.huge
  for _, t in ipairs(targets) do
    local d = CnR.distance(at, t.at)
    if d < bestDist and (awake or d <= cfg.wake and math.abs(at.z - t.at.z) <= cfg.floor or t.shooting and d <= cfg.hear
      or Game.HasCharBeenDamagedByChar(ped, t.char, false)) then best, bestDist = t.char, d end
  end
  return best
end

local function lead(r)
  local _, me = CnR.me()
  local targets, here = {}, CnR.here()
  for _, char in ipairs({ me, mateChar(r) }) do
    targets[#targets + 1] = { char = char, at = position(char), shooting = Game.IsCharShooting(char) }
  end
  for i = #r.left, 1, -1 do
    local e = r.left[i]
    if CnR.distance(here, e) <= cfg.stream and spawn(r, e) then table.remove(r.left, i) end
    if run ~= r then return end
  end
  for ped, e in pairs(r.peds) do
    if not Game.DoesCharExist(ped) or Game.IsCharDead(ped) then
      forget(r, ped)
      if Game.DoesCharExist(ped) then Game.MarkCharAsNoLongerNeeded(ped) end
    elseif not e.awake or not Game.IsPedInCombat(ped) then
      local target = targetFor(ped, e.awake, targets)
      if target then
        e.awake = true
        Game.TaskCombat(ped, target)
      end
    end
  end
  local next_ = not next(r.peds) and r.left[#r.left]
  if next_ then CnR.marker("mission_next", next_.x, next_.y, next_.z, 3) else CnR.unmark("mission_next") end
  local now = System.GetTime()
  if now < r.renew then return end
  r.renew = now + cfg.renew
  if #r.ids > 0 then Events.CallRemote("cnr:mission:peds", { table.concat(r.ids, ",") }) end
  if #r.left == 0 and not next(r.peds) then Events.CallRemote("cnr:mission:clear", {}) end
end

-- partner tylko pokazuje kropki
local function follow(r)
  for id in pairs(r.wanted) do
    local ped = Game.GetPedFromNetworkId(id)
    if ped and ped > 0 and Game.DoesCharExist(ped) then
      r.wanted[id], r.known[id] = nil, true
      if not Game.IsCharDead(ped) then r.peds[ped] = { blip = Game.AddBlipForChar(ped) } end
    end
  end
  for ped in pairs(r.peds) do
    if not Game.DoesCharExist(ped) or Game.IsCharDead(ped) then forget(r, ped) end
  end
end

CnR.hear("cnr:mission:go", function(id, seat, mate, msLeft)
  if stopped then return end
  stop()
  CnR.unmark("mission")
  local spot = cfg.spots[id]
  local r = { spot = spot, leads = seat == 1, mate = mate, renew = 0, peds = {}, models = {}, ids = {},
    left = seat == 1 and table.move(spot.enemies, 1, #spot.enemies, 1, {}) or {}, wanted = {}, known = {} }
  run = r
  CnR.timer("mission", msLeft)
  CnR.thread(function()
    if run ~= r or stopped then return end
    if spot.inside then place(spot.inside[seat], r) end
    if run ~= r or stopped then return end
    if r.leads and mate ~= 0 then Game.ReserveNetworkMissionPeds(#spot.enemies) end
    while run == r do
      if r.leads then lead(r) else follow(r) end
      Thread.Pause(Config.tick)
    end
  end)
end)

CnR.hear("cnr:mission:peds", function(ids)
  if not run or run.leads then return end
  for text in ids:gmatch("%d+") do
    local id = math.tointeger(tonumber(text))
    if id and not run.known[id] then run.wanted[id] = true end
  end
end)

CnR.hear("cnr:mission:end", function(id, out)
  stop()
  if out then place(cfg.spots[id]) end
end)

CnR.onStop(function()
  stopped = true
  stop()
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while not stopped do
      Thread.Pause(CnR.spawned and not run and draw() and 0 or Config.tick)
    end
  end)
end)
