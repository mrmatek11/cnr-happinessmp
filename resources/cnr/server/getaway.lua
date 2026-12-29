-- Kierowca na ucieczkę: pasażer z ekipy wpłaca łup, a kierowca dostaje stałą premię od serwera.
-- Kto siedzi za kierownicą, wie tylko klient. To zgłoszenie jedynie zawęża wybór: serwer sam sprawdza ekipę,
-- wspólną drogę według pozycji, łup, adres IP i limit pary.
local cfg = Config.getaway

CnR.on("cnr:driving", { CnR.oneOf({ true, false }) }, { guest = true }, function(player, driving)
  player.driving = driving
end)

local function driverOf(player)
  if player.driving or player.onFoot or not CnR.able(player) then return end
  for _, mate in ipairs(CnR.mates(player)) do
    if mate.driving and not mate.onFoot and mate.role == "civ" and CnR.able(mate)
      and CnR.near(player, mate, cfg.distance) then return mate end
  end
end

CnR.every(1000, function()
  for _, player in pairs(CnR.players) do
    local driver = player.role == "civ" and (player.loot > 0 or player.stars > 0) and driverOf(player)
    if driver then
      local ride = player.ride
      if not ride or ride.driver ~= driver then ride = { driver = driver, metres = 0 }; player.ride = ride end
      ride.metres = ride.metres + math.min(player.speed, driver.speed) -- co sekundę, więc m/s to metry
      ride.at = System.GetTime()
    end
  end
end)

-- śmierć, areszt, zmiana roli i wyjście kończą ucieczkę
CnR.onReset(function(player) player.ride = nil end)

-- po udanej wpłacie łupu w banku
function CnR.payDriver(player, cash)
  local ride = player.ride
  player.ride = nil
  if not ride or cash < cfg.minLoot or ride.metres < cfg.minDistance
    or System.GetTime() - ride.at > cfg.window then return end
  local driver = ride.driver
  if CnR.players[driver.id] ~= driver or driver.role ~= "civ" or not CnR.able(driver)
    or not CnR.sameParty(player, driver) or Player.GetIP(player.id) == Player.GetIP(driver.id)
    or not CnR.pairReady("getaway", driver, player) then return end
  CnR.pay(driver, cfg.money)
  CnR.addXp(driver, cfg.xp, true)
  CnR.say(driver, "getaway_paid", player.name, cfg.money, cfg.xp)
  CnR.say(player, "getaway_thanks", driver.name)
end
