# Historia zmian

## 0.7.28

NIESPRAWDZONE w grze.

- Wpłata do banku od razu zeruje gotówkę zapisaną w bazie, więc restart serwera nie odda jej drugi raz.
- Gdy zapis statystyk kursu ciężarówką zawiedzie, serwer ponawia zaliczenie bez drugiej wypłaty.
- Po odzyskaniu ciężarówki garaż odświeża się dopiero po udanym zapisie.
- Eksport aut działa także przy jednym modelu na liście.
- Angielska nazwa baru szybkiej obsługi to „Bistro”. Ustawienia są ciaśniejsze.

## 0.7.27

Nowy wygląd z gałęzi `experiment/hud-classic`. Klient i serwer wymagają wspólnej aktualizacji. NIESPRAWDZONE w grze.

- M otwiera listę działów na środku ekranu. Cyfry 1–9 otwierają pierwsze dziewięć działów.
- Moje auta to tabela: pojazd, klasa, stan i status. Zostały ubezpieczalnia, darmowe auto na start, chowanie i mechanik.
- HUD obok radaru i czat mają grubsze napisy z czarnym obrysem. Klawisze apteczki i kamizelki, `/help` i `/discord` zostały.
- Logowanie ma prosty panel bez skosu.
- Nieudana wypłata od razu trafia do tabeli `pending_pay`, nie dopiero przy wyjściu gracza.
- Policjant widzi przy poszukiwanym kwotę razem z premią za areszt. Dla członka własnej ekipy kwota to 0.
- Po przeładowaniu strony wygasłe zaproszenia i liczniki nie wracają.

## 0.7.26

Poprawki z gałęzi GitHub (tam nazwane 0.7.19 do 0.7.22) połączone z tą wersją. Klient i serwer wymagają wspólnej aktualizacji. NIESPRAWDZONE w grze.

- Ostatni krok wyzwania, pierwszych kroków i osiągnięcia zapisuje się razem z pieniędzmi, XP oraz premią za komplet i awans. Po błędzie zapisu gracz widzi, że ma powtórzyć akcję.
- Zaległa wypłata przetrwa wyjście gracza i restart serwera. Serwer trzyma ją w nowej tabeli `pending_pay`.
- F7 pokazuje pieniądze i XP za bieżące zadanie. Na służbie pierwsze jest otwarte wyzwanie danej roli.
- M → Wyzwania pokazuje sumę nagród, które zostały na dziś.
- Ponowne przywołanie auta czeka też na czas po wraku. Sprzedaż i schowanie auta kończą jego wydanie, więc spóźniona odmowa nie przywoła go drugi raz.
- Kopia dzienna ponawia się po błędzie. Uszkodzony plik nie jest nadpisywany.
- Serwer rzadziej czyta bazę przy zakupie auta i w wyzwaniach.

## 0.7.25

- Apteczka ze szpitala i sklepu trafia do Ekwipunku, najwyżej 3 sztuki. Używasz jej klawiszem J albo w M, zakładka Ekwipunek, raz na 30 s. NIESPRAWDZONE w grze.
- Klawisz K zakłada najlepszą kamizelkę z zapasu. NIESPRAWDZONE w grze.
- Pasek na dole ekranu pokazuje oba klawisze z liczbą sztuk. Zmienisz je w M, zakładka Ustawienia (B, I, J, K, L, O, U, Y). NIESPRAWDZONE w grze.
- Trzy nowe stałe redzone na Algonquin: Castle Gardens, Fishmarket South i The Meat Quarter. NIESPRAWDZONE w grze.
- Członek gangu widzi na mapie pole i ikonę każdego terenu: do przejęcia albo własny. NIESPRAWDZONE w grze.

## 0.7.24

- Nowy towar w warsztacie: zestaw naprawczy za $300, najwyżej 2 sztuki. Używasz go w M, zakładka Ekwipunek, stojąc przy swoim aucie. Po 8 s stan auta rośnie do 60%. NIESPRAWDZONE w grze.

## 0.7.23

- Pierwszy kurs busem nie włącza się już sam. Nowy gracz dostaje przy bazie propozycję i zaczyna go klawiszem E, jeśli chce. NIESPRAWDZONE w grze.

## 0.7.22

- Redzone na mapie są czerwone, bezpieczna strefa zielona, a tereny gangów i poszukiwani mają kolory z menu. Wcześniej numery kolorów były z innej tabeli gry. NIESPRAWDZONE w grze.
- Zdarzenie na mieście nie zabiera już trasy GPS pracy, wyścigu ani garażu. Widać tylko jego ikonę. NIESPRAWDZONE w grze.
- W warsztacie przy bazie stoi Sultan z otwartą maską, a na placu dodatkowe Futo. Ruiner i Hakumai z tych miejsc nigdy się nie pojawiały, bo były za duże. NIESPRAWDZONE w grze.

## 0.7.21

- Czerwone pola redzone na dużej mapie mają rozmiar strefy. Wcześniej były to prostokąty na pół mapy. NIESPRAWDZONE w grze.
- Auto z zakładki Test szuka wolnego miejsca wokół gracza, a potem na najbliższej ulicy. Wcześniej odmawiało, gdy coś stało 5 m przed graczem. NIESPRAWDZONE w grze.

## 0.7.20

- Każde kupione auto pamięta uszkodzenia, także po wyjściu z serwera. Stan w procentach widać w M → Moje auta. NIESPRAWDZONE w grze.
- Auto poniżej 10% naprawi ubezpieczalnia w M → Moje auta za 10% ceny, od $200 do $2000. Bez pieniędzy rozbite auto też przyjeżdża, ale ledwo jeździ. NIESPRAWDZONE w grze.
- Warsztat przy bazie ma 15 nowych obiektów, a mechanik stoi przy stanowisku. Służbę mechanika zaczniesz w bazie i w każdym warsztacie. NIESPRAWDZONE w grze.

## 0.7.19

