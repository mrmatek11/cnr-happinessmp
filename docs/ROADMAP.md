# Plan po etapie 6

Bierzemy tylko pomysły z "Cops and Robbers V" (Sasinosoft). Zero kodu, grafik, tekstów i nazw (ich wiki ma licencję CC BY-NC-ND 4.0).

## Co ma pierwowzór

Skrót W = `https://github.com/Sasino97/gta-cnr-wiki/blob/main`. Wiki jest niedokończona, część stron to puste nagłówki, a dane mogą być nieaktualne.
O więzieniu i o tym, co gracze chwalą lub krytykują na tym serwerze, nic nie znaleźliśmy.

| Funkcja | Źródło | W planie? |
|---|---|---|
| Role: cywil, policjant, ratownik | W/basics/jobs.md | tak |
| Inne prace: mechanik, płatny zabójca, lekarz, dilerzy | W/basics/jobs.md | nie |
| Kurier | W/basics/jobs.md | tak |
| Gwiazdki (0-5), gubienie przez dystans i czas | W/criminal/wanted-level.md | tak (0-6); dystans: nie |
| Mandat za 1 gwiazdkę | W/criminal/wanted-level.md | nie |
| Długa lista przestępstw z widełkami gwiazdek | W/criminal/crimes.md | częściowo (`cnr:crime:report`) |
| Areszt | W/criminal/wanted-level.md | tak |
| Przeszukanie, łapówka dla policjanta | W/copguide/menubribes.md | nie |
| Zgłoszenia dla policji, XP za dojazd | W/copguide/responding.md | częściowo (`cnr:alarm`) |
| Napad: łup rośnie z zastraszaniem, wspólnik otwiera sejf | W/criminal/robbery.md | napad tak, reszta nie |
| Sprzedaż i złomowanie kradzionych aut, poszukiwane auto dnia | W/criminal/exporting.md | nie |
| Nagroda za głowę | W/criminal/bounties.md | nie |
| Ekipy (własne radio, znaczniki na mapie) | W/basics/parties.md | nie |
| Lista do zemsty | W/criminal/revenge.md | nie |
| Śmierć: wezwanie ratownika lub szpital za opłatą | W/basics/death.md | tak |
| Strefy walki z premiami | W/basics/redzones.md | nie |
| Poziomy odblokowują prace, auta, broń | W/basics/levels.md | częściowo (poziom przy autach) |
| Wypłaty, bank, długi | W/basics/money.md | nie |
| Telefon, nieruchomości (garaże, magazyny) | W/faq.md, W/index.md | nie |
| Wyzwania dzienne, osiągnięcia | https://discord.do/cops-and-robbers-v/ (tylko streszczenie wyszukiwarki) | nie |

## Co dodać po etapie 6

Kolejność: zabawa do nakładu, przy 1-5 graczach. To nasze wnioski, nie obietnice pierwowzoru.
Rozmiar: S to około dzień, M kilka dni. Wszystko, co dotyczy natywów GTA IV i HappinessMP: **do sprawdzenia**.

1. **Napad z rosnącym łupem (S).** Gracz sam decyduje: uciec teraz z mniejszą kwotą albo stać dłużej, aż dojedzie policja. Daje napięcie także solo.
   Serwer: liczy czas i łup, nowe `cnr:rob:leave`. Ryzyko: celowanie w sprzedawcę i NPC za ladą (do sprawdzenia); na start wystarczy obecność w strefie.
2. **Wyzwania dzienne (S).** Np. "3 kursy kurierskie", "2 udane ucieczki"; stała nagroda, bez losowania nagród. Daje powód do powrotu na pusty serwer.
   Serwer: liczniki w bazie przy istniejących nagrodach, `cnr:challenge`. Ryzyko: sfałszowane pozycje dają się farmić; potrzebne limity.
