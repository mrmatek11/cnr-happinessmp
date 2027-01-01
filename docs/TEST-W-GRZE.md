# Test w grze

Do pierwszych prób wystarczy jeden PC. Wypłaty zależne od IP sprawdź na dwóch różnych łączach, a zlot na trzech. [Arkusz wyników](WYNIKI-TESTOW.md). `settings.example.xml` ma włączony tryb `developer`: połącz się, naciśnij F1 i wpisz `newinstance`, a otworzy się drugi klient z nickiem `Nick_2`. Komunikaty `[TEST]` trafiają też do logu gry (folder `logs`). Współrzędne sklepów pochodzą z internetu i mogą być nietrafione.

### 0.7.16 — logowanie (NIESPRAWDZONE w grze)

1. Wejdź na serwer. Kamera ma powoli krążyć przed Twoją postacią na starcie, postać stoi z prawej strony formularza. Kamera nie wchodzi w ściany ani auta. Po zalogowaniu stoisz na starcie i możesz chodzić.
2. Zaloguj się zwykłym kontem z zaznaczonym „Zapamiętaj mnie”, wyjdź i wejdź ponownie. Gra loguje bez hasła.
3. Administrator po ponownym wejściu wpisuje hasło.
4. Ustawienia, „Wyloguj ten komputer”, ponowne wejście: potrzebne hasło.
5. Sprawdź przycisk „Kopiuj” przy Discordzie.

### 0.7.12 — widoczność postaci (NIESPRAWDZONE w grze)

1. Przejdź Triadę i Lost samemu i we dwóch. Na obu klientach sprawdź widoczność na schodach, piętrach i po przejściu przeciwnika przez drzwi. Szczególnie sprawdź numery 3 i 7 u Triady oraz 1–4 w Lost.
2. Około 2 s po pojawieniu się pierwszych przeciwników sprawdź pojedynczy wpis `[cnr] mission_dragon roomZero=0 roomNonzero=24` i analogicznie Lost (0 i 18). Liczby dotyczą aktualnie widocznych dla skryptu postaci. W magazynie przy pełnej obsadzie oczekuj 1 i 17. Sprawdź nr 2 na zewnątrz oraz 6 i 7 przy bocznej sali. W ruinach szpitala i na budowie brak klucza jest oczekiwany.
3. Podejdź do sprzedawców w sklepach, Burger Shot, barach, klubach i banku. Sprawdź widoczność i rozmowę również po odejściu i powrocie.

### Auta, stan i ubezpieczalnia (NIESPRAWDZONE w grze)

1. Uszkodź zwykłe prywatne auto (karoseria i osobno silnik). Sprawdź stan w procentach w **M → Moje auta**. Schowaj, wyjdź z serwera i wróć, przywołaj auto: przyjeżdża w tym samym stanie (karoseria i silnik z tym samym zapisanym stanem). Ponów wezwanie, zamień na inne auto, wpisz `/quit`, zgiń i wyjdź: stan się nie podnosi.
2. Zniszcz zwykłe auto albo zostaw je poniżej 10%. W Moich autach pojawia się przycisk **Ubezpieczalnia: $X** (10% ceny, najmniej $200, najwięcej $2000). Zapłać: stan wraca do 100%, przycisk znika, zwykłe wezwanie podstawia pełne auto. Powtórz, gdy wrak stoi jeszcze w świecie: ma zniknąć, a nie zostać drugim sprawnym autem. Spróbuj ubezpieczyć auto w dobrym stanie i ciężarówkę: odmowa bez opłaty.
3. Bez pieniędzy na ubezpieczenie wezwij zniszczone zwykłe auto: przyjeżdża ledwo jeżdżące (`Config.carHealth.limp`, NIESPRAWDZONE: sprawdź, czy nie płonie i da się jeździć). Ciężarówka nadal wymaga `/recover` u dyspozytora.
4. Z dwoma autami w garażu uszkodź oba. Napraw jedno u mechanika, potem drugie w warsztacie: zapis zmienia się tylko we właściwym aucie (po numerze wydania). Sprawdź, że zapłata za naprawę innego auta niczego nie podnosi.
5. Sprawdź PL i EN: stan przy aucie, przycisk ubezpieczalni, listę z kluczami strzałek, wszystkie dzisiejsze akcje oraz listę działów pod M. Sprawdź kłamliwy klient: starszy numer wydania i wzrost stanu są odrzucane.
6. Kup zestaw naprawczy w warsztacie (dwa i próba trzeciego), uszkodź prywatne auto poniżej 60% i użyj go z M → Ekwipunek stojąc obok przywołanego auta. Sprawdź pasek 8 s, stan 60% i zniknięcie jednej sztuki; odejdź, wsiądź albo zgiń w trakcie i sprawdź, że sztuka zostaje, a auto się nie naprawia. Wrak i stan >= 60% odmawiają (wrak: ubezpieczalnia). Ciężarówka z kursu i cudze auto odmawiają.

### 0.7.11 — przywołanie (dojazd własnego auta potwierdzony)

1. Daleko od bazy zamów aktywne auto przez M → Moje auta i od razu ponów przez `/car KLUCZ`. Sprawdź jeden licznik, co najmniej 15 s, jeden pojazd, wygląd i ikonę. Powtórz dla policjanta przez menu pracy i `/service`. Sprawdź PL i EN oraz listę działów pod M z cyframi 1–9.
2. Stań na węźle drogi, drugie miejsce zajmij autem. Sprawdź kolejne miejsce, także pod wiaduktem i w tunelu. Zablokuj wszystkie miejsca. Stare auto ma zostać. W bazie sprawdź parking. Z pasażerem w starym aucie wymiana ma się nie udać. Po jego wyjściu zamów ponownie, porównaj widok obu graczy.
3. Zniszcz prywatne auto i radiowóz przed zamówieniem oraz tuż przed końcem odliczania. Od raportu do wydania musi upłynąć co najmniej 45 s. Sprawdź stan garażu, jedną wypłatę przy sprzedaży i brak drugiego auta. Po odbiorze spod komisariatu uwzględnij też pozostałą przerwę parkingu.
4. W trakcie oczekiwania kolejno zmień rolę, sprzedaj lub schowaj auto, wejdź do wnętrza, zacznij wyścig, strzelaninę lub kurs, zgiń, daj się aresztować albo wyjdź z gry. Za każdym razem sprawdź brak wydania. Gwiazdki nie blokują ani cywila, ani radiowozu. Trafienie gracza tylko wydłuża czekanie o 10 s. Policjant z przyjętym zadaniem dostaje radiowóz.
5. Przy własnej ciężarówce sprawdź stan po wymianie, odmowę przy ładunku i odzyskanie wraku przez `/recover`. Sprawdź jeden ładunek i jedną wypłatę.

