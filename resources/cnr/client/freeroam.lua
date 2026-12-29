-- Swobodna gra u klienta: przechodzień na muszce i znacznik pobliskiej skrytki.
local cfg = Config.mug
local victim, until_, nextMug, mugAt = nil, 0, 0, nil
local busy = {}  -- napad, zadanie i wyścig: serwer i tak by odmówił
local stash, cash -- skrytka w pobliżu; własna gotówka w miejscu śmierci

CnR.hear("cnr:rob", function(_, msLeft) busy.rob = msLeft > 0 or nil end)
CnR.hear("cnr:job", function(kind) busy.job = kind ~= "" or nil end)
CnR.hear("cnr:race", function(kind) busy.race = kind ~= "" or nil end)

CnR.hear("cnr:stash", function(x, y, z, near)
  stash = near and { x = x + 0.0, y = y + 0.0, z = z + 0.0 } or nil
  if stash then CnR.marker("stash", x, y, z, 0) CnR.show("stash_near") else CnR.unmark("stash") end
end)
-- licznik na ekranie: kwota, odległość i czas; strona tylko wyświetla
local function showCash(now)
  CnR.ui("drop", { cash = cash.cash, ms = math.max(0, cash.ends - now), total = Config.medic.dropTime,
    distance = CnR.distance(CnR.here(), cash) })
end
CnR.hear("cnr:drop", function(x, y, z, active, amount, msLeft)
  cash = active and { x = x + 0.0, y = y + 0.0, z = z + 0.0, cash = amount, ends = System.GetTime() + msLeft } or nil
  if cash then
    CnR.marker("cash", x, y, z, 0, true)
    if CnR.spawned then showCash(System.GetTime()) end
  else
    CnR.unmark("cash")
    CnR.ui("drop", {})
  end
end)
CnR.sends("/stash", "cnr:stash")

local function armed(char)
  local usable, weapon = Game.GetCurrentCharWeapon(char)
  return usable and weapon ~= 0
end

local function alive(ped) return Game.DoesCharExist(ped) and not Game.IsCharDead(ped) end

-- Przechodzień, w którego celujemy. Postacie z misji pomijamy: to gracze, sprzedawcy, policja i bandyci.
local function aimed(id, char)
  for _, ahead in ipairs({ 2.5, 6.0 }) do
    local x, y, z = Game.GetOffsetFromCharInWorldCoords(char, 0.0, ahead, 0.0)
    local found, ped = Game.GetClosestChar(x, y, z, 4.0, true, false)
    if found and ped ~= char and alive(ped) and not Game.IsPedAMissionPed(ped) and not Game.IsCharInAnyCar(ped)
      and (Game.IsPlayerFreeAimingAtChar(id, ped) or Game.IsPlayerTargettingChar(id, ped)) then return ped end
  end
end

local function free(id, char)
  return CnR.state.role == "civ" and not next(busy) and not CnR.menu and not Game.IsPlayerDead(id)
    and not Game.IsCharInAnyCar(char) and armed(char)
end

local function release(char, robbed)
  local ped = victim
  victim = nil
  if not alive(ped) then return end
  Game.SetBlockingOfNonTemporaryEvents(ped, false)
  Game.ClearCharTasks(ped)
  if robbed then Game.TaskSmartFleeChar(ped, char, 100.0, 20000) end
end

local function step(now)
  local id, char = CnR.me()
  local ok = free(id, char)
  if victim then
    local near = false
    if ok and alive(victim) then
      local x, y, z = Game.GetCharCoordinates(victim)
      near = CnR.distance(CnR.here(), { x = x, y = y, z = z }) <= cfg.range
    end
    if not near then
      CnR.timer("mug", 0)
      nextMug = now + 2000
      return release(char)
    end
    if now < until_ then return end
    nextMug, mugAt = now + cfg.cooldown, CnR.here()
    Events.CallRemote("cnr:mug", {})
    return release(char, true)
  end
  if not ok or now < nextMug or mugAt and CnR.distance(CnR.here(), mugAt) <= cfg.move then return end
  victim = aimed(id, char)
  if not victim then return end
  until_ = now + cfg.hold
  Game.SetBlockingOfNonTemporaryEvents(victim, true)
  Game.TaskHandsUp(victim, cfg.hold + 1000)
  CnR.timer("mug", cfg.hold)
end

CnR.onStop(function() if victim then release(1) end end)

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    local nextStep = 0
    while true do
      local now = System.GetTime()
      if CnR.spawned and now >= nextStep then
        nextStep = now + 200
        step(now)
        if cash then showCash(now) end
      end
      if stash then Game.DrawCheckpoint(stash.x, stash.y, stash.z - 1.0, 1.5, 80, 220, 120) end
      if cash then Game.DrawCheckpoint(cash.x, cash.y, cash.z - 1.0, 1.5, 80, 220, 120) end
      Thread.Pause((stash or cash) and 0 or 200)
    end
  end)
end)
