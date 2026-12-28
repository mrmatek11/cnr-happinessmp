# CnR Liberty City

Tryb gry Cops and Robbers (policjanci i złodzieje) dla serwera HappinessMP (multiplayer GTA IV), napisany w Lua. To własny kod, zainspirowany pomysłem trybów policjanci i złodzieje w otwartym świecie.

## Status

Dokumentacja: [przewodnik po HappinessMP](docs/HAPPINESSMP.md) (od czego zacząć, gdzie szukać błędu), [miejsca, skiny i auta trybu z ID](docs/DANE-TRYBU.md), [wszystkie modele](docs/MODELE.md), [bronie, klawisze, ikony, kolory](docs/NUMERY.md), [wnętrza](docs/WNETRZA.md), [animacje](docs/ANIMACJE.md), [kontrakt kodu](docs/CONTRACT.md), [pomysły](docs/ROADMAP.md).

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

Wystarczy jeden PC. `settings.example.xml` ma włączony tryb `developer`: połącz się, naciśnij F1 i wpisz `newinstance`, a otworzy się drugi klient z nickiem `Nick_2`. Komunikaty `[TEST]` trafiają też do logu gry (folder `logs`). Współrzędne sklepów pochodzą z internetu i mogą być nietrafione.

**A. Podstawy (najpierw to, od tego zależy reszta)**

| # | Co zrobić | Co powinno się stać |
|---|---|---|
| 1 | Wejdź na serwer | Postać stoi na mapie, otwiera się okno logowania po angielsku (polski: menu, Settings, albo `/lang pl`). Jeśli okna nie ma, wyślij log i graj dalej komendami. |
| 2 | Załóż konto w oknie (albo `/register haslo123`) | Konto utworzone, otwiera się wybór roli, a po prawej u góry widać bank. (Limit: 3 nowe konta na godzinę z jednego IP; restart serwera go zeruje.) |
| 3 | Bez medyka w pobliżu: `/kill` | Po około 3 s wstajesz w szpitalu, znika $100 i gotówka z ręki. Masz nadal broń. Jeśli w logu jest `gra odrodzila sama`, zapisz to. |
| 4 | `/kill` i szybko `/self` | `OK: podniesiony przez skrypt`. Możesz chodzić i strzelać. |
| 5 | Drugi klient: `/register`, `/role med`. Pierwszy: `/kill`. Medyk stoi bliżej niż 200 m, podchodzi i naciska E (albo `/revive`) | Ranny leży i czeka, potem wstaje, **a medyk widzi, że stoi i się rusza**. Medyk dostaje $200. |

Jeśli punkt 3, 4 albo 5 zawiedzie, zatrzymaj się i napisz, co się stało. Medyk dostanie wtedy inną wersję.

**B. Reszta**

