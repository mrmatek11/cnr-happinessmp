# Stan prac

Stan na 30.12.2026. Co jest zrobione, co sprawdzone i co zostało. Pełna lista zmian: [CHANGELOG](../CHANGELOG.md), próby w grze krok po kroku: [TEST-W-GRZE](TEST-W-GRZE.md).

- **Na serwerze publicznym** od 30.12.2026 20:18 jest 0.7.11 z dodatkami TLAD.
- **0.8.0 jest niewgrane.** Wejście do komisariatu czeka na zgodę.
- **0.7.11** Przywołanie własnego auta i radiowozu na ulicy, licznik HUD i dłuższe czekanie za wrak. Pełny zestaw testów przechodzi, przegląd Codexa poprawiony. NIESPRAWDZONE w grze pozostają wnętrza, zajętość węzłów drogi, kasowanie auta i wykrycie wraku. Klient może przemilczeć zniszczenie. Sam raport nie skróci czasu serwera.
- **0.7.10** Dokupowanie amunicji i zapas cywila, szlabany na spawnie i przy budkach z mapy, pokoje wnętrza w strzelaninach (Triada, klub Lost), oddawanie myszy przez menu i czat. Pełny zestaw testów przechodzi. NIESPRAWDZONE w grze.

„Testy” to testy automatyczne na atrapie gry. Nie pokazują, jak coś wygląda ani czy działa u innych graczy. Do tego jest kolumna „W grze”.

## Sprawdzone w grze

- 0.7.11: przywołane własne auto dojeżdża do gracza (30.12.2026).
- 0.6.10: napisy nad głowami i nad miejscami, pasek XP, bonus dnia i zadanie na HUD, auto z dodatku (Cheetah 1984) z teksturami, kołami i światłami.

Nowszych zmian nikt jeszcze nie potwierdził w grze.

## 0.8.0 — wejście do komisariatu (NIESPRAWDZONE w grze)

Pierwsza pasująca akcja w `client/ui.lua` zajmuje E i przycisk pada. Wejście jest w pierwszej zakładce menu policjanta. Przy radiowozach nadal działa odbiór auta. W holu przy drzwiach E od razu wyprowadza.

- W `pc/data/maps/manhat/manhat03.img` i odpowiedniku TBoGT wpis `copshop` ma początek (−408.273743, 287.009216, 17.776424) i obrót (0, 0, 0, −1), czyli bez obrotu. Nie potwierdzono lokalizacji (98.4, −683.3, 14.8).
- W `interiors/generic/public_3.ide` portal z `Coplobby` do `limbo` leży na lokalnym Y = −3.83423, od X = 0.25312 do 3.01812. Po dodaniu początku środek ma X = −406.638 i Y = 283.175. W głąb holu jest +Y, czyli kierunek 0°. Punkt docelowy odsunięto o 1.5 m od progu do Y = 284.675. `copshopMloRoom` leży wyżej.
- W `public_3.img` trójkąt `Pub3_lobbyFLOOR` pod tym punktem ma po uwzględnieniu przesunięcia modelu z IDE (1.18185, 2.84188, −4.86382) wysokości 12.67530 i 12.67823. Interpolacja daje Z = 12.678. Dla postaci i pomiaru odległości od drzwi dodano 1 m jak przy stawianiu postaci nad ulicą. Tolerancja 0.25 m odróżnia podłogę od jezdni `newroads_26_mh3` na Z około 12.1.
- Portal łączy hol z zewnętrzem, ale przed nim na Y około 283.1 jest powierzchnia fasady `mh3_07_copshop`. Nie znaleziono osobnego skrzydła drzwi w rozmieszczeniu obiektów przy progu. Kolizja i możliwość wyjścia pieszo na ulicę wymagają próby w grze.
- Parametry rozgrywki dobrano lokalnie. Promień 2 m obejmuje punkt przybycia, przerwa 2000 ms to dwa okresy raportowania pozycji. Granica 16 m obejmuje narożniki obu pokojów z IDE. Przekroczenie progu w stronę ulicy kasuje wejście wcześniej. Na zewnątrz obowiązują współrzędne z `Config.places` z poprawkami administratora i zasięg `npc.talk`. Limit wczytania pochodzi z `placeEdit.loadTime`. Po jego upływie w holu klient prosi serwer o powrót. Na ulicy po limicie puszcza postać.
- `allowTeleport` ustawia cel kontroli prędkości i zeruje poprzednią pozycję. Przejście zeruje prędkość, blokuje aktywności mierzące drogę. Hol leży poza strefą startową i czerwonymi strefami z Config. Baza zapisuje poprawki miejsc, a sesja gracza zaczyna się w `Config.spawn`. Numer wejścia żyje tylko w sesji.
- Pojedyncze testy na atrapach obejmują przejścia, odmowy, reset, menu, podłogę i przerwanie wczytywania.

## 0.7.9: radiowozy pod komisariatami

