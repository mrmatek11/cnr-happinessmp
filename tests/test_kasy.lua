-- Sprzedawca za ladą: z punktu przed ladą (z plików mapy gry) musi się dać z nim porozmawiać.
Mock.load("shared/config", "shared/util")

-- id miejsca -> gdzie staje klient
local front = {
  [3] = { 888.6, -445.3 }, [4] = { -172.8, 287.4 }, [5] = { 1639.9, 226.0 }, [6] = { 1109.6, 1585.9 },
  [7] = { -1006.3, 1626.3 }, [8] = { 935.8, -491.8 }, [9] = { 17.7, 981.7 }, [10] = { 1201.2, -673.3 },
  [11] = { -434.5, 352.9 }, [12] = { -483.3, 157.4 }, [13] = { -388.2, 437.6 }, [14] = { 1188.3, 1701.8 },
  [15] = { 949.7, -270.4 }, [16] = { 1083.3, 646.7 }, [17] = { -333.2, 1389.9 },
}

for id, at in pairs(front) do
  local p = Config.places[id]
  local me = { x = at[1], y = at[2], z = p.z }
  local d = CnR.distance(me, p)
  assert(d >= 1 and d <= Config.npc.talk, "miejsce " .. id .. ": do sprzedawcy " .. d .. " m")
  -- patrzy w stronę klienta
  assert(p.inside)
  local a = math.rad(p.heading)
  assert(-math.sin(a) * (me.x - p.x) + math.cos(a) * (me.y - p.y) > 0.9 * d, "miejsce " .. id .. ": heading")
end
