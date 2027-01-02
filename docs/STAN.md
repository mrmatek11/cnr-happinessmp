# Stan prac

Stan na 1.01.2027. Co jest zrobione, co sprawdzone i co zostało. Pełna lista zmian: [CHANGELOG](../CHANGELOG.md), próby w grze krok po kroku: [TEST-W-GRZE](TEST-W-GRZE.md).

- **0.7.28** Poprawki zapisu: wpłata do banku, statystyki kursu, odzyskanie ciężarówki. Testy automatyczne przechodzą. W grze sprawdzić wpłatę i kurs ciężarówką.
- **0.7.27** Nowy wygląd: lista pod M, tabela Moje auta, HUD, czat i logowanie. Testy automatyczne przechodzą. W grze sprawdzić czytelność HUD i czatu, cyfry w M oraz garaż z rozbitym autem.
- **0.7.26** Połączone poprawki z GitHuba: wspólny zapis nagród, zaległe wypłaty, nagroda na F7, suma w M → Wyzwania. W grze sprawdzić ukończenie kompletu zadań z awansem i saldo po ponownym wejściu.

- **Na serwerze publicznym** działa **0.7.28** od 2.01.2027 (poprawki zapisu; nowy wygląd; w 0.7.26 poprawki z GitHuba; wcześniej w 0.7.25 apteczki w ekwipunku, klawisze J i K na ekranie i do zmiany, trzy redzone na Algonquin, tereny gangów na mapie). Wcześniejszy zakres (zestaw naprawczy, pierwszy kurs do wyboru, właściwe kolory na mapie, trasa GPS przy zdarzeniach, auta na placu startowym, zapis uszkodzeń aut, ubezpieczalnia, baza mechanika, rozmiar pól redzone, auto z zakładki Test).
- **0.7.19** łączy poprawki wyglądu, przywołanie auta, dwie partie błędów serwera i nowe zasady: areszt bez więzienia, wyższa płaca policji, szpital od majątku. Doszli gracze na mapie, pole redzone, kamizelki w ekwipunku, 46 aut i darmowe auto na start. Testy automatyczne przechodzą. NIESPRAWDZONE w grze.
- **0.7.18 poprawia przywołanie auta.** Powód odmowy trafia do logu klienta i serwera. Przyczyna z 31.12 nie jest potwierdzona. NIESPRAWDZONE w grze.
- 0.7.16 i 0.7.17 są wgrane. Tłem logowania jest respawn, kamera krąży przed postacią. NIESPRAWDZONE w grze.
- **0.7.15** Szlaban na spawnie czeka na teren, zadania i F7 działają podczas zdarzeń z zegarem. NIESPRAWDZONE w grze.
- **0.7.14** Nowy ekran logowania bez Esc, logo CNR zamiast napisu Liberty City, przezroczysty nagłówek menu. NIESPRAWDZONE w grze.
- **0.7.13** Widok miasta przy logowaniu i zapamiętanie komputera. NIESPRAWDZONE w grze.
- **0.7.12** Pokoje przeciwników i NPC, przywołanie auta z gwiazdkami, czerwone redzone na mapie. NIESPRAWDZONE w grze.
- W 0.7.11 do sprawdzenia pozostają przywołanie radiowozu, zajętość węzłów drogi, kasowanie auta i wykrycie wraku. Klient może przemilczeć zniszczenie. Sam raport nie skróci czasu serwera.

„Testy” to testy automatyczne na atrapie gry. Nie pokazują, jak coś wygląda ani czy działa u innych graczy. Do tego jest kolumna „W grze”.

## Sprawdzone w grze

- 0.7.11 — właściciel potwierdził, że u Triady widać wyposażenie wnętrza i że przywołane własne auto dojeżdża, a kupowanie amunicji działa. Przeciwnicy i NPC we wnętrzu pozostawali niewidzialni.
- 0.6.10: napisy nad głowami i nad miejscami, pasek XP, bonus dnia i zadanie na HUD, auto z dodatku (Cheetah 1984) z teksturami, kołami i światłami.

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
2. Próba w grze radiowozów z 0.7.9 oraz amunicji, szlabanów z 0.7.10 i widoczności postaci z 0.7.12.
3. Później: wejście do komisariatów i ekran „Teraz” w menu.
