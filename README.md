# CnR Liberty City

Tryb gry Cops and Robbers (policjanci i złodzieje) dla serwera HappinessMP (multiplayer GTA IV), napisany w Lua. To własny kod, zainspirowany pomysłem trybów policjanci i złodzieje w otwartym świecie.

## Status

**Na początek** · [Jak grać](docs/GRACZ.md) · [Wdrożenie i odzyskiwanie danych](docs/WDROZENIE.md) · [Wyniki i próby na PC](docs/WYNIKI-TESTOW.md) · [Ekonomia](docs/EKONOMIA.md) · [Architektura](docs/ARCHITEKTURA.md) · [Stan prac](docs/STAN.md) · [Zmiany](CHANGELOG.md)

Dokumentacja: [przewodnik po HappinessMP](docs/HAPPINESSMP.md) (od czego zacząć, gdzie szukać błędu), [miejsca, skiny i auta trybu z ID](docs/DANE-TRYBU.md), [wszystkie modele](docs/MODELE.md), [bronie, klawisze, ikony, kolory](docs/NUMERY.md), [wnętrza](docs/WNETRZA.md), [sceneria przy bazie](docs/SCENERIA.md), [animacje](docs/ANIMACJE.md), [kontrakt kodu](docs/CONTRACT.md), [plan i pomysły](docs/PLAN.md).

Wersja do testów. Sprawdzono logikę w Lua, GUI w Chromium i wybrane operacje na serwerze HappinessMP 2.6.1 z symulowanym graczem. **Testy w GTA IV na Windows wciąż są potrzebne.**

## Instalacja (Windows)

