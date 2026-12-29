-- Wszystkie pliki klienta naraz, w kolejności z meta.xml: każda komenda, każde zdarzenie z serwera i kilka sekund pętli.
-- Atrapa sprawdza typy argumentów natywów, więc zły argument w rzadkiej komendzie też tu wyjdzie.
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
local meta = assert(io.open(ROOT .. "/resources/cnr/meta.xml")):read("a")
local commands, where = {}, "start"
Client.natives.GetCharCoordinates = function() return Config.spawn.x + 0.0, Config.spawn.y + 0.0, Config.spawn.z + 0.0 end
Client.natives.IsCharModel = function() return true end
Client.natives.IsCarModel = function() return true end
for src in meta:gmatch('type="%a+" src="([^"]+)%.lua"') do
  if not src:find("^server/") then
    Mock.load(src)
    if src == "client/main" then
      local command = CnR.command
      CnR.command = function(name, fn) commands[#commands + 1] = name; return command(name, fn) end
    end
  end
end
assert(#commands > 60, "za mało komend: " .. #commands)
local function try(label, fn)
  local ok, err = pcall(fn)
  assert(ok, label .. ": " .. tostring(err))
end
Mock.builtin("sessionInit")
Mock.builtin("scriptInit")
Client.ready()
Mock.run(3000)
assert(CnR.spawned)
for _, role in ipairs({ "civ", "cop", "med", "mech" }) do
  for _, sub in ipairs(Mock.subs["cnr:state"]) do sub.fn(role, 5000, 900, 9, 0, 100, 1, 0) end
  for _, name in ipairs(commands) do
    for _, args in ipairs({ "", " 1", " x", " 1 2 3", " set 4", " %s {FF0000} ąę" }) do
      try(role .. " " .. name .. args, function() Mock.builtin("chatCommand", name .. args) end)
    end
    if name == "/hints" then Mock.builtin("chatCommand", name) end
    try("pętla po " .. name, function() Mock.run(100) end)
  end
  try("pętla " .. role, function() Mock.run(5000) end)
end
for _, text in ipairs(Client.chat) do assert(not text:find("nil", 1, true), text) end
try("koniec trybu", function() Mock.builtin("resourceStop", "cnr"); Mock.run(2000) end)
