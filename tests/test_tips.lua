-- Podpowiedzi na czacie: dopiero po zalogowaniu, zgodne z rolą, bez powtórek i do wyłączenia.
if not DEFS then return end
dofile(ROOT .. "/tests/mock_client.lua")
Client.reset()
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_tips", "client/main", "client/tips")
local cfg, shown = Config.tips, {}
local show = CnR.show
function CnR.show(key, ...) if key:find("^tip_") then shown[#shown + 1] = key end return show(key, ...) end
local keys, civ = {}, 0
for _, tip in ipairs(cfg.list) do
  local key = "tip_" .. tip.key .. "_chat"
  keys[key] = tip
  if tip.role ~= "cop" then civ = civ + 1 end
  assert(CnR.t("pl", key) ~= key and CnR.t("en", key) ~= CnR.t("pl", key) and CnR.onChat(key), key)
end
Mock.builtin("scriptInit")
CnR.spawned, CnR.state.role = true, "civ"
Mock.run(cfg.first + 5000)
assert(#shown == 0, "przed zalogowaniem cisza")
CnR.logged = true
Mock.run(cfg.first + 2000)
assert(#shown == 1)
Mock.run(cfg.every * (civ - 1) + 60000)
local seen = {}
assert(#shown == civ, #shown)
for _, key in ipairs(shown) do
  assert(not seen[key] and keys[key].role ~= "cop", key)
  seen[key] = true
end
CnR.state.role = "cop"
shown = {}
Mock.run(cfg.every * 2)
for _, key in ipairs(shown) do assert(keys[key].role ~= "civ", key) end
assert(#shown == 2)
Mock.builtin("chatCommand", "/tips")
assert(shown[3] == "tip_off_chat")
Mock.run(cfg.every * 2)
assert(#shown == 3, "wyłączone")
Mock.builtin("chatCommand", "/tips")
Mock.run(cfg.every + 1000)
assert(shown[4] == "tip_on_chat" and #shown == 5)
