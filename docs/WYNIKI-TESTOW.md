# Wyniki i pierwsza próba na PC

| Zakres | Wynik przed testami graczy |
|---|---|
| Lua 5.5 przez Lupa 2.9, Python 3.12 | 90 zestawów zaliczone, w tym odmowa zapisu, ponowienie, garaże i migracja kont |
| Definicje HappinessMP | tryb ścisły, 120 plików Lua zasobu, bez pominięć |
| Playwright i systemowy Chromium | 37 zaliczonych scenariuszy, w tym profil, garaż, HUD i policyjny GPS. Układ PL i EN, 1280×720, 3440×1440, 3840×2160 |
| Proces Argon2id | test na lokalnym porcie z rzeczywistym obliczeniem, poprawną i błędną weryfikacją |
| HappinessMP 2.6.1 Linux (wcześniejsza wersja) | zasób wystartował i przeszedł `resrestart cnr`. Na oddzielnej kopii z symulowanym graczem sprawdzono rejestrację, logowanie z Argon2id, kupno i sprzedaż, wycofanie transakcji i jednorazową wypłatę |
| Windows i GTA IV | czeka na próbę z klientami gry |

## Pierwsza sesja

Na lokalnym serwerze testowym zacznij od [kroków 1–5](TEST-W-GRZE.md). Potem wykonaj 20, 10, 25, 25a, 7, 7a, 8 i 24. Przy błędzie zanotuj wersję kodu, model pojazdu lub ID miejsca, pozycję obu graczy i fragment logu z czasem. Sprawdź `logs/core_2.log` drugiego klienta i `logs/webui.log` dla menu. Usuń z logów hasła, klucze, IP i identyfikatory kont.

| Data i wersja | Krok | Liczba klientów i łączy | Wynik i różnica względem oczekiwania | Log |
|---|---|---|---|---|
| — | 1–5, wejście i medyk | | | |
| — | 20, pierwszy kurs | | | |
| — | 10, 25 i 25a, garaże | | | |
| — | 7, 7a i 8, napad oraz areszt | | | |
| — | 24, przeładowanie | | | |
