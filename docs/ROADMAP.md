# Co jeszcze można dodać

Bierzemy tylko pomysły z "Cops and Robbers V" (Sasinosoft). Zero kodu, grafik, tekstów i nazw (ich wiki ma licencję CC BY-NC-ND 4.0).

## Co ma pierwowzór

Skrót W = `https://github.com/Sasino97/gta-cnr-wiki/blob/main`. Wiki jest niedokończona, część stron to puste nagłówki, a dane mogą być nieaktualne.
O więzieniu i o tym, co gracze chwalą lub krytykują na tym serwerze, nic nie znaleźliśmy.

| Funkcja | Źródło | W planie? |
|---|---|---|
| Role: cywil, policjant, ratownik | W/basics/jobs.md | tak |
| Inne prace: mechanik, płatny zabójca, lekarz, dilerzy | W/basics/jobs.md | nie |
| Kurier | W/basics/jobs.md | tak |
| Gwiazdki (0-6) nad nickiem, gubienie przez dystans i czas | W/criminal/wanted-level.md | tak |
| Mandat za 1 gwiazdkę | W/criminal/wanted-level.md | tak |
| Długa lista przestępstw z widełkami gwiazdek | W/criminal/crimes.md | tak, 8 podstawowych i nieopłacony mandat |
| Areszt | W/criminal/wanted-level.md | tak |
| Przeszukanie, łapówka dla policjanta | W/copguide/menubribes.md | nie |
| Zgłoszenia dla policji, XP za dojazd | W/copguide/responding.md | częściowo (`cnr:alarm`) |
| Napad: łup rośnie z zastraszaniem, wspólnik otwiera sejf | W/criminal/robbery.md | tak, bez sejfu |
| Sprzedaż i złomowanie kradzionych aut, poszukiwane auto dnia | W/criminal/exporting.md | tak: jedno poszukiwane auto naraz |
| Nagroda za głowę | W/criminal/bounties.md | tak, od 6 gwiazdek |
| Ekipy (własne radio, znaczniki na mapie) | W/basics/parties.md | tak: czat, znaczniki, część XP, wspólny napad |
| Lista do zemsty | W/criminal/revenge.md | nie |
| Śmierć: wezwanie ratownika lub szpital za opłatą | W/basics/death.md | tak |
| Strefy walki z premiami | W/basics/redzones.md | nie |
| Poziomy odblokowują prace, auta, broń | W/basics/levels.md | tak: auta, broń, stroje, miejsca na auta, premia |
| Wypłaty, bank, długi | W/basics/money.md | gotówka i bank tak, reszta nie |
| Telefon, nieruchomości (garaże, magazyny) | W/faq.md, W/index.md | nie |
| Wyzwania dzienne, osiągnięcia | https://discord.do/cops-and-robbers-v/ (tylko streszczenie wyszukiwarki) | są oba, także ranking tygodnia |

## Co dodać dalej

Kolejność w tabelach: najpierw to, co daje najwięcej przy najmniejszej pracy.
Rozmiar: S = mała zmiana w istniejących plikach, M = nowy moduł, L = duża rzecz z nową tabelą i GUI.
To nasze pomysły, a wszystko, co dotyczy natyw GTA IV i HappinessMP, jest **do sprawdzenia w grze**.

### 1. Najpierw: po pierwszym teście w grze

| Co | Rozmiar | Po co |
|---|---|---|
| Sprawdzić obronę sprzedawcy (`/testclerk` we dwóch) i wejście na TBoGT z niedostępnym modelem | S | wdrożone, do sprawdzenia strzelanie z miejsca, brak broni na ziemi i model zapasowy |
| Sprawdzić miejsca w grze narzędziem admina (`Config.dev`, `/place N`, `next`, `prev`, `set`, `off`, `list`), przenieść poprawki z logu do `Config.places` | S | pozycje są z plików mapy gry, do sprawdzenia, które drzwi są otwarte w multi |
| Osobne więzienie i szpital (`Config.jail`, `Config.hospital`) | S | teraz oba są w bazie; kandydaci są w komentarzach configu |
| Numery kolorów nicków i znaczników (`/colour N`) | S | kolory gwiazdek są zgadnięte |
| Ustawić ceny i nagrody po kilku godzinach gry | S | nikt jeszcze nie grał tymi liczbami |

### 2. Przed otwarciem serwera dla ludzi

| Co | Rozmiar | Po co |
|---|---|---|
| Tryb obserwowania gracza dla admina | M | widać, kto oszukuje; wyrzucanie, bany i reset hasła już są |
| **Gotowe** – kopia `cnr.db` raz dziennie | S | jedna awaria dysku kasuje postęp wszystkich |
| **Gotowe** – dziennik dużych wpłat, nagród i wydatków | S | widać oszustów, a pozycję gracza da się podrobić |
| `dev = false`, `secret`, `listingkey` | S | opis w README |

### 3. Nowa zabawa