| # | Co zrobić | Co powinno się stać |
|---|---|---|
| 6 | Wyjdź, wejdź, `/login haslo123` | Pieniądze i poziom zostały. |
| 7s | Przy `Config.dev` dwóch cywilów przy sklepie z bronią. Pierwszy wpisuje `/testclerk`, drugi `/rob`. Zabijcie sprzedawcę, dokończcie napad. | Po 2,5 s sprzedawca wyciąga broń i strzela z miejsca. Po śmierci znika u obu, bez broni do zebrania. Jedna dodatkowa gwiazdka do limitu, łup dalej rośnie. Po napadzie wraca zwykły sprzedawca. |
| 7 | `/role civ`, jedź do ikony sklepu, `/rob` albo wyceluj w sprzedawcę | Sprzedawca podnosi ręce. Odliczanie 30 s, gwiazdki, policja dostaje alarm. Gotówka rośnie co sekundę i zostaje, gdy uciekniesz wcześniej. |
| 7a | Odjedź ponad 200 m, poczekaj, aż gwiazdki znikną, i wpisz `/bank` w bazie | Gwiazdka znika co minutę. Gotówka przechodzi do banku. |
| 7b | Drugi cywil wpisuje `/rob` w tym samym miejscu | Obaj mają swój łup, każdy o 25% większy. |
| 7d | Poza zdarzeniem wpisz `/heist` przy banku sam, potem z drugim cywilem z ekipy. Utrzymajcie sejf przez minutę. Jeden jedzie do doków, drugi daje się aresztować. | Samemu odmowa. Razem alarm dla policji, gwiazdki i odliczanie. Po podziale znacznik doków i 3 min na dostawę. Na czas +$750 do ręki i 150 XP, aresztowany traci łup. |
| 8 | Drugi klient `/role cop` w bazie, podejdź do poszukiwanego, `/arrest` | Po 3 s areszt, złodziej traci gotówkę i trafia do więzienia na 30 s. |
| 7c | Na komisariacie (ikona policji) podejdź do policjanta, E: rola, mundur, broń służbowa, radiowóz | Wszystko działa bez wracania do bazy. Zapisz, jeśli policjant stoi w złym miejscu. |
| 8a | Cywil strzela w powietrze (1 gwiazdka), policjant `/ticket`, cywil `/pay` | Mandat $150 i brak gwiazdek. Bez `/pay` po 15 s są 2 gwiazdki. |
| 8a1 | Cywil bez gwiazdek przy `Config.dev`: `/testbots 1`, potem 2, 3, 6 i 0. Zdobądź gwiazdki, poczekaj sam, wezwij policjanta i niech odjedzie. Zgiń od bota po trafieniu przez gracza. | Jeden pieszy, strzały dopiero od 3, przy 6 trzy auta i sześciu ludzi, 0 sprząta. Patrol po 15 s, znika przy 150 m, wraca po 30 s. Szpital zabiera łup, gwiazdki zostają, brak nagrody. |
| 8b | Policjant strzela do gracza z 0-2 gwiazdkami, a potem z 3 | Najpierw brak obrażeń, od 3 gwiazdek obrażenia działają. |
| 8c | `/wanted` i nick poszukiwanego | Lista w kolorach. Zapisz, jaki kolor ma nick nad głową i znacznik; numery sprawdzisz przez `/colour N`. |
| 8d | Cywil: `/export`, ukradnij z ulicy podany model | Trasa do doków, gwiazdka, po dojeździe $1500 gotówki. Zapisz, czy takie auta w ogóle jeżdżą. |
| 8d1 | Samemu wpisz `/tag 1`, `/tag 6`, potem `/tag 0`. | Sprawdź położenie, rozmiar i kolor napisu nad własną głową. Przy 6 jest czerwony, przy 0 znika. Gwiazdki się nie zmieniają. W logu po jednym wpisie `[TEST]` z x, y, ID widoku i rozdzielczością dla 1 i 6. |
| 8e | Drugi cywil obserwuje gracza przy 0, 5 i 6 gwiazdkach, zza ściany i z ponad 40 m. Zmień język. | Nad nickiem z bliska kolejno brak napisu, 5/6 i czerwone 6/6 NAGRODA lub BOUNTY. Za ścianą i z daleka napis znika. Dopiero przy 6 cel jest na mapie cywila i daje nagrodę. |
| 9 | `/job` w każdej roli | Cel z trasą na mapie, wypłata po dojeździe. |
| 9a | `/role med`, `/blood` (albo menu, Praca). Dojedź do szpitala, potem do drugiego przed końcem odliczania. Powtórz i spóźnij się. | Po odbiorze nowy znacznik i licznik „Krew”. Wypłata raz, po terminie komunikat i brak pieniędzy. Sprawdź, czy czas starcza na przejazd drogami. |
| 9b | `/role cop`, `/witness`. Odwiedź trzy kolejne znaczniki. | Po każdym postoju nowy cel i informacja, ile zostało. Rozmówca stoi w znaczniku. Wypłata dopiero po trzecim. |
| 10 | Podejdź do sprzedawcy w salonie, E, wybierz auto i kolor, kup, potem „Moje auta” | Obok menu widać auto w wybranym kolorze. Po kupnie auto stoi przy Tobie, poprzednie znika. Po zamknięciu menu kamera wraca. |
| 10a | Obejrzyj ludzi w kilku miejscach | Stoją na ziemi, nie uciekają, obracają się do Ciebie. Zapisz miejsca, w których wiszą w powietrzu albo w ścianie. |
| 10b | Sklep z ubraniami: kup strój | Zmienia się postać, broń zostaje. |
| 10g | Cywil w sklepie i bazie: zmień wariant i teksturę, wyjdź, spróbuj zapisu z gwiazdką, potem zapisz bez niej. Zmień strój i wróć, sprawdź szpital i ponowne logowanie. | Wyjście i odmowa cofają podgląd. Opłata raz, ubrania wracają tylko z właściwym strojem, broń zostaje. |
| 10c | Dwóch graczy: menu, Ekipa, zaproś, `/accept`, potem strzel do kolegi | Widać go na mapie i liście. Strzał nie rani. |
| 10d | Menu, Wyzwania; zrób kurs | Pasek postępu rośnie. Po awansie widać, co się odblokowało. |
| 10d1 | Na nowym koncie ukończ trzy napady, otwórz Osiągnięcia i porównaj z `/achievements` i `/top`. Zaloguj się ponownie | Za trzeci napad komunikat, $300 i 40 XP za osiągnięcie tylko raz. Postęp zostaje, w poniedziałek zeruje się tylko ranking. |
| 10e | Dopisz się do `admins.txt`, zakładka Admin: wycisz, wyrzuć i zbanuj drugiego klienta na 1 dzień, potem zdejmij bana | Wyciszony nie może pisać. Wyrzucony widzi powód, a zbanowany nie wejdzie ponownie. (Drugi klient ma Twoje Rockstar ID, więc ban obejmie tylko jego konto.) |
| 10f | „New password” dla drugiego konta, zaloguj się nim, potem zmień je w Settings | Stare hasło nie działa, nowe działa. |
| 11 | Stań w grze i poczekaj 3 minuty, wpisz `/events`. | Rusza losowe zdarzenie pasujące do liczby graczy; po końcu 3 min przerwy i inne. Stojący 10 min nie liczy się jako aktywny. |
| 11a | Dwóch cywilów bez policji: poczekaj na króla wzgórza, stójcie w kole osobno, razem i w ekipie. `/hill` | Znacznik, koło na ziemi i odliczanie. Punkty tylko samemu lub z ekipą. Sprawdź, czy koło ma 25 m zgodne z punktowaniem. |
| 11b | Trzech graczy: na zaproszenie wpisz `/manhunt`, pozostali polują (także policja). | Wszyscy widzą ruchomy znacznik uciekającego, atak nie daje gwiazdek. Zabójstwo płaci raz, przetrwanie daje gotówkę, 45 s w miejscu kończy obławę. |
| 12 | Stań przy sklepie, którego brakuje, i wpisz `/mark clothes` (typy: food, shop, clothes, bar, club, garage, dealer, guns) | W logu jest gotowa linia do `Config.places`. Wyślij mi log, a dodam wszystkie. |
| 12a | Przy `Config.dev` jako admin wpisz `/place 1` pieszo, potem `/place next` i `/place prev` w aucie. Stań w poprawnym miejscu, odczekaj sekundę, wpisz `/place set`, `/place off`, `/place list`. | Po wczytaniu terenu działa ruch. Drugi gracz widzi przeniesienie sprzedawcy i znacznika, potem ich zniknięcie także po restarcie. Zakupy i napad w starym miejscu nie działają. Ponowne `set` włącza miejsce. Wiersze z logu można wkleić na końcu config.lua. |
| 13 | Dwóch policjantów i cywil. Jako policjant wpisz `/radio test` i `/backup`. Po 30 s powtórz po wyciszeniu. | Radio słyszą tylko policjanci. Tylko drugi policjant dostaje wezwanie i znacznik w miejscu nadania na 30 s. Po wyciszeniu nic do niego nie dochodzi. |

