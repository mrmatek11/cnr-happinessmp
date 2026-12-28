# Plan

Zasada: jedna rzecz na raz, potem sprawdzenie w grze. Nowe zabawy dopiero, gdy podstawy działają.

## Kolejność

1. **Markery.** Ustalić w grze, które są złe (numer przez `/place next`), poprawić pozycje przez `/place set` i przenieść je do `shared/config.lua`. Ikony na mapie tylko dla miejsc, do których warto jechać.
2. **Interfejs zamiast komend.** Zrobione: powiadomienia, zakładka Rozrywka, czarny rynek, skok na sejf i wsparcie pod przyciskami, teksty wskazują klawisz albo zakładkę. Ranking, lista redzone i trwające zdarzenie też są w zakładce Rozrywka, a powtórzone powiadomienia usunięte.
3. **Spokojniejszy start.** Zrobione, do sprawdzenia w grze: start, baza, szpital i więzienie są na parkingu na południu Algonquin, a auto przywołane w bazie staje na wolnym miejscu. Sprawdzić wysokość, ogrodzenia i wyjazd. Zapasowe miejsca: Colony Island (503.0, 30.4, 9.5) i Lancet (187.4, 163.7, 13.9).
4. **Bitwy cywilów o sklepy.** Zrobione, do sprawdzenia w grze: czy koło 25 m przy drzwiach starcza na walkę, czy w środku nie ma gwiazdek i czy przychodzi udział z napadu. Biorą udział tylko miejsca na zewnątrz (ubrania, salony, lakiernia, sklepy z bronią).
5. **Wyścigi.** Zrobione: szybkie auto nie omija punktów, nagroda reżysera wymaga dwóch na mecie z różnych IP, stojący zawodnik nie blokuje wypłaty. Potem stałe trasy z rekordami.

## Co przyciągnie graczy

Najwięcej tracimy na pustym serwerze i na nowych, którzy nie wiedzą, co robić. Kolejność według tego, ile daje w stosunku do pracy. Jedna rzecz na raz, po sprawdzeniu w grze.

1. **Pierwsze kroki.** Nowe konto dostaje trzy krótkie zadania pod przyciskami: przywołaj auto, zrób kurs, okradnij sklep. Każde płaci, a po trzecim jest większa nagroda. Oprzeć na wyzwaniach dnia (`server/progress.lua`), raz na konto.
2. **Godzina zdarzeń.** Codziennie o stałej porze (na przykład 20:00) przez godzinę zdarzenia idą częściej i lepiej płacą. Godzina widoczna w Rozrywce i w opisie serwera, żeby ludzie wchodzili naraz. Oprzeć na reżyserze (`server/director.lua`).
3. **Rekordy wyścigów.** Kilka stałych tras, najlepszy czas i nick rekordzisty w menu. Działa też, gdy ktoś gra sam.
4. **Tytuł za wygrany tydzień.** Pierwszy w rankingu tygodnia ma przez następny tydzień tytuł przy nicku. Ranking już jest.
5. **Fale bandytów dla ekipy.** Wspólna walka i podział nagrody, dla znajomych, którzy nie chcą walczyć ze sobą.
6. **Własne miejsca na mapie.** Tor albo arena z obiektów, które gra już ma: `CreateObject`, `SetObjectRotation`, `FreezeObjectPosition`, układ w configu, każdy klient stawia je u siebie blisko gracza. Gracze nic nie pobierają. Zacząć od jednego miejsca i sprawdzić kolizje we dwóch. Nowe modele 3D przez addony dopiero potem: wymagają programu 3D i pobierania przed wejściem.

Bez nagród za zapraszanie: łatwo je farmić drugim kontem.

## Przegląd skryptu

Każdą część czytamy w całości. Wynik to lista błędów z plikiem, linią i sposobem odtworzenia. Najpierw poprawki błędów, potem uproszczenia.

| Część | Na co patrzeć |
|---|---|
| Pieniądze i XP | podwójna wypłata, farmienie drugim kontem, utrata łupu |
| Zdarzenia od klienta | brak sprawdzenia roli, odległości, przerwy lub zakresu |
| Stan gracza | śmierć, areszt, wyjście i zmiana roli w trakcie każdej aktywności |
| Reżyser i aktywności | dwie rzeczy naraz, zdarzenie bez końca, pusty serwer |
| Klient | pozostawione postacie, auta i znaczniki; pętle liczone co klatkę |
| Interfejs i teksty | komendy bez przycisku, przestarzałe wskazówki, brak tłumaczenia |
| Baza | zapytania w pętlach, zapis przy wyjściu, zgodność starych danych |

## Później

Jeszcze jeden skok (mnożnik za kolejne napady), noc klubowa, wyścig w gubieniu gwiazdek, kierowca do ucieczki, spadochron.

Z dawnej listy pomysłów: taksówka jako nowe zadanie, wypłata co 15 minut dla policji i medyków (nie dla stojących), tuning aut, mechanik jako czwarta rola, meta z garażem, gangi. Trzy ostatnie dopiero przy stałych graczach. Gdy serwer zwolni: zapisy do bazy w wersjach Async i czyszczenie starych wierszy `daily`.

## Zanim wejdą inni

Wyłączyć `Config.dev`, otworzyć porty 9999 (TCP i UDP) i 9998 (UDP), wpisać klucz z portalu HappinessMP. Potem test na dwóch łączach. Admin mógłby też obserwować gracza (jeszcze nie ma).

## Jak dodawać

Prawie wszystko zaczyna się w `resources/cnr/shared/config.lua`: nowe auto, broń, strój, sklep czy wyzwanie to jedna linia (plus nazwa w `shared/text_*.lua`).
Nowy plik trzeba wpisać do `meta.xml`. Nowe zdarzenie najpierw opisać w `docs/CONTRACT.md`. Po zmianie uruchomić `python tests/run.py`.

## Czego nie robić

- **Płatnego członkostwa i płatnych żetonów** (pierwowzór je ma): zasady HappinessMP zabraniają płatnego dostępu.
- **Skrzynek i losowych nagród za pieniądze:** zakazane przez zasady; dotyczy też "losowania" kupowanego pośrednio.
- **Prawdziwych marek i logotypów** (sklepy, auta, telefony) ani nazw z pierwowzoru: zasady i cudza własność.
- **Zbierania danych po cichu:** gracz musi wiedzieć, że zapisujemy RockstarID, nick, skrót hasła, postęp i daty. Każdą nową daną (np. statystyki wyzwań) dopisać do tej informacji.
- **Długiej listy przestępstw wykrywanych u klienta, listy zemsty i wysokich progów poziomu na role:** zgłoszenia można sfałszować, zemsta wymaga aktywnej administracji, a progi na pustym serwerze zostawią go bez policji.
