# Ekonomia i balans

Wartości bazowe pochodzą z [config.lua](../resources/cnr/shared/config.lua). [Pełny katalog](DANE-TRYBU.md) zawiera ceny modeli, strojów i broni oraz kwoty napadów dla każdego miejsca. Bank startowy wynosi $500.

W 0.7.10 cywil płaci za broń z jednym kompletem. Następny komplet kosztuje 10% ceny broni, na czarnym rynku dodatkowo obowiązuje mnożnik 0,75. Limit wynosi dwa komplety. Gdy mieści się tylko część, cena maleje proporcjonalnie. Każdy etap zaokrąglamy w dół. Przykładowo pistolet kosztuje $600, 120 nabojów kosztuje $60 ($45 u handlarza), a ostatnie 60 miejsc kosztuje $30 ($22 u handlarza). Pełny zapas, drugi kij lub nóż oznaczają odmowę bez opłaty. Mołotow i bomba rurowa podlegają zasadom amunicji. NIESPRAWDZONE w grze.

| Aktywność | Podstawa | Warunek |
|---|---|---|
| Pierwsze kroki | $300, $300, $400 i $1000 za komplet | raz na konto, łącznie 200 XP |
| Ciężarówka (NIESPRAWDZONE) | $200 + $600/km, 5 + 20 XP/km | żywność +0%, elektronika +5%, ekspres +8%, paliwo +10%, seria +4% za każdy kolejny kurs, najwyżej +20%, potem potrącenie za szkody |
| Patrol, pacjent, awaria | $50 + $220/km, 5 + 20 XP/km | odległość w linii prostej, między startami 60 s |
| Napad na sklep | $300–500 do ręki za 30 s | łup narasta w czasie, wspólnicy dają +25% za wspólny czas |
| Bank w zdarzeniu | $4000–7000 za 60 s | oddzielny skok ekipy przez `/heist` ma premię $750 za dostawę |
| Seria napadów | +15% łupu i XP za każdy poprzedni, najwyżej +75% | 10 min na następny, wpłata w banku kończy serię |
| Taksówka | $60 + $280/km, 8 + 22 XP/km | +10% za każdy kolejny kurs do +50%, napiwek 25% za tempo |
| Przechodzień | $40–120 do ręki i 5 XP | co 45 s, co najmniej 60 m dalej, 1 gwiazdka |
| Skrytki dnia | 8 po $150 i 15 XP, komplet $1000 i 150 XP | raz na konto i dzień |
| Drift | $0,05 za punkt, do $250 na combo, XP to 10% kwoty | od 250 pkt, wypłata co 10 s, do $1500 na godzinę na konto |
| Zlot w Alderney (NIESPRAWDZONE w grze) | $250 do banku, bez XP | 4 min od pierwszego zgłoszenia, jeden zwycięzca z głosem, min. 3 różne IP wśród obecnych wystawców i ważnych głosujących. Przerwa konta 15 min, para z głosującym o najniższym ID 10 min, obowiązuje też rewardCooldown |
| Konkurs driftu | $1200 i 120 XP dla najlepszego combo | 4 min, wynik musi mieć dwóch niepowiązanych graczy |
| Aktywna gra | $300 i 40 XP co 15 min, policja i medyk o połowę więcej | liczą się minuty w ruchu |
| Aktywna gra | $300 i 40 XP co 15 min, policja, medyk i mechanik o połowę więcej | liczą się minuty w ruchu |
| Eksport | $1500 i 60 XP | cel w dokach, łup do ręki |
| Przemyt | $300 + $400/km i do $800 premii | odstęp 10 min, wymagany termin |
| Reanimacja | $200 i 40 XP | od 5 s i po potwierdzeniu wstania |
| Naprawa auta gracza | $150 i 30 XP, płaci serwer | od 5 s po uszkodzeniu, przerwa 10 min dla pary, 30 s dla zarabiającego |
| Areszt | $150 × 1,5 = $225 i 40 XP za potwierdzoną gwiazdkę | 30 s przerwy dla zarabiającego, wspólne okno pary 10 min |
| Śmierć poszukiwanego bez udziału gracza | połowa pieniędzy i XP za areszt | najbliższy żywy policjant do 100 m, ten sam limit pary |
| Wyścig graczy | wpisowe $200, pula 100%, 70/30 lub 60/30/10 | odpowiednio 2, 3 lub co najmniej 4 na starcie |
| Wyścig solo | zwrot wpisowego i $150 za ukończenie | nagroda co 10 min, otwarcie wyścigu co 5 min |
| Wyścig serwera | pula $1000 przed mnożnikami | dwóch na mecie z różnych IP, inaczej limit solo |
| Fale | $40, $60, $80, $100, $140 | po przetrwaniu kolejnych fal i ruchu w kole |
| Bitwa o sklep | $1500 i 80 XP oraz 10% cudzego łupu | co najmniej 60 punktów, przez 10 min do $1000 udziału |
| Teren gangu | $75 co 10 min do banku gangu | za każdy teren, gdy ktoś z gangu gra; założenie gangu kosztuje $5000 |
| Redzone | $150 i 15 XP | różne IP, limit pary i premie za serię |
| Obława | $2000 za ucieczkę, $800 za zatrzymanie | co najmniej trzech aktywnych graczy |

