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
| Gwiazdki (0-5), gubienie przez dystans i czas | W/criminal/wanted-level.md | tak |
| Mandat za 1 gwiazdkę | W/criminal/wanted-level.md | tak |
| Długa lista przestępstw z widełkami gwiazdek | W/criminal/crimes.md | tak, 8 podstawowych i nieopłacony mandat |
| Areszt | W/criminal/wanted-level.md | tak |
| Przeszukanie, łapówka dla policjanta | W/copguide/menubribes.md | nie |
| Zgłoszenia dla policji, XP za dojazd | W/copguide/responding.md | częściowo (`cnr:alarm`) |
| Napad: łup rośnie z zastraszaniem, wspólnik otwiera sejf | W/criminal/robbery.md | tak, bez sejfu |
| Sprzedaż i złomowanie kradzionych aut, poszukiwane auto dnia | W/criminal/exporting.md | tak: jedno poszukiwane auto naraz |
| Nagroda za głowę | W/criminal/bounties.md | tak, od 5 gwiazdek |
| Ekipy (własne radio, znaczniki na mapie) | W/basics/parties.md | tak: czat, znaczniki, część XP, wspólny napad |
| Lista do zemsty | W/criminal/revenge.md | nie |
| Śmierć: wezwanie ratownika lub szpital za opłatą | W/basics/death.md | tak |
| Strefy walki z premiami | W/basics/redzones.md | nie |
| Poziomy odblokowują prace, auta, broń | W/basics/levels.md | tak: auta, broń, stroje, miejsca na auta, premia |
| Wypłaty, bank, długi | W/basics/money.md | gotówka i bank tak, reszta nie |
| Telefon, nieruchomości (garaże, magazyny) | W/faq.md, W/index.md | nie |
| Wyzwania dzienne, osiągnięcia | https://discord.do/cops-and-robbers-v/ (tylko streszczenie wyszukiwarki) | wyzwania tak, osiągnięcia nie |

## Co dodać po etapie 6

Kolejność: zabawa do nakładu, przy 1-5 graczach. To nasze wnioski, nie obietnice pierwowzoru.
Rozmiar: S to około dzień, M kilka dni. Wszystko, co dotyczy natywów GTA IV i HappinessMP: **do sprawdzenia**.

Zrobione: napad z rosnącym łupem i wspólnikiem, zgłoszenia dla samotnego policjanta (`/job`), gubienie gwiazdek przez ucieczkę, mandat, nagroda za głowę, eksport kradzionych aut, wyzwania dzienne, ekipy, GUI, ludzie w sklepach, salon, stroje, broń na koncie.

1. **Gorąca dzielnica (S).** Co pewien czas jedna okolica płaci więcej za napady i kursy, a policja widzi ją na mapie. Ściąga kilku graczy w jedno miejsce, bez przymusu walki.
   Serwer: nowy rodzaj w `cnr:event`. Ryzyko: rysowanie obszaru na radarze (do sprawdzenia).
2. **Meta z garażem (L).** Kupowana za kasę z gry kryjówka: zabezpiecza łup i przechowuje auta. Daje długi cel.
    Serwer: nowa tabela, własność, `cnr:home:*`. Ryzyko: wnętrza i ich synchronizacja w GTA IV (do sprawdzenia).
3. **Z planu "na później":** mechanik, okradanie graczy, płatny zabójca, wypłaty. Wymagają kilku graczy naraz, więc dopiero gdy serwer ma stałych graczy.

## Czego nie robić

- **Płatnego członkostwa i płatnych żetonów** (pierwowzór je ma, W/faq.md): zasady HappinessMP zabraniają płatnego dostępu.
- **Skrzynek i losowych nagród za pieniądze:** zakazane przez zasady; dotyczy też "losowania" kupowanego pośrednio.
- **Prawdziwych marek i logotypów** (sklepy, auta, telefony) ani nazw z pierwowzoru: zasady i cudza własność.
- **Zbierania danych po cichu:** gracz musi wiedzieć, że zapisujemy RockstarID, nick, skrót PIN-u, postęp i daty. Każdą nową daną (np. statystyki wyzwań) dopisać do tej informacji.
- **Długiej listy przestępstw wykrywanych u klienta, listy zemsty i wysokich progów poziomu na role:** zgłoszenia można sfałszować, zemsta wymaga aktywnej administracji, a progi na pustym serwerze zostawią go bez policji.