- Wygląd menu i HUD-u — NIESPRAWDZONE w grze.
- Czat jest niżej. Nowe wiadomości pojawiają się na dole i przesuwają starsze w górę. Otwarcie pola pisania nie przesuwa wiadomości. Podpowiedzi komend są nad czatem. Wygląd czatu — NIESPRAWDZONE w grze.
- Menu ma mniejsze odstępy. Stopka zostawia miejsce na opis tylko w zakładkach, które mają opisy.
- W ustawieniach opcje są obok nazwy. W wyzwaniach nagroda jest obok paska postępu.
- Listy ekipy i gangu zajmują mniej miejsca. Przycisk opuszczenia ekipy jest obok przycisku wysyłania wiadomości.
- W sklepie z bronią saldo jest obok opisu. W profilu widać ramkę przycisku „Wszystkie odblokowania”.
- Na HUD-zie karta gracza jest szersza, panel zadań niższy, a klawisze na dole są w jednym wierszu.
- Cel i podpowiedź E są wyśrodkowane nad klawiszami. Gdy brakuje miejsca, widać mniej powiadomień. Najnowsze zostają na ekranie, starsze czekają na swoją kolej.
- W salonie przycisk kupna znów jest pomarańczowy. W panelu admina przyciski zajmują dwa rzędy, więc widać listę graczy.
- Przyciski admina, gangu i ekipy mają cienkie ramki. „Wyrzuć” mieści się obok gracza. Wygląd — NIESPRAWDZONE w grze.
- Przy logowaniu widać nowości z wersji 0.7.18 i 0.7.19 po polsku i angielsku.
- Jeśli po nieudanej wymianie gra nie usunie nowego auta, klient ponawia usuwanie i do tego czasu nie tworzy kolejnego.
- Po zmianie roli spóźniona odmowa nie wznawia zamówienia. Serwer ponawia też przywołanie radiowozu przez /service. Przed kolejną próbą widać odliczanie, a powód odmowy pojawia się po ostatniej próbie.
- Areszt trwa 2 s z 5 m. Nie ma już czekania w więzieniu: zatrzymany traci gwiazdki i gotówkę z ręki, i od razu jest wolny. NIESPRAWDZONE w grze.
- Policjant dostaje za areszt $225 za gwiazdkę zamiast $150. Kolejne areszty tej samej osoby w 10 minut płacą połowę, ćwierć i ćwierć, potem nic. Gdy poszukiwany zginie bez udziału gracza, najbliższy policjant do 100 m dostaje połowę.
- Mandat wymaga pełnej kwoty. Podczas aresztu i po śmierci menu i E są zablokowane, czat działa.
- Szpital kosztuje 2% pieniędzy, najwyżej $2000.
- Wyjście z serwera zapisuje postęp, a nieudany zapis jest ponawiany. Wyciszenie i dzienny limit skrytek przetrwają ponowne wejście.
- Naprawa liczy się tylko temu autu, które naprawdę naprawiono, a wezwanie auta do wyzwań dopiero wtedy, gdy auto stoi.
- Na pierwszy odbiór ciężarówki są 2 minuty. Napad w trakcie kursu mówi, jak porzucić zadanie. Znacznik poszukiwanego znika, gdy jego pozycja jest nieaktualna.
- Każdego gracza widać na radarze i na dużej mapie, w kolorze roli albo gwiazdek. Redzone ma na mapie dodatkowe czerwone pole. NIESPRAWDZONE w grze.
- Kamizelki kupuje się do ekwipunku, najwyżej 3 razem, i zakłada z zakładki Ekwipunek. NIESPRAWDZONE w grze.
- 46 nowych aut w salonie: 39 z gry i 7 z dodatku `cnr_auta2` (Asterope, Glendale, Schwartzer, 9F, Carbonizzare, JB 700, Typhoon). Auta z dodatków do GTA IV mają znacznik TLAD albo TBoGT. NIESPRAWDZONE w grze.
- Każde konto, także stare, może raz odebrać za darmo Chavosa, Blistę albo Faggio. Potrzebne jest wolne miejsce w garażu. Tego auta nie można sprzedać.

## 0.7.18

- NIESPRAWDZONE w grze. Przywołane auto czasem się nie pojawiało mimo końca odliczania.
- Starego auta nie blokuje już martwy kierowca ani przechodzień, który je ukradł. Blokuje gracz za kierownicą i każdy pasażer.
- Gdy parking bazy jest cały zajęty, klient szuka miejsca na węzłach ulicy, zamiast rezygnować.
- Gdy klient odmówi podstawienia auta, serwer ponawia po 5 s, najwyżej 3 razy, a po wyczerpaniu prób gracz dostaje powód. Odmowa idzie też do logu serwera (numer gracza, powód, zaokrąglona pozycja).
- Każde podstawienie auta zostawia w logu klienta jeden wiersz: model, wynik (współrzędne albo powód z zamkniętej listy) i po 2 s, czy auto nadal istnieje.

## 0.7.17

- NIESPRAWDZONE w grze. Zmiany dotyczą wyglądu HUD i menu.
- Klawisze na HUD widać raz. Gdy panel zadań jest otwarty, podpowiedź F7 mówi, że można go schować.
- Przyciski akcji w menu mają teraz biały pasek po zaznaczeniu. Ujednolicono pismo, a strzałki w podpowiedziach są ikonami.
- W profilu poziom i XP mają osobne miejsce, odstępy są równe, a ikona miejsca pojawia się razem z opisem.
- Pod zakładką nie powtarza się już jej nazwa. Kwota i opis zostają.

## 0.7.16

- NIESPRAWDZONE w grze. Tłem logowania jest respawn zamiast odległego miasta: kamera powoli krąży nisko przed postacią. Teren na starcie zostaje wczytany, więc mechanik i sprzedawcy znów stoją tam już przy logowaniu.

## 0.7.15

- NIESPRAWDZONE w grze. Szlaban na spawnie znowu stoi na ziemi. Od 0.7.13 kamera przy logowaniu wyładowywała teren i szlaban powstawał ponad pół metra za wysoko. Teraz czeka na teren.
- Zadania i F7 działają też podczas zdarzeń z zegarem. Wcześniej pasek czasu chował je na kilka minut.
- NIESPRAWDZONE w grze. Mechanik, sprzedawcy i inne postacie pojawiają się po zalogowaniu, gdy teren jest już wczytany.

## 0.7.14

- Ekran logowania od nowa: formularz na ciemnym klinie z lewej, miasto na całym ekranie, na dole gracze, zdarzenie, nowości i Discord. Tłem jest zawsze obraz z gry.
- Zamiast napisu „Liberty City” wszędzie jest logo CNR. Rysowana panorama zniknęła, a przez nagłówek menu widać grę.
- „Moje auta” to prosta lista bez rysunków. Strzałka wybiera auto, Enter je przywołuje. Sprzedaż jest pod listą, w salonie i w bazie.
- Przy logowaniu nie ma już Esc. Bez konta nie było do czego wracać.

## 0.7.13