| Co | Rozmiar | Jak | Ryzyko |
|---|---|---|---|
| Gorąca dzielnica | S | co pewien czas jedna okolica płaci więcej; nowy rodzaj w `cnr:event` | rysowanie obszaru na radarze |
| **Do testu w grze** – redzone | M | bez policji strefa walk cywilów: kasa, serie, lider, `/redzone` | koło, wstawanie przy brzegu, farmienie kontami |
| **Gotowe** – gorąca dzielnica | S | `/hot`, premia przy rozliczeniu napadu | sprawdzić koło na radarze |
| **Do testu w grze** – zaginiona walizka | M | `/case`, zdarzenie z coraz mniejszym kołem na radarze | koła na radarze; lista miejsc jest jawna w kliencie |
| Osiągnięcia | S | "100 napadów", "50 aresztów"; liczniki obok `CnR.did` | brak |
| Rankingi tygodnia w menu | S | najwięcej zarobił, aresztował, uratował | kasa z farmienia psuje ranking |
| **Gotowe** – transport krwi i poszukiwanie świadka | S | `/blood` (medyk) i `/witness` (policja), etapy pilnuje serwer | sprawdzić czas dostawy i miejsca w grze |
| Taksówka | S | nowy rodzaj w `Config.jobs`, pasażer przez `CnR.npcAt` | pasażer musi umieć wsiąść |
| Wypłata co 15 minut dla policji i medyków | S | daje powód, by grać rolą służbową | nie płacić stojącym (jest już `police.afk`) |
| **Do testu w grze** – reżyser zdarzeń, król wzgórza, obława | M | `/events`, `/hill`, `/manhunt`; zdarzenia dobierane do tego, kto jest online | przerwa, promień, kwoty; koło i znacznik uciekającego |
| **Gotowe** – radio policji | S | `/radio` i `/backup` ze znacznikiem | brak |
| **Do testu w grze** – lokalne patrole policji | L | pościg przy braku graczy na służbie, `/testbots N` | jazda, obrażenia, widoczność u drugiego gracza i sprzątanie po rozłączeniu |
| Paliwo i tuning aut | M | kolory już są; warsztat jako nowe menu | natywy tuningu |
| Mechanik | M | czwarta rola, naprawia auta graczom za opłatą | potrzebuje ludzi na serwerze |
| **Gotowe** – skok na bank w ekipie | M | `/heist`, sejf, podział łupu i dostawa do doków | sprawdzić zasięg sejfu i czas dojazdu |
| **Do testu w grze** – wyścigi uliczne | M | `/race`, start i punkty z `Config.places`, wpisowe i pula, czasówka solo | czy da się przejechać między miejscami; sfałszowana pozycja |
| **Do testu w grze** – przemyt na czas | S | `/smuggle`, dwa etapy z terminem, gwiazdki po odbiorze | czy terminy i płace są sensowne |
| **Do testu w grze** – fale bandytów | M | `/waves` i zdarzenie reżysera, 5 fal, płaca za przeżyty czas | spawn i celność bandytów, płace |
| **Do testu w grze** – podwójne uderzenie | S | premia dla dwóch z ekipy za różne napady naraz | czy 25% i 15 min przerwy wystarczą |
| **Gotowe** – czarny rynek | S | `/blackmarket` raz dziennie, tańsza broń u wędrownego handlarza | sprawdzić miejsca w grze |
| Meta z garażem | L | kryjówka kupowana za kasę z gry, bezpieczny łup, więcej aut | wnętrza i ich synchronizacja |
| Gangi | L | stała ekipa z nazwą, kasą i terenem | potrzebuje wielu graczy |

Osiągnięcia, gorąca dzielnica, czarny rynek, skok na bank i patrole botów są gotowe i czekają na sprawdzenie w grze.
Okradanie graczy i płatny zabójca dopiero wtedy, gdy na serwerze są stali gracze.

### 4. Technika, gdy zrobi się tłoczno

- Zapytania do bazy w wersjach Async (dziś każdy zapis zatrzymuje na chwilę serwer).
- Czyszczenie starych wierszy `daily`.
- Limity nagród za pary graczy zapisywać w bazie (dziś kasuje je restart serwera).

### Jak dodawać

Prawie wszystko zaczyna się w `resources/cnr/shared/config.lua`: nowe auto, broń, strój, sklep czy wyzwanie to jedna linia (plus nazwa w `shared/text_*.lua`).
Nowy plik trzeba wpisać do `meta.xml`. Nowe zdarzenie najpierw opisać w `docs/CONTRACT.md`. Po zmianie uruchomić `python tests/run.py`.

## Czego nie robić

- **Płatnego członkostwa i płatnych żetonów** (pierwowzór je ma, W/faq.md): zasady HappinessMP zabraniają płatnego dostępu.
- **Skrzynek i losowych nagród za pieniądze:** zakazane przez zasady; dotyczy też "losowania" kupowanego pośrednio.
- **Prawdziwych marek i logotypów** (sklepy, auta, telefony) ani nazw z pierwowzoru: zasady i cudza własność.
- **Zbierania danych po cichu:** gracz musi wiedzieć, że zapisujemy RockstarID, nick, skrót hasła, postęp i daty. Każdą nową daną (np. statystyki wyzwań) dopisać do tej informacji.
- **Długiej listy przestępstw wykrywanych u klienta, listy zemsty i wysokich progów poziomu na role:** zgłoszenia można sfałszować, zemsta wymaga aktywnej administracji, a progi na pustym serwerze zostawią go bez policji.