### 0.7.10 — amunicja (NIESPRAWDZONE w grze)

1. Na kopii starej bazy sprawdź jeden komplet po migracji. Wystrzel część, odczekaj 2 s, zmień strój, przejdź przez szpital, pomoc medyka i areszt. Porównaj stan po wyjściu i powrocie. Powtórz tuż po strzale i sprawdź granicę jednego interwału.
2. W bazie, sklepie i na czarnym rynku porównaj wiersz, saldo i liczbę nabojów dla całego i częściowego kompletu. Sprawdź odmowę przy pełnym zapasie, braku pieniędzy i drugim zakupie kija lub noża. Sprawdź PL i EN oraz kafelki pod M.
3. Zużyj ostatni nabój, mołotow i bombę rurową. Sprawdź, czy GTA pozwala odczytać zero przed usunięciem broni. Po ponownym wejściu broń powinna zostać w ekwipunku z zerem, także po restarcie zasobu.
4. Przełączaj w ekwipunku i pod TAB pary pistol/deagle, uzi/mp5 i ak47/m4. Porównaj osobne zapasy po zmianach, także podczas ładowania modeli. Sprawdź, czy GTA nie sumuje amunicji i nie zmienia licznika wypartej broni.
5. Zużyj naboje w służbie i po wydaniu przez admina lub redzone. Wróć do cywila i porównaj prywatny stan. Sprawdź też misję oraz odnowienie sprzętu policji po przerwie.
6. Strzelanina u Triady i w klubie Lost: czy na każdym piętrze widać drzwi, poręcze i wyposażenie, a przeciwnicy nie znikają. Od 0.7.12 sprawdź liczniki pokojów powyżej.
7. Szlabany na spawnie i przy budkach z mapy: stoją na ziemi, ramię się podnosi i opada.

### 0.7.2 — bazy załadunku (NIESPRAWDZONE w grze)

1. `/place 46`, `/place 47` i `/place 48`: sprawdź ikonę, dyspozytora, budkę i kontener. Czy stoją na ziemi i nie przenikają mapy?
2. W każdej bazie weź kurs dwoma graczami naraz, także z PACKER lub PHANTOM z naczepą. Towar ma się ładować od razu na stanowisku. Wyjedź na ulicę. W bazie 46 sprawdź przejazd przez krawężnik.
3. Dowieź towar do nowej bazy, weź kolejny ładunek i zwróć auto. Rozbij auto i odbierz następne w tej samej bazie.
4. Z różnych części mapy wpisz `/trucker`: trasa ma prowadzić do najbliższej bazy.

### 0.7.0 — zlot w Alderney (NIESPRAWDZONE w grze)

1. W obu językach sprawdź Rozrywkę, ikonę, trasę i podpowiedź przy organizatorze. Wjedź od zachodu przy Y = 687. Ustaw po sześć aut w rzędach, zawróć i wyjedź. Sprawdź ruch uliczny, kolizje, spadek gruntu, ławki i światła przed i po 20 oraz 6. Odwiedź też bazę, salon i plac ciężarówek.
2. Przy organizatorze wpisz `/enter comet` z własnym autem i bez niego. Sprawdź listę przez `/meet` i klawisz akcji, potem `/vote ID`. Spróbuj głosować na siebie, drugi raz, z tego samego IP i spoza parkingu.
3. Porównaj rundy z dwoma i trzema adresami IP. Po 4 min sprawdź wynik, saldo i ponowną wygraną w ciągu 15 min. Powtórz z wyjazdem, śmiercią, aresztem i rozłączeniem lidera.

### 0.6.9 — baza i salon Grotti (NIESPRAWDZONE w grze)

1. Sprawdź `/place list` pod kątem poprawek 43 i 18. Po starcie rozejrzyj się w stronę latarni na wysepce. Sprawdź widoczność postaci, stopy, obrót, ikonę i koło. Podejdź i otwórz menu klawiszem E. Przebiegnij prosto, przywołaj auto i wyjedź ciężarówką.
2. Przy `/place 18` przejdź przez oba skrzydła drzwi. Sprawdź dostęp do sprzedawcy, podgląd i odbiór kupionego auta. Zanotuj wybrany przez grę węzeł drogi. Sprawdź przejścia przy drzewach, ławce, lampach i szybach oraz koła aut na chodniku.
3. Obejrzyj salon za dnia i nocą, z dodatkiem `cnr_auta` i bez niego (4 lub 2 auta). Oddal się i wróć. Sprawdź światła, rozmowę i brak duplikatów. Przy pozostałych salonach nie powinno być nowego wystroju.

### 0.6.0 — własne ciężarówki (NIESPRAWDZONE w grze)

1. Na nowym koncie sprawdź równą stawkę w pierwszej dostawie. Potem porównaj najem i własne auto przy tym samym ładunku. Najem zabiera 30% przed premią firmy, XP bez zmian.
2. Kup busa w salonie, Mule w bazie i większe auta w Acter. Sprawdź limit miejsc, drugi zakup, odbiór, znacznik, /park, warsztat i sprzedaż. Powtórz zlecenia firmowe z Flatbed i Packer przy obu pasach.
3. Zajmij pas i zostaw pasażera w poprzednim aucie. Drugi egzemplarz nie może się pojawić. Sprawdź kolejkę, zwalnianie pasa, E, /quit i serię.
4. Uszkodź własne auto, sprawdź stan i wygląd po ponownym wejściu i restarcie. Rozbij je podczas dostawy. Przed opłatą odbiór zablokowany, po jednej opłacie u drugiego dyspozytora E wznawia kurs z połową stanu towaru. Sprawdź brak drugiej wypłaty i drugiego obciążenia.

