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

## Zanim wejdą inni

Wyłączyć `Config.dev`, otworzyć porty 9999 (TCP i UDP) i 9998 (UDP), wpisać klucz z portalu HappinessMP. Potem test na dwóch łączach.
