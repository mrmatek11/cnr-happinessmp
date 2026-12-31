-- Swobodna gra: okradanie przechodniów i skrytki dnia.
local mug, stash = Config.mug, Config.stash

-- Przechodnia widzi tylko klient. Serwer pilnuje przerwy i tego, żeby każdy napad był w innym miejscu.
CnR.on("cnr:mug", {}, { role = "civ", alive = true }, function(player)
  if player.waves or not player.onFoot or CnR.occupied(player) then return end
  if player.mugAt and CnR.near(player.mugAt, player, mug.move) then return CnR.say(player, "mug_moved", mug.move) end
  if not CnR.ready(player, "mug", mug.cooldown) then return CnR.say(player, "wait") end
  player.mugAt = player.pos
  local bonus = CnR.bonus(player, "mug")
  local cash = math.floor(math.random(mug.min, mug.max) * bonus)
  player.loot = player.loot + cash
  CnR.addCrime(player, Config.crimes.mugging, false) -- wysyła też nowy stan
  CnR.addXp(player, math.floor(mug.xp * bonus))
  CnR.say(player, "mug_done", cash)
  CnR.did(player, "mug")
end)

-- Skrytki: te same dla wszystkich, co dzień inne. Miejsca zna tylko serwer; klient dostaje najbliższą dopiero z bliska.
local today, spots = nil, {}

local function shuffle(id, day) return ((id * 7919) ~ (day * 104729)) * 2654435761 & 0xffffffff end

local function refresh()
  local day = CnR.today()
  if day == today then return end
  local ids = {}
  for id, place in ipairs(Config.places) do
    if not place.disabled and not place.inside and not place.atBase and place.kind ~= "base" then ids[#ids + 1] = id end
  end
  table.sort(ids, function(a, b)
    local x, y = shuffle(a, day), shuffle(b, day)
    return x < y or x == y and a < b
  end)
  today, spots = day, table.move(ids, 1, math.min(stash.count, #ids), 1, {})
end

local function foundBy(player)
  if player.stashDay ~= today then
    player.stashDay, player.stashes = today, CnR.claimedDaily(player, today, "stash:")
  end
  return player.stashes
end

-- najbliższa nieznaleziona: miejsce, odległość, klucz; na końcu liczba znalezionych
local function nearest(player)
  local found, count, best, bestAt, bestKey = foundBy(player), 0, nil, math.huge, nil
  for _, id in ipairs(spots) do
    local place, key = Config.places[id], "stash:" .. id
    local d = CnR.distance(player.pos, place)
    if found[key] then count = count + 1
    elseif not place.disabled and d < bestAt then best, bestAt, bestKey = place, d, key end
  end
  return best, bestAt, bestKey, count
end

local function show(player, place)
  if player.stashShown == place then return end
  player.stashShown = place
  if place then CnR.send(player, "cnr:stash", place.x, place.y, place.z, true)
  else CnR.send(player, "cnr:stash", 0, 0, 0, false) end
end

local function reward(player, money, xp)
  local bonus = CnR.bonus(player, "stash")
  money, xp = math.floor(money * bonus), math.floor(xp * bonus)
  CnR.pay(player, money)
  CnR.addXp(player, xp, true)
  return money, xp
end

-- Znaleziona dopiero po zapisie. Po odmowie następny takt czyta stan z bazy i, gdy wpisu tam nie ma, próbuje znowu.
local function claim(player, key)
  local ok, new = pcall(CnR.claimDaily, player, today, key)
  if ok and new then
    player.stashes[key] = true
    return true
  end
  player.stashDay = nil
  if not ok and CnR.ready(player, "stash_error", Config.minute) then Console.Log("[cnr] Błąd zapisu skrytki: " .. tostring(new)) end
  return false
end

local function open(player, key, count)
  if not claim(player, key) then return end
  show(player, nil)
  local money, xp = reward(player, stash.money, stash.xp)
  CnR.say(player, "stash_found", count, #spots, money, xp)
  CnR.did(player, "stash")
end

CnR.on("cnr:stash", {}, {}, function(player)
  if not CnR.near(player, player, 0) then return CnR.say(player, "work_no_pos") end
  refresh()
  local place, d, _, count = nearest(player)
  if not place then return CnR.say(player, "stash_none", count) end
  CnR.say(player, "stash_hint", count, #spots, math.ceil(d / 10) * 10)
end)

CnR.every(Config.tick, function()
  refresh()
  for _, player in pairs(CnR.players) do
    if CnR.able(player) and CnR.near(player, player, 0) then
      local place, d, key, count = nearest(player)
      if place and d <= stash.radius and player.onFoot then open(player, key, count + 1)
      else show(player, d <= stash.show and place or nil) end
      -- osobno od ostatniej skrytki, żeby nieudany zapis premii też się ponowił
      if count > 0 and count == #spots and not player.stashes["stash:all"] and claim(player, "stash:all") then
        CnR.say(player, "stash_set", reward(player, stash.allMoney, stash.allXp))
      end
    end
  end
end)
