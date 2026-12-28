CnR = CnR or {}

local texts = {
    pl = {
        welcome = "{33CCFF}CnR Liberty City: wersja testowa (etapy 1-2).",
        data_notice = "{AAAAAA}Serwer zbiera: Rockstar ID, nick i postęp (wymóg zasad HappinessMP). W tej wersji nic nie jest jeszcze zapisywane.",
        down = "{FF5555}%s jest ranny, ID %d. Użyj /revive %d",
        revived = "{55FF55}Podniesiono cię.",
        too_far = "{FF5555}Jesteś za daleko.",
        not_down = "{FF5555}Ten gracz nie jest ranny.",
        self_not_allowed = "{FF5555}Nie możesz tego zrobić na sobie.",
        no_target = "{FF5555}Nie ma takiego gracza.",
        pos = "{FFFFFF}Pozycja: %.2f, %.2f, %.2f",
    },
    en = {
        welcome = "{33CCFF}CnR Liberty City: test build (stages 1-2).",
        data_notice = "{AAAAAA}The server collects: Rockstar ID, nick and progress (required by the HappinessMP rules). Nothing is stored yet in this build.",
        down = "{FF5555}%s is down, ID %d, use /revive %d",
        revived = "{55FF55}You have been revived.",
        too_far = "{FF5555}You are too far away.",
        not_down = "{FF5555}That player is not down.",
        self_not_allowed = "{FF5555}You cannot do that to yourself.",
        no_target = "{FF5555}No such player.",
        pos = "{FFFFFF}Position: %.2f, %.2f, %.2f",
    },
}

function CnR.t(lang, key, ...)
    local s = (texts[lang] or texts.en)[key]
    if not s then return key end
    return string.format(s, ...)
end
