local texts = {}

-- CnR.addTexts({ klucz = { pl = "...", en = "..." } }); kolory w postaci {RRGGBB}
function CnR.addTexts(list)
  for key, versions in pairs(list) do texts[key] = versions end
end

function CnR.t(lang, key, ...)
  local versions = texts[key]
  if not versions then return key end
  return string.format(versions[lang] or versions.en, ...)
end

-- Na czat idą rozmowy, pomoc i listy po komendzie; reszta to powiadomienia na ekranie.
local onChat = { "^welcome$", "^data_notice$", "^help", "_chat$", "_list$", "_line$", "^places_", "^admin_reset_done$",
  "^ach_week$", "^ach_empty$", "^ach_rank$", "^ach_jobs$", "^ach_aid$", "^ach_crime$", "^rz_info", "^rz_none$", "^rz_always_", "^rz_top$" }
function CnR.onChat(key)
  for _, pattern in ipairs(onChat) do
    if key:find(pattern) then return true end
  end
  return false
end

-- wszystkie teksty w jednym języku, dla strony GUI
function CnR.allTexts(lang)
  local list = {}
  for key, versions in pairs(texts) do list[key] = versions[lang] or versions.en end
  return list
end

CnR.addTexts({
  welcome = {
    pl = "{33CCFF}CnR Liberty City. Menu: klawisz M. Gdy menu nie działa: /help",
    en = "{33CCFF}CnR Liberty City. Menu: the M key. If the menu does not work: /help",
  },
  data_notice = {
    pl = "{AAAAAA}Serwer zapisuje: nick, Rockstar ID, skrót hasła, postęp, auta, daty wejść i bany. Adres IP trzyma tylko w pamięci, do ochrony kont. Użyj hasła, którego nie masz nigdzie indziej. Gra od 18 lat.",
    en = "{AAAAAA}The server stores: nick, Rockstar ID, password hash, progress, cars, login dates and bans. Your IP address is kept in memory only, to protect accounts. Use a password you use nowhere else. 18+ only.",
  },
  ui_missing = { pl = "{FF5555}Menu jeszcze się nie wczytało. Komendy: /help", en = "{FF5555}The menu has not loaded yet. Commands: /help" },
  help = { pl = "{33CCFF}/menu /help /lang pl|en", en = "{33CCFF}/menu /help /lang pl|en" },
  unknown_command = { pl = "{FF5555}Nie ma takiej komendy. Lista: /help", en = "{FF5555}Unknown command. List: /help" },
  lang_usage = { pl = "Użycie: /lang pl albo /lang en", en = "Usage: /lang pl or /lang en" },
  lang_set = { pl = "Język: polski", en = "Language: English" },
  login_first = { pl = "{FF5555}Najpierw /login HASŁO albo /register HASŁO.", en = "{FF5555}First /login PASSWORD or /register PASSWORD." },
  wrong_role = { pl = "{FF5555}Twoja rola tego nie robi. Zmiana roli w bazie: /role", en = "{FF5555}Not with your role. Change it in the base: /role" },
  not_now = { pl = "{FF5555}Nie teraz: jesteś ranny albo w więzieniu.", en = "{FF5555}Not now: you are injured or in jail." },
  no_target = { pl = "{FF5555}Nie ma takiego gracza.", en = "{FF5555}No such player." },
  too_far = { pl = "{FF5555}Jesteś za daleko.", en = "{FF5555}You are too far away." },
  not_in_base = { pl = "{FF5555}Musisz być w bazie (policja: także na komisariacie).", en = "{FF5555}You have to be in the base (police: or at the station)." },
  wait = { pl = "{FF5555}Za wcześnie. Spróbuj za chwilę.", en = "{FF5555}Too soon. Try again in a moment." },
  no_money = { pl = "{FF5555}Za mało pieniędzy.", en = "{FF5555}Not enough money." },
  low_level = { pl = "{FF5555}Potrzebny poziom %d.", en = "{FF5555}Level %d required." },
})