**A. Podstawy (najpierw to, od tego zależy reszta)**

| # | Co zrobić | Co powinno się stać |
|---|---|---|
| 1 | Wejdź na serwer | Postać stoi na mapie, otwiera się okno logowania po angielsku (polski: menu, Settings, albo `/lang pl`). Jeśli okna nie ma, wyślij log i graj dalej komendami. |
| 2 | Załóż konto w oknie (albo `/register haslo123`) | Konto utworzone, otwiera się wybór roli, a po prawej u góry widać bank. (Limit: 3 nowe konta na godzinę z jednego IP; restart serwera go zeruje.) |
| 2a | Na nowym koncie sprawdź czat i GPS, wpisz `/quit`, otwórz broń i auta w bazie. Wpisz `/weapon pistol`. Rozpocznij kurs przez `/job`, ukończ go i zaloguj się ponownie. | Jeden kurs z trasą, zapłatą, XP i instrukcją rezygnacji. Po rezygnacji kurs nie wraca w tej sesji. Po dostawie nie wraca też przy kolejnym logowaniu. Przy blokadach widać brakujące XP i źródła XP. Odmowa na czacie podaje ten sam brak. |
| 3 | Bez medyka w pobliżu: `/kill` | Po około 3 s wstajesz w szpitalu, łup zostaje na ziemi. Sprawdź rachunek 2% banku i zachowanej gotówki przy $0, $100 i $150 000 (raz $0, $2 i $2000). Powtórz z medykiem bez opłaty. Masz nadal broń. Jeśli w logu jest `gra odrodzila sama`, zapisz to. |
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
| 8 | Biegnij jako policjant obok celu z dwiema gwiazdkami. Sprawdź E przy 5 m i dalej, ucieczkę oraz szybkie auto. | E do 5 m, po 2 s na piechotę zatrzymanie. Ucieczka przerywa, szybkie auto chroni cel. |
| 8.1 | Powtórz z rannym, po rozłączeniu w trakcie oraz na koncie ze starym terminem kary. | Utrata gwiazdek, gotówki i kursu, bank bez zmian. Napis z kwotą i informacją o wolności. W punkcie aresztu od razu działają ruch, broń, M i wezwanie auta. Po powrocie bez blokady. |
| 8.2 | Powtórz co 31 s w ciągu 10 min, zamień role. Porównaj dwie potwierdzone gwiazdki bez premii. | $450, $225, $112, $112, $0 oraz 80, 40, 20, 20, 0 XP. Po oknie znów pełna stawka. |
| 8.3 | Wypadek z łupem i dwiema potwierdzonymi gwiazdkami. Policjanci stoją 10, 80 i 101 m dalej, pierwszy ranny. Powtórz z trafieniem gracza i aresztem rannego. | Tylko drugi dostaje $225 i 40 XP przed premiami i limitami. Łup do odzyskania po szpitalu. Przy zabiciu lub zatrzymaniu bez drugiej wypłaty. |
| 8.4 | Z otwartym M zgiń lub rozpocznij aresztowanie. Sprawdź obie strony, pad, M, panel zadań, E, czat i ponowne logowanie. | Menu znika, zwykłe akcje i zadania zablokowane. Czat, logowanie, mandat i dostępny szpital działają. |
| 7c | Na komisariacie (ikona policji) podejdź do policjanta, E: rola, mundur, broń służbowa, radiowóz. Potem kup strzelbę u handlarza i zmień rolę na cywila i z powrotem. | Wszystko działa bez wracania do bazy. Za darmo są tylko nóż i pistolet, strzelba zostaje w obu rolach. Zapisz, jeśli policjant stoi w złym miejscu. |
| 8a | Cywil strzela w powietrze (1 gwiazdka), policjant `/ticket`, cywil `/pay` | Przy $50 w banku i $99 przy sobie komunikat, obie kwoty i mandat pozostają. Z $100 przy sobie płatność pełna i znika gwiazdka. Po 15 s odmowa, bez potrącenia, 2 gwiazdki. |
| 8a1 | Cywil bez gwiazdek przy `Config.dev`: `/testbots 1`, potem 2, 3, 6 i 0. Zdobądź gwiazdki, poczekaj sam, wezwij policjanta i niech odjedzie. Zgiń od bota po trafieniu przez gracza. | Jeden pieszy, strzały dopiero od 3, przy 6 trzy auta i sześciu ludzi, 0 sprząta. Patrol po 15 s, znika przy 150 m, wraca po 30 s. Po szpitalu łup na ziemi, gwiazdki znikają, bez nagrody za zabicie. |
| 8b | Policjant strzela do gracza z 0-2 gwiazdkami, a potem z 3 | Najpierw brak obrażeń, od 3 gwiazdek obrażenia działają. |
| 8c | `/wanted` i nick poszukiwanego | Lista w kolorach. Zapisz, jaki kolor ma nick nad głową i znacznik; numery sprawdzisz przez `/colour N`. |
| 8d | Cywil: `/export`, ukradnij z ulicy podany model | Trasa do doków, gwiazdka, po dojeździe $1500 gotówki. Zapisz, czy takie auta w ogóle jeżdżą. |
| 8d1 | Samemu wpisz `/tag 1`, `/tag 6`, potem `/tag 0`. | Sprawdź położenie, rozmiar i kolor napisu nad własną głową. Przy 6 jest czerwony, przy 0 znika. Gwiazdki się nie zmieniają. W logu po jednym wpisie `[TEST]` z x, y, ID widoku i rozdzielczością dla 1 i 6. |
| 8e | Drugi cywil obserwuje gracza przy 0, 4 i 5 gwiazdkach, zza ściany i z ponad 40 m. Zmień język. | Nad nickiem z bliska kolejno brak napisu, 4/6 i czerwone 5/6 NAGRODA z kwotą lub BOUNTY. Za ścianą i z daleka napis znika. Dopiero przy 5 cel jest na mapie cywila i daje nagrodę. |
| 9 | `/job` w każdej roli | Cel z trasą na mapie, wypłata po dojeździe. |
| 9a | `/role med`, `/blood` (albo menu, Praca). Dojedź do szpitala, potem do drugiego przed końcem odliczania. Powtórz i spóźnij się. | Po odbiorze nowy znacznik i licznik „Krew”. Wypłata raz, po terminie komunikat i brak pieniędzy. Sprawdź, czy czas starcza na przejazd drogami. |
| 9b | `/role cop`, `/witness`. Odwiedź trzy kolejne znaczniki. | Po każdym postoju nowy cel i informacja, ile zostało. Rozmówca stoi w znaczniku. Wypłata dopiero po trzecim. |
| 9c | Dwóch graczy, jeden `/role mech` w bazie. `/service`. Drugi rozbija swoje auto, wysiada obok i wpisuje `/mechanic`. Mechanik jedzie do znacznika, wysiada i naciska E. Powtórz bez wezwania i od razu z tym samym graczem. | Pickup BOBCAT się wczytuje. Przy aucie właściciela znika uszkodzenie, **a mechanik też widzi je naprawione**. $150 i 30 XP raz, powtórka naprawia bez nagrody. Zapisz, jak mocno trzeba rozbić auto, żeby zadziałało (`Config.mech.damaged`). |
| 9d | Jako mechanik `/job`, dojedź do znacznika i zostań w aucie, potem wysiądź. | Przy drodze stoi auto z otwartą maską i dymem, obok kierowca. Wypłata dopiero po wyjściu. Auto zostaje naprawione i znika, gdy odjedziesz. Zapisz, jeśli blokuje ruch albo stoi daleko od znacznika. |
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
| 12a | Jako admin wpisz `/place 1` pieszo, potem `/place next` i `/place prev` w aucie. Stań w poprawnym miejscu, odczekaj sekundę, wpisz `/place set`, `/place off`, `/place list`. | Po wczytaniu terenu działa ruch. Drugi gracz widzi przeniesienie sprzedawcy i znacznika, potem ich zniknięcie także po restarcie. Zakupy i napad w starym miejscu nie działają. Ponowne `set` włącza miejsce. Wiersze z logu można wkleić na końcu config.lua. |
| 12b | Jako admin otwórz M, zakładka Test. Sprawdź kasę, poziom, gwiazdki, rolę, ulecz i nieśmiertelność. Zaznacz punkt na mapie gry i wybierz „Do punktu z mapy”. Uruchom i zakończ każde zdarzenie. W Znacznikach wpisz opis i wybierz „Postaw tutaj”, potem wróć tam przez Teleport i usuń znacznik. | Każda akcja daje „Zrobione” albo „Teraz się nie da”. Teleport nie wrzuca pod mapę. Znacznik widać na mapie i w świecie, zostaje po restarcie, a gotowa linia jest w `server.log`. Gracz spoza `admins.txt` nie widzi zakładki. |
| 13 | Zaloguj 6 kont, w tym dwóch aktywnych policjantów i cywila. Przygotuj je wcześniej ze względu na limit rejestracji. Jako policjant wpisz `/radio test` i `/backup`. Po 30 s powtórz po wyciszeniu. | Radio słyszą tylko policjanci. Tylko drugi policjant dostaje wezwanie i znacznik w miejscu nadania na 30 s. Po wyciszeniu nic do niego nie dochodzi. |
| 14 | Sprawdź `/hot`, obrabuj lokal w kole. Wpisz dwa razy `/blackmarket`, u handlarza jako cywil użyj `/weapons` i `/weapon bat`. | Koło znika po zdarzeniu, premia 50% tylko raz przy rozliczeniu. Jedna wskazówka dziennie, brak znacznika handlarza. Kij kosztuje $75 do 3 gwiazdek, przy 4 odmowa. |
| 15 | Cywil: `/smuggle` (albo menu, Zadanie, Przemyt na czas), odbierz towar i dowieź. Potem jeszcze dwa razy po 10 minutach: raz spóźnij się, raz daj się aresztować. | Znacznik i odliczanie odbioru, po odbiorze 2 gwiazdki i nowy znacznik z terminem. Szybsza dostawa płaci więcej gotówki do ręki. Po terminie i po areszcie brak wypłaty. Zapisz, czy terminy są do zrobienia autem. |
| 16 | Stałe redzone: `/redzone` podaje osiem miejsc, jedź do kasyna i strzelajcie się przy policjancie online. Potem bez policji, dwóch cywilów: poczekaj 2 min, wejdź w nowe koło na radarze, strzelajcie się, `/redzone`, zgiń w środku, potem jeden `/role cop`. | Brak gwiazdek w środku, pistolet raz, $150 do ręki (to samo IP: bez nagrody). Wstajesz po ok. 5 s przy kole, bez rachunku. Po wejściu policji ostrzeżenie i po 60 s koniec. |
| 17 | Dwóch cywilów w ekipie rabuje w tym samym czasie dwa różne sklepy, obaj co najmniej do połowy. Powtórz od razu w innych. | Po drugim napadzie obaj dostają raz 25% swojego łupu. Powtórka przed 15 min bez premii. |
| 18 | Cywil bez gwiazdek: `/waves` (w drugim przejściu przy dwóch graczach). Chodź i strzelaj; potem osobno: stój w miejscu, wyjdź z koła, daj się zabić. | Bandyci pojawiają się w pobliżu, na ziemi, i atakują. Za strzały w kole brak gwiazdek i brak patroli. Po fali gotówka do ręki, po 5 falach razem ok. $420. Po końcu, śmierci i wyjściu z koła bandyci znikają. Zapisz, czy modele się wczytują, czy celność i liczba są do przeżycia i co widzi drugi gracz. |
| 19 | Dwóch cywilów w autach: jeden `/race`, drugi `/race` w 45 s. Stańcie na starcie, przejedźcie trasę. Potem sam `/race` (po 5 min) i raz wyjdź z auta przed startem. | Trasa na mapie, odliczanie 3-2-1, „Punkt 1/4, pozycja 1/2”, pula dla zwycięzcy. Solo zwraca wpisowe i płaci $150 najwyżej raz na 10 min. W wyścigu organizowanym przez serwer pełna nagroda wymaga dwóch graczy z różnych IP na mecie. Zapisz miejsca, do których nie da się dojechać autem w promieniu 30 m, i czy limit czasu wystarcza. |
| 14a | Poczekaj na zdarzenie z walizką (rodzaj losowy, patrz 11). Wpisz `/case` w kolejnych etapach, dojedź do punktu raz jako cywil, raz jako policjant. | Koło na radarze maleje: 600, 300, 150 m, potem dokładny znacznik. Cywil dostaje gotówkę do ręki i 2 gwiazdki, policjant mniejszą nagrodę na konto. Nieznaleziona znika po 5 min, `/case` mówi, że nic nie ma. |
| 20 | Nowe konto cywila. Sprawdź automatyczny kurs żywności przy bazie. Dowieź ładunek, zakończ pracę i okradnij sklep. | Na górze „Pierwsze kroki”. Każde zadanie płaci raz, po trzecim $1000 i sekcja znika. |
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
| 38 | Cywil z 2 gwiazdkami i policjant (nikt jeszcze tego nie sprawdził w grze). Odjedź ponad 200 m od miejsca przestępstwa i ponad 150 m od policjanta. Policjant dogania w połowie licznika, potem znowu ucieknij i poczekaj. | Licznik „Ucieczka: gwiazdka mniej” rusza od 60 s, znika przy policjancie i zaczyna od nowa. Po każdym końcu ubywa jedna gwiazdka. |
| 39 | Dwóch cywilów w ekipie, różne IP (nikt jeszcze tego nie sprawdził w grze). Pasażer ma co najmniej $300 łupu, kierowca wiezie go ponad 800 m do banku, pasażer wpłaca. Powtórz od razu. Potem niech łup wiezie sam kierowca. | Za pierwszym razem kierowca dostaje $150 i 30 XP, łup pasażera cały. Powtórka przed 10 min i jazda z własnym łupem bez premii. |
| 40 | O 21:00 czasu serwera (albo zmień `Config.club.hour`) wpisz `/club`, dojedź, użyj „Zatańcz” w menu klubu i `/dance`, chodź po sali 2 min. Potem stój bez ruchu. Nikt jeszcze tego nie sprawdził w grze. | Trasa znika na miejscu. Postać tańczy około 10 s i wraca do sterowania; zapisz, czy taniec się zapętla i czy widzi go drugi gracz. Co 2 min zabawy 15 XP, bez ruchu nic. Zapisz, czy 25 m od lady obejmuje parkiet w każdym klubie. |
| 41 | M → Gang: załóż gang za $5000, zaproś drugiego gracza, wpłać i wypłać z banku gangu, napisz `/g test`. | Drugi gracz widzi zaproszenie i czat. Salda konta i banku gangu się zgadzają. Po ponownym wejściu do gry gang nadal jest. |
| 42 | Otwórz mapę. Stań pieszo przy banku w Algonquin (miejsce 22) i poczekaj minutę. Sprawdź mapę jako członek gangu i bez gangu. | Tereny widać jako półprzezroczyste koła. W gangu każde ma też pole na dużej mapie i ikonę z nazwą („Nasz teren” albo „Do przejęcia”); bez gangu tylko koło. Odliczanie rusza, a po przejęciu koło i pole mają kolor gangu. Sprawdź, czy kolor i przezroczystość pasują do menu (`Config.gang.colours`, `ALPHA` i `MAP_ALPHA` w `client/gang.lua`). |
| 43 | Dwaj gracze z różnych gangów wchodzą na ten sam teren i strzelają do siebie. Potem to samo z kolegą z gangu. | Odliczanie stoi, jest napis o spornym terenie i nie ma gwiazdek. Kolega z gangu nie traci zdrowia. |
| 44 | Wyrzuć albo awansuj członka, który jest poza grą. | Po wejściu do gry ma nową rangę albo nie ma gangu. |
| 45 | Załóż nowe konto, a potem wyjdź i zaloguj się ponownie. | Od razu jesteś cywilem, możesz chodzić i nie otwiera się menu bazy. |
| 46a | NIESPRAWDZONE w grze. Sam jako policjant przyjmij /job, podejdź do bankomatu, wyceluj i użyj akcji z 3 m. Powtórz z /cuff, potem zastrzel napastnika. | Jeden lokalny napastnik na ziemi. Strzela z 15 m, po wycelowaniu podnosi ręce. Sprawdź celowanie na padzie i myszy. Sam przejazd nie płaci. Pieszo przy celu pełna wypłata za zatrzymanie, połowa za zabicie. Brak broni do podniesienia. |
| 46b | Podczas patrolu drugi gracz zdobywa gwiazdkę. Powtórz ze śmiercią policjanta, /quit, wyjściem i upływem 5 min. | Znikają GPS, licznik i napastnik. Bez wypłaty ani wznowienia. Poszukiwany dostępny w M. Po wypłacie zmiana roli i ponowne wejście nie skracają minuty przerwy. |
| 46c | Wystaw mandat, odejdź od celu, zmień rolę przed /pay. Sprawdź pusty radiowóz, auto w trakcie ładowania i auto z pasażerem. | Brak XP w innej roli. Pusty radiowóz znika, ładowanie przerwane, auto z pasażerem oddane grze. Po powrocie do służby sprawdź broń i poziom. |
| 46 | Jako policjant zrób `/job`, otwórz M → Profil, przejdź na cywila i wróć do policji. | Rośnie XP konta i osobno XP służby. Po powrocie poziom służby jest ten sam, a poziom konta wspólny. |
| 47 | Podjedź własnym autem do warsztatu przy bazie (na wyspie za parkingiem, ID 44), naciśnij E w aucie. Wybierz oba kolory i połysk, zamknij menu bez zakupu. Powtórz i zamów. Schowaj auto i przywołaj po minucie, także po ponownym zalogowaniu. | Auto od razu zmienia kolor, po zamknięciu wraca stary. Po zakupie opłata raz, a auto wraca w nowym lakierze. **Drugi gracz widzi nowy wygląd.** Zapisz, czy połysk w ogóle widać, czy mechanik stoi przy stanowisku (nie na jezdni) i czy koło oraz napis nie zasłaniają auta z otwartą maską. |
| 47a | To samo pieszo przy mechaniku, z autem z ulicy i służbowym. Sprawdź model z dodatkami (np. taksówka, Bobcat) i z malowaniami. | Lakier działa, komunikat mówi, że wygląd nie zostaje. Przyciski Dodatki i Malowanie są tylko przy modelach, które je mają. Włączenie dodatku nie naprawia auta. |
| 47b | Pobrudź i uszkodź auto, kup naprawę w warsztacie. | Auto jest całe i czyste, także u drugiego gracza. |
| 47c | Zdobądź 2 gwiazdki, zgub policję, podjedź i wybierz „Zamów i zgub policję”. Powtórz z policjantem w pobliżu, przy 4 gwiazdkach i od razu drugi raz. | Gwiazdki znikają, łup zostaje, koszt to lakier i $500 za gwiazdkę. W pozostałych przypadkach odmowa bez opłaty. |
| 47d | Jako cywil w bazie (przy pracowniku) wpisz `/role mech` i `/service`. Potem podejdź do mechanika przy warsztacie na wyspie (ID 44) i powtórz oba. | W obu miejscach rola mechanika wchodzi, a auto służbowe (BOBCAT, od poziomu 3 TOWTRUCK) staje na wolnym miejscu. Sprawdź to też w warsztacie w Brokerze. |
| 47e | Jako mechanik otwórz E przy mechaniku warsztatu i kup naprawę myjącą. Wyjedź z warsztatu i sprawdź auto. | Menu garażu ma warsztat, moje auta i auta służbowe; naprawa działa. Koło warsztatu jest przy postaci mechanika, a nie w środku jezdni. |
| 48 | Obejdź warsztat przy bazie: stanowisko z autem (SULTAN z otwartą maską), opony, beczki, skrzynie i palety na chodniku za miejscem, lampę i pachołki na linii miejsc. Przejedź pętlę i oba wyjazdy autem, zaparkuj na miejscach wzdłuż wschodniego krawężnika. | 41 obiektów bazy (26 starych i 15 nowych) stoi na ziemi, żaden nie wisi, nie tkwi w murku, drzewie ani na jezdni. Nowe nie blokują przejazdu, miejsc parkingowych, drogi ani chodnikowego dojścia. Brak podnośnika, narzędzi, regału i tablicy: tych modeli nie ma w potwierdzonych plikach gry. Poprawki: `/obj MODEL`, a potem linia do `Config.scenery`. Wyłącznik: `on = false`. |
| 48a | Odjedź na 150 m i wróć. We dwóch uderzcie autem w pachołki i beczki. | Obiekty znikają i wracają bez podwójnych. U obu graczy stoją w tych samych miejscach i się nie przesuwają. |
| 49 | Wejdź do gry i od razu rozejrzyj się przy starcie, otwórz mapę. Potem podjedź do salonu, banku, sklepu z bronią i sklepu z ubraniami. | Od startu widać pomarańczowe koło bazy i niebieskie koło warsztatu z napisem „Warsztat”. Na mapie są ikony wszystkich miejsc. Salon ma koło fioletowe, bank zielone, broń czerwone, ubrania różowe. Koła leżą na ziemi, a napis nie skacze i nie zasłania widoku. |
| 50 | Weź kurs, wyjdź z gry w drodze i zaloguj się w ciągu 5 minut. Powtórz z taksówką, eksportem, przemytem i jako policjant z `/witness`. | Wraca ten sam cel na mapie, licznik czasu (przemyt) i rola. Zapłata taka sama, w taksówce bez napiwku. Przy eksporcie trzeba ukraść auto jeszcze raz. |
| 51 | Jako administrator jeździj po mieście obok bankomatów. Podejdź do dodanego z łupem i bez gwiazdek, wciśnij E. | Czat mówi o nowym bankomacie, ikona jest na mapie, zielone koło stoi przy nim. Wpłata działa. Drugi gracz widzi te same. |
| 53 | Zdobądź 1, 3 i 5 gwiazdek, uciekaj autem i pieszo, daj się złapać i zabić. | Po 5 s ściga policja z gry, siła rośnie z gwiazdkami. Nie ma podwójnych gwiazdek na ekranie. Po zgubieniu naszych gwiazdek policja odpuszcza. Złapanie przez policję z gry nie blokuje postaci. |
| 54 | `/jump`, klawisz akcji na starcie, potem klawisz akcji w powietrzu. Skręcaj A i D, wyląduj w celu. Drugi gracz patrzy z ziemi. Powtórz bez otwierania i na padzie. | Czasza jest nad postacią i widzi ją drugi gracz. Bez klawisza otwiera się sama około 80 m nad ziemią. Lądowanie nie zabiera życia, nagroda zależy od odległości od środka. |
| 55 | Otwórz mapę w menu gry i najedź na ikony. | Salon to auto, baza to dom, bankomaty to znak dolara, każda ikona ma nazwę. |
| 52 | Zgiń z łupem od patrolu, wyjdź ze szpitala, wróć na miejsce w 5 minut. | Trasa prowadzi do zielonego koła, gotówka wraca do ręki. |
| 56 | Postój po minucie przy barze, klubie, sklepie, salonie i w dokach. Naciśnij E, potem zacznij napad. | Postać co kilkanaście sekund coś robi, przy E patrzy na Ciebie i się wita. Przy napadzie od razu podnosi ręce. |
| 57 | NIESPRAWDZONE. Obejdź informację, warsztat i załadunek za parkingiem. Wyjedź z każdego stanowiska obiema drogami. Spróbuj wsiąść do PHANTOM i MULE, przepchnąć je i ruszyć. Oddal się o ponad 110 m od placu, wróć, zatrzymaj zasób. | Sprawdź grunt, murki, widoczność lamp nocą, brak kolizji z otoczeniem i dostęp do ludzi. Obie ciężarówki mają stać na kołach i pozostać niedostępne. Po powrocie po jednej kopii, po zatrzymaniu brak dekoracji. |
| 58 | NIESPRAWDZONE. Przejedź ciężarówką przez bramę i zachodnią pętlę. Sprawdź cztery ciężarówki, wózek i dziewięć osób, spróbuj E i celowania. Wróć przed 20, o 20, przed 6 i o 6. W dev zajmij punkt autem przy wejściu w zasięg. | Bez zacięcia, kolizji ze ścianą, kradzieży, interakcji ze statystami i podwójnych modeli. Sprawdź gesty, telefon, lampy do 60 m i indeks pominiętego punktu w konsoli. |
| 59 | NIESPRAWDZONE. Na obu torach sprawdź /bike i kafelek, nazwę ikony, start pieszo, odliczanie i przejazd. Powtórz wolniej i po upadku, zniszcz motor, odjedź ponad 80 m, zatrzymaj zasób w siodle. Obserwuj też z drugiego klienta. | Sanchez stoi do startu skierowany na drugą bramkę. Inni widzą motor, tylko kierowca widzi przeszkody na cztery bramki. Sprawdź grunt, naprzemienne beczki i co czwartą barierkę, czasy medali, rekordy, wypłatę raz na 10 min i sprzątanie dopiero po zejściu. |