- Nowy ekran logowania: widok miasta z kamery gry, obok formularza liczba graczy w rolach, zdarzenia, nowości i adres Discorda. NIESPRAWDZONE w grze.
- „Zapamiętaj mnie na tym komputerze”: hasło raz na 30 dni. Klucz działa tylko z tego samego adresu IP, zmienia się przy każdym wejściu i znika po zmianie hasła lub banie. Administrator zawsze podaje hasło. Ustawienia mają „Wyloguj ten komputer”.
- Informacja o zapisywanych danych nie wyskakuje na czacie. Jest zwinięta w oknie logowania.
- Wgranie wymaga też nowego `tools/cnr_auth.py` i restartu procesu kont. Ze starym logowanie hasłem działa, ale klucz nie powstaje.

## 0.7.12

- Każdy z 59 przeciwników w biurowcu Triady, klubie Lost i magazynie ma przypisany pokój. Obaj klienci ustawiają go po wczytaniu wnętrza. Ta sama funkcja obsługuje 17 NPC w lokalach. Po około 2 s konsola podaje liczbę przeciwników z pokojem i bez niego. NIESPRAWDZONE w grze.
- Menu nie blokuje już przywołania auta przy gwiazdkach. Serwer pozwalał na to od 0.7.11, ale przycisk był wyłączony.
- Redzone na mapie i radarze mają czerwone pole, tak jak tereny gangów mają pole w kolorze gangu. NIESPRAWDZONE w grze.

## 0.7.11

- Cywil zamawia własne auto przez M lub `/car KLUCZ`, policjant radiowóz przez M lub `/service` także poza bazą i komisariatem. Serwer odlicza co najmniej 15 s od zamówienia i 45 s od zgłoszenia wraku. Pozostały czas widać na HUD.
- Klient sprawdza kolejne miejsca na drodze. Stare auto znika dopiero, gdy nowe stoi. Zajęte auto zostaje, wymiana czeka na ponowne zamówienie. Gwiazdki i zwykłe zadanie nie przeszkadzają, walka odsuwa wydanie o 10 s. Wrak nie usuwa wpisu z garażu. Własne ciężarówki nadal wymagają odzyskania u dyspozytora. NIESPRAWDZONE w grze.

## 0.7.10

- Cywil zachowuje broń i pozostałe naboje, również przy zerowym zapasie. Dotychczasowa broń dostaje jeden komplet przy migracji.
- W bazie, sklepie i na czarnym rynku ponowny wybór broni kupuje amunicję do limitu dwóch kompletów. Kij i nóż kupuje się raz. NIESPRAWDZONE w grze.

- NIESPRAWDZONE w grze. Strzelanina w restauracji Triady zaczyna się we właściwym pokoju wnętrza, a przeciwnicy na innych piętrach nie są już do niego przypisywani. Wcześniej brakowało drzwi, poręczy i wyposażenia.
- NIESPRAWDZONE w grze. Szlaban przy wjeździe na spawn nie wisi nad ziemią, a szlabany przy budkach z mapy w ogóle się pojawiają (wcześniej błąd `GetAllObjects` je wyłączał).
- Zatrzymanie trybu przy otwartym menu oddaje mysz i klawiaturę. Czat przeładowany w trakcie pisania się zamyka. Przy otwartym kole broni nie działają T, `/` i X. Błąd logowania znika po zmianie języka.

## 0.7.9

- Menu pod M znowu ma kafelki po trzy w rzędzie zamiast listy. Ekwipunek i pozostałe działy zostają.
- NIESPRAWDZONE w grze. Przy 12 komisariatach stoją po dwa zamknięte radiowozy. Jeden jest od pierwszego poziomu służby, drugi lepszy, na każdym komisariacie inny. Policjant pieszo odbiera auto klawiszem E. Obowiązują poziomy służby i wspólna przerwa z `/service`. Po dwóch minutach radiowóz wraca na wolne miejsce. Gdy auto nie może powstać, miejsce od razu się zwalnia. Wysokość ziemi ustala gra, bo miejsca z mapy wiszą nawet 4 m nad nią.

## 0.7.8