Mandat kosztuje $150. Do upływu 15 s można zapłacić z banku i gotówki razem. Gdy brakuje choćby dolara, mandat zostaje bez potrącenia. Po terminie dochodzi gwiazdka.

Szpital pobiera raz 2% sumy banku i zachowanej gotówki, zaokrąglone w dół do dolara, najwyżej $2000. Najpierw płacisz z banku. Łup pozostawiony na ziemi nie wchodzi do rachunku. Przy $0, $100 i $150 000 zapłacisz odpowiednio $0, $2 i $2000. Pomoc medyka i odrodzenie na zasadach redzone pozostają darmowe.

Naprawa kosztuje $250. Zestaw naprawczy w warsztacie kosztuje $300 (najwyżej 2 w ekwipunku) i podnosi stan przywołanego auta z garażu do 60%; pełną naprawę robi mechanik albo warsztat. W warsztacie lakier kosztuje $400, połysk $150, malowanie $500, dodatki $200, a zgubienie policji dodatkowo $500 za gwiazdkę (do 3, raz na 10 min). Za sprzedaż auta wraca połowa ceny zaokrąglona w dół. Garaż ma jedno miejsce na starcie i kolejne co trzy poziomy. Parkowanie nic nie kosztuje.

Ubezpieczalnia w M → Moje auta naprawia zniszczone zwykłe auto (stan 0 albo poniżej 10% pełnego, `Config.carHealth.wreckBelow`) do pełna za 10% ceny auta, najmniej $200 i najwięcej $2000 (`Config.carHealth.insuranceRate`, `insuranceMin`, `insuranceMax`). Przykładowo Blista $250, Faggio $200, drogie auto $2000. Ciężarówki nadal odzyskuje się u dyspozytora za `recovery` ze swojej ceny. Zniszczone zwykłe auto bez opłaty można wezwać: przyjeżdża z `Config.carHealth.limp` (NIESPRAWDZONE w grze). Mechanik i warsztat naprawiają zapisany stan właściwego auta.

## Powtarzanie aresztu

Pierwsza wypłata otwiera okno dla obu kont, także po zmianie ról lub ponownym wejściu. Pieniądze i XP maleją razem. Przy sześciu potwierdzonych gwiazdkach bez premii kolejne wypłaty to $1350, $675, $337 i $337 oraz 240, 120, 60 i 60 XP. Potem do końca okna para dostaje zero. Zabicie przez gracza zachowuje dotychczasową blokadę wspólną z aresztem. Swoja ekipa i niepotwierdzone gwiazdki nie dają wypłaty.