## Transport ciężarowy — NIESPRAWDZONE

- Dwóch cywilów otwiera tablicę przez E, Pracę lub `/trucker`. Porównaj ID przez `/load` z listy przy niedostępnej stronie. Sprawdź równoczesny wybór, próg poziomu, wygaśnięcie oferty, strzałki, mysz i pad.
- NIESPRAWDZONE w grze. W bazie i w Acter podstaw BURRITO i MULE na każdym stanowisku. Sprawdź koła, kierunek wyjazdu, zapas do ludzi, naczep, aut i ścian. Zajmij wszystkie pasy, zwolnij jeden w trakcie oczekiwania, potem powtórz bez zwalniania. Sprawdź komunikat, limit prób i ponowny odbiór. Sprawdź GPS i przerwanie rozładunku ruchem.
- Wysiądź, spróbuj ukraść lub przepchnąć auto drugim graczem, wróć przez E. Sprawdź brak zaliczenia pasażerowi. Zostaw na dwie minuty, zatop, dachuj, zablokuj, zniszcz i zgiń w osobnych próbach. Odbierz pieszo u obu dyspozytorów. Powtarzaj E oraz /quit. Sprawdź tylko jedno auto, brak dodatkowej wypłaty i zwolnienie stanowiska.
- Zajmij parking, przywołaj auto i sprawdź brak pojazdu na graczu lub drodze. Po przesunięciu lub zniszczeniu dekoracji sprawdź powrót jednej kopii po zwolnieniu miejsca. Po restarcie zasobu i serwera sprawdź brak starych aut i możliwość rozpoczęcia nowego kursu.
- Porównaj wypłaty po kolizjach, limit ekspresu, trzy kursy i zwrot. Zmierz czas od przyjęcia do wypłaty. Sprawdź statystyki po logowaniu.
- Sprawdź znikanie auta po /quit, śmierci, rozłączeniu i zatrzymaniu zasobu, także z pasażerem. Wróć przed upływem 5 minut przed rozładunkiem i po wypłacie. Sprawdź zachowanie szkód i brak ponownej wypłaty.