- NIESPRAWDZONE w grze. Koło broni pod TAB na HUD: trzymanie pokazuje posiadaną broń na kole, nazwę, ikonę i amunicję wybranej w środku; puszczenie bierze broń pod kursorem, a bez wyboru nic się nie zmienia. Nie działa w aucie, w menu, w czacie, w pauzie, po śmierci i w areszcie. Fokus wraca do gry po puszczeniu, utracie fokusu, śmierci, areszcie, wejściu do auta, zatrzymaniu zasobu i po 10 s.
- NIESPRAWDZONE w grze. Ikony broni w kole i przy liście broni w zakładce Ekwipunek (`ui/img/weapons/<klucz>.png`); bez pliku widać nazwę.
- NIESPRAWDZONE w grze. Zakładka „Ekwipunek” w menu pod M (po Profilu i na końcu komisariatu): kamizelka z paskiem, posiadana broń z amunicją, wybór broni w ręku i broń służbowa z blokadą według poziomu służby.
- NIESPRAWDZONE w grze. Treści z The Lost and Damned: dodatki `tlad_vehicles` i `tlad_weapons` (modele na serwerze, nie w repozytorium). Nowe bronie: sweeper, sawnoff, cz75 i pipebomb. W salonie auta gburrito, rhapsody, regina, pbus i motocykle z TLAD, a mechanik od 3. poziomu służby dostaje TOWTRUCK.
- NIESPRAWDZONE w grze. Zatrzymanie zasobu w trakcie odsiadki przywraca sterowanie. Medyk nie dostaje nagrody po zmianie roli, gdy leży albo siedzi w areszcie. Schowanie ciężarówki czyści śledzone auto w garażu.
- Zaproszenie do gangu traci ważność, gdy zapraszający wyjdzie z gry. Wcześniej dało się wejść do rozwiązanego gangu i utknąć bez możliwości dołączenia do innego.
- NIESPRAWDZONE w grze. W misjach we wnętrzach gracz i przeciwnicy dostają właściwy pokój. Wcześniej gra dostawała numer wnętrza zamiast klucza pokoju, przez co postacie mogły być niewidoczne.
- Nieudany zapis bana zostawia poprzedni ban i pokazuje administratorowi błąd. Wyłączenie albo przeniesienie miejsca kasuje też zadania graczy, których rozłączyło.
- NIESPRAWDZONE w grze. Zmiana munduru nie zdejmuje kamizelki, a podniesienie przez medyka oddaje broń. Przy otwartym kole broni nie działają E, M, F7 i Z. Znacznik fal znika po zmianie roli, klub nie liczy tańca z poprzedniej nocy, a auto dla mechanika ładuje się ponownie po nieudanej próbie.
- Nie da się założyć drugiego gangu o nazwie różniącej się tylko wielkością polskiej litery. Na wzgórzu dwóch obcych nie zbiera już naraz punktów przez wspólnego kolegę.
- NIESPRAWDZONE w grze. Kto strzela ze strefy bezpiecznej, traci w niej ochronę także na serwerze. Karetka i auto mechanika znikają po zejściu ze służby, a policjant wracający do przerwanego zadania dostaje kamizelkę. Komenda `/lang` zmienia też język menu i HUD. Premia obejmuje XP za skok.
- Co 6 minut na czacie pojawia się jedna podpowiedź „Czy wiesz, że...”: klawisze, komendy i sposoby na zarobek, dobrane do roli. `/tips` je wyłącza.
- NIESPRAWDZONE w grze. Nowy wygląd czatu: wiadomości w półprzezroczystych dymkach jak lekkie szkło, kolorowe plakietki ról, a otwarty czat to jedna tafla z polem i podpowiedziami komend.
- NIESPRAWDZONE w grze. Po wyjściu z misji we wnętrzu gracz nie zostaje przypisany do pokoju tego wnętrza.
- Nitro w cudzym aucie nie odpali się z cudzego zgłoszenia i nie zabiera strzałów. Schowanie ciężarówki serwer uznaje tylko po własnej zgodzie.
- Bez wpisu dodatku TLAD w `settings.xml` serwer nie sprzeda jego aut i broni, a mechanik dostaje zwykłe auto.
- NIESPRAWDZONE w grze. Zatrzymanie zasobu sprząta też szlaban w trakcie stawiania, a awaryjne gasną od razu także po użyciu ich w innym aucie.
- Areszt rannego kierowcy kończy jego kurs ciężarówką. Wcześniej kurs zostawał i dało się go wznowić po wyjściu z więzienia. Ranny nie użyje też `/quit`.
- Mniej wywołań gry na klatkę w pętlach klienta.
- NIESPRAWDZONE w grze. Policja z gry przyjeżdża w takiej liczbie jak w trybie dla jednego gracza (`SetPoliceDispatchReduced(false)`), dotąd była połowa.
- NIESPRAWDZONE w grze. Nitro kupowane tylko w warsztacie (zakładka Warsztat i `/nitro`): 5 strzałów za $1500, pamiętane na serwerze dla auta. Klawisz X za kierownicą daje na 1 s lekkie przyspieszenie do 38 m/s i płomień z wydechu u wszystkich; nie działa w wyścigu, drifcie ani w skoku. HUD pokazuje strzały i klawisz X.
- NIESPRAWDZONE w grze. Strefa bezpieczna na spawnie: zielone koło na radarze. Bez gwiazdek nikt cię tu nie trafi, ale kto strzela albo jest poszukiwany, ochrony nie ma.
- NIESPRAWDZONE w grze. Szlabany na budkach z mapy i na wjeździe na spawn, gdzie budkę stawia klient (policyjne przy komisariatach i ogólne): lokalne ramiona unoszą się w 2 s do 84 stopni, gdy auto podjedzie na 6 m wolniej niż 5 m/s, i opadają po odjeździe dalej niż 10 m. Przy policyjnych otwierają się tylko dla policjanta albo radiowozu, przy ogólnych dla każdego auta. Dwie budki East Holland działają naraz, pozostałe tylko najbliższe.
- NIESPRAWDZONE w grze. Kierunkowskazy (strzałka w lewo i w prawo, gasną same po 5 s), światła awaryjne (strzałka w dół), ręce do góry (przytrzymany X pieszo). Kamera nie rusza się w menu pauzy.

## 0.7.7

- HUD stale pokazuje pieniądze w banku i przy sobie. Gotówka do stracenia świeci na pomarańczowo.
- Podpowiedź `M` menu jest na dole zawsze, także z panelem zadań, przy napadzie i w minimalnym HUD.
- Broń kupiona przez cywila zostaje u cywila. Policjant dostaje własną: nóż i pistolet od razu, strzelbę od 3. poziomu służby, MP5 od 7., M4 od 12. i snajperkę od 18. Broń kupuje tylko cywil.
- Policjant dostaje kamizelkę przy wejściu na służbę i razem z bronią służbową (`/gear`): 50, od 5. poziomu służby 100. Po odejściu z policji ją oddaje. NIESPRAWDZONE w grze.
- Policjant po śmierci wstaje na najbliższym komisariacie, a nie w szpitalu. NIESPRAWDZONE w grze.
- Radiowóz wybiera się z listy. Doszły auta z TBoGT: Police Cruiser, Police Bike, Police Stinger i `POLICEW`. `/service` dalej daje najlepsze dostępne. NIESPRAWDZONE w grze.
- NIESPRAWDZONE w grze. Po auto do kursu idziesz pieszo. Po przyjęciu zlecenia dostajesz własne stanowisko (zielone koło), a auto wyjeżdża, gdy do niego podejdziesz. Masz 30 sekund.
- Nie zdążysz: stanowisko się zwalnia, a auto odbierzesz ponownie u dyspozytora, bez kary.
- Gdy wszystkie stanowiska są zajęte, czekasz w kolejce przy dyspozytorze. Numer widzisz na ekranie i zmienia się, gdy ktoś przed tobą odchodzi.
- Załadunek, wypłaty, XP i przerwy bez zmian.
- NIESPRAWDZONE w grze. Menu pod M to teraz pionowa lista zamiast kafelków: ikona, nazwa działu i po prawej liczba (auta, ekipa, gang, poszukiwani). Działy i liczby są te same co wcześniej.
- Strzałki w górę i w dół przechodzą o jeden i zawijają listę. Strzałki w lewo i prawo nic na niej nie robią.

## 0.7.6

- 15 komisariatów zamiast jednego, we wszystkich dzielnicach. Przy każdym można wstąpić do policji i wziąć radiowóz (`/service`). Stary punkt na Algonquin stał w środku budynku, teraz jest przy wjeździe na parking. NIESPRAWDZONE w grze.
- Naprawiony crash gry przy zabijaniu uzbrojonych postaci (strzelaniny, fale, sprzedawca z bronią). Gra hosta wywalała się na broni upuszczanej po śmierci (`GTAIV.exe+0x8D7B0`). Zabici nie zostawiają już broni. NIESPRAWDZONE w grze.
- Otwarty bank, transport gotówki, walizka i gorąca dzielnica mają pasek z czasem przez całe zdarzenie, także dla tych, którzy weszli w trakcie.
- NIESPRAWDZONE w grze. Gdy po napadzie znikną gwiazdki, mapa prowadzi z łupem do najbliższego bankomatu, banku albo bazy. Trasa znika na miejscu albo po wpłacie.

