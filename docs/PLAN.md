# Plan

Zasada: jedna rzecz na raz, potem sprawdzenie w grze. Nowe zabawy dopiero, gdy podstawy działają.

## Po 0.7.19

1. **Próba na Windows we dwie osoby.** Sprawdzić własne auto i radiowóz, pasażera w poprzednim aucie, pełny parking, zmianę roli i wrak. Oczekiwany wynik to jeden pojazd i jedno zaliczenie albo powód odmowy. Przy zniknięciu auta zachować log klienta po 2 s oraz serwera z tej samej próby.
2. **Odzyskiwanie danych.** Na kopii bazy sprawdzić restart serwera z zaległością i odtworzenie dziennej kopii. Kolejny krok to wspólny zapis zakończenia zadania i nagrody oraz obsługa braku odpowiedzi klienta bez tworzenia drugiego auta.
3. **Porządki.** Spiąć testy Lua, Pythona i WebUI w CI. Przejrzeć osobno obsługę pojazdów w pracy i na parkingach. Zmierzyć obciążenie przy kilku graczach przed zmianą częstotliwości aktualizacji.
4. **Rozgrywka.** Sprawdzić widoczność NPC i przeciwników u Triady, markery i zadania F7. Po stabilizacji wrócić do wnętrz komisariatów i ekranu „Teraz”.

## Kolejność

1. **Markery.** Ustalić w grze, które są złe (numer przez `/place next`), poprawić pozycje przez `/place set` i przenieść je do `shared/config.lua`. Ikony na mapie tylko dla miejsc, do których warto jechać.
2. **Interfejs zamiast komend.** Zrobione: powiadomienia, zakładka Rozrywka, czarny rynek, skok na sejf i wsparcie pod przyciskami, teksty wskazują klawisz albo zakładkę. Ranking, lista redzone i trwające zdarzenie też są w zakładce Rozrywka, a powtórzone powiadomienia usunięte.
3. **Spokojniejszy start.** Zrobione, do sprawdzenia w grze: start, baza, szpital i więzienie są na parkingu na południu Algonquin, a auto przywołane w bazie staje na wolnym miejscu. Sprawdzić wysokość, ogrodzenia i wyjazd. Zapasowe miejsca: Colony Island (503.0, 30.4, 9.5) i Lancet (187.4, 163.7, 13.9).
4. **Bitwy cywilów o sklepy.** Zrobione, do sprawdzenia w grze: czy koło 25 m przy drzwiach starcza na walkę, czy w środku nie ma gwiazdek i czy przychodzi udział z napadu. Biorą udział tylko miejsca na zewnątrz (ubrania, salony, lakiernia, sklepy z bronią).
5. **Wyścigi.** Zrobione: szybkie auto nie omija punktów, nagroda reżysera wymaga dwóch na mecie z różnych IP, stojący zawodnik nie blokuje wypłaty. Stałe trasy i rekordy są już w kodzie.

## Co przyciągnie graczy

Najwięcej tracimy na pustym serwerze i na nowych, którzy nie wiedzą, co robić. Kolejność według tego, ile daje w stosunku do pracy. Jedna rzecz na raz, po sprawdzeniu w grze.

Gotowe, do sprawdzenia w grze: pierwsze kroki (trzy zadania na konto), godzina zdarzeń (20:00) i rekordy na stałych trasach wyścigów.

1. **Tytuł za wygrany tydzień.** Pierwszy w rankingu tygodnia ma przez następny tydzień tytuł przy nicku. Ranking już jest.
2. **Fale bandytów dla ekipy.** Wspólna walka i podział nagrody, dla znajomych, którzy nie chcą walczyć ze sobą.
3. **Własne miejsca na mapie.** Tor albo arena z obiektów, które gra już ma: `CreateObject`, `SetObjectRotation`, `FreezeObjectPosition`, układ w configu, każdy klient stawia je u siebie blisko gracza. Gracze nic nie pobierają. Podstawa jest gotowa: baza ma obiekty z `Config.scenery` ([SCENERIA.md](SCENERIA.md)), stawia je `client/scenery.lua`. Najpierw sprawdzić we dwóch kolizje przy bazie, potem dopisać układ toru albo areny. Nowe modele 3D przez addony dopiero potem: wymagają programu 3D i pobierania przed wejściem.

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

