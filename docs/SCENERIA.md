# Sceneria: baza, salon, plac ciężarówek i zlot

Układ jest w `Config.scenery` na końcu `shared/config.lua`. Każdy klient stawia obiekty u siebie, gdy gracz jest bliżej niż `distance`, a usuwa je, gdy odejdzie 20 m dalej. Obiekty są zamrożone i nie są sieciowe, więc serwer ich nie zna.

**Wyłączenie:** `on = false` w `Config.scenery` i restart zasobu. Żeby usunąć jeden obiekt, skasuj jego linię w `objects` lub `cars`.

[Plan placu w skali](spawn-plan.svg) pokazuje strefy, stanowiska i osie dróg. Najedź na obiekt, aby odczytać nazwę i obrót.

## Bazy załadunku w 0.7.2

**NIESPRAWDZONE w grze.** Miejsca wybrane z brył mapy i węzłów dróg z plików gry. `Config.trucker.sites` trzyma stanowiska, `Config.places` 46–48 postać i cel dostaw, `Config.scenery.freight` wystrój: po jednym kontenerze i budce na bazę.

| Miejsce | Gdzie | Stanowiska (przód) | Wyjazd |
| --- | --- | --- | --- |
| 46 | parking przy hali, zachodni Algonquin | (−589, 250) i (−589, 258), na wschód | niski krawężnik na ulicę albo na południe, za wysepką |
| 47 | magazyn przy lotnisku, Dukes | (2337, 76) i (2337, 84), na wschód | płaski plac przy skrzyżowaniu |
| 48 | koniec ulicy portowej, Alderney | (−946, 296) i (−946, 303), na zachód | prosto ulicą |

Długa oś stanowiska musi leżeć na X, bo tak klient sprawdza zajętość. Test pilnuje 16 m za środkiem ciągnika (naczepa) i 19 m przed nim.

## Zlot w Alderney w 0.7.0

**NIESPRAWDZONE w grze.** W `nj_docks.img` i `nj_docks.wpl` parking `ET_carpark01` leży między naczepami i garażami. Wjazd od zachodu przy Y = 687, skręt na południe przed ogrodzeniem. Środki aut graczy przy X = −1109 i −1096, Y od 640 do 660 co 4 m. Dla stanowisk 6 × 3 m zostaje 7 m przejazdu. Grunt opada na wschód z 8 do 7,5 m.

`Config.scenery.meet` ma cztery latarnie, dwa krótkie odcinki bariery, dwie ławki, donicę i organizatora w południowym rogu. Po zmroku chłodne światło przy wjeździe, ciepłe przy ławkach. Przy `on = false` pozostają ikona i akcja, znika wystrój z postacią.

Limit 100 obiektów razem z autami oraz 10 statystów obowiązuje jednocześnie u klienta. Kolejka uwzględnia już wyświetlone elementy, także czekające na usunięcie, a wolne miejsca przydziela od najbliższych.

## Baza i salon w 0.6.8
## Baza i salon w 0.6.9

**NIESPRAWDZONE w grze.** Postać bazy stoi na wysepce przy latarni, 9,5 m od startu. Pozycję postaci, rozmowy, koła i ikony określa `Config.places[43].npc`. Współrzędne samego miejsca pozostają środkiem strefy zakupów i garażu oraz celem tras, dostaw i teleportu. Poprawka administratora przez `/place set` zastępuje obie pozycje.

**NIESPRAWDZONE w grze.** Tylko salon nr 18 przy (51, 808) ma wystrój `Config.scenery.dealer`. W plikach manhat08.img i manhat08.wpl widać dwie witryny i skośne wejście. Chodnik na wysokości 13,66 m mieści rząd wzdłuż zachodniej witryny (Comet i Issi) oraz północnej (Turismo i Comet2). Bez dodatku `cnr_auta` zostaje po jednym aucie. Nocą dwa światła bez lamp budowlanych oświetlają auta, a przy ławce rozmawiają sprzedawca i klientka. Sześć donic rozdziela stanowiska i ozdabia otoczenie.

Przy `on = false` znika też wystrój salonu. Plac ciężarówek i dyspozytor bazy pozostają.

## Warsztat mechanika przy bazie

**NIESPRAWDZONE w grze.** Warsztat to miejsce `Config.places[44]` (`kind = "garage"`, `atBase = true`, -263, -627). Jego postać stoi osobno w `Config.places[44].npc` (-257.5, -629.5, z 4.9), przy stanowisku z autem i poza pasem jezdni; koło, napis i rozmowa idą za postacią, a sama współrzędna miejsca zostaje celem `/place` i tras. Postać ma model `M_Y_MECHANIC_02` z `Config.npc.models.garage`.

