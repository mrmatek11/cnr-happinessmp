# CnR Liberty City

Tryb gry Cops and Robbers (policjanci i złodzieje) dla serwera HappinessMP (multiplayer GTA IV), napisany w Lua. To własny kod, zainspirowany pomysłem trybów policjanci i złodzieje w otwartym świecie.

## Status

Etapy 1-2 (wersja testowa). **Nic nie zostało jeszcze sprawdzone w grze.**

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
- wpisz `listingkey` z https://happinessmp.net/portal (od 1.01.2027 bez niego serwera nie ma na liście),
- poinformuj graczy, że HappinessMP jest od 18 lat (zasady operatora) i jakie dane zbiera serwer.

Po zmianach w `addons/` zatrzymaj serwer całkowicie i uruchom go ponownie. Nigdy nie commituj `settings.xml` ani plików `*.db`.

## Testy

```
pip install lupa
python tests/run.py
```

## Test w grze

Wystarczy jeden PC. `settings.example.xml` ma włączony tryb `developer`: połącz się, naciśnij F1 i wpisz `newinstance`, a otworzy się drugi klient. Komunikaty próby zaczynają się od `[TEST]` i trafiają też do logu gry.

| # | Co zrobić | Co powinno się stać |
|---|---|---|
| 1 | Wejdź na serwer | Postać stoi na mapie, widać powitanie. Sprawdź polskie znaki na czacie i w napisie na ekranie. |
| 2 | `/kill` i nic nie rób przez 60 s | `smierc wykryta`, potem co 15 s `nadal lezy`. Jeśli pojawi się `UWAGA: gra odrodzila sama`, zapisz po ilu sekundach. |
| 3 | `/self`, gdy leżysz | `OK: podniesiony`. Wstajesz w miejscu śmierci, możesz chodzić i strzelać. |
| 4 | Drugi klient: `/id` w obu oknach | Dwa różne ID. Zapisz, czy RockstarID jest taki sam. |
| 5 | Klient A: `/kill`. Klient B podchodzi na 3 m i wpisuje `/revive ID` | A wstaje. **B widzi, że A stoi i się rusza.** |
| 6 | To samo, ale B stoi daleko | `Jesteś za daleko.` |
| 7 | Punkt 5 po śmierci w aucie, w wodzie i po upadku | Zapisz, w którym przypadku się nie udało. |
| 8 | `/pos` przy kilku sklepach i przy banku | Zapisz współrzędne, trafią do `Config.robbery.stores`. |

`/spawn` stawia postać na starcie, gdyby coś się zacięło.