| Rzecz | Testy | W grze |
|---|---|---|
| Po dwa radiowozy przy 12 komisariatach, odbiór przez E, powrót po 2 minutach | tak | nie |
| Lepsze auto od wyższego poziomu służby, na każdym komisariacie inne | tak | nie |

Miejsca i kierunki pochodzą z mapy gry. Hove Beach, Acter i South Slopes są bez aut, bo nie ma tam dwóch pewnych miejsc poza jezdnią.

## 0.7.8: nowe rzeczy

| Rzecz | Testy | W grze |
|---|---|---|
| Koło broni pod TAB | tak | nie |
| Zakładka Ekwipunek w menu | tak | nie |
| Broń i pojazdy z The Lost and Damned (dodatki `tlad_vehicles`, `tlad_weapons`) | tak, bez samych modeli | nie |
| Nitro z warsztatu, klawisz X | tak | nie |
| Szlabany na budkach z mapy i przy spawnie | tak | nie |
| Strefa bezpieczna na spawnie, koło na radarze | tak | nie |
| Kierunkowskazy, awaryjne, ręce do góry, kamera w pauzie | tak | nie, nie wiadomo też, czy widzą je inni gracze |
| Podpowiedzi „Czy wiesz, że...” na czacie, `/tips` | tak | nie |
| Nowy wygląd czatu (lekkie szkło) | tak, i obejrzany na zrzucie z gry | nie |
| Policja z gry w pełnej liczbie | nie | nie |

## 0.7.8: naprawione błędy

Każdy ma test, chyba że napisano inaczej. Żadnego nie sprawdzono jeszcze w grze.

- **Policja:** zmiana munduru nie zdejmuje kamizelki. Policjant wracający do przerwanego zadania dostaje kamizelkę. Areszt rannego kierowcy kończy jego kurs.
- **Medyk:** podniesiony gracz odzyskuje broń.
- **Strefa bezpieczna:** kto z niej strzela, traci ochronę. Uciekający w obławie jej nie ma.
- **Auta:** karetka i auto mechanika znikają po zejściu ze służby. Ciężarówka przestaje być śledzona dopiero po schowaniu. Awaryjne gasną po jednym naciśnięciu także po powrocie do auta. Auto do naprawy ładuje się ponownie po nieudanej próbie (bez testu).
- **Gangi:** zaproszenie wygasa, gdy zapraszający wyjdzie. Nazwa nie powtórzy się przez wielkość polskiej litery.
- **Wzgórze i klub:** dwóch obcych nie zbiera naraz punktów przez wspólnego kolegę. Taniec nie przechodzi na następną noc.
- **Misje:** gracz i przeciwnicy dostają właściwy pokój we wnętrzu, a po wyjściu gracz przestaje do niego należeć.
- **Menu i HUD:** `/lang` zmienia też język strony. Przy otwartym kole broni nie działają E, M, F7 i Z (bez testu). Znacznik fal znika po zmianie roli (bez testu).
- **Skok:** premia obejmuje też XP.
- **Administracja:** nieudany zapis bana nie kasuje poprzedniego. Wyłączenie miejsca kasuje zadania graczy, których rozłączyło.
- **Nitro i dodatki:** cudzym nitrem nie da się sterować. Bez dodatku na serwerze jego aut i broni nie można kupić.
- **Restart trybu:** nie zostają podwójne szlabany ani kolory nicków.

## Jak to sprawdzano

- Pełny zestaw testów: wszystkie części przechodzą, testy Lua 81 z 81.
- Nowe testy z ostatnich trzech rund poprawek uruchomiono też bez poprawek: wtedy nie przechodzą. Wyjątkiem są podpowiedzi, bo to nowa rzecz.
- Kod przeszukał DeepSeek, częściami po kilka plików. Każde zgłoszenie sprawdzono w kodzie. Większość okazała się fałszywa albo zgodna z zasadami trybu.
- Codex przejrzał całe 0.7.8: pięć błędów, wszystkie naprawione i z testami. Przejście bazy z 0.7.7 sprawdził na próbnych danych, bez problemów.
- Codex przejrzał też 0.7.9: dwa błędy naprawione. Trzeci zostaje: kto oszukuje pozycję, może zabrać auto z parkingu z daleka, wraca ono po 2 minutach.
- Czat, administracja, ekipa, zlot i radio: ostatnie szukanie nic nie znalazło. Misje, redzone i skrytki: jeden prawdziwy błąd, naprawiony.

## Znane i zostawione

- Serwer nie widzi aut ani zdrowia graczy, więc w tych sprawach wierzy klientowi.
- Gdy gra odmówi podstawienia ciężarówki, bo stara ma pasażera, serwer przestaje liczyć uszkodzenia starej.

## Do zrobienia

1. Próba w grze tabeli z 0.7.8, najlepiej we dwóch.
2. Próba w grze radiowozów z 0.7.9 oraz amunicji, szlabanów i wnętrza Triady z 0.7.10.
3. Próba przywołania auta i radiowozu z 0.7.11.
4. Wgranie 0.8.0 i próba wejścia do komisariatu.
5. Później policjanci i usługi w holu oraz ekran „Teraz” w menu.