3. **Zlecenia patrolowe dla samotnego policjanta (S).** Gdy nie ma poszukiwanych, serwer wysyła fikcyjny alarm: dojedź na czas, dostań XP. Policjant ma co robić bez przeciwnika.
   Serwer: rozszerzenie `cnr:job`, limit czasu i odległość. Ryzyko: bez NPC to tylko punkt na mapie; tworzenie i synchronizacja pedów do sprawdzenia.
4. **Gubienie gwiazdek przez ucieczkę (S).** Gwiazdki schodzą dopiero daleko od miejsca przestępstwa i od policji, więc ucieczka jest grą, a nie czekaniem.
   Serwer: miejsce przestępstwa i pozycje graczy z `cnr:pos`. Ryzyko: fałszywa pozycja; działa tylko limit prędkości z kontraktu.
5. **Dziupla: kradzione auta na sprzedaż (M).** Gracz kradnie auto z ulicy i dowozi je do portu; jedno "poszukiwane auto dnia" płaci więcej. Świetne solo, świetniejsze z pościgiem.
   Serwer: losuje cel i cenę, nowe `cnr:export:start/end`, minimalny czas. Ryzyko: serwer nie zna modelu ani stanu auta, klient może go udać; wybrane modele muszą pojawiać się na ulicach.
6. **Ekipa (S).** `/ekipa`, wspólne znaczniki i podział łupu z napadu. Z 2-5 graczami to główny powód, by zaprosić znajomych.
   Serwer: skład ekipy, `cnr:party:*`, pozycje członków. Ryzyko: odświeżanie znaczników gracza poza zasięgiem streamingu (do sprawdzenia).
7. **Gorąca dzielnica (S).** Co pewien czas jedna okolica płaci więcej za napady i kursy, a policja widzi ją na mapie. Ściąga kilku graczy w jedno miejsce, bez przymusu walki.
   Serwer: nowy rodzaj w `cnr:event`. Ryzyko: rysowanie obszaru na radarze (do sprawdzenia).
8. **Mandat i łapówka (S).** Za 1 gwiazdkę policjant wystawia mandat: płacisz albo dostajesz drugą. Więcej rozmów, mniej samych pościgów. Wymaga 2 graczy.
   Serwer: kwoty z configu, `cnr:ticket:*`. Ryzyko: czytelne okienko wyboru w UI HappinessMP (do sprawdzenia); zmowa dwóch kont.
9. **Nagroda za najbardziej poszukiwanych (M).** Przy 5-6 gwiazdkach rośnie premia za areszt. Tylko areszt, bez płacenia za zabójstwo.
   Serwer: kwota rosnąca z przestępstwami, pole w `cnr:wanted`. Ryzyko: farmienie ze znajomym; limit czasowy na parę graczy.
10. **Meta z garażem (L).** Kupowana za kasę z gry kryjówka: zabezpiecza łup i przechowuje auta. Daje długi cel.
    Serwer: nowa tabela, własność, `cnr:home:*`. Ryzyko: wnętrza i ich synchronizacja w GTA IV (do sprawdzenia).

## Czego nie robić

- **Płatnego członkostwa i płatnych żetonów** (pierwowzór je ma, W/faq.md): zasady HappinessMP zabraniają płatnego dostępu.
- **Skrzynek i losowych nagród za pieniądze:** zakazane przez zasady; dotyczy też "losowania" kupowanego pośrednio.
- **Prawdziwych marek i logotypów** (sklepy, auta, telefony) ani nazw z pierwowzoru: zasady i cudza własność.
- **Zbierania danych po cichu:** gracz musi wiedzieć, że zapisujemy RockstarID, nick, skrót PIN-u, postęp i daty. Każdą nową daną (np. statystyki wyzwań) dopisać do tej informacji.
- **Długiej listy przestępstw wykrywanych u klienta, listy zemsty i wysokich progów poziomu na role:** zgłoszenia można sfałszować, zemsta wymaga aktywnej administracji, a progi na pustym serwerze zostawią go bez policji.