Na wyspie jest miejsce na drobny sprzęt wokół dotychczasowego stanowiska, ale nie na nowy budynek, podnośnik ani kontener. W `pc/data/maps/props` nie ma podnośnika, narzędzi, regału ani tablicy warsztatowej; są tylko modele z tabeli niżej, więc ich nie stawiamy. Stanowisko z autem to istniejący `SULTAN` z otwartą maską (`bonnet = 4`), a sprzęt i oznakowanie to 15 nowych obiektów w `Config.scenery.objects` (z 26 starymi daje 41 obiektów bazy; statystów nadal 6, razem z innymi obszarami nadal w limicie 100 obiektów i 10 osób):

| Model | Ile | Gdzie |
| --- | --- | --- |
| `CJ_IND_CRATE_2`, `BM_cratepallate`, `BM_IND_CRATE_03` | 3 | skrzynie i paleta z częściami na chodniku za stanowiskiem |
| `BM_drum_1`, `BM_drum_10` | 6 | beczki: po dwie na chodniku na północ i południe od stanowiska, jedna między nimi, jedna przy północnym narożniku stanowiska |
| `EC_hbr_trucktyre` | 3 | opony: dwie na chodniku, jedna na linii między miejscami |
| `CJ_IND_LIGHT_1` | 1 | długa lampa robocza na linii między miejscami, obok auta z maską |
| `BM_CONE_1` | 2 | pachołki: jeden na linii między miejscami, jeden na chodniku |

Nowe obiekty stoją na asfalcie (z 3.9) albo na chodniku (z 4), poza pasem manewrowym, miejscami postojowymi i drogą. Współrzędne policzono od istniejących punktów wyspy, nie z powietrza.

## Układ placu

**NIESPRAWDZONE w grze.** Wschodnia brama ma po obu stronach lampę, barierę i pachołek. Na zachód od parkingu są budka informacji, automaty, ławki, donice, kiosk i stoisko z hot dogami. Warsztat stoi przy wschodnim krawężniku parkingu (miejsce 44, przy stanowisku z autem z otwartą maską).

Od zachodniego zakrętu pętli pas szerokości 6 m prowadzi między znakami do bazy. Jedź na zachód wzdłuż ciężarówek, za skrzyniami skręć w prawo i wróć łukiem na ten sam pas. Promień obu łuków osi wynosi 10 m. To rezerwa geometryczna. Promień skrętu konkretnego auta i przejazd między elementami oryginalnej mapy trzeba potwierdzić w grze.

Dziewięć lokalnych postaci z `peds.ide` korzysta z animacji w [ANIMACJE.md](ANIMACJE.md) i rozmowy telefonicznej. Dyspozytor, ładowacze, kierowca, pomocnik, klientka, rozmówcy i sprzedawca są lokalni. Przy dyspozytorze działa osobny punkt pracy ciężarówką (NIESPRAWDZONE).

Od 20 do 6 rano w promieniu 60 m klient rysuje do sześciu świateł. Informacja ma ciepłe światło, warsztat chłodne, a plac załadunkowy bursztynowe. W dzień i poza zasięgiem sprawdza warunki co pół sekundy.

## Zasady układu

- Test sprawdza rozłączne obrysy, pas manewrowy, dojazdy, 4 m od osi dróg i 5 m od startu, miejsc z postaciami oraz stanowisk graczy. Statyści z `people` mogą stać przy swoich rekwizytach i rozmawiać z bliska. Każdy ma wolny kwadrat o boku 0,9 m.
- PHANTOM, MULE, BIFF, FLATBED i FORKLIFT są w `common/data/vehicles.ide`. Plik nie podaje obrysów. Rezerwa wynosi 4 × 12 m na ciężarówkę i 3,2 × 7 m na wózek. Klient sprawdza rozmiar, ustawia lakier, wyłącza silnik, blokuje drzwi, wyklucza wybór auta i zamraża je.
- Wspólna kolejka scenerii zaczyna od najbliższych, najwyżej jeden model na klatkę. Statyści używają odległości NPC. Obiekty i pojazdy pojawiają się do 90 m i znikają powyżej 110 m.
- Brak gruntu lub odchylenie większe od `drop` powoduje ponowienie próby. Przed ciężarówką klient sprawdza przez `IsAreaOccupied`, czy na stanowisku nie stoi inne auto lub człowiek. Budynków tak nie sprawdzamy: z ich flagą natyw zgłasza zajęte wszędzie i 29.12.2026 gra pominęła przez to całą scenerię. Po zwolnieniu miejsca klient ponawia próbę. Zniszczone lub przesunięte auto zastępuje dopiero po opróżnieniu i usunięciu poprzedniego. W dev lub po otwarciu panelu administratora w konsoli jest podsumowanie pominięć z kolejki (numery obiektów, dalej aut, osobno crew z numerem).
- Czytelne IPL nie zawierają wpisów `inst`. Po zmianie przez `/place` sprawdź układ ręcznie.

