# Test w grze

Do pierwszych prób wystarczy jeden PC. Wypłaty zależne od IP sprawdź na dwóch różnych łączach. [Arkusz wyników](WYNIKI-TESTOW.md). `settings.example.xml` ma włączony tryb `developer`: połącz się, naciśnij F1 i wpisz `newinstance`, a otworzy się drugi klient z nickiem `Nick_2`. Komunikaty `[TEST]` trafiają też do logu gry (folder `logs`). Współrzędne sklepów pochodzą z internetu i mogą być nietrafione.

**A. Podstawy (najpierw to, od tego zależy reszta)**

| # | Co zrobić | Co powinno się stać |
|---|---|---|
| 1 | Wejdź na serwer | Postać stoi na mapie, otwiera się okno logowania po angielsku (polski: menu, Settings, albo `/lang pl`). Jeśli okna nie ma, wyślij log i graj dalej komendami. |
| 2 | Załóż konto w oknie (albo `/register haslo123`) | Konto utworzone, otwiera się wybór roli, a po prawej u góry widać bank. (Limit: 3 nowe konta na godzinę z jednego IP; restart serwera go zeruje.) |
| 3 | Bez medyka w pobliżu: `/kill` | Po około 3 s wstajesz w szpitalu, znika $100 i gotówka z ręki. Masz nadal broń. Jeśli w logu jest `gra odrodzila sama`, zapisz to. |
| 4 | `/kill` i szybko `/self` | `OK: podniesiony przez skrypt`. Możesz chodzić i strzelać. |
| 5 | Drugi klient zakłada konto, wybiera `/role med` i stoi do 200 m od pierwszego. Pierwszy wpisuje `/kill`. Po 6 s medyk podchodzi na mniej niż 3 m i naciska E lub używa `/revive`. | Ranny leży i czeka, potem wstaje, **a medyk widzi, że stoi i się rusza**. Nagroda bazowa wynosi $200 i 40 XP, sprawdź bonus dnia i poziomu. W osobnej próbie przed 5 s brak wypłaty. Użyj świeżej pary, bo limit tej samej pary wynosi 10 min. |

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
| 7c | Na komisariacie (ikona policji) podejdź do policjanta, E: rola, mundur, broń służbowa, radiowóz. Potem kup strzelbę u handlarza i zmień rolę na cywila i z powrotem. | Wszystko działa bez wracania do bazy. Za darmo są tylko nóż i pistolet, strzelba zostaje w obu rolach. Zapisz, jeśli policjant stoi w złym miejscu. |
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
| 10 | Podejdź do sprzedawcy w salonie, E, wybierz auto i kolor, kup, potem „Moje auta” | Obok menu widać auto w wybranym kolorze. Po kupnie przywołaj auto w Moich autach. Pojawia się przy Tobie, poprzednie puste znika. Po zamknięciu menu kamera wraca. |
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
| 12b | Przy `Config.dev` jako admin otwórz M, zakładka Test. Sprawdź kasę, poziom, gwiazdki, rolę, ulecz i nieśmiertelność. Zaznacz punkt na mapie gry i wybierz „Do punktu z mapy”. Uruchom i zakończ każde zdarzenie. W Znacznikach wpisz opis i wybierz „Postaw tutaj”, potem wróć tam przez Teleport i usuń znacznik. | Każda akcja daje „Zrobione” albo „Teraz się nie da”. Teleport nie wrzuca pod mapę. Znacznik widać na mapie i w świecie, zostaje po restarcie, a gotowa linia jest w `server.log`. Gracz spoza `admins.txt` nie widzi zakładki. |
| 13 | Zaloguj 6 kont, w tym dwóch aktywnych policjantów i cywila. Przygotuj je wcześniej ze względu na limit rejestracji. Jako policjant wpisz `/radio test` i `/backup`. Po 30 s powtórz po wyciszeniu. | Radio słyszą tylko policjanci. Tylko drugi policjant dostaje wezwanie i znacznik w miejscu nadania na 30 s. Po wyciszeniu nic do niego nie dochodzi. |
| 14 | Sprawdź `/hot`, obrabuj lokal w kole. Wpisz dwa razy `/blackmarket`, u handlarza jako cywil użyj `/weapons` i `/weapon bat`. | Koło znika po zdarzeniu, premia 50% tylko raz przy rozliczeniu. Jedna wskazówka dziennie, brak znacznika handlarza. Kij kosztuje $75 do 3 gwiazdek, przy 4 odmowa. |
| 15 | Cywil: `/smuggle` (albo menu, Zadanie, Przemyt na czas), odbierz towar i dowieź. Potem jeszcze dwa razy po 10 minutach: raz spóźnij się, raz daj się aresztować. | Znacznik i odliczanie odbioru, po odbiorze 2 gwiazdki i nowy znacznik z terminem. Szybsza dostawa płaci więcej gotówki do ręki. Po terminie i po areszcie brak wypłaty. Zapisz, czy terminy są do zrobienia autem. |
| 16 | Stałe redzone: `/redzone` podaje pięć miejsc, jedź do kasyna i strzelajcie się przy policjancie online. Potem bez policji, dwóch cywilów: poczekaj 2 min, wejdź w nowe koło na radarze, strzelajcie się, `/redzone`, zgiń w środku, potem jeden `/role cop`. | Brak gwiazdek w środku, pistolet raz, $150 do ręki (to samo IP: bez nagrody). Wstajesz po ok. 5 s przy kole, bez rachunku. Po wejściu policji ostrzeżenie i po 60 s koniec. |
| 17 | Dwóch cywilów w ekipie rabuje w tym samym czasie dwa różne sklepy, obaj co najmniej do połowy. Powtórz od razu w innych. | Po drugim napadzie obaj dostają raz 25% swojego łupu. Powtórka przed 15 min bez premii. |
| 18 | Cywil bez gwiazdek: `/waves` (w drugim przejściu przy dwóch graczach). Chodź i strzelaj; potem osobno: stój w miejscu, wyjdź z koła, daj się zabić. | Bandyci pojawiają się w pobliżu, na ziemi, i atakują. Za strzały w kole brak gwiazdek i brak patroli. Po fali gotówka do ręki, po 5 falach razem ok. $420. Po końcu, śmierci i wyjściu z koła bandyci znikają. Zapisz, czy modele się wczytują, czy celność i liczba są do przeżycia i co widzi drugi gracz. |
| 19 | Dwóch cywilów w autach: jeden `/race`, drugi `/race` w 45 s. Stańcie na starcie, przejedźcie trasę. Potem sam `/race` (po 5 min) i raz wyjdź z auta przed startem. | Trasa na mapie, odliczanie 3-2-1, „Punkt 1/4, pozycja 1/2”, pula dla zwycięzcy. Solo zwraca wpisowe i płaci $150 najwyżej raz na 10 min. W wyścigu organizowanym przez serwer pełna nagroda wymaga dwóch graczy z różnych IP na mecie. Zapisz miejsca, do których nie da się dojechać autem w promieniu 30 m, i czy limit czasu wystarcza. |
| 14a | Poczekaj na zdarzenie z walizką (rodzaj losowy, patrz 11). Wpisz `/case` w kolejnych etapach, dojedź do punktu raz jako cywil, raz jako policjant. | Koło na radarze maleje: 600, 300, 150 m, potem dokładny znacznik. Cywil dostaje gotówkę do ręki i 2 gwiazdki, policjant mniejszą nagrodę na konto. Nieznaleziona znika po 5 min, `/case` mówi, że nic nie ma. |
| 20 | Nowe konto cywila. W M → Wyzwania bez zmiany zakładki uruchom kurs i przywołaj auto służbowe. Dowieź paczkę i okradnij sklep. | Na górze „Pierwsze kroki”. Każde zadanie płaci raz, po trzecim $1000 i sekcja znika. |
| 21 | Bądź w grze o 20:00 czasu serwera, otwórz Rozrywkę. | Jedno powiadomienie o godzinie zdarzeń, przerwy około minuty, nagrody zdarzeń o połowę większe. O 21:00 wraca zwykły rytm. |
| 22 | Trasa bez rekordu. Dwa razy sam `/race` z tego samego miejsca, co najmniej 5 min między otwarciami, drugi raz szybciej. Otwórz Rozrywkę. | Ta sama trasa. Najpierw „Pierwszy rekord”, potem „Nowy rekord” u wszystkich. W Rozrywce widać nick i czas. |
| 23 | `/race`, po starcie wsiądź do helikoptera. | Od razu „W wyścigu nie wolno latać helikopterem” i koniec wyścigu dla Ciebie. |
| 24 | Dwóch zalogowanych graczy. Zapisz bank, łup, gwiazdki i liczbę znaczników. W konsoli serwera wykonaj `resrestart cnr`. | Sprawdź ponowne logowanie bez rozłączenia, ruch, pojedynczą reakcję M i E, znaczniki i stan każdego konta. Zapisz, które wpisy `[TEST] cnr scriptInit`, `sessionInit` i `webUIReady` pojawiają się w logu klienta po restarcie. |
| 25 | Cywil bez gwiazdek przywołuje prywatne auto. Użyj `/garage` poza bazą, dojedź, wyjdź i wybierz M → Moje auta → Schowaj. Po minucie przywołaj je ponownie. | GPS znika na miejscu, auto znika u obu graczy, status zmienia się na „W garażu”. Model i kolor wracają również po zalogowaniu. Parkowanie nie zeruje przerwy. |
| 25a | Powtórz `/park` z pasażerem, z kierowcą, ponad 12 m od auta, poza garażem, z gwiazdką i z autem służbowym. W salonie sprzedaj puste prywatne auto. | W każdym przypadku odmowy auto pozostaje. Po sprzedaży znika ze świata i z listy, gracz dostaje połowę ceny raz. Sprawdź też ID 18–21 i 43 przez `/place`. |
| 26 | Dwóch aktywnych cywilów bez policji. Poczekaj na bitwę o sklep. Jeden zdobędzie co najmniej 60 punktów i wygra. Drugi obrabuje sklep w ciągu 10 min. | Z innego IP i spoza ekipy właściciel otrzymuje 10% łupu, maksymalnie $1000 w czasie przejęcia. Przy wspólnym IP brak udziału. |
| 27 | Cywil pieszo z bronią: celuj z 3–5 m w przechodnia, potem w policjanta z ulicy, sprzedawcę i drugiego gracza. | Przechodzień podnosi ręce, po 2,5 s oddaje gotówkę i ucieka, 1 gwiazdka. Pozostali nie liczą się jako przechodnie. Odejście przerywa. |
| 28 | `/taxi`, podejdź do pasażera pieszo, weź auto z M → Praca, przejedź punkt bez hamowania, zatrzymaj się. Zrób trzy kursy, potem `/quit`. | Pieszo i w pędzie nic się nie dzieje. Kolejne kursy płacą więcej, szybki pokazuje napiwek. |
| 29 | Obrabuj trzy różne sklepy w 10 min, potem wpłać łup w banku. | Licznik serii na ekranie, rosnąca premia, po wpłacie licznik znika. |
| 30 | `/stash`, idź według odległości do najbliższej skrytki. Wejdź ponownie na serwer. | Poniżej 60 m zielony znacznik, nagroda tylko pieszo. Po ponownym wejściu znaleziona skrytka się nie wraca. |
| 31 | Wyścig dwóch graczy. | Po prawej miejsce, punkty i czas. Miejsce zmienia się po wyprzedzeniu, po mecie panel znika. |
| 32 | W zwykłym aucie: jedź prosto w cztery strony świata, cofaj, kręć bączki w miejscu, potem wejdź w zakręt na ręcznym. | Punkty tylko w poślizgu podczas jazdy. Jeśli lecą na wprost, `GetCarSpeedVector` działa inaczej, niż zakładamy. Zapisz, czy progi z `Config.drift` są za łatwe. |
| 33 | Połącz dwa poślizgi w 1,5 s, potem zrób combo i uderz w ścianę. Powtórz na motorze i jako pasażer. | Pasek pokazuje czas na połączenie, mnożnik rośnie. Zderzenie kasuje combo. Motor i pasażer nic nie dostają. |
| 34 | Dokończ combo od 250 pkt, od razu zrób drugie. Sprawdź `/drift` i M → Rozrywka. | Wynik z kwotą i XP, drugi z informacją o przerwie. Rekord w czacie i w menu. |
| 35 | Kup zwykłe Futo i Futo Drift. Przywołaj oba po kolei, wysiądź i wsiądź, przesiądź się do obcego auta i wróć, sprzedaj jedno. | Tylko Futo Drift się ślizga, także po powrocie. Sprzedaż jednego nie zabiera drugiego. |
| 36 | W Futo Drift wpisuj `/traction 1`, `0.8`, `0.6`, `0.4` (tylko `Config.dev`). | Zapisz wartość, przy której auto łatwo wchodzi w poślizg i da się prowadzić, i wpisz ją do `Config.drift.traction`. |
| 37 | Dwóch graczy z różnych adresów: M → Test → Zdarzenia → konkurs driftu. | Odliczanie u obu, po 4 min wygrywa lepsze combo. Gdy wynik ma jeden gracz, nagrody nie ma. |