## Kontrola menu i HUD

- Przy 1280×720 sprawdź profil cywila, pierwszy kurs, tablicę transportu i powrót do profilu po ukończeniu zadania. Porównaj z postępem w Wyzwaniach. Sprawdź również strzałki, Enter i Backspace.
- Pad: przytrzymaj Select pół sekundy, przejdź krzyżakiem do Moich aut, wejdź A, wróć B, zamknij B. Postać nie rusza się i nie wyjmuje telefonu, gdy menu jest otwarte, a po zamknięciu sterowanie wraca. Niech drugi gracz strzeli do Ciebie przy otwartym menu: obrażenia muszą wejść. Przy sprzedawcy sprawdź podpowiedź LB i samą akcję, w bazie zmianę zakładek i kupno auta.
- Lista M: cyfry 1–9, strzałki i krzyżak w górę i w dół, przytrzymany krzyżak, mysz, Enter i powrót Backspace na ten sam wiersz.
- Panel zadań: na nowym koncie widać pierwsze kroki, po ich ukończeniu wyzwania dnia. F7 chowa i pokazuje panel, ale nie podczas pisania na czacie i nie przy otwartym menu. Sprawdź, czy sama gra nie robi nic pod F7. Zacznij wyścig i napad: panel znika, a po końcu wraca. Weź pada: na dole zamiast M pojawia się Select. Wyjdź i wejdź: wybór F7 zostaje.
- W Ustawieniach zmień rozmiar na 115%, włącz ciemne tło i minimalny HUD. Zamknij M. Sprawdź bank, łup, cel pracy, podpowiedź E i gwiazdki. Po ponownym wejściu sprawdź, czy klient utrzymuje ustawienia.
- Na koncie policjanta wybierz Prowadź, przełącz cel, wyłącz GPS. Powtórz po zniknięciu gwiazdek celu, jego rozłączeniu i zmianie roli policjanta. Sprawdź, czy trasa znika. Cywil nie widzi przycisku GPS ani stawek za areszt. Od 5 gwiazdek obie role widzą w menu i nad celem tę samą nagrodę za głowę.
- Weź łup i zgiń od NPC. Po szpitalu na dole po prawej widać gotówkę, odległość i czas, odległość maleje w drodze. Rozłącz się i wróć: licznik idzie dalej, nie od 5:00. Po 4 minutach przychodzi ostrzeżenie. Stań na gotówce jako policjant (raz mówi, czemu nie), potem podnieś jako cywil. Powtórz z aresztem i ze śmiercią z ręki gracza przy gwiazdkach: gra mówi, ile przepadło.