## Modele

Lokalne granice podstawy w metrach względem początku modelu z `pc/data/maps/props`. Test obraca je o `heading`. Ostatnia kolumna podaje zasięg rysowania w metrach.

| Model | Plik | min X | min Y | max X | max Y | Zasięg |
|---|---|---|---|---|---|---|
| `cj_SECURITY_hut_1` | `amenitie.ide` | -1.63581 | -1.15242 | 1.63582 | 1.15242 | 40 |
| `BM_generator_2` | `works.ide` | -1.56465 | -0.685549 | 0.791871 | 0.717394 | 60 |
| `BM_drum_1` | `drums.ide` | -0.298018 | -0.298018 | 0.298018 | 0.298018 | 40 |
| `BM_drum_10` | `drums.ide` | -0.298018 | -0.298018 | 0.298018 | 0.298018 | 70 |
| `EC_hbr_trucktyre` | `amenitie.ide` | -0.583405 | -0.583405 | 0.583405 | 0.583405 | 40 |
| `CJ_Pallet_trolly_2` | `rubbish.ide` | -0.721017 | -1.22616 | 0.706915 | 0.826538 | 60 |
| `CJ_IND_LIGHT_4` | `works.ide` | -0.59756 | -0.654943 | 0.597552 | 0.647036 | 40 |
| `BM_CONE_1` | `works.ide` | -0.187169 | -0.177318 | 0.18717 | 0.177318 | 50 |
| `CJ_BARRIER_8` | `works.ide` | -0.094543 | -0.094543 | 1.68097 | 0.094543 | 60 |
| `cj_parking_sign_1` | `amenitie.ide` | -0.938473 | -0.395083 | 0.938473 | 0.395084 | 50 |
| `NY_MAN_FD_LAMP1` | `lamppost.ide` | -0.727582 | -0.726444 | 0.730418 | 0.731556 | 150 |
| `EC_hbr_bench_1` | `amenitie.ide` | -1.27147 | -0.506575 | 1.27147 | 0.506576 | 40 |
| `CJ_BIN_1` | `bins.ide` | -0.336085 | -0.338238 | 0.335171 | 0.340478 | 20 |
| `BM_vend_soda1` | `office.ide` | -0.503177 | -0.485822 | 0.501649 | 0.460195 | 40 |
| `BM_vend_snak` | `office.ide` | -0.505141 | -0.509722 | 0.505141 | 0.509722 | 40 |
| `CJ_IND_CRATE_2` | `rubbish.ide` | -0.778635 | -0.734174 | 0.772029 | 0.721978 | 30 |
| `BM_cont_blue` | `skips.ide` | -1.33603 | -3.3894 | 1.34869 | 3.02732 | 100 |
| `BM_cont_Red` | `skips.ide` | -1.33603 | -3.3894 | 1.34869 | 3.02732 | 100 |
| `BM_cratepallate` | `crates.ide` | -0.561194 | -0.526971 | 0.55276 | 0.526971 | 20 |
| `BM_newskiosk` | `st_vend.ide` | -2.11272 | -1.30734 | 2.16381 | 0.653257 | 80 |
| `GB_hotdogstand01` | `st_vend.ide` | -1.45226 | -0.112617 | 0.890324 | 0.513502 | 60 |
| `GB_plantpotext01` | `ext_veg.ide` | -0.467649 | -0.604852 | 0.551267 | 0.425317 | 40 |
| `GB_plantpotext03` | `ext_veg.ide` | -0.765041 | -0.759731 | 0.718932 | 0.569122 | 50 |
| `BM_IND_CRATE_01` | `rubbish.ide` | -1.2766 | -0.7644 | 0.6971 | 0.297 | 60 |
| `BM_IND_CRATE_02` | `rubbish.ide` | -0.6322 | -0.57 | 0.5077 | 0.5701 | 80 |
| `BM_IND_CRATE_03` | `rubbish.ide` | -0.6323 | -0.5773 | 0.5079 | 0.5773 | 60 |
| `BM_bigskip_Y` | `skips.ide` | -1.2069 | -2.3746 | 1.2204 | 2.5684 | 100 |
| `BM_cont_Red_low` | `skips.ide` | -1.3316 | -3.3875 | 1.3442 | 3.0354 | 100 |
| `BM_cont_blue_Low` | `skips.ide` | -1.3316 | -3.3875 | 1.3442 | 3.0354 | 100 |
| `BM_cont_yellow_low` | `skips.ide` | -1.3316 | -3.3875 | 1.3442 | 3.0354 | 100 |
| `CJ_BARRIER_7b` | `works.ide` | -1.0346 | -0.3164 | 5.271 | 0.4968 | 110 |
| `CJ_BRIAZER` | `bins.ide` | -0.3433 | -0.3318 | 0.3242 | 0.3254 | 20 |
| `CJ_IND_LIGHT_1` | `works.ide` | -1.4563 | -0.3803 | 1.5142 | 0.3803 | 40 |
| `CJ_IND_LIGHT_2` | `works.ide` | -0.9879 | -0.3803 | 1.0166 | 0.3803 | 40 |
| `CJ_IND_WOODPILE_5` | `rubbish.ide` | -1.417 | -4.7094 | 1.4458 | 4.7094 | 40 |
| `CJ_PORTA_CABIN_1` | `works.ide` | -2.2757 | -2.3232 | 2.2757 | 2.3232 | 80 |
| `EC_trailer_Pipe` | `industrial.ide` | -1.398 | -3.2374 | 1.398 | 9.2083 | 120 |
| `EC_trailer_Ptank1` | `industrial.ide` | -1.5064 | -2.6489 | 1.5064 | 9.2874 | 120 |
| `EC_trailer_side2` | `industrial.ide` | -1.3484 | -2.1978 | 1.3497 | 10.0343 | 120 |
| `EC_trailer_side_LSD` | `industrial.ide` | -1.3488 | -2.2626 | 1.3488 | 10.1002 | 120 |
| `GB_portaloo01` | `amenitie.ide` | -0.7469 | -0.6961 | 0.7469 | 0.6961 | 50 |
| `GB_CAFEtable1` | `amenitie.ide` | -0.3431 | -0.3431 | 0.3431 | 0.3431 | 40 |
| `GB_CAFEchair1` | `amenitie.ide` | -0.2419 | -0.2783 | 0.2419 | 0.2783 | 40 |
| `CJ_NY_POSTBOX_2` | `amenitie.ide` | -0.3434 | -0.2923 | 0.3199 | 0.2568 | 40 |
| `EC_hbr_bench_2` | `amenitie.ide` | -1.2692 | -0.6622 | 1.2692 | 0.6622 | 40 |
| `GB_plantpotext11` | `ext_veg.ide` | -0.7879 | -1.1399 | 0.9646 | 0.6319 | 40 |
| `GB_plantpotext12` | `ext_veg.ide` | -0.6284 | -0.5976 | 0.6284 | 0.5976 | 40 |
| `GB_plantpotext13` | `ext_veg.ide` | -0.9022 | -1.0031 | 0.9172 | 0.8175 | 40 |

W tych plikach nie ma samodzielnego budynku garażu, podnośnika, narzędzi, regału ani tablicy warsztatowej. Są tylko same bramy (`Garage_Door_1`) i kontenery biurowe (`CJ_PORTA_CABIN_1`, 4,6 × 4,6 m), które nie mieszczą się na wolnym pasie wyspy. Dlatego warsztat oznaczają stanowisko z autem, skrzynie, beczki, opony, lampa i pachołki.

Przy bazie nie ma osobnego salonu, sklepu z bronią ani baru: auta i broń sprzedaje menu bazy, więc nic ich nie oznacza.

## Poprawianie układu w grze

Tylko przy `Config.dev`:

1. Stań twarzą do miejsca i wpisz `/obj BM_CONE_1`. Model stanie 3 m przed Tobą, obrócony jak Ty.
2. Czat i dziennik klienta pokażą gotową linię do `Config.scenery.objects`.
3. Kolejne `/obj` usuwa poprzednią próbkę przed sprawdzeniem wolnego miejsca, a samo `/obj` go usuwa.

Do większych układów HappinessMP ma własny edytor mapy.