## Kontrola menu i HUD

- Przy 1280×720 sprawdź profil cywila, pierwszy kurs, przywołanie auta i powrót do profilu po ukończeniu zadania. Porównaj z postępem w Wyzwaniach. Sprawdź również strzałki, Enter i Backspace.
- Pad: przytrzymaj Select pół sekundy, przejdź krzyżakiem do Moich aut, wejdź A, wróć B, zamknij B. Postać nie rusza się i nie wyjmuje telefonu, gdy menu jest otwarte, a po zamknięciu sterowanie wraca. Niech drugi gracz strzeli do Ciebie przy otwartym menu: obrażenia muszą wejść. Przy sprzedawcy sprawdź podpowiedź LB i samą akcję, w bazie zmianę zakładek i kupno auta.
- W Ustawieniach zmień rozmiar na 115%, włącz ciemne tło i ukryj XP oraz ekipę. Zamknij M. Sprawdź bank, łup, cel pracy, podpowiedź E i gwiazdki. Po ponownym wejściu sprawdź, czy klient utrzymuje ustawienia.
- Na koncie policjanta wybierz Prowadź, przełącz cel, wyłącz GPS. Powtórz po zniknięciu gwiazdek celu, jego rozłączeniu i zmianie roli policjanta. Sprawdź, czy trasa znika. Cywil nie powinien widzieć przycisku GPS ani kwot policyjnych.
