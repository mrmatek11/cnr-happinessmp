# CnR Liberty City

Tryb gry Cops and Robbers (policjanci i złodzieje) dla serwera HappinessMP (multiplayer GTA IV), napisany w Lua. To własny kod, zainspirowany pomysłem trybów policjanci i złodzieje w otwartym świecie.

## Status

Kod etapów 1-6 jest napisany. Logika serwera przeszła testy, także na prawdziwym serwerze HappinessMP 2.6.1 z udawanymi graczami. **Nic nie zostało jeszcze sprawdzone w grze.**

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

Po zmianach w `addons/` zatrzymaj serwer całkowicie i uruchom go ponownie. Nigdy nie commituj `settings.xml` ani plików `*.db`.

## Testy

```
pip install lupa
python tests/run.py
```

## Test w grze

Wystarczy jeden PC. `settings.example.xml` ma włączony tryb `developer`: połącz się, naciśnij F1 i wpisz `newinstance`, a otworzy się drugi klient z nickiem `Nick_2`. Komunikaty `[TEST]` trafiają też do logu gry (folder `logs`). Współrzędne sklepów pochodzą z internetu i mogą być nietrafione.

**A. Podstawy (najpierw to, od tego zależy reszta)**

| # | Co zrobić | Co powinno się stać |
|---|---|---|
| 1 | Wejdź na serwer | Postać stoi na mapie, widać powitanie i polskie znaki. |
| 2 | `/register haslo123` | Konto utworzone, na ekranie widać bank, gotówkę i poziom. (Limit: 3 nowe konta na godzinę z jednego IP; restart serwera go zeruje.) |
| 3 | `/kill` i nic nie rób przez 60 s | `[TEST] smierc wykryta`, potem co 15 s `nadal lezy`. Jeśli pojawi się `gra odrodzila sama`, zapisz po ilu sekundach. |
| 4 | `/self`, gdy leżysz | `OK: podniesiony przez skrypt`. Możesz chodzić i strzelać. Zapisz, czy została broń. |
| 5 | Drugi klient: `/register`, `/role med`. Pierwszy: `/kill`. Medyk podchodzi i wpisuje `/revive` | Ranny wstaje, **a medyk widzi, że stoi i się rusza**. Medyk dostaje $200. |

Jeśli punkt 3, 4 albo 5 zawiedzie, zatrzymaj się i napisz, co się stało. Medyk dostanie wtedy inną wersję.

**B. Reszta**

| # | Co zrobić | Co powinno się stać |
|---|---|---|
| 6 | Wyjdź, wejdź, `/login haslo123` | Pieniądze i poziom zostały. |
| 7 | `/role civ`, jedź do ikony sklepu, `/rob` | Odliczanie 30 s, gwiazdki, policja dostaje alarm. Gotówka rośnie co sekundę i zostaje, gdy uciekniesz wcześniej. |
| 7a | Odjedź ponad 200 m, poczekaj, aż gwiazdki znikną, i wpisz `/bank` w bazie | Gwiazdka znika co minutę. Gotówka przechodzi do banku. |
| 7b | Drugi cywil wpisuje `/rob` w tym samym miejscu | Obaj mają swój łup, każdy o 25% większy. |
| 8 | Drugi klient `/role cop` w bazie, podejdź do poszukiwanego, `/arrest` | Po 3 s areszt, złodziej traci gotówkę i trafia do więzienia na 30 s. |
| 8a | Cywil strzela w powietrze (1 gwiazdka), policjant `/ticket`, cywil `/pay` | Mandat $150 i brak gwiazdek. Bez `/pay` po 15 s są 2 gwiazdki. |
| 8b | Policjant strzela do gracza z 0-2 gwiazdkami, a potem z 3 | Najpierw brak obrażeń, od 3 gwiazdek obrażenia działają. |
| 8c | `/wanted` i nick poszukiwanego | Lista w kolorach. Zapisz, jaki kolor ma nick nad głową i znacznik; numery sprawdzisz przez `/colour N`. |
| 8d | Cywil: `/export`, ukradnij z ulicy podany model | Trasa do doków, gwiazdka, po dojeździe $1500 gotówki. Zapisz, czy takie auta w ogóle jeżdżą. |
| 9 | `/job` w każdej roli | Cel z trasą na mapie, wypłata po dojeździe. |
| 10 | `/cars`, `/buy KLUCZ`, `/car KLUCZ`, `/service`, `/weapon KLUCZ` | Auto stoi przy Tobie, poprzednie znika. |
| 11 | Poczekaj 10 minut | Zdarzenie: konwój z gotówką albo otwarty bank. |
| 12 | Stań przy sklepie, którego brakuje, i wpisz `/mark clothes` (typy: food, shop, clothes, bar, club, garage, dealer, guns) | W logu jest gotowa linia do `Config.places`. Wyślij mi log, a dodam wszystkie. |

## Opis na listę serwerów

> **PL:** Cops and Robbers w Liberty City. Otwarty świat bez rund: rabuj sklepy, uciekaj, wpłacaj gotówkę albo łap złodziei. Prywatne auta, broń i poziomy zapisują się na stałe. Polski i angielski, 18+. Serwer zapisuje nick, Rockstar ID, skrót hasła, postęp, auta i daty wejść.
>
> **EN:** Cops and Robbers in Liberty City. Open world, no rounds: rob stores, run, bank your cash, or catch the robbers. Your cars, weapon unlocks and levels are saved. Polish and English, 18+. The server stores your nick, Rockstar ID, password hash, progress, cars and login dates.
