# Plan

Zasada: jedna rzecz na raz, potem sprawdzenie w grze. Nowe zabawy dopiero, gdy podstawy działają.

## Kolejność

1. **Markery.** Ustalić w grze, które są złe (numer przez `/place next`), poprawić pozycje przez `/place set` i przenieść je do `shared/config.lua`. Ikony na mapie tylko dla miejsc, do których warto jechać.
2. **Interfejs zamiast komend.** Komunikaty są już powiadomieniami, a rozrywka ma zakładkę. Zostało:
   - przegląd wszystkich komend: co ma przycisk, a co nadal wymaga pisania,
   - listy (`/top`, `/wanted`, `/shop`, redzone) tylko w menu, nie na czacie,
   - teksty, które każą wpisać komendę, mają wskazywać klawisz albo zakładkę.
3. **Spokojniejszy start.** Nowe miejsce z parkingiem obok i autem od ręki, z dala od głównych ulic i redzone. Pozycje z danych gry, potem sprawdzenie na miejscu. Razem ze startem przenosi się baza.
4. **Bitwy cywilów o sklepy.** Co jakiś czas jeden sklep staje się sporny: cywile walczą w kole bez gwiazdek, a wygrany bierze utarg i przez pewien czas udział z napadów w tym miejscu. Oprzeć na królu wzgórza i redzone, bez nowego systemu. Jedna bitwa naraz, wybiera ją reżyser.
5. **Wyścigi.** Sprawdzić w grze, czy szybkie auto nie omija punktów. Potem stałe trasy z rekordami i nagroda reżysera tylko wtedy, gdy drugi zawodnik zaliczył choć jeden punkt.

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