## 0.7.5

- NIESPRAWDZONE w grze. Miejsca odbioru towaru mają jedną ikonę ciężarówki na mapie zamiast znaku zapytania. Przy nowych bazach były dwie takie same naraz, a napisy nad dyspozytorem nachodziły na siebie.
- Każde stanowisko odbioru ma żółte koło i napis na ziemi.

## 0.7.4

- NIESPRAWDZONE w grze. Strzelaniny mają na mapie własną ikonę. Wcześniej wyglądały jak garaże.
- Policja dostaje zgłoszenie o strzelaninie: odległość na czacie i znacznik na mapie, także gdy ktoś zaczyna służbę w jej trakcie.
- Gdy policjant dojedzie na 60 m do graczy, dostają 2 gwiazdki i można ich aresztować. Areszt kończy strzelaninę. Bez policji zasady są jak dotąd.

## 0.7.3

- Napad razem: cywile w pobliżu widzą, kto robi napad i jak dołączyć. Zasady bez zmian: do 4 osób, każdy ma swój łup, większy o 25%.
- Przy sprzedawcy jest podpowiedź o celowaniu, a bez broni o `/rob`.

## 0.7.2

- NIESPRAWDZONE w grze. Trzy nowe bazy załadunku: zachodni Algonquin, magazyn przy lotnisku w Dukes i nabrzeże w Alderney. Każda ma dyspozytora, dwa stanowiska i ikonę na mapie, a towar czeka tam, gdzie pojawia się auto.
- Nowe bazy są też celami kursów. `/trucker` prowadzi do najbliższej.
- Bazy nie wchodzą do tras wyścigów, więc trasy i rekordy zostają bez zmian.

## 0.7.1

- Śmierć w redzone i wyjście z gry nie zabierają już reszty gotówki.
- Drugi medyk nie przejmie nagrody za rannego, którego ktoś już podnosi, a `/respawn` w tej samej chwili nie wyśle rannego do szpitala.
- Serwer usuwa z pamięci zgubioną gotówkę i przerwane zadania graczy, którzy nie wrócili.
- Napisy nad postaciami i miejscami liczy tylko kamera. Sprawdzone w grze.

## 0.7.0

- NIESPRAWDZONE w grze. Nocny zlot w Alderney, zapisy własnych aut, głosowanie i trasa z Rozrywki. Limity scenerii obejmują jednocześnie obecne obiekty, auta i statystów.

## 0.6.10

- NIESPRAWDZONE w grze. Salon ma 16 nowych aut Thundersmackera. Wymagana aktualizacja dodatku `cnr_auta`.
- Administrator może podstawić sobie auto przez `/admin car NAZWA`. Bez nazwy albo po literówce dostanie listę kluczy.

## 0.6.9

- NIESPRAWDZONE w grze. Postać bazy i jej znacznik stoją przy latarni poza trasą biegu. Start i granice bazy bez zmian.
- NIESPRAWDZONE w grze. Salon Grotti ma dwa rzędy aut, oświetlenie i miejsce rozmowy z klientką (zgłoszenie 19).

## 0.6.8

- HUD przy radarze: XP z paskiem, bonus dnia i bieżące zadanie są znowu widoczne cały czas.
- Napisy nad miejscami: gdy gra nie poda pozycji na ekranie, liczy ją kamera. NIESPRAWDZONE w grze.
- `/respawn` działa także dla zdrowego gracza, na przykład gdy utknie: szpital, rachunek i utrata gotówki przy sobie. Z gwiazdkami, w areszcie i w więzieniu nie działa.

## 0.6.7

- Tabela graczy pod Z: plakietki ról i administratora, gwiazdki, za wysoki ping na czerwono, mieści 32 graczy.

## 0.6.6

- Czat: plakietka roli przy nicku, a administrator ma własną plakietkę i tło wiersza.
- Discord w grze: niebieskie koło obok startu (E albo `/discord` wypisuje zaproszenie na czacie).
- Komendy `/help` i `/discord` wiszą na stałe w jednej linii na dole, a przy miejscu do napadu także `/rob`. Klawisze są w tej samej linii i już nie znikają.
- Przy radarze jeden kafelek: rola, poziom i gotówka do stracenia.
- Pierwszy napis w świecie zapisuje raz w logu serwera, co zwraca gra. Gracze nie widzą napisów nad miejscami, przyczyna nieznana.

## 0.6.5

- Dziesięć nowych aut w salonie: Issi 1959, Phoenix, Gauntlet 1970, Yosemite, Sultan 1998, Elegy 1989, Comet 1975, Torero, Turismo 1987 i Cheetah 1984. Gracz pobiera je przed wejściem (9,6 MB). Autor modeli: Thundersmacker, paczka First Degree (DrShagz, danieldraken). Jazda NIESPRAWDZONA w grze.
- Nowy HUD. Kasę, gwiazdki, broń i radar rysuje gra, w układzie i kolorach z addonu `cnr_hud`. Obok radaru na stałe jest tylko gotówka do stracenia, a poziom i bieżące zadanie pokazują się na chwilę po zmianie. Po wejściu do gry przez 20 sekund widać tam klawisze. Pełny panel zadań otwiera F7. NIESPRAWDZONE w grze.
- Błąd skryptu u gracza nie wyłącza już klawiszy ani znaczników do końca sesji: pętla rusza od nowa. Błędy graczy zapisują się w logu serwera (`BLAD U GRACZA`).
- Panel zadań, tabela graczy, awans, zaproszenie, wyścig i odliczanie w stylu powiadomień. Rola i poziom są stale widoczne przy radarze.
- Powiadomienia z ikoną tematu na kolorowym kafelku: zielony to sukces, czerwony odmowa, bursztynowy informacja.
- Własny czat w stylu HUD-u. Otwiera się na T, a `/` od razu pokazuje komendy z podpowiedzią, co wpisać. Tab uzupełnia, strzałki cofają do wpisanych, PageUp przewija. Wyciszenie sprawdza teraz serwer. Wymaga `<chat>false</chat>` w `settings.xml`. NIESPRAWDZONE w grze.

## 0.6.4