Firmy transportowe graczy ([#18](https://github.com/mrmatek11/cnr-happinessmp/issues/18)) i więcej urządzonych miejsc na mapie ([#19](https://github.com/mrmatek11/cnr-happinessmp/issues/19)).

Wyścig w gubieniu gwiazdek.

Spadochron czeka na próbę w grze, więc nie ma go w sklepie. Wiadomo, że to broń 41 (`EPISODIC_21`, miejsce 11) i że broń daje `GiveWeaponToChar`. Nie wiadomo, co go otwiera: `WeaponInfo.xml` epizodu ma dla niego tylko typ „pięści”, bez modelu i zachowania, a definicje mają tylko `AttachParachuteModelToPlayer(ped, obj)` i `SetNetworkPedUsingParachute(networkId)` bez opisu. Nie ma funkcji otwarcia, sterowania ani lądowania, nazwy modelu czaszy ani nazwy skryptu gry dla `StartNewScript`. Próba: dać sobie `Game.GiveWeaponToChar(char, 41, 1, true)`, skoczyć z dachu i sprawdzić klawisz ataku, a potem widok u drugiego gracza. Jeśli się otworzy, wystarczy towar w `Config.goods` i gałąź w `cnr:goods:give`.

Z dawnej listy pomysłów: mechanik jako czwarta rola i gangi przy stałych graczach. Garaże przy bazie, salonach i warsztacie czekają na próbę w grze. Tuning odkładamy. Gdy serwer zwolni: zapisy do bazy w wersjach Async i czyszczenie starych wierszy `daily`.

## Zanim wejdą inni

Przejść [listę wdrożenia](WDROZENIE.md), włączyć Argon2id, wyłączyć `Config.dev` i `developer`, ustawić adres nasłuchu, otworzyć porty 9999 (TCP i UDP) i 9998 (UDP), wpisać klucz z portalu HappinessMP. Potem test na dwóch łączach. Admin mógłby też obserwować gracza (jeszcze nie ma).

## Jak dodawać

Prawie wszystko zaczyna się w `resources/cnr/shared/config.lua`: nowe auto, broń, strój, sklep czy wyzwanie to jedna linia (plus nazwa w `shared/text_*.lua`).
Nowy plik trzeba wpisać do `meta.xml`. Nowe zdarzenie najpierw opisać w `docs/CONTRACT.md`. Po zmianie uruchomić `python tests/run.py`.

## Czego nie robić

- **Płatnego członkostwa i płatnych żetonów** (pierwowzór je ma): zasady HappinessMP zabraniają płatnego dostępu.
- **Skrzynek i losowych nagród za pieniądze:** zakazane przez zasady; dotyczy też "losowania" kupowanego pośrednio.
- **Prawdziwych marek i logotypów** (sklepy, auta, telefony) ani nazw z pierwowzoru: zasady i cudza własność.
- **Zbierania danych po cichu:** gracz musi wiedzieć, że zapisujemy RockstarID, nick, skrót hasła, postęp i daty, a przy zapamiętanym komputerze skrót klucza z IP. Pełna treść jest w oknie logowania pod „Co zapisujemy”. Każdą nową daną (np. statystyki wyzwań) dopisać do tej informacji.
- **Długiej listy przestępstw wykrywanych u klienta, listy zemsty i wysokich progów poziomu na role:** zgłoszenia można sfałszować, zemsta wymaga aktywnej administracji, a progi na pustym serwerze zostawią go bez policji.