## 0.5.0 · Firmy transportowe (NIESPRAWDZONE w grze)

1. Sprawdź odmowę przed poziomem 5 i bez $10 000. Załóż „Łódź”, odrzuć duplikat „łÓDŹ”. Sprawdź PL i EN oraz /company bez strony.
2. Zaproś drugiego gracza z gangu. Sprawdź wygaśnięcie, limit miejsc, wpłatę, odmowę wypłaty, wyrzucenie i powrót. Porównaj historię i ranking po restarcie.
3. Na każdym progu sprawdź oba punkty (baza i Acter). Zobacz, czy FLATBED i PACKER mieszczą się na pasie, czy kierowca wsiada i czy drugi klient widzi kolor po wznowieniu. Zrób serię i kurs z uszkodzeniami. Zmień udział w trasie i porównaj oba salda z ofertą.
4. Przekaż firmę, wyjdź i sprawdź brak wypłaty. Nowy szef zamyka firmę dwa razy. Tylko pierwsza próba zwraca bank, gang zostaje.

## Salon i auto na start

1. Na nowym i starym koncie przypomnienie przychodzi przy każdym wejściu, aż odbierzesz auto. Na starym koncie bez auta również sprawdź wybór w M → Moje auta i w salonie.
2. Kliknij szybko dwa różne modele. Sprawdź jedno auto, jedno zajęte miejsce i niezmienione saldo. Po ponownym wejściu przywołaj, schowaj i spróbuj sprzedać przez salon oraz /sell. Kupiony zwyczajnie egzemplarz na innym koncie można sprzedać.
3. W PL i EN przy 1280×720 i 115% przejdź strzałkami od początku do końca listy i z powrotem. Sprawdź podgląd, Enter, cenę i Posiadane. Porównaj znaczniki Slamvana, Super Drop Diamond i Chavosa w salonie i w Moich autach.
4. Najpierw uruchom tylko cnr_auta. Kup Issi, spróbuj kupić Asterope z menu i przez /buy. Sprawdź brak potrącenia za Asterope. Po instalacji cnr_auta2 i restarcie sprawdź podgląd, zakup i przywołanie dziesięciu modeli. Sprawdź też SCHAFTER, SCHAFTER2 i zapisany wcześniej SCHAFTER3.
5. Sprawdź dostępność nowych celów eksportu w ruchu ulicznym. Przywołanie własnego auta nie powinno uruchomić eksportu. Osobno sprawdź, czy LIMO2 może strzelać.