Do gry potrzebujesz aktualnego GTA IV Complete Edition i [klienta HappinessMP](https://happinessmp.net/docs/getting-started). Przykład używa epizodu 2 (The Ballad of Gay Tony). Na pierwszą próbę użyj osobnego folderu i konta testowego. Połączenie lokalne działa bez instalacji Pythona.

1. Pobierz i rozpakuj serwer: https://happinessmp.net/docs/server/getting-started
2. Skopiuj `resources/cnr` do folderu `resources` serwera.
3. Skopiuj `settings.example.xml` do folderu serwera jako `settings.xml`. Wpisz własny losowy `secret`.
4. Nie włączaj obok zasobu `lua-gamemode`. Sam odradza graczy po 2 s, więc medyk nie zdąży.
5. Uruchom `HappinessMP.Server.exe`. W oknie powinno być `Started resource cnr.`
6. W launcherze połącz się przez Quick Connect z `127.0.0.1`.

Na serwerze dostępnym dla innych graczy wykonaj [procedurę wdrożenia](docs/WDROZENIE.md). Przed zmianą adresu nasłuchu uruchom lokalny proces Argon2id. Po wyłączeniu `Config.dev` obsługa kont wymaga tego procesu.

Serwer publiczny dodatkowo:

- zmień `hostaddress` z `127.0.0.1` na adres interfejsu serwera lub `::`,
- otwórz porty 9999 TCP i UDP oraz 9998 UDP w zaporze i routerze,
- ustaw `listed` na `true`, a `developer` na `false`,
- ustaw `dev = false` w `resources/cnr/shared/config.lua`,
- wpisz `listingkey` z https://happinessmp.net/portal (od 1.01.2027 bez niego serwera nie ma na liście),
- poinformuj graczy, że HappinessMP jest od 18 lat (zasady operatora) i jakie dane zbiera serwer.

Po zmianach w `addons/` zatrzymaj serwer całkowicie i uruchom go ponownie. Do repo nie dodawaj plików `settings.xml`, `admins.txt`, `haslo-serwera.txt`, `cnr-auth.key` ani baz `*.db`.

Domyślny język zmienisz w `resources/cnr/shared/config.lua` (`lang`).

Miejsca i ustawienie przeciwników w strzelaninach pochodzą z modyfikacji [Cooperative shootout missions](https://libertycity.net/files/242522-cooperative-shootout-missions.html), autor Cowboy69.

Czcionki w GUI (Antonio, Kaushan Script, Bowlby One) są na wolnej licencji SIL OFL, jej treść jest w `resources/cnr/ui/FONTS-LICENSE.txt`. Pricedown, znany z logo GTA, nie pozwala na dołączanie do gier. Gracz, który ma go zainstalowanego w systemie, zobaczy nim kasę.

## Administracja

1. Najpierw załóż konto w grze. **Kolejność jest ważna:** wpisany nick bez konta mógłby zarejestrować ktoś obcy i zostać administratorem.
2. W folderze serwera, obok `cnr.db`, utwórz plik `admins.txt` i wpisz swój nick. Jeden nick w wierszu. Uważaj, żeby Windows nie zapisał go jako `admins.txt.txt`.
3. Po zalogowaniu w menu (M) pojawi się zakładka **Admin**. Zmiany w pliku działają od razu, bez restartu.

**Serwer na hasło.** Obok `cnr.db` utwórz `haslo-serwera.txt` z hasłem w pierwszym wierszu. Nowe konto założy tylko ten, kto je zna (pole przy rejestracji albo `/register HASŁO HASŁO_SERWERA`). Kto nie zaloguje się w 5 minut, zostaje wyrzucony. Istniejące konta wchodzą bez niego. Zmiana działa od razu; usunięcie pliku otwiera serwer.

| Komenda | Co robi |
|---|---|
| `/admin` | pomoc i lista graczy z ID |
| `/admin kick KTO POWÓD` | wyrzuca |
| `/admin mute KTO MINUTY` | wycisza, 0 zdejmuje |
| `/admin ban KTO DNI POWÓD` | ban, 0 = na zawsze; działa też na kogoś, kogo nie ma na serwerze |
| `/admin unban NICK` | zdejmuje bana |
| `/admin reset KTO` | nowe losowe hasło, widzisz je tylko Ty |
| `/password STARE NOWE` | każdy gracz zmienia swoje hasło |

`KTO` to ID albo nick. Nick ze spacją wpisz w zakładce Admin. Każde użycie jest w logu serwera, bez haseł.
Administrator ma też zakładkę **Test** z narzędziami do prób w grze. To samo z czatu: `/test AKCJA WARTOŚĆ ID` i `/mark OPIS`. Działa też na publicznym serwerze; każde użycie trafia do `server.log`. Przy `Config.dev=false` nie ma tylko komend, których nie pilnuje serwer (`/kill`, `/spawn`, `/obj` i podobnych).
Zanim zresetujesz komuś hasło, upewnij się, że to jego konto. Zapomniane hasło administratora: załóż drugie konto, dopisz je do `admins.txt` i zresetuj pierwsze.
Ban obejmuje konto i Rockstar ID. Rockstar ID podaje klient gry, więc ktoś z przerobionym klientem może go obejść. Wyciszenie zwykłego czatu też działa po stronie gracza; na oszusta zostaje ban.

Serwer przy starcie i po zmianie lokalnej daty (kontrola co minutę) robi spójną kopię otwartej bazy przez `VACUUM INTO`. Obok `cnr.db` powstaje `cnr-RRRR-MM-DD.db`. Serwer nie nadpisuje plików. **Właściciel sam usuwa stare kopie.** Przechowuj je też na innym dysku i chroń jak bazę kont. Po błędzie sprawdź konsolę, wolne miejsce i ewentualny niepełny plik. Po usunięciu przyczyny i przeniesieniu uszkodzonej kopii restart ponowi próbę.

Od `Config.moneyLog` (domyślnie $5000) konsola pokazuje nick konta, pojedynczą zmianę ze znakiem i nowe saldo. Wyciszenie blokuje też policyjne `/radio TEKST` i `/backup`.

## FusionFix

HappinessMP przyjmuje FusionFix **5.1.1**, a starsze odrzuca ([wpis z października](https://happinessmp.net/blog/update-10-07)). Później wyszedł 5.1.2, o którym HappinessMP nic nie pisze. Jeśli gra nie działa z FusionFix, zainstaluj dokładnie [5.1.1](https://github.com/ThirteenAG/GTAIV.EFLC.FusionFix/releases/tag/v5.1.1), a gdy i to nie pomoże, usuń go. Tryb CnR go nie potrzebuje.

## Testy

PowerShell w katalogu repo. Sprawdzone wersje narzędzi to Python 3.12 i Node.js 24 z npm. Testy Lua wymagają co najmniej Pythona 3.11 i Lupy z Lua 5.5.

```powershell
py -3.12 -m venv .venv
$env:PYTHON = (Resolve-Path .\.venv\Scripts\python.exe).Path
& $env:PYTHON -m pip install lupa==2.9 -r tools/requirements-auth.txt
& $env:PYTHON tests/run.py --strict
& $env:PYTHON -m unittest discover -s tests -p test_auth_service.py
npm install --no-save --package-lock=false playwright@1.62.1
npx playwright install chromium
node tests/ui_test.js
```

Pierwszy start pobiera [definicje HappinessMP](https://happinessmp.net/definitions/hmp-definitions.lua) do `tests/hmp-definitions.lua`. Korzysta z nich również GUI. Po aktualizacji serwera odśwież plik. Tryb `--strict` kończy się błędem przy braku definicji. Bez niego `SKIP` oznacza niepełną kontrolę. Do użycia lokalnego Chromium ustaw `CNR_CHROMIUM` na pełną ścieżkę programu.

Po zmianach w konfiguracji uruchom `& $env:PYTHON tools/dane_trybu.py` i sprawdź różnice w `docs/DANE-TRYBU.md`.

## Sterowanie

**E** rozmowa, zakupy, mandat, areszt, podniesienie rannego. **M** menu. **F7** panel zadań. **Z** (trzymany) tabela graczy. **Esc** zamyka. Wszystko działa też komendami (`/help`), na wypadek gdyby strona GUI się nie wczytała.
Garaże obsługują baza, trzy salony i dwa warsztaty. W M → Moje auta wybierz GPS lub użyj `/garage`. Wysiądź i schowaj puste auto przez `/park`.

Napad: wyceluj bronią w sprzedawcę albo wpisz `/rob`.

## Test w grze

Pełna lista kroków z oczekiwanym wynikiem: [docs/TEST-W-GRZE.md](docs/TEST-W-GRZE.md).

## Opis na listę serwerów

> **PL:** CnR Liberty City. Rabuj sklepy, ścigaj złodziei lub ratuj rannych. Codziennie o 20.00 czasu serwera wyższe nagrody za zdarzenia. PL/EN, 18+. Zapisujemy nick, Rockstar ID, skrót hasła, postęp, auta, daty wejść i bany, a przy zapamiętanym komputerze skrót klucza powiązany z IP.
>
> **EN:** CnR Liberty City. Rob stores, chase thieves or save injured players. Bigger event rewards daily at 8 pm server time. PL/EN, 18+. We store your nickname, Rockstar ID, password hash, progress, cars, login dates and bans. If you remember a computer, also a key hash linked to your IP.
