# CnR Liberty City

Tryb gry Cops and Robbers (policjanci i złodzieje) dla serwera HappinessMP (multiplayer GTA IV), napisany w Lua. To własny kod, zainspirowany pomysłem trybów policjanci i złodzieje w otwartym świecie.

## Status

Dokumentacja: [przewodnik po HappinessMP](docs/HAPPINESSMP.md) (od czego zacząć, gdzie szukać błędu), [miejsca, skiny i auta trybu z ID](docs/DANE-TRYBU.md), [wszystkie modele](docs/MODELE.md), [bronie, klawisze, ikony, kolory](docs/NUMERY.md), [wnętrza](docs/WNETRZA.md), [animacje](docs/ANIMACJE.md), [kontrakt kodu](docs/CONTRACT.md), [plan i pomysły](docs/PLAN.md).

Kod etapów 1-6, GUI, ekipy, wyzwania dnia, poziomy z odblokowaniami, stroje i salon są napisane. Logika serwera przeszła testy, także na prawdziwym serwerze HappinessMP 2.6.1 z udawanymi graczami. **Nic nie zostało jeszcze sprawdzone w grze.**

## Instalacja (Windows)

1. Pobierz i rozpakuj serwer: https://happinessmp.net/docs/server/getting-started
2. Skopiuj `resources/cnr` do folderu `resources` serwera.
3. Skopiuj `settings.example.xml` do folderu serwera jako `settings.xml`. Wpisz własny losowy `secret`.
4. Nie włączaj obok zasobu `lua-gamemode`. Sam odradza graczy po 2 s, więc medyk nie zdąży.
5. Uruchom `HappinessMP.Server.exe`. W oknie powinno być `Started resource cnr.`
6. W launcherze połącz się przez Quick Connect z `127.0.0.1`.

Serwer publiczny dodatkowo:

- otwórz porty 9999 TCP i UDP oraz 9998 UDP w zaporze i routerze,
- ustaw `listed` na `true`, a `developer` na `false`,
- ustaw `dev = false` w `resources/cnr/shared/config.lua`,
- wpisz `listingkey` z https://happinessmp.net/portal (od 1.01.2027 bez niego serwera nie ma na liście),
- poinformuj graczy, że HappinessMP jest od 18 lat (zasady operatora) i jakie dane zbiera serwer.

Po zmianach w `addons/` zatrzymaj serwer całkowicie i uruchom go ponownie. Nigdy nie commituj `settings.xml`, `admins.txt` ani plików `*.db`.

Domyślny język zmienisz w `resources/cnr/shared/config.lua` (`lang`).

Czcionki w GUI (Antonio, Kaushan Script, Bowlby One) są na wolnej licencji SIL OFL, jej treść jest w `resources/cnr/ui/FONTS-LICENSE.txt`. Pricedown, znany z logo GTA, nie pozwala na dołączanie do gier. Gracz, który ma go zainstalowanego w systemie, zobaczy nim kasę.

## Administracja

1. Najpierw załóż konto w grze. **Kolejność jest ważna:** wpisany nick bez konta mógłby zarejestrować ktoś obcy i zostać administratorem.
2. W folderze serwera, obok `cnr.db`, utwórz plik `admins.txt` i wpisz swój nick. Jeden nick w wierszu. Uważaj, żeby Windows nie zapisał go jako `admins.txt.txt`.
3. Po zalogowaniu w menu (M) pojawi się zakładka **Admin**. Zmiany w pliku działają od razu, bez restartu.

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
Zanim zresetujesz komuś hasło, upewnij się, że to jego konto. Zapomniane hasło administratora: załóż drugie konto, dopisz je do `admins.txt` i zresetuj pierwsze.
Ban obejmuje konto i Rockstar ID. Rockstar ID podaje klient gry, więc ktoś z przerobionym klientem może go obejść. Wyciszenie zwykłego czatu też działa po stronie gracza; na oszusta zostaje ban.

Serwer przy starcie i po zmianie lokalnej daty (kontrola co minutę) robi spójną kopię otwartej bazy przez `VACUUM INTO`. Obok `cnr.db` powstaje `cnr-RRRR-MM-DD.db`. Serwer nie nadpisuje plików. **Właściciel sam usuwa stare kopie.** Przechowuj je też na innym dysku i chroń jak bazę kont. Po błędzie sprawdź konsolę, wolne miejsce i ewentualny niepełny plik. Po usunięciu przyczyny i przeniesieniu uszkodzonej kopii restart ponowi próbę.

Od `Config.moneyLog` (domyślnie $5000) konsola pokazuje nick konta, pojedynczą zmianę ze znakiem i nowe saldo. Wyciszenie blokuje też policyjne `/radio TEKST` i `/backup`.

## FusionFix

HappinessMP przyjmuje FusionFix **5.1.1**, a starsze odrzuca ([wpis z października](https://happinessmp.net/blog/update-10-07)). Później wyszedł 5.1.2, o którym HappinessMP nic nie pisze. Jeśli gra nie działa z FusionFix, zainstaluj dokładnie [5.1.1](https://github.com/ThirteenAG/GTAIV.EFLC.FusionFix/releases/tag/v5.1.1), a gdy i to nie pomoże, usuń go. Tryb CnR go nie potrzebuje.

## Testy

```
pip install lupa
python tests/run.py
node tests/ui_test.js        # strona GUI, wymaga playwright
```

## Sterowanie

**E** rozmowa, zakupy, mandat, areszt, podniesienie rannego. **M** menu. **Esc** zamyka. Wszystko działa też komendami (`/help`), na wypadek gdyby strona GUI się nie wczytała.
Napad: wyceluj bronią w sprzedawcę albo wpisz `/rob`.

## Test w grze

Pełna lista kroków z oczekiwanym wynikiem: [docs/TEST-W-GRZE.md](docs/TEST-W-GRZE.md).

## Opis na listę serwerów

> **PL:** Cops and Robbers w Liberty City. Otwarty świat bez rund: rabuj sklepy, uciekaj, wpłacaj gotówkę albo łap złodziei. Prywatne auta, broń i poziomy zapisują się na stałe. Codziennie od 20:00 godzina zdarzeń z większymi nagrodami. Polski i angielski, 18+. Serwer zapisuje nick, Rockstar ID, skrót hasła, postęp, auta, daty wejść i bany.
>
> **EN:** Cops and Robbers in Liberty City. Open world, no rounds: rob stores, run, bank your cash, or catch the robbers. Your cars, weapon unlocks and levels are saved. Event hour with bigger rewards daily from 20:00 server time. Polish and English, 18+. The server stores your nick, Rockstar ID, password hash, progress, cars, login dates and bans.