- Trzymany klawisz Z pokazuje tabelę graczy: gang, rola, poziom, zabójstwa, zgony, kursy ciężarówką, ping i gwiazdki. Zabójstwa i zgony liczą się od tej wersji i zostają na koncie. NIESPRAWDZONE w grze.

## 0.6.3

- Ciężarówki: seria nie kończy się już po trzech kursach. Menu ze zleceniami wyskakuje po każdej dostawie, a premia za serię rośnie do 20%.

## 0.6.2

- Ciężarówki: towar ładuje się od razu tam, gdzie pojawia się auto, w bazie na spawnie i na placu w Acter. Wystarczy zostać 5 sekund w aucie, nie trzeba już jechać po ładunek.
- Kursy płacą więcej: $200 i $600 za kilometr zamiast $70 i $350.

## 0.6.1

- Własna ciężarówka, która sama zniknęła z gry, nie staje się wrakiem z opłatą. Ładunek też nie traci wtedy na wartości.
- Powrót do gry z wrakiem: czas rozłączenia nie liczy się do limitu kursu.
- Policjant nie pyta już gry o pozycję gracza, którego postać właśnie znika albo się wczytuje.
- Kolejny kurs po dostawie na plac w Acter liczy czas dojazdu do załadunku z Acter, a nie z głównej bazy. Kierowca nie czeka już na punkcie.
- Dwa nowe testy: losowa rozgrywka ośmiu graczy na całym serwerze i każda komenda klienta w każdej roli.

## 0.6.0

- Salon i obie dyspozytornie sprzedają Burrito, Mule, Flatbed i Packer. Własne auta korzystają z garażu i warsztatu. Stan auta zapisuje się w nowej kolumnie cars.health.
- Tablica pokazuje obie stawki. Najem kosztuje 30% przed premią firmy, bez potrącenia przy pierwszej dostawie. XP bez zmian.
- Wrak można odzyskać za opłatą u dyspozytora. Wydanie, stan auta i sprzątanie są NIESPRAWDZONE w grze.
- Naprawa w warsztacie i u mechanika cofa zapisane szkody. Wraka nie podnosi.

## 0.5.4

- Parking bazy od nowa: auta stoją równo w liniach, między nimi są wolne miejsca. Przywołane auto też staje w liniach.
- Warsztat przeniesiony z krzaków na wyspie na dwa stanowiska przy wschodnim krawężniku. Marker warsztatu jest tuż przed nimi.
- Przy dyspozytorze strefa załadunku z kontenerami, skrzyniami i wózkiem widłowym. NIESPRAWDZONE w grze.

## 0.5.3

- Plac w Acter: E działa przy truckerze, przy którym staje teleport. Wcześniej stało tam dwóch takich samych, a kursy wydawał tylko drugi, 5 m dalej.
- Z południowego brzegu placu zniknęły naczepy, ciężarówka i kontenery, które stały w krzakach.

## 0.5.2

- Baza i Acter rezerwują stanowiska osobno. Przy zajętym pasie kierowca czeka na ponowienie. Gra sprawdza grunt i wymiary auta.
- Kierowca wraca do zamkniętego auta przez E. Porzucone, zatopione i przewrócone auto można odebrać ponownie u dyspozytora. Zajęte auto czeka na opuszczenie.
- Poprawiono powrót dekoracji i wybór wolnego miejsca dla odebranych aut. NIESPRAWDZONE w grze.

## 0.5.1

- Patrol przez /job prowadzi do napadu przy bankomacie. Za zatrzymanie jest dwa razy więcej niż za zabicie. Poszukiwany gracz przerywa zgłoszenie.
- Od pięciu gwiazdek widać nagrodę za głowę osobno od podstawy za areszt. Ranny policjant nie zatrzymuje spadku gwiazdek.
- Po służbie znika pusty radiowóz, a spóźniona zapłata mandatu nie daje XP innej roli.

## 0.5.0

- Firmy transportowe mają własny skład, bank z historią, poziomy i ranking. Szef ustala udział firmy w kursach.
- W bazie i w Acter firmy odblokowują lakier oraz większe zlecenia na stal i maszyny. NIESPRAWDZONE w grze.

## 0.4.11

- Dyspozytor na placu ciężarówek w Acter wydaje kursy (E), a auto czeka na podjeździe placu. Wcześniej był tylko ozdobą.

## 0.4.10

- Teleport administratora (/place i zakładka Test) działa także w odległe miejsca: postać czeka zatrzymana, aż gra wczyta grunt.

- Zakładka Test: przełącznik „Bez gwiazdek” (/test nowanted). Czyści gwiazdki i wyłącza nowe do wyjścia z serwera.

## 0.4.9

- Od pięciu gwiazdek gracz ma czerwony nick, a nad nim kwotę nagrody. Każdy widzi go na mapie i może go zabić bez gwiazdek (wcześniej od sześciu).

## 0.4.8

- Pięć strzelanin dla jednej lub dwóch osób: klub motocyklowy, ruiny szpitala, restauracja Triady, magazyn i plac budowy. Miejsca z modyfikacji Cowboy69. NIESPRAWDZONE w grze.

## 0.4.7

- Po śmierci i po podniesieniu przez medyka gracz odzyskuje sterowanie. NIESPRAWDZONE w grze.

## 0.4.6

- Baza ma znowu wystrój: ogródek kawiarni, stoiska, ławki, zieleń, punkt dyspozytora i warsztat. Układ policzony z pomiaru terenu w grze. NIESPRAWDZONE w grze: wygląd.
- Gwiazdki znikają po śmierci i powrocie ze szpitala, także gdy zabił patrol. Podniesienie przez medyka ich nie kasuje.
- Panel testowy: teleport do punktu z mapy działa, a auto staje przed graczem.
- Odebrane auto ma ikonę na mapie i znacznik nad dachem, dopóki do niego nie wsiądziesz.
- Ciężarówki pojawiają się na jezdni. Dwa z trzech dawnych miejsc były w budynku.

## 0.4.5

- Plac ciężarówek ułożony od nowa na wzór prawdziwych placów z gry: naczepy na skos, cysterna, drewno, kontenery, biuro z dwóch kabin, toaleta, skrzynie, robotnicy przy koksowniku i maszty świateł. NIESPRAWDZONE w grze.
- Rajd wokół lotniska: 2 km drogi technicznej, własny Sultan RS, medale na czas i rekord trasy. NIESPRAWDZONE w grze.

## 0.4.4