Bez ograniczenia liczby ćwiartek jeden policjant przy przerwie 30 s mógłby dostać w sześciu oknach 6 × ($1350 + $675 + 18 × $337) = $48 546. Przy czterech wypłatach na parę to najwyżej 6 × $2699 = **$16 194 w godzinę od pierwszej wypłaty**, nawet gdy zdobycie gwiazdek nic nie kosztuje. Zmiana ról nie zwiększa limitu. Dla porównania dwie osoby wykonujące po 30 zwykłych zadań po 1 km dostaną 2 × 30 × $270 = **$16 200**. Przy dwóch taksówkach i takim samym tempie wychodzi $20 400 bez serii i napiwków. Zakładamy dwie minuty na kurs, bez premii dnia, poziomu, gangu, awansów i wyzwań. To model do sprawdzenia w grze. Wolniejsze kursy mogą dać mniej.

## Nowe auta w salonie

Cywil z pustym garażem może raz na konto odebrać Chavosa, Blistę lub Faggio za $0. Odbiór zajmuje zwykłe miejsce i wyklucza sprzedaż tego egzemplarza. Ceny dotyczą zwykłych zakupów.

| Model | Grupa | Poziom | Cena | Źródło |
|---|---|---:|---:|---|
| Dundreary Admiral (ADMIRAL) | cars | 5 | $8200 | GTA IV |
| Dinka Chavos (CHAVOS) | cars | 1 | $2300 | GTA IV |
| Imponte DF8-90 (DF8) | cars | 8 | $18500 | GTA IV |
| Karin Dilettante (DILETTANTE) | cars | 6 | $11500 | GTA IV |
| Albany Emperor (EMPEROR) | cars | 2 | $3100 | GTA IV |
| Albany Esperanto (ESPERANTO) | cars | 2 | $2800 | GTA IV |
| Bravado Feroci (FEROCI) | cars | 7 | $15500 | GTA IV |
| Dinka Hakumai (HAKUMAI) | cars | 5 | $9800 | GTA IV |
| Vulcar Ingot (INGOT) | cars | 2 | $3900 | GTA IV |
| Karin Intruder (INTRUDER) | cars | 8 | $17500 | GTA IV |
| Emperor Lokus (LOKUS) | cars | 7 | $16300 | GTA IV |
| Willard Marbella (MARBELLA) | cars | 1 | $1600 | GTA IV |
| Declasse Merit (MERIT) | cars | 6 | $12500 | GTA IV |
| Übermacht Oracle (ORACLE) | cars | 12 | $36000 | GTA IV |
| Dinka Perennial (PERENNIAL) | cars | 4 | $6200 | GTA IV |
| Annis Pinnacle (PINNACLE) | cars | 9 | $21500 | GTA IV |
| Schyster PMP 600 (PMP600) | cars | 11 | $32500 | GTA IV |
| Declasse Premier (PREMIER) | cars | 5 | $8700 | GTA IV |
| Albany Presidente (PRES) | cars | 13 | $41000 | GTA IV |
| Albany Primo (PRIMO) | cars | 3 | $4600 | GTA IV |
| Benefactor Schafter (SCHAFTER) | cars | 14 | $46500 | GTA IV |
| Willard Solair (SOLAIR) | cars | 3 | $5400 | GTA IV |
| Zirconium Stratum (STRATUM) | cars | 6 | $13200 | GTA IV |
| Vapid Uranus (URANUS) | cars | 4 | $7500 | GTA IV |
| Maibatsu Vincent (VINCENT) | cars | 7 | $14200 | GTA IV |
| Dundreary Virgo (VIRGO) | cars | 4 | $6800 | GTA IV |
| Albany Washington (WASHINGTON) | cars | 10 | $24500 | GTA IV |
| Willard (WILLARD) | cars | 2 | $3400 | GTA IV |
| Willard Faction (FACTION) | cars | 6 | $10800 | GTA IV |
| Vapid Fortune (FORTUNE) | cars | 5 | $9000 | GTA IV |
| Benefactor Schafter (SCHAFTER2) | cars | 15 | $54000 | TBoGT |
| Enus Super Drop Diamond (SUPERD2) | cars | 29 | $210000 | TBoGT |
| Emperor Habanero (HABANERO) | suv | 6 | $14500 | GTA IV |
| Vapid Minivan (MINIVAN) | suv | 5 | $8500 | GTA IV |
| Declasse Moonbeam (MOONBEAM) | suv | 3 | $5200 | GTA IV |
| Declasse Rancher (RANCHER) | suv | 7 | $16500 | GTA IV |
| Vapid Bobcat (BOBCAT) | suv | 5 | $9800 | GTA IV |
| Albany Cavalcade FXT (FXT) | suv | 10 | $29000 | GTA IV |
| Vapid Contender (E109) | suv | 11 | $33000 | GTA IV |
| Karin Asterope (ASTEROPE) | cars | 5 | $9000 | cnr_auta2 |
| Benefactor Glendale (GLENDALE) | cars | 7 | $14000 | cnr_auta2 |
| Benefactor Schwartzer (SCHWARZER) | cars | 14 | $48000 | cnr_auta2 |
| Obey 9F (NINEF) | sport | 28 | $280000 | cnr_auta2 |
| Grotti Carbonizzare (CARBONIZZARE) | sport | 29 | $420000 | cnr_auta2 |
| Dewbauchee JB 700 (JB700) | sport | 30 | $600000 | cnr_auta2 |
| Typhoon (TYPHOON) | sport | 30 | $1000000 | cnr_auta2 |

