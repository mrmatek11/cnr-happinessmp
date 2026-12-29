-- Taniec w klubie i trasa do dzisiejszego klubu. O nagrodach decyduje serwer.
local cfg = Config.club
local SPRITE = 51 -- "Club"

CnR.sends("/club", "cnr:club")
CnR.sends("/dance", "cnr:dance")

CnR.hear("cnr:club", function(x, y, z, active)
  if not active then return CnR.unmark("club") end
  CnR.marker("club", x, y, z, SPRITE, true)
end)

CnR.hear("cnr:dance", function()
  Thread.Create(function()
    local _, char = CnR.me()
    local list = Game.IsCharMale(char) and cfg.dances.male or cfg.dances.female
    local dance = list[math.random(#list)]
    Game.RequestAnims(dance[1])
    local limit = System.GetTime() + 3000
    while not Game.HaveAnimsLoaded(dance[1]) do
      if System.GetTime() > limit then return end
      Thread.Pause(50)
    end
    if Game.IsCharDead(char) or Game.IsCharInAnyCar(char) then return Game.RemoveAnims(dance[1]) end
    -- pierwsza flaga to pętla (tak w skryptach gry); NIESPRAWDZONE tutaj, więc koniec i tak wymuszamy sami
    Game.TaskPlayAnim(char, dance[2], dance[1], 8.0, true, false, false, false, cfg.dance)
    Thread.Pause(cfg.dance)
    if Game.DoesCharExist(char) and not Game.IsCharDead(char) and not Game.IsCharInAnyCar(char) then Game.ClearCharTasks(char) end
    Game.RemoveAnims(dance[1])
  end)
end)