- Plac ciężarówek w Acter (Alderney): kontenery, palety, wózek widłowy, budka, lampy i kierowcy. Ma ikonę na mapie, a kursy mogą się tam ładować i rozładowywać. Teren wybrany z plików mapy tak, żeby nic nie weszło w budynek. NIESPRAWDZONE w grze.

## 0.4.3

- Dyspozytor ma na mapie własną ikonę, a trasa do garażu ikonę garażu. Warsztat zostaje przy swojej. NIESPRAWDZONE w grze.
- Stałe redzone mają na mapie ikonę z nazwą, a doki koło i napis.
- Rozrywka dzieli się na „Zagraj” i „Znajdź na mieście”.

## 0.4.2

- Kurs z bazy ma dwa postoje: załadunek i rozładunek. Zapłata liczy się za całą drogę, a limit ekspresu rusza po załadunku.
- Kontrabanda: płaci o 60% więcej, ale czasem ktoś doniesie. Policjant może skontrolować stojące auto (`E` albo `/inspect`): zabiera nielegalny towar, a kierowca dostaje gwiazdki. NIESPRAWDZONE w grze.
- Dyspozytor znów stoi na swoim miejscu. Zniknął razem z wystrojem placu.
- Napad zaczniesz też z menu miejsca, więc działa na padzie. W pierwszych krokach jest przycisk z trasą do najbliższego celu.
- Pod gwiazdkami jest rada, jak je zgubić. Poziom i XP są w jednym miejscu, bez drugiego paska u góry.
- Nowe auto do kursu dostaniesz pieszo u dyspozytora także wtedy, gdy stare utknęło.
- Napisy nad miejscami mają cień, a teksty pierwszych kroków mówią o busie.

## 0.4.1

- Rola, poziom i XP są stale widoczne nad stanem konta. Minimalny HUD zostawia samą rolę i poziom.

## 0.4

- Transport ciężarowy zastępuje kuriera. Dyspozytor, wspólna tablica zleceń, cztery ładunki, serie dostaw, zwrot ciężarówki i statystyki. Dotychczasowy postęp pozostaje na koncie. NIESPRAWDZONE w grze.
- Małe paczki wozi bus, duże ciężarówka. Auto dostajesz razem z ładunkiem. Po jego stracie lub śmierci nowe czeka u dyspozytora, a wypłata jest niższa.
- Nad miejscami wisi napis: nazwa, klawisz i komenda, np. `E: rozmowa   /rob: napad`. Widać tylko to, co możesz zrobić teraz. `/hints` go wyłącza do wyjścia z gry.
- Wystrój placu startowego wyłączony, bo wchodził w ściany. U administratora gra zapisuje do logu mapę terenu, z której powstanie nowy układ.

## 0.3.5

- Plac startowy, jego obsada i przeszkody na torze znowu się pojawiają. Test wolnego miejsca zgłaszał w grze zajęte wszędzie i pomijał wszystko.

## 0.3.4

- Nowy plac startowy: baza ciężarówek z czterema ciężarówkami, wózkiem widłowym i pasem do zawracania, brama, informacja z automatami, kiosk, hot dogi i zieleń. Dziewięć osób z obsługi, nocą światła. Na razie bez nowej pracy. NIESPRAWDZONE w grze.
- Dwa tory motocyklowe solo z przeszkodami, medalami i rekordami. Do startu prowadzi `/bike` lub kafelek w Rozrywce. NIESPRAWDZONE w grze.

## 0.3.3

- Sprzedawcy i zleceniodawcy nie stoją już jak słupy: wycierają bar, rozglądają się, patrzą na zegarek, rozmawiają przez telefon i witają gracza.
- Skoki ze spadochronem: pięć miejsc na mapie, `/jump` prowadzi do najbliższego. Lądowanie w celu płaci tym więcej, im bliżej środka. Klawisz akcji otwiera spadochron przy każdym spadaniu z dużej wysokości.
- Salony, baza, sklepy i doki mają czytelne ikony na mapie. Dwie dotychczasowe były w grze prawie niewidoczne. Legenda mapy podaje nazwę miejsca.
- Czternaście bankomatów jest na mapie od razu, następne dopisuje administrator, jeżdżąc po mieście.
- Gdy po śmierci gotówka leży na mieście, na ekranie cały czas widać kwotę, odległość i pozostały czas. Gra mówi też, kiedy gotówka zostanie na ulicy, kiedy została minuta, kiedy i dlaczego przepadła oraz czemu nie da się jej podnieść w innej roli niż cywil.
- Pierwszy kurs kuriera rusza automatycznie raz na sesję, dopóki cywil nie ukończy dostawy. Czat podaje zapłatę, XP i sposób rezygnacji.
- Przy zablokowanej broni i autach widać brakujące XP i podpowiedź, jak je zdobyć. Brakujące XP podaje też czat przy odmowie zakupu.

## 0.3.2

- Gwiazdki rosną wolniej: strzał, pobicie i kradzież auta mają wspólną przerwę 60 s, a napady i atak na gracza niższe progi.
- Ściga prawdziwa policja z GTA IV: liczbę gwiazdek dalej ustala serwer. Dawne boty wracają po ustawieniu `Config.bots.native = false`.
- Bankomaty: wpłata gotówki klawiszem akcji albo `/bank`, ikony na mapie. Działają prawdziwe bankomaty z gry. Lista powstaje sama, gdy administrator jeździ po mieście, i zostaje w bazie.
- Po śmierci gotówka z ręki nie przepada od razu. Leży 5 minut tam, gdzie padłeś, z trasą na mapie, i podniesiesz ją tylko Ty. Przepada dalej przy areszcie i gdy za gwiazdki zabije Cię inny gracz.

## 0.3.1

- Po rozłączeniu zadanie czeka 5 minut: po zalogowaniu wraca ten sam cel, zapłata i rola. Napad, skok i wyścig dalej przepadają.
- Sprzedawca w Perseusie przy ratuszu i kasjer w banku stoją w środku.
- Policja z gry goni też jadącego: szybsze radiowozy na sygnale, przed autem gracza, nowe co 20 s.
- Policjanci i radiowozy nie znikają już na oczach gracza: odwołany patrol odjeżdża, a zabici i wraki zostają.
- Administrator ma na publicznym serwerze zakładkę Test (kasa, poziom, gwiazdki, teleporty, auta, broń, zdarzenia, znaczniki, miejsca) i komendy `/test`, `/mark`, `/place`.
- Uzbrojeni sprzedawcy są na razie wyłączeni: po wyjęciu broni przez kasjera gra się raz zamknęła.
- Przepchnięty sprzedawca wraca na swoje miejsce.
- Poszukiwany widzi przy sprzedawcy, że najpierw musi zgubić gwiazdki. Wcześniej klawisz akcji po prostu nie działał.
- Podpowiedź przy sklepie mówi, jak go obrabować, także bez broni. Poszukiwany zaczyna napad klawiszem akcji.
- Kolorowe koło nie zasłania podglądu postaci w menu, a żółty znacznik celu nie zalewa ekranu, gdy w nim stoisz.

