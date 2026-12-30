# Stan prac

Stan na 30.12.2026, 16:40. Co jest zrobione, co sprawdzone i co zostało. Pełna lista zmian: [CHANGELOG](../CHANGELOG.md), próby w grze krok po kroku: [TEST-W-GRZE](TEST-W-GRZE.md).

- **0.7.9 lokalnie, NIESPRAWDZONE w grze.** Radiowozy przy 12 komisariatach. Do sprawdzenia ustawienie, odbiór przez E i odnowienie przy dwóch graczach. Bez pewnej pary miejsc pozostały Hove Beach, Acter i South Slopes.
- **Na serwerze publicznym:** 0.7.7.
- **Gotowe do wgrania:** 0.7.8 (PR #58). Przegląd Codexa zrobiony, czeka na chwilę bez innych graczy.
- **Zaplanowane:** 0.7.9, radiowozy pod komisariatami.

„Testy” to testy automatyczne na atrapie gry. Nie pokazują, jak coś wygląda ani czy działa u innych graczy. Do tego jest kolumna „W grze”.

## Sprawdzone w grze

- 0.6.10: napisy nad głowami i nad miejscami, pasek XP, bonus dnia i zadanie na HUD, auto z dodatku (Cheetah 1984) z teksturami, kołami i światłami.

Nowszych zmian nikt jeszcze nie potwierdził w grze.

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

- Pełny zestaw testów: wszystkie części przechodzą, testy Lua 80 z 80.
- Nowe testy z ostatnich trzech rund poprawek uruchomiono też bez poprawek: wtedy nie przechodzą. Wyjątkiem są podpowiedzi, bo to nowa rzecz.
- Kod przeszukał DeepSeek, częściami po kilka plików. Każde zgłoszenie sprawdzono w kodzie. Większość okazała się fałszywa albo zgodna z zasadami trybu.
- Codex przejrzał całe 0.7.8: pięć błędów, wszystkie naprawione i z testami. Przejście bazy z 0.7.7 sprawdził na próbnych danych, bez problemów.
- Czat, administracja, ekipa, zlot i radio: ostatnie szukanie nic nie znalazło. Misje, redzone i skrytki: jeden prawdziwy błąd, naprawiony.

## Znane i zostawione

- Zmiana stroju, szpital i ponowne wejście oddają kupioną broń z pełną amunicją za darmo. Decyzja należy do właściciela.
- Serwer nie widzi aut ani zdrowia graczy, więc w tych sprawach wierzy klientowi.
- Gdy gra odmówi podstawienia ciężarówki, bo stara ma pasażera, serwer przestaje liczyć uszkodzenia starej.

## Do zrobienia

1. Wgranie 0.7.8 na serwer z dodatkami TLAD.
2. Próba w grze tabeli z 0.7.8, najlepiej we dwóch.
3. 0.7.9: pod każdym komisariatem 2-3 radiowozy do wzięcia, lepsze od wyższego poziomu służby.
4. Później: wejście do komisariatów i ekran „Teraz” w menu.
