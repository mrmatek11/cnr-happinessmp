# Historia zmian

## 0.1 (wersja testowa)

- Seria napadów: kolejny napad w ciągu 10 minut daje większy łup i XP. Wpłata w banku, śmierć i areszt kończą serię.
- Ucieczka na czas: gdy policja Cię nie widzi, na ekranie leci licznik do spadku gwiazdki. Zobaczenie albo trafienie przez policjanta zaczyna go od nowa.
- Kierowca na ucieczkę: wieziesz kogoś z ekipy z łupem albo gwiazdkami, a gdy wpłaci łup, dostajesz premię od serwera.
- Noc w klubie: codziennie od 21:00 do 23:00 czasu serwera w jednym z klubów. Taniec (`/dance`) i zakupy przy barze dają XP. Trasa: `/club` albo zakładka Rozrywka.
- Taksówka: kurs za kursem, rosnąca stawka i napiwek za tempo. Komenda `/taxi` i zakładka Praca.
- Okradanie przechodniów: wyceluj z bliska, poczekaj i uciekaj z gotówką.
- Osiem skrytek dnia na mapie, co dzień w innych miejscach. Komenda `/stash`.
- Wypłata za każde 15 minut aktywnej gry.
- Miejsce, punkty i czas w trakcie wyścigu.
- Nowe wyzwania dnia i osiągnięcia: kursy taksówką, przechodnie, skrytki.
- Menu przy lewej krawędzi ekranu: lista działów, strzałki, Enter i Backspace. Radar i postać zostają widoczne.
- Obsługa pada: przytrzymany Select otwiera menu, krzyżak wybiera, A zatwierdza, B cofa, LB uruchamia akcję.
- Policjant dostaje za darmo tylko nóż i pistolet. Lepszą broń kupuje w bazie albo u handlarza. Kupiona broń zostaje na koncie i działa u cywila i policjanta.
- Zakładka Test dla administratora przy `Config.dev`: kasa, poziom, gwiazdki, rola, teleporty, auta, broń, start i koniec zdarzeń oraz znaczniki zapisywane w bazie.
- Menu główne z boczną nawigacją, skrótami, bieżącym zadaniem i pierwszym kursem w profilu. Garaż pokazuje karty pojazdów w kolorach z zakupu. Sylwetki oznaczają klasy pojazdów.
- Osobne kwoty banku i łupu, rozmiar i tło HUD, opcja ukrycia ekipy oraz XP, ikony powiadomień. Policjanci mogą wyznaczyć trasę do widocznego celu i sprawdzić odległość oraz podstawę nagrody za areszt.

- Garaże w bazie, trzech salonach i warsztacie. GPS, chowanie prywatnego pojazdu i informacja o aktywnym aucie w Moich autach.
- Pierwszy kurs i auto służbowe dostępne z Wyzwań.
- Wpłata potwierdzana po zapisie. Transakcje dla handlu autami, wpisowego i wypłat wyścigowych.
- Argon2id przez lokalny proces dla kont publicznego serwera. Starsze konta migrują przy logowaniu. Przed aktualizacją przeczytaj [wdrożenie](docs/WDROZENIE.md).
- Przykładowa konfiguracja ogranicza nasłuch do jednego komputera. Dodatkowe logi startu klienta działają w trybie deweloperskim.
- Testy odmowy zapisu, garaży i kont oraz [scenariusze testów w grze](docs/TEST-W-GRZE.md).