## 0.3

- Warsztat z podglądem na żywo: lakier główny i drugi, połysk, malowania i dodatki, naprawa z myciem. Prywatne auto zapamiętuje wygląd. Za dopłatą nowy lakier gubi policję (do 3 gwiazdek). Drugi warsztat stoi przy bazie. Komendy `/workshop`, `/paint`, `/respray`, `/livery`, `/extra`.
- Obiekty z gry przy bazie: stanowisko warsztatu z budką i pachołkami, bariery przy wyjeździe, znak parkingu i latarnia. Układ i wyłącznik są w `Config.scenery`, a `/obj MODEL` przy `Config.dev` stawia obiekt próbny i drukuje linię do configu.
- Koła na ziemi przy wszystkich miejscach w zasięgu 40 m od razu po wejściu, każdy typ w swoim kolorze. Dotąd było jedno koło, dopiero gdy pojawiła się postać. Nad warsztatem stoi napis.

## 0.2.1

- Po zamknięciu menu gracz znowu może się ruszać.
- Po zalogowaniu od razu grasz jako cywil. Rolę zmienia pracownik bazy.
- Osobny poziom służby policjanta, medyka i mechanika, który odblokowuje mundury i auta służbowe.

## 0.2

- Serwer na hasło: plik `haslo-serwera.txt` obok `cnr.db`. Bez hasła nie da się założyć konta, a niezalogowany gracz wylatuje po 5 minutach.

## 0.1 (wersja testowa)

- Panel zadań na ekranie: pierwsze kroki, potem wyzwania dnia, z postępem, wskazówką i nagrodą. F7 albo `/tasks` chowa go i pokazuje.
- Podpowiedzi ważnych klawiszy na dole ekranu, także dla pada.
- Menu główne jako kafelki, po trzy w rzędzie. Strzałki i krzyżak chodzą w cztery strony.
- Nowa rola: mechanik (`/role mech`). Naprawia auta innych graczy (E albo `/repair`), jeździ do awarii na mieście i ma własny strój, auto, wyzwanie dnia oraz osiągnięcia. Każdy wezwie go w Moich autach albo przez `/mechanic`.
- Stałe gangi: nazwa, tag i kolor, rangi, wspólny bank, czat `/g`, poziom z małą premią do nagród, tereny na mapie z wypłatą i ranking. Zakładka Gang i komenda `/gang`. Członkowie jednego gangu nie ranią się nawzajem.
- Ucieczka na czas: gdy policja Cię nie widzi, na ekranie leci licznik do spadku gwiazdki. Zobaczenie albo trafienie przez policjanta zaczyna go od nowa.
- Kierowca na ucieczkę: wieziesz kogoś z ekipy z łupem albo gwiazdkami, a gdy wpłaci łup, dostajesz premię od serwera.
- Noc w klubie: codziennie od 21:00 do 23:00 czasu serwera w jednym z klubów. Taniec (`/dance`) i zakupy przy barze dają XP. Trasa: `/club` albo zakładka Rozrywka.
- Drift: punkty za kąt i prędkość, mnożnik za połączone poślizgi, nagroda i rekordy serwera. Komenda `/drift` i zakładka Rozrywka. Reżyser zdarzeń ogłasza konkurs na najlepsze combo.
- Driftowozy w salonie: sześć aut z mniejszą przyczepnością, od Futo do Cometa.

## 0.1 (wersja testowa)

- Seria napadów: kolejny napad w ciągu 10 minut daje większy łup i XP. Wpłata w banku, śmierć i areszt kończą serię.
- Taksówka: kurs za kursem, rosnąca stawka i napiwek za tempo. Komenda `/taxi` i zakładka Praca.
- Okradanie przechodniów: wyceluj z bliska, poczekaj i uciekaj z gotówką.
- Osiem skrytek dnia na mapie, co dzień w innych miejscach. Komenda `/stash`.
- Wypłata za każde 15 minut aktywnej gry.
- Miejsce, punkty i czas w trakcie wyścigu.
- Nowe wyzwania dnia i osiągnięcia: kursy taksówką, przechodnie, skrytki.
- Menu przy lewej krawędzi ekranu: lista działów, strzałki, Enter i Backspace. Radar i postać zostają widoczne.
- Obsługa pada: przytrzymany Select otwiera menu, krzyżak wybiera, A zatwierdza, B cofa, LB uruchamia akcję.
- Policjant dostaje za darmo tylko nóż i pistolet. Lepszą broń kupuje w bazie albo u handlarza. Kupiona broń zostaje na koncie i działa u cywila i policjanta.
- Zakładka Test dla administratora przy `Config.dev`: kasa, poziom, gwiazdki, rola, teleporty, auta, broń, start i koniec zdarzeń oraz znaczniki zapisywane w bazie.
- Menu główne z boczną nawigacją, skrótami, bieżącym zadaniem i pierwszym kursem w profilu. Garaż pokazuje karty pojazdów w kolorach z zakupu. Sylwetki oznaczają klasy pojazdów.
- Osobne kwoty banku i łupu, rozmiar i tło HUD, opcja ukrycia ekipy oraz XP, ikony powiadomień. Policjanci mogą wyznaczyć trasę do widocznego celu i sprawdzić odległość oraz podstawę nagrody za areszt.

- Garaże w bazie, trzech salonach i warsztacie. GPS, chowanie prywatnego pojazdu i informacja o aktywnym aucie w Moich autach.
- Pierwszy kurs i auto służbowe dostępne z Wyzwań.
- Wpłata potwierdzana po zapisie. Transakcje dla handlu autami, wpisowego i wypłat wyścigowych.
- Argon2id przez lokalny proces dla kont publicznego serwera. Starsze konta migrują przy logowaniu. Przed aktualizacją przeczytaj [wdrożenie](docs/WDROZENIE.md).
- Przykładowa konfiguracja ogranicza nasłuch do jednego komputera. Dodatkowe logi startu klienta działają w trybie deweloperskim.
- Testy odmowy zapisu, garaży i kont oraz [scenariusze testów w grze](docs/TEST-W-GRZE.md).