## Mapa i kamizelki — NIESPRAWDZONE

1. Otwórz dużą mapę. Każdy zalogowany gracz ma znacznik, także z drugiego końca miasta: cywil, policjant, medyk i mechanik mają różne kolory, poszukiwany kolor gwiazdek. Po wyjściu gracza znacznik znika.
2. Na dużej mapie i na radarze sprawdź czerwone pola ośmiu stałych redzone, w tym trzech nowych na Algonquin blisko startu. Zanotuj, co widać: koło, prostokąt czy oba.
3. Kup trzy kamizelki, czwartej sklep nie sprzeda. W M, Ekwipunek załóż jedną i sprawdź pasek pancerza. Po ponownym wejściu zapas zostaje.

### Apteczki i klawisze — NIESPRAWDZONE w grze

1. Kup trzy apteczki w sklepie i szpitalu (czwartej nie sprzeda), a przekąskę sprawdź osobno: nadal leczy od razu. Apteczka nie leczy przy zakupie, widać ją w **M → Ekwipunek** w sekcji Apteczki (`n / 3`). Z 3 apteczkami kup 2 zestawy naprawcze, trzeci odmówi; z 2 zestawami kup 3 apteczki.
2. Na dole ekranu widzisz `[J] Apteczka ×n` i `[K] Kamizelka ×m`, także przy zerze; `m` to suma zapasu. Klawisz **J** przy niepełnym zdrowiu zużywa sztukę i leczy; przy pełnym zdrowiu pokazuje komunikat, a sztuka zostaje. Druga próba przed 30 s daje komunikat „za wcześnie”. J działa pieszo i w aucie, milczy w menu, na czacie, w kole broni, w pauzie i przy aresztowaniu.
3. Klawisz **K**: z lekką i ciężką kamizelką w zapasie zakłada ciężką, gdy obecna jest słabsza; z równie dobrą na sobie i bez zapasu pokazuje komunikat. K działa i milczy w tych samych miejscach co J. Sprawdź PL/EN, listę klawiszy w **M → Ustawienia** oraz „Użyj” przy apteczce w Ekwipunku (ta sama przerwa 30 s).
4. W **M → Ustawienia** kliknij klawisz apteczki: pokazuje „Wciśnij klawisz”. Naciśnij dozwolony klawisz (B, I, J, K, L, O, U, Y): przycisk, pasek na dole i podpowiedź w Ekwipunku pokazują nowy klawisz, a stary przestaje działać. Wybierz klawisz używany przez kamizelkę: oba zamieniają się miejscami. Klawisz spoza listy pokazuje komunikat z dozwolonymi i nadal czeka. Esc i Backspace anulują bez zamykania menu. **Przywróć domyślne** ustawia J i K. Wybór przeżywa ponowne wejście (zapis w WebUI), a klawisz naciśnięty przy wyborze nie zużywa apteczki zaraz po zamknięciu menu.
5. Zestaw naprawczy z warsztatu nadal używa się przy aucie, a jego sztuka nie jest zabierana przez apteczkę.