## Jak mierzyć tempo

Poziom n wymaga łącznie `50 × n × (n − 1)` XP. Awans daje `$100 × nowy poziom`. Aktywności korzystające z `CnR.bonus` mnożą nagrodę przez premię dnia i doliczają 1% za każdy poziom powyżej pierwszego. Gang dodaje 1% za każdy swój poziom powyżej pierwszego, najwyżej 9%. Zdarzenia korzystające z `CnR.crowd` mają +3% za każdą aktywną osobę powyżej czterech, maksymalnie +30%, a od 20.00 do 21.00 mnożnik ×1,5.

Przykład bez premii, awansów i wyzwań. Kurs na 1 km daje $270. Przy zwykłym zakupie do Faggio za $800 brakuje na starcie $300, więc wystarczą dwa takie kursy. Przy aktywnych Pierwszych krokach już samo przywołanie auta służbowego może dać brakujące $300. Zapisz czas do pierwszego zakupu, sumę wpłat i straty po 30 minutach osobno na nowym i rozwiniętym koncie. Czas przejazdów wymaga pomiaru w grze.
Przykład bez premii, awansów i wyzwań. Kurs na 1 km daje $270. Do Faggio za $800 brakuje na starcie $300, więc wystarczą dwa takie kursy. Przy aktywnych Pierwszych krokach już samo przywołanie auta służbowego może dać brakujące $300. Zapisz czas do pierwszego zakupu, sumę wpłat i straty po 30 minutach osobno na nowym i rozwiniętym koncie. Czas przejazdów wymaga pomiaru w grze.

## Zapis nagród za postęp

Od 0.7.26 ostatni krok wyzwania, pierwszych kroków lub progu osiągnięcia jest zapisywany w jednej transakcji z odpowiednią nagrodą. Obejmuje ona też ewentualną premię za komplet i awans. Gracz widzi komunikat sukcesu po zatwierdzeniu transakcji. Po odmowie zapisu trzeba powtórzyć akcję, zanim wyzwanie wygaśnie. Poszczególne osiągnięcia, zadania oraz wynik tygodniowy są niezależne. Zmiana nie wyrównuje wcześniejszych brakujących wypłat.
