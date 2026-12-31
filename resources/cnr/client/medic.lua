-- Wykrywanie śmierci, wezwania na mapie, wstawanie (samo wstawanie: CnR.raise).
local REPORT = 5000          -- ponawiamy, bo zgłoszenie mogło przepaść; serwer ignoruje powtórki
local SPRITE = 62

local down, nextReport = false, 0
local calls = {} -- ID rannego -> {x, y, z}

local function isDead()
  return Game.IsPlayerDead(Game.GetPlayerId())
end

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    while true do
      if CnR.spawned then
        if isDead() then
          if not down then
            if CnR.closeMenu and CnR.menu ~= "login" then CnR.closeMenu() end -- otwarte menu zabiera klawisz akcji
            CnR.ui("dead", { text = CnR.t(CnR.lang, "med_down") })
          end
          down = true
          local now = System.GetTime()
          if now >= nextReport then
            nextReport = now + REPORT
            Events.CallRemote("cnr:med:down", {})
          end
        elseif down then
          down, nextReport = false, 0
          CnR.waiting = nil
          CnR.ui("dead", {})
          Events.CallRemote("cnr:med:up", {})
        end
      end
      Thread.Pause(100)
    end
  end)
end)

CnR.hear("cnr:med:wait", function(msLeft, name)
  CnR.waiting = System.GetTime() + msLeft
  CnR.ui("dead", { text = CnR.t(CnR.lang, "med_wait", name), ms = msLeft })
  if not (CnR.uiReady and CnR.uiReady()) then CnR.show("med_wait", name) end -- bez strony nie ma nakładki
end)

-- `down = true` po rozkazie: pętla wyśle cnr:med:up, także gdy gra odrodziła nas wcześniej sama.
CnR.hear("cnr:med:revived", function()
  down = true
  if not isDead() then return end
  local _, char = CnR.me()
  local x, y, z = Game.GetCharCoordinates(char)
  CnR.raise(x, y, z, Game.GetCharHeading(char))
end)

-- /respawn zdrowego gracza; śmierć zgłasza pętla wyżej
CnR.hear("cnr:med:fall", function()
  local _, char = CnR.me()
  Game.SetCharHealth(char, 99)
end)

CnR.hear("cnr:med:hospital", function(x, y, z, heading)
  down = true
  Game.RequestCollisionAtPosn(x + 0.0, y + 0.0, z + 0.0)
  CnR.raise(x, y, z, heading)
end)

local function drop(target)
  calls[target] = nil
  CnR.unmark("med" .. target)
end

CnR.hear("cnr:med:call", function(target, _, x, y, z, active)
  if not active then return drop(target) end
  calls[target] = { x = x, y = y, z = z }
  if not CnR.playerMap then CnR.marker("med" .. target, x, y, z, SPRITE) end
end)

CnR.hear("cnr:role", function(role)
  if role == "med" then return end
  for target in pairs(calls) do drop(target) end
end)

local function nearest()
  local here, best, bestDist = CnR.here(), nil, math.huge
  for target, p in pairs(calls) do
    local d = CnR.distance(here, p)
    if d < bestDist then best, bestDist = target, d end
  end
  return best
end

CnR.addAction(function()
  if CnR.waiting and System.GetTime() >= CnR.waiting then
    return { allowed = true, text = CnR.t(CnR.lang, "med_action_hospital"), run = function() if CnR.waiting then Events.CallRemote("cnr:med:respawn", {}) end end }
  end
  if CnR.state.role ~= "med" or isDead() then return end
  local target = nearest()
  if target and CnR.distance(CnR.here(), calls[target]) <= Config.medic.reviveDistance then
    return { text = CnR.t(CnR.lang, "med_action_revive"), run = function() Events.CallRemote("cnr:med:revive", { target }) end }
  end
end)

CnR.command("/revive", function(arg)
  local target
  if arg then
    target = math.tointeger(tonumber(arg))
    if not target then return CnR.show("med_usage") end
  else
    target = nearest()
    if not target then return CnR.show(CnR.state.role == "med" and "med_no_calls" or "wrong_role") end
  end
  Events.CallRemote("cnr:med:revive", { target })
end)

CnR.sends("/respawn", "cnr:med:respawn")
