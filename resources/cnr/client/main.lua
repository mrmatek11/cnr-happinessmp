CnR.spawned = false -- true po pierwszym postawieniu na mapie

function CnR.show(key, ...)
  Chat.AddMessage(CnR.t(Config.lang, key, ...))
end

-- Stawia gracza na nogi w podanym miejscu; działa dla żywego i dla martwego.
function CnR.raise(x, y, z, heading)
  local id = Game.GetPlayerId()
  Game.ResurrectNetworkPlayer(id, x, y, z, heading)
  local char = Game.GetPlayerChar(id)
  Game.ClearCharTasksImmediately(char)
  Game.SetCharHealth(char, Config.medic.health)
end

-- Gra sama nie stawia gracza na mapie, musi to zrobić skrypt. Wołać z wątku.
function CnR.spawn()
  local s = Config.spawn
  local id = Game.GetPlayerId()
  local model = Game.GetHashKey(s.model)
  if not Game.IsCharModel(Game.GetPlayerChar(id), model) then
    Game.RequestModel(model)
    while not Game.HasModelLoaded(model) do Thread.Pause(0) end
    Game.ChangePlayerModel(id, model)
    Game.MarkModelAsNoLongerNeeded(model)
  end
  Game.RequestCollisionAtPosn(s.x, s.y, s.z)
  CnR.raise(s.x, s.y, s.z, s.heading)

  local char = Game.GetPlayerChar(id)
  Game.SetCharVisible(char, true)
  Game.SetCharCollision(char, true)
  Game.FreezeCharPosition(char, false)
  Game.SetPlayerControlForNetwork(id, true, false)
  Game.CamRestoreJumpcut()
  Game.ForceLoadingScreen(false)
  Game.DoScreenFadeIn(500)
  CnR.spawned = true
end

Events.Subscribe("sessionInit", function()
  Thread.Create(CnR.spawn)
end)

Events.Subscribe("scriptInit", function()
  Events.CallRemote("cnr:join", { tostring(Player.GetRockstarID()), Config.lang })
  CnR.show("welcome")
  CnR.show("data_notice")

  Thread.Create(function()
    while true do
      if CnR.spawned then
        local char = Game.GetPlayerChar(Game.GetPlayerId())
        local x, y, z = Game.GetCharCoordinates(char)
        Events.CallRemote("cnr:pos", { x, y, z, not Game.IsCharInAnyCar(char) })
      end
      Thread.Pause(Config.pos.interval)
    end
  end)
end)

Events.Subscribe("chatCommand", function(text)
  if text == "/pos" then
    CnR.show("pos", Game.GetCharCoordinates(Game.GetPlayerChar(Game.GetPlayerId())))
  end
end)