| 14 | Sprawdź `/hot`, obrabuj lokal w kole. Wpisz dwa razy `/blackmarket`, u handlarza jako cywil użyj `/weapons` i `/weapon bat`. | Koło znika po zdarzeniu, premia 50% tylko raz przy rozliczeniu. Jedna wskazówka dziennie, brak znacznika handlarza. Kij kosztuje $75 do 3 gwiazdek, przy 4 odmowa. |
| 15 | Cywil: `/smuggle` (albo menu, Zadanie, Przemyt na czas), odbierz towar i dowieź. Potem jeszcze dwa razy po 10 minutach: raz spóźnij się, raz daj się aresztować. | Znacznik i odliczanie odbioru, po odbiorze 2 gwiazdki i nowy znacznik z terminem. Szybsza dostawa płaci więcej gotówki do ręki. Po terminie i po areszcie brak wypłaty. Zapisz, czy terminy są do zrobienia autem. |
| 16 | Stałe redzone: `/redzone` podaje pięć miejsc, jedź do kasyna i strzelajcie się przy policjancie online. Potem bez policji, dwóch cywilów: poczekaj 2 min, wejdź w nowe koło na radarze, strzelajcie się, `/redzone`, zgiń w środku, potem jeden `/role cop`. | Brak gwiazdek w środku, pistolet raz, $150 do ręki (to samo IP: bez nagrody). Wstajesz po ok. 5 s przy kole, bez rachunku. Po wejściu policji ostrzeżenie i po 60 s koniec. |
| 17 | Dwóch cywilów w ekipie rabuje w tym samym czasie dwa różne sklepy, obaj co najmniej do połowy. Powtórz od razu w innych. | Po drugim napadzie obaj dostają raz 25% swojego łupu. Powtórka przed 15 min bez premii. |
| 18 | Cywil bez gwiazdek: `/waves` (w drugim przejściu przy dwóch graczach). Chodź i strzelaj; potem osobno: stój w miejscu, wyjdź z koła, daj się zabić. | Bandyci pojawiają się w pobliżu, na ziemi, i atakują. Za strzały w kole brak gwiazdek i brak patroli. Po fali gotówka do ręki, po 5 falach razem ok. $420. Po końcu, śmierci i wyjściu z koła bandyci znikają. Zapisz, czy modele się wczytują, czy celność i liczba są do przeżycia i co widzi drugi gracz. |
| 19 | Dwóch cywilów w autach: jeden `/race`, drugi `/race` w 45 s. Stańcie na starcie, przejedźcie trasę. Potem sam `/race` (po 5 min) i raz wyjdź z auta przed startem. | Trasa na mapie, odliczanie 3-2-1, „Punkt 1/4, pozycja 1/2”, pula dla zwycięzcy. Solo zwraca wpisowe i płaci $150. Zapisz miejsca, do których nie da się dojechać autem w promieniu 30 m, i czy limit czasu wystarcza. |
| 14a | Poczekaj na zdarzenie z walizką (co 10 min, rodzaj losowy). Wpisz `/case` w kolejnych etapach, dojedź do punktu raz jako cywil, raz jako policjant. | Koło na radarze maleje: 600, 300, 150 m, potem dokładny znacznik. Cywil dostaje gotówkę do ręki i 2 gwiazdki, policjant mniejszą nagrodę na konto. Nieznaleziona znika po 5 min, `/case` mówi, że nic nie ma. |
| 14a | Poczekaj na zdarzenie z walizką (rodzaj losowy, patrz 11). Wpisz `/case` w kolejnych etapach, dojedź do punktu raz jako cywil, raz jako policjant. | Koło na radarze maleje: 600, 300, 150 m, potem dokładny znacznik. Cywil dostaje gotówkę do ręki i 2 gwiazdki, policjant mniejszą nagrodę na konto. Nieznaleziona znika po 5 min, `/case` mówi, że nic nie ma. |

## Opis na listę serwerów

> **PL:** Cops and Robbers w Liberty City. Otwarty świat bez rund: rabuj sklepy, uciekaj, wpłacaj gotówkę albo łap złodziei. Prywatne auta, broń i poziomy zapisują się na stałe. Polski i angielski, 18+. Serwer zapisuje nick, Rockstar ID, skrót hasła, postęp, auta, daty wejść i bany.
>
> **EN:** Cops and Robbers in Liberty City. Open world, no rounds: rob stores, run, bank your cash, or catch the robbers. Your cars, weapon unlocks and levels are saved. Polish and English, 18+. The server stores your nick, Rockstar ID, password hash, progress, cars, login dates and bans.
