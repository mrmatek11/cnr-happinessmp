-- Uszkodzone auta graczy: wezwanie mechanika, naprawa i zapłata.
-- Serwer nie widzi aut, więc o uszkodzeniu wie tylko z klienta kierowcy. Zmyślone zgłoszenia ograniczają
-- CnR.pairReady, minBroken i to, że miejsce auta musi być blisko właściciela, a mechanik blisko auta.
local cfg = Config.mech
local RESEND = 2000          -- co ile mechanicy dostają listę aut (ruch znacznika, nowi mechanicy)
local ORDER_VALID = 10000    -- tyle po rozkazie przyjmujemy "naprawione"
local orders = 0
local coord = CnR.num(-Config.pos.limit, Config.pos.limit)

-- każdemu mechanikowi cała lista: wezwania z daleka i to, co stoi obok
local function sendCalls()
  for _, mech in pairs(CnR.players) do
    if mech.role == "mech" then
      local list = {}
      for _, p in pairs(CnR.players) do
        local w = p.wreck
        if w and p ~= mech and (w.called or CnR.near(mech, w, cfg.nearDistance)) then
          list[#list + 1] = { id = p.id, x = w.x, y = w.y, z = w.z, called = w.called == true }
        end
      end
      if #list > 0 or mech.mechCalls then CnR.send(mech, "cnr:mech:calls", list) end
      mech.mechCalls = #list > 0
    end
  end
end
CnR.every(RESEND, sendCalls)

CnR.on("cnr:mech:broken", { coord, coord, coord }, {}, function(player, x, y, z)
  -- slack: pozycja gracza bywa o sekundę starsza od pozycji auta
  if not CnR.near(player, { x = x, y = y, z = z }, cfg.carDistance + Config.pos.slack) then return end
  local w = player.wreck or { since = System.GetTime() }
  w.x, w.y, w.z = x, y, z
  player.wreck = w
end)

-- Numer rozkazu = auto naprawione na ten rozkaz, 0 = tylko odwołanie (sprawne, zniszczone albo zostawione).
CnR.on("cnr:mech:fixed", { CnR.int(0), CnR.int(0) }, {}, function(player, order, issue)
  local w = player.wreck
  if not w then return end
  player.wreck = nil
  sendCalls()
  local fix = w.fix and w.fix[order]
  if not fix or System.GetTime() - fix.at > ORDER_VALID then return end
  local mech = fix.mech
  CnR.fixTruck(player, issue)
  CnR.say(player, "mech_fixed", mech.name)
  if CnR.players[mech.id] ~= mech then return end
  if not fix.earns or not CnR.pairReady("repair", mech, player) then return CnR.say(mech, "mech_free") end
  local bonus = CnR.bonus(mech, "repair")
  local money, xp = math.floor(cfg.reward * bonus), math.floor(cfg.xp * bonus)
  CnR.pay(mech, money)
  CnR.addXp(mech, xp)
  CnR.say(mech, "mech_reward", money, xp)
  CnR.did(mech, "repair")
end)

CnR.on("cnr:mech:repair", { CnR.int(0) }, { role = "mech", alive = true }, function(player, id)
  local target = CnR.players[id]
  if not target then return CnR.say(player, "no_target") end
  if target == player then return CnR.say(player, "mech_own") end
  local w = target.wreck
  if not w then return CnR.say(player, "mech_not_broken") end
  if not player.onFoot then return CnR.say(player, "mech_on_foot") end
  if not CnR.near(player, w, cfg.repairDistance) then return CnR.say(player, "too_far") end
  local now = System.GetTime()
  orders = orders + 1
  w.fix = w.fix or {} -- dwóch mechaników naraz: zarabia ten, którego rozkaz klient wykonał
  w.fix[orders] = { mech = player, at = now, earns = now - w.since >= cfg.minBroken }
  CnR.send(target, "cnr:mech:fix", orders) -- naprawia klient właściciela, bo to jego auto; wypłata po cnr:mech:fixed
end)

CnR.on("cnr:mech:request", {}, { alive = true }, function(player)
  local w = player.wreck
  if not w then return CnR.say(player, "mech_no_wreck") end
  if w.called then return CnR.say(player, "mech_waiting") end
  local mechs = {}
  for _, p in pairs(CnR.players) do
    if p.role == "mech" and p ~= player and CnR.able(p) then mechs[#mechs + 1] = p end
  end
  if #mechs == 0 then return CnR.say(player, "mech_none") end
  if not CnR.ready(player, "mech_call", cfg.callCooldown) then return CnR.say(player, "wait") end
  w.called = true
  CnR.say(player, "mech_called")
  for _, p in ipairs(mechs) do CnR.say(p, "mech_call", player.name, player.id) end
  sendCalls()
end)
