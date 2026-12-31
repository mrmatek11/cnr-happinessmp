# HappinessMP: przewodnik do pracy nad trybem

Wyciąg z dokumentacji https://happinessmp.net/docs (stan 28.12.2026, serwer 2.6.1), ograniczony do tego, co przydaje się przy CnR. Zdania oznaczone **u nas** mówią o tym projekcie. Nic z tego pliku nie zostało sprawdzone w grze, chyba że jest to napisane.

1. [Praca na co dzień](#1-praca-na-co-dzień)
2. [Gdzie szukać błędu](#2-gdzie-szukać-błędu)
3. [Objaw i przyczyna](#3-objaw-i-przyczyna)
4. [Ustawienia serwera](#4-ustawienia-serwera)
5. [Skrypty: co wolno, a co nie](#5-skrypty-co-wolno-a-co-nie)
6. [Zdarzenia](#6-zdarzenia)
7. [Interfejs (WebUI)](#7-interfejs-webui)
8. [Baza danych](#8-baza-danych)
9. [Miejsca, wnętrza i drzwi](#9-miejsca-wnętrza-i-drzwi)
10. [Własne auta i modele (addony)](#10-własne-auta-i-modele-addony)
11. [Serwer publiczny](#11-serwer-publiczny)
12. [Inne źródła](#12-inne-źródła)
13. [Co w trybie zrobić lepiej](#13-co-w-trybie-zrobić-lepiej)

Spisy z numerami:

| Plik | Co w nim jest |
|---|---|
| [DANE-TRYBU.md](DANE-TRYBU.md) | miejsca z ID i pozycjami, skiny, ludzie, auta i bronie użyte w trybie; tworzy go skrypt z configu |
| [MODELE.md](MODELE.md) | wszyscy ludzie i wszystkie auta z gry, z numerami |
| [NUMERY.md](NUMERY.md) | bronie, klawisze, ikony mapy, znaczniki, lakiery, części ubrania, kości, pogoda, kolory HUD |
| [WNETRZA.md](WNETRZA.md) | nazwy wnętrz i pokoi |
| [ANIMACJE.md](ANIMACJE.md) | wszystkie animacje |

## 1. Praca na co dzień

**Po zmianie w Lua lub w `ui/`** wpisz w oknie serwera:

```
resrestart cnr
```

Przeładowuje sam tryb, bez restartu serwera. Gotówka, gwiazdki i nagroda za głowę są przy tym zapisywane, ale trzeba zalogować się ponownie. Dokumentacja nie mówi, czy po takim przeładowaniu klient dostaje znowu `scriptInit`, a na nim opiera się nasze menu: jeśli menu się nie pojawi, wejdź na serwer od nowa i zapisz to. Reszta komend okna serwera ([źródło](https://happinessmp.net/docs/server/commands)):

| Komenda | Co robi |
|---|---|
| `resstart cnr`, `resstop cnr` | uruchamia, zatrzymuje tryb |
| `restart` | restartuje serwer i łączy graczy ponownie; **nie czyta ponownie `settings.xml` ani addonów** |
| `stop POWÓD` | pokazuje graczom powód i wyłącza serwer |
| `kick ID` | wyrzuca gracza |
| `stats` | czas pracy, gracze, obciążenie, stan zasobów |

| Zmieniłem | Co zrobić |
|---|---|
| skrypt, config trybu, stronę GUI | `resrestart cnr` |
| `settings.xml` albo `addons/` | `stop`, potem uruchomić serwer od nowa |
| `admins.txt` | nic, działa od razu (**u nas**) |

**Drugi gracz na jednym PC** ([źródło](https://happinessmp.net/docs/server/multiple-clients)). Serwer ma `developer` = `true`, w launcherze włączone jest „Keep HappinessMP Injected” (domyślnie tak). W grze F1, potem `newinstance`. Najwyżej 8 klientów. Dodatkowy dostaje nick `Nick_2` i własny log `logs/core_2.log`.

**Podpowiedzi w edytorze** ([źródło](https://happinessmp.net/docs/scripting/editor-setup)). VS Code, rozszerzenie „Lua” (sumneko). Plik [hmp-definitions.lua](https://happinessmp.net/definitions/hmp-definitions.lua) wrzuć do folderu `definitions` obok `resources`, a obok niego `.luarc.json`:

```json
{ "runtime.version": "Lua 5.5", "workspace.library": ["definitions"] }
```

Edytor pokaże wtedy parametry każdej funkcji gry i podkreśli błędne. Ten sam plik sprawdzają nasze testy: `tests/run.py` nie przepuści funkcji, której w nim nie ma.

## 2. Gdzie szukać błędu

| Gdzie | Co tam jest |
|---|---|
| okno serwera i jego log | błędy `server/*.lua`, powód, dla którego zasób się nie wczytał, literówki w ustawieniach |
| gra: `logs/` obok `HappinessMP.exe` | błędy `client/*.lua`, nasze wpisy `[cnr]` i `[TEST]` |
| gra: `logs/webui.log` | błędy strony GUI z numerem linii |
| gra: `logs/launcher.log` | błędy pobierania i addonów |
| gra: `crashes/` | zrzuty po awarii gry. `GTAIV.exe+0x8D7B0`: uzbrojona postać bez numeru sieciowego zginęła u hosta i upuściła broń; chroni przed tym `Game.SetDeadPedsDropWeapons(false)` w `CnR.spawn` |
| gra: F1 | konsola klienta |

**Podgląd GUI w Chrome** ([źródło](https://happinessmp.net/docs/scripting/webui)). Do `settings.xml` obok **`HappinessMP.exe`** (gry, nie serwera) dopisz w `<settings>`:

```xml
<webuiDebugPort>9222</webuiDebugPort>
```

Uruchom grę ponownie, w Chrome otwórz `chrome://inspect`, Configure, dodaj `localhost:9222`. Widać konsolę strony, elementy i style na żywo. Najszybszy sposób na poprawianie wyglądu. Drugi klient ma port 9223.

**Obciążenie.** Komenda `stats` pokazuje to samo co adres `/stats` ([źródło](https://happinessmp.net/docs/server/http-api)). Patrz na:

| Pole | Kiedy jest źle |
|---|---|
| `tick.peak` | setki ms: jakiś skrypt robi za dużo naraz |
| `peakCallMs` zasobu | zbliża się do 5000: tryb zostanie wyłączony |
| `peakMemoryBytes` | zbliża się do 256 MiB: to samo |
| `relay.bound` mniejsze niż `players` | port 9998 UDP nie przechodzi, gracze się nie widzą |

## 3. Objaw i przyczyna

| Objaw | Najczęstsza przyczyna |
|---|---|
| Zdarzenie z klienta nic nie robi, w logu tylko ostrzeżenie | w `Events.Subscribe` brakuje trzeciego argumentu `true` (**u nas** robią to `CnR.on` i `CnR.hear`) |
| Cały tryb nagle przestał działać | jedno wywołanie trwało ponad 5 s albo pamięć przekroczyła 256 MiB; serwer wyłącza wtedy cały zasób |
| Gra lub serwer stoi | pętla bez `Thread.Pause` |
| `playerDamage` nigdy nie przychodzi | `gameevents` jest wyłączone albo obrażenia dotyczą auta lub zwykłego przechodnia; to zdarzenie jest tylko dla gracza ranionego przez gracza |
| Ustawienie nie działa | literówka w nazwie (jest ostrzeżenie w logu) albo `restart` zamiast pełnego `stop` |
| Obrazek lub czcionka w GUI się nie ładuje | plik nie jest wymieniony w `meta.xml` jako `<file>` |
| GUI traci dane po przeładowaniu strony | dane trzeba wysłać z obsługi `webUIReady`, a nie raz po `WebUI.Create` |
| Gracze wchodzą, ale się nie widzą | zamknięty port 9998 UDP |
| Nikt spoza domu nie wejdzie | `hostaddress` zostało na `127.0.0.1`; ustaw `0.0.0.0` |
| Gracz nie widzi powodu wyrzucenia na czacie | między wiadomością a `Player.Kick` musi minąć około sekundy (wątek i pauza) |
| `Player.GetServerID` zwraca bzdury | działa tylko dla graczy z tej samej sesji |
| Model się nie wczytuje | zła nazwa albo model z innego epizodu niż ustawiony na serwerze |
| „This server requires new additional content” | zmieniły się addony; trzeba wejść ponownie przez launcher |

Serwer musi mieć `episode` = 2. Na epizodzie 0 gra najpewniej nie wczyta 17 aut z salonu, a kupno i tak pobierze pieniądze.

## 4. Ustawienia serwera

[Źródło](https://happinessmp.net/docs/server/settings). Prawda to `true`, `1` lub `yes`, wszystko inne znaczy nie.

| Ustawienie | Domyślnie | Uwagi |
|---|---|---|
| `hostaddress` | `127.0.0.1` | z internetu dopiero `0.0.0.0` (IPv4) albo `::` (IPv4 i IPv6) |
| `port`, `relayport` | 9999, 9998 | pierwszy TCP i UDP, drugi UDP |
| `maxplayers` | 32 | najwyżej 100 |
| `episode` | 2 (domyślnie 0) | 0 = GTA IV, 1 = TLAD, 2 = TBoGT; zmiana epizodu zmienia też dostępne auta i ludzi |
| `secret` | `changeme` | szyfruje skrypty klienta; **zmień**, bo domyślny znają wszyscy |
| `listed`, `listingkey` | `true`, puste | lista serwerów, patrz [rozdział 11](#11-serwer-publiczny) |
| `gameevents` | `false` | **u nas musi być `true`**, bez tego policja może ranić niewinnych, a kolegów z ekipy nic nie chroni; kosztuje kilka ms przy trafieniach |
| `developer` | `false` | `true` tylko do testów |
| `loglevel` | 2 | 1 lub 0 pokazuje więcej |
| `statstoken` | puste | włącza adres `/stats`; bez niego adres nie istnieje |
| `chat` | `true` | **u nas `false`**, bo tryb ma własny czat, który sam zgłasza komendy; przy `Config.chat.own = false` musi być `true`, inaczej nie działają komendy z ukośnikiem |

## 5. Skrypty: co wolno, a co nie

[Źródło](https://happinessmp.net/docs/scripting/sandbox).

- Nie ma `require`, `package`, `dofile`, `loadfile` ani `coroutine`. Każdy plik musi być w `meta.xml`, w dobrej kolejności. Zamiast `coroutine` jest `Thread`.
- `io` działa tylko na serwerze. W `os` nie ma m.in. `execute`, `remove`, `rename`, więc skrypt nie usunie pliku.
- Limit 5 s dotyczy **jednego wywołania**. Długą pracę dziel w wątku przez `Thread.Pause(0)`: każdy krok dostaje nowe 5 s.
- Nie nadpisuj globalnych `Exports` i `Timer`.
- W `meta.xml` działają wzorce, np. `<file src="ui/*"/>`.

**Wątki i czas** ([wątki](https://happinessmp.net/docs/scripting/functions/thread), [timery](https://happinessmp.net/docs/scripting/functions/timer)):

- `Thread.Create` nie uruchamia funkcji od razu, tylko w następnym kroku.
- Krok serwera to około 10 ms, krok klienta to jedna klatka.
- `Thread.Pause(1000)` znaczy „co najmniej sekundę”. **Nie licz czasu z pauz**, porównuj `System.GetTime()`. To samo dotyczy `Timer.SetInterval`: po godzinie wykona się mniej razy, niż wychodzi z rachunku.
- `Thread.WaitUntil(funkcja)` czeka na warunek i jest krótsze niż pętla z `Pause(0)`.
- Wszystko działa po kolei na jednym wątku, więc nie ma wyścigów między skryptami.

**Gracze i sesje** ([gracz](https://happinessmp.net/docs/scripting/functions/player), [sesja](https://happinessmp.net/docs/scripting/functions/session)):

- Numer gracza w grze (`playerID`) i na serwerze (`serverID`) to dwie różne rzeczy. Zamieniają je `Player.GetServerID` i `Player.GetIDFromServerID`.
- `Player.GetRockstarID` istnieje **tylko u klienta**, więc przerobiony klient może podać cokolwiek. Dlatego **u nas** jest konto z hasłem.
- `Player.SetSession(id, numer)` przenosi gracza do osobnej sesji (0-65535). Nadaje się na osobne więzienie, wyścig lub tutorial, w którym nikt nie przeszkadza. Przeniesienie trwa, gotowość sprawdza `Player.IsSessionActive`.

## 6. Zdarzenia

[Lista](https://happinessmp.net/docs/scripting/events), [funkcje](https://happinessmp.net/docs/scripting/functions/events).

| Zdarzenie | Strona | Można anulować |
|---|---|---|
| `scriptInit`: gracz wszedł, skrypty wczytane | klient | nie |
| `sessionInit`: wejście do sesji, także po jej zmianie | klient | nie |
| `sessionFail(próba)` | klient | tak |
| `chatCommand(tekst)` | klient | nie |
| `chatSubmit(tekst)` | klient | tak |
| `webUIReady(id)` | klient | nie |
| `windowFocusChange(czy)` | klient | nie |
| `playerDamage(cel, broń, obrażenia, jawne, część ciała)` | serwer | tak, wtedy cel nie traci zdrowia |
| `playerDisconnect(id, nick, powód)`: 0 zerwane, 1 wyszedł, 2 wyrzucony | serwer | nie |
| `resourceStart(nazwa)`, `resourceStop(nazwa)` | obie | `resourceStop` na serwerze: zasób zostaje |

- Przy `playerDamage` strzelającego podaje `Events.GetSource()`. Przy zwykłym strzale `obrażenia` = 0; prawdziwa wartość jest tylko, gdy `jawne` = `true`.
- Przez sieć przechodzą: `nil`, `bool`, liczby, tekst i tabele. Funkcje nie. Tabele najwyżej 32 poziomy w głąb.
- Liczba bez części ułamkowej przychodzi jako całkowita, nawet jeśli wysłano `5.0`. Funkcje gry, które chcą ułamka, dostają u nas `x + 0.0`.
- **Każde zdarzenie z `true` klient może wywołać z dowolnymi danymi.** Sprawdzaj typ, zakres, rolę, odległość i przerwę. **U nas** nowe zdarzenia zakładaj przez `CnR.on`, które to robi.

## 7. Interfejs (WebUI)

[Przewodnik](https://happinessmp.net/docs/scripting/webui), [funkcje](https://happinessmp.net/docs/scripting/functions/webui).

- To zwykła przeglądarka Chromium w grze. Stronę można budować i testować w Chrome, a potem podłączyć.
- **`webUIReady` może przyjść kilka razy**: po przeładowaniu strony i po awarii przeglądarki w grze. Pełny stan wysyłaj z jego obsługi.
- Zdarzenia wysłane przed wczytaniem strony czekają w kolejce, najwyżej 256. Nadmiar usuwa najstarsze.
- `WebUI.SetFocus(id)` daje stronie klawiaturę i mysz, `SetFocus(-1)` oddaje. Drugi argument `true` zostawia klawisze także grze, np. żeby jechać z otwartym GUI.
- Ukryta strona (`SetVisible(id, false)`) dalej odbiera zdarzenia, ale jej animacje i timery zwalniają. Ukrycie zdejmuje focus. Nie da się dać focusu ukrytej stronie.
- `SetRect` zmienia miejsce na ekranie, `SetSize` rozdzielczość strony, `SetFrameRate` ogranicza odświeżanie (dobre dla rzadko zmienianego HUD).
- Najwyżej 10 stron naraz na gracza, czat liczy się jako jedna.
- `localStorage` strony zostaje na PC gracza między wejściami. Nadaje się na ustawienia wyglądu, nigdy na pieniądze czy poziom.
- Wszystko, co przychodzi ze strony, traktuj jak dane od gracza: przez narzędzia deweloperskie może wywołać dowolne zdarzenie.

## 8. Baza danych

[Źródło](https://happinessmp.net/docs/scripting/functions/database). `Database.Connect(1, "plik.db")` to SQLite, i tego używamy.

- Jeden zasób ma jedno połączenie. Drugie `Connect` bez `Close` to błąd.
- `Execute`, `Select` i `Insert` zatrzymują serwer na czas zapytania. Wersje z `Async` oddają wynik do funkcji. Przy małej bazie SQLite zwykłe wystarczą; jeśli `tick.peak` w `stats` rośnie, zacznij od nich.
- Wartości zawsze przez `?` i listę parametrów, nigdy przez sklejanie tekstu.
- `Insert` wymaga klucza głównego nadawanego automatycznie.
- MySQL działa tylko z wtyczką X (X DevAPI).

## 9. Miejsca, wnętrza i drzwi

Dokumentacja HappinessMP **nie podaje żadnych współrzędnych**. Mamy trzy źródła, od najlepszego:

1. Stanąć w miejscu w grze: `/place ID` przenosi, `/place set` zapisuje pozycję i obrót (tylko admin, także na publicznym serwerze). Nowe miejsce: `/mark TYP`, gotowa linia trafia do logu.
2. Pliki mapy gry, z których pochodzi obecna lista.
3. Internet, tylko jako wskazówka do sprawdzenia w grze.

Po zmianie `Config.places` uruchom `python tools/dane_trybu.py`, odświeży spis z ID.

Funkcje klienta przydatne przy miejscach. Są na liście HappinessMP, ale **nie sprawdzone przez nas w grze**:

| Do czego | Funkcja |
|---|---|
| wysokość ziemi pod punktem | `found, z = Game.GetGroundZFor3dCoord(x, y, z)` |
| bezpieczne miejsce dla postaci obok | `found, x, y, z = Game.GetSafePositionForChar(x, y, z, tylkoChodnik)` |
| najbliższa droga (auta) | `Game.GetClosestCarNodeWithHeading(x, y, z)` |
| czy punkt jest we wnętrzu | `Game.GetInteriorAtCoords(x, y, z)` |
| stan drzwi: zamek i uchylenie | `lock, open = Game.GetStateOfClosestDoorOfType(model, x, y, z)` |
| odblokowanie drzwi (`false` = nie zamknięte) | `Game.SetStateOfClosestDoorOfType(model, x, y, z, false, 0.0)` |
| wczytanie terenu przed przeniesieniem | `Game.RequestCollisionAtPosn(x, y, z)` |

**Drzwi:** jeśli lokal okaże się zamknięty, dwie funkcje z tabeli mogą go otworzyć. Potrzebny jest skrót modelu drzwi (z plików mapy). Drzwi ustawia każdy klient u siebie, więc skrypt musi działać u wszystkich graczy w pobliżu.

**Wnętrza:** wysokość ziemi sprawdzaj, gdy teren jest już wczytany, inaczej wynik jest zły. Człowiek za ladą może wymagać przypisania do pokoju, patrz [WNETRZA.md](WNETRZA.md).

## 10. Własne auta i modele (addony)

[Źródło](https://happinessmp.net/docs/scripting/addon).

Dodatek `cnr_auta` od wersji 0.6.10 zawiera 26 aut do salonu. Składa go `tools/addon_auta.py` z paczki pobranej z Nexusa, bo samych modeli nie wolno wrzucać do repozytorium. Gotowy folder idzie do `addons/`, a do `settings.xml` wpis `<addon>cnr_auta</addon>`. Autor modeli: Thundersmacker. Modeli z paczki nie wolno używać w rzeczach sprzedawanych za prawdziwe pieniądze.

**Druga paczka.** Zachowaj istniejący `cnr_auta`. Polecenie `python tools/addon_auta.py PACZKA "FOLDER GTA IV" ADDONY --second` tworzy tylko `cnr_auta2` z dziesięcioma kolejnymi modelami. Bez opcji nadal powstaje pierwsze 26. Przed instalacją porównaj autorów z opisem swojej kopii First Degree. Wybór obejmuje wyłącznie prace Thundersmackera według przekazanej listy. Zostaw plik AUTORZY.txt.

Umieść folder w `addons/cnr_auta2`, dopisz `<addon>cnr_auta2</addon>` w `settings.xml` i uruchom serwer ponownie. Brak wpisu, plików danych albo pary WFT i WTD danego modelu blokuje zakup przed pobraniem pieniędzy. Sprawdź również podgląd i wydanie auta w grze. Sam napis TLAD lub TBoGT pochodzi z pola `episode` i nie potwierdza wczytania dodatku.

Treści z The Lost and Damned to dodatki `tlad_vehicles` (auta i motocykle) i `tlad_weapons` (broń). Oba foldery idą do `addons/`, a do `settings.xml` dwa wpisy: `<addon>tlad_vehicles</addon>` i `<addon>tlad_weapons</addon>`. Modeli nie ma w repozytorium.

Po wymianie dodatku i pełnym restarcie sprawdź podgląd w salonie i podstawianie obok siebie przez `/admin car remus`. Komenda działa także przy `Config.dev = false` dla nicków z `admins.txt`. Bez nazwy lub po błędzie wyświetla klucze z `Config.cars` według grup.

Drugi dodatek to `cnr_hud`: układ (`HUDDAT`), kolory (`HUDCOLOR`) i pierścień radaru (`HUDTXD`) prawdziwego HUD-u gry. Składa go `tools/addon_hud.py` z plików zainstalowanej gry. Tryb działa też bez niego, tylko w kolorach epizodu.

```
addons/moje-auto/
├── meta.xml
├── content.dat        # tylko przy nowych modelach
├── items.ide
└── stream/            # bez podfolderów
    ├── moje.wft       # model
    └── moje.wtd       # tekstury
```

- **Podmiana auta z gry:** wystarczy `stream/` z plikami o tej samej nazwie, np. `police.wft` i `police.wtd`, oraz `<stream src="*"/>` w `meta.xml`.
- **Nowe auto:** nowa nazwa pliku i wpis w `items.ide`, wskazany w `content.dat`.
- **Syrena:** `<siren carmodel="moje" lights="1"/>`. 0 sam dźwięk, 1 policja, 2 karetka, 3 straż.
- Gracz pobiera addony przed wejściem, więc każdy megabajt wydłuża pierwsze wejście.
- Zmiana wymaga pełnego zatrzymania serwera.
- Nazwy plików `<file>` bez polskich znaków. Jeden plik do 1 GB, wszystkie razem do 2 GB.
- Zasady operatora: bez cudzych marek, logotypów i muzyki bez zgody, sprzedawać wolno tylko rzeczy własne lub takie, do których masz prawa. Gracze muszą wiedzieć, że HappinessMP jest od 18 lat.

## 11. Serwer publiczny

[Start serwera](https://happinessmp.net/docs/server/getting-started), [portal](https://happinessmp.net/docs/server/portal), [zasady operatora](https://happinessmp.net/server-policy). Przed udostępnieniem CnR w sieci uruchom obsługę kont, wyłącz oba tryby deweloperskie i zmień adres nasłuchu zgodnie z [instrukcją wdrożenia](WDROZENIE.md).

- Porty: 9999 TCP i UDP, 9998 UDP. W zaporze i w routerze.
- Dla samych znajomych: `listed` = `false`, wchodzą po adresie przez Quick Connect.
- **Od 1.01.2027 serwer bez klucza znika z listy.** Klucz jest w portalu (logowanie przez Discord), jeden na serwer. Gdy wycieknie, kliknij „New key”.
- Opis w portalu: do 300 znaków, bez linków, do trzech trybów i trzech języków. Jedno konto: 3 serwery za darmo.
- Portal daje stały link `happinessmp.net/join/...`, który działa także po zmianie adresu. Dobry do zaproszeń.
- Serwer pojawia się na liście po około minucie. Jeśli po dwóch go nie ma, zwykle zamknięty jest port.

## 12. Inne źródła

- [Lista funkcji gry HappinessMP](https://happinessmp.net/natives): **jedyna, której wolno używać do nazw i parametrów.**
- [Dokumentacja HappinessMP](https://happinessmp.net/docs)
- [Wiki GTA Connected](https://wiki.gtaconnected.com/Resources/GTAIV): **pomaga, ale tylko do objaśnień.**

### Jak korzystać z GTA Connected

To inny multiplayer. Obsługuje też GTA IV i woła **te same funkcje gry**, więc jego opisy często mówią, co znaczy parametr, który u HappinessMP nazywa się tylko `arg7`.

| Bierz | Nie bierz |
|---|---|
| znaczenie parametrów funkcji gry (`natives.*`) | ich własne funkcje, zdarzenia i `server.xml`: w HappinessMP ich nie ma |
| listy modeli jako drugie potwierdzenie | gotowe skrypty: jest tam inne API, głównie JavaScript |
| [listę pickupów](https://wiki.gtaconnected.com/Resources/GTAIV/Pickups), której HappinessMP nie ma | kolejność parametrów bez sprawdzenia: pozycja to tam jeden `Vec3`, u nas trzy liczby |

Zasada: opis z wiki, nazwa i kolejność z listy HappinessMP. Pełny [spis funkcji GTA IV](https://wiki.gtaconnected.com/Client/Natives/IV) na wiki.

### Co już z niej wiemy

Nic z tego nie zostało sprawdzone w grze pod HappinessMP.

- **Drzwi** ([opis](https://wiki.gtaconnected.com/natives.setStateOfClosestDoorOfType)): zamek 1 blokuje drzwi, 0 pozwala nimi ruszać; uchylenie 0.0 to zamknięte, 1.0 otwarte. Żeby gracz mógł wejść: `false, 0.0`. Przykład z wiki: model `cj_int_door_10` przy `892.98, -501.76, 19.41`.
- **Znaczniki** ([opis](https://wiki.gtaconnected.com/natives.drawCheckpoint)): `DrawCheckpoint` trzeba wołać w każdej klatce, inaczej koło miga lub znika. U nas robi to pętla z `Thread.Pause(0)`. Czwarta liczba to promień.
- **Celowanie** ([opis](https://wiki.gtaconnected.com/natives.isPlayerFreeAimingAtChar)): `IsPlayerFreeAimingAtChar` i `IsPlayerTargettingChar` trzeba sprawdzać obie (celowanie wolne i z namierzaniem). Tak mamy przy napadzie.
- **Nick nad głową:** `GivePedFakeNetworkName` działa tylko, gdy włączone jest `DisplayPlayerNames(true)`.
- **Tekst na ekranie:** `SetTextScale`, `SetTextFont` i reszta działają tylko na najbliższe wypisanie, w tej samej klatce. Czcionki 0-8.
- **Typ postaci** w `CreateChar`: 0 gracz, 1 cywil mężczyzna, 2 cywil kobieta, 3 policjant, 4-15 gangi, 21 strażak, 23 przestępca, 25 gang, 26 specjalny, 28 handlarz bronią.
- **Typ pickupa:** 2 zdrowie lub kamizelka, 3 gołąb, 8 pieniądze, 15 broń, 22 przedmiot z misji.
- **Animacje** ([opis](https://wiki.gtaconnected.com/natives.taskPlayAnimNonInterruptable)), flagi w `TaskPlayAnimNonInterruptable`: 1 pętla, 2 pętla z zablokowanym ruchem, 3 postać zostaje tam, gdzie skończyła animację, 4 zatrzymanie na ostatniej klatce.
- **Sprzeczność:** w `TaskPlayAnimWithFlags` dwa ostatnie parametry to u HappinessMP `czas, flagi`, a na wiki `flaga, czas`. Przed użyciem sprawdzić w grze.

**Jazda kierowcy** ([opis](https://wiki.gtaconnected.com/natives.taskCarDriveToCoord)), `TaskCarDriveToCoord`. Przydatne do konwoju, taksówki i pościgów. Parametr 7: 0 zwykła jazda, 1 jak najszybciej do celu, 2 na wstecznym, 3 jazda bez celu. Parametr 9 to styl:

| Styl | Światła | Inne auta | Piesi | Gdy utknie |
|---|---|---|---|---|
| 0, 2 | ignoruje | objeżdża | objeżdża | cofa |
| 1, 7 | staje na czerwonym | jedzie za nimi | staje i trąbi | czeka |
| 3 | ignoruje | ignoruje | ignoruje | cofa |
| 4 | ignoruje | jedzie za nimi | staje i trąbi | czeka |
| 5 | staje na czerwonym | objeżdża | objeżdża | cofa |
| 6 | staje i cofa | objeżdża | objeżdża | cofa |

Patrol i konwój: 1 lub 5. Pościg: 0.

## 13. Co w trybie zrobić lepiej

Wynik porównania kodu (`40df396`) z dokumentacją. Kolejność według ważności. Najpierw potwierdź objaw w grze, potem poprawiaj.

| # | Co | Gdzie | Dlaczego i jak |
|---|---|---|---|
| 1 | ~~17 aut, których może nie być~~ | `Config.cars` | Sprawdzone: serwer ma epizod 2, a wszystkie 17 jest w `TBoGT/common/data/vehicles.ide` w plikach gry. Nic nie podmieniać. |
| 2 | **Start klienta po `resrestart`** | `client/main.lua`, `client/ui.lua`, `client/npc.lua` i inne | Wszystko rusza z `scriptInit` i `sessionInit`, a dokumentacja opisuje je jako wejście gracza na serwer. Sprawdź, czy przychodzą po przeładowaniu. Jeśli nie, użyj `resourceStart`. |
| 3 | **Znacznik za ladą** | `client/npc.lua`, `drawNearby` | Koło jest rysowane pod sprzedawcą, więc w lokalach z `inside = true` wypada za ladą. Potrzebny osobny punkt dla klienta przed ladą albo przesunięcie zgodnie z `heading`. **Czeka:** pozycje najpierw sprawdza właściciel w grze. |
| 4 | **Drzwi lokali** | nowe | Tryb w ogóle nie rusza drzwi. Jeśli lokal jest zamknięty, odblokuj go przez `SetStateOfClosestDoorOfType(model, x, y, z, false, 0.0)`, gdy gracz jest blisko. |
| 5 | **Sprzedawca niewidoczny w środku** | `client/npc.lua`, `add` | Człowiek we wnętrzu nie dostaje pokoju. Jeśli go nie widać, przypisz pokój, patrz [WNETRZA.md](WNETRZA.md). |
| 6 | ~~Szpital i więzienie w miejscu startu~~ | `Config.hospital`, `Config.jail` | Tak ma być: start, baza, szpital i więzienie są na jednym parkingu na południu Algonquin. |
| 7 | **Zapytania do bazy** | `server/data.lua` (27), `achievements.lua`, `admin.lua` | Wszystkie zatrzymują serwer na czas zapytania. Przy kilku graczach to nie problem. Zmierz `stats`; dopiero gdy `tick.peak` rośnie, przenieś **zapisy bez wyniku** na `ExecuteAsync`. Kasa i zakupy zostają zwykłe, żeby nie dało się wydać tych samych pieniędzy dwa razy. |
| 8 | **GUI w 4K** | `client/ui.lua`, `WebUI.Create` | Strona powstaje w pełnej rozdzielczości ekranu i zajmuje tyle pamięci. Jeśli gra zwalnia, twórz mniejszą i rozciągnij przez `SetRect`, a przy samym HUD ogranicz `SetFrameRate`. |
| 9 | **Jazda botów i konwoju** | `client/bots.lua`, `mission`, `drivingMode` | Znaczenie numerów: [taskCarMissionPedTarget](https://wiki.gtaconnected.com/Client/Natives/IV/taskCarMissionPedTarget). `mission` 4 wyprzedza i staje, 6 goni na pełnym gazie; `drivingMode` 0 i 2 omijają auta i ignorują światła. Opis dotyczy innego klienta, w HappinessMP trzeba sprawdzić. |

Pomysły, na które pozwala API, a których jeszcze nie używamy:

- osobna sesja (`Player.SetSession`) na wyścig albo samouczek dla nowych;
- animacje przy napadzie, areszcie i leczeniu ([ANIMACJE.md](ANIMACJE.md), zestawy `cop`, `arrest`, `medic`);
- pieniądze leżące na ziemi po śmierci (`CreateMoneyPickup`), kwotę musi wtedy rozliczać serwer.

**Przy przepisywaniu:** testy (`tests/run.py`, `tests/ui_test.js`) muszą zostać zielone po każdym kroku, a zabezpieczenia z `CnR.on` (typy, zakres, rola, odległość, przerwa) bez zmian. Po zmianie configu uruchom `python tools/dane_trybu.py`.
