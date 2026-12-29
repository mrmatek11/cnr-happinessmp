# Sceneria: obiekty przy bazie

Układ jest w `Config.scenery` na końcu `shared/config.lua`. Każdy klient stawia obiekty u siebie, gdy gracz jest bliżej niż `distance`, a usuwa je, gdy odejdzie 20 m dalej. Obiekty są zamrożone i nie są sieciowe, więc serwer ich nie zna.

**Wyłączenie:** `on = false` w `Config.scenery` i restart zasobu. Żeby usunąć jeden obiekt, skasuj jego linię w `objects` lub `cars`.

[Plan placu w skali](spawn-plan.svg) pokazuje strefy, stanowiska i osie dróg. Najedź na obiekt, aby odczytać nazwę i obrót.

## Układ placu

**NIESPRAWDZONE w grze.** Wschodnia brama ma po obu stronach lampę, barierę i pachołek. Na zachód od parkingu są budka informacji, automaty, ławki, donice, kiosk i stoisko z hot dogami. Warsztat pozostaje na wyspie.

Od zachodniego zakrętu pętli pas szerokości 6 m prowadzi między znakami do bazy. Jedź na zachód wzdłuż ciężarówek, za skrzyniami skręć w prawo i wróć łukiem na ten sam pas. Promień obu łuków osi wynosi 10 m. To rezerwa geometryczna. Promień skrętu konkretnego auta i przejazd między elementami oryginalnej mapy trzeba potwierdzić w grze.

Dziewięć lokalnych postaci z `peds.ide` korzysta z animacji w [ANIMACJE.md](ANIMACJE.md) i rozmowy telefonicznej. Dyspozytor, ładowacze, kierowca, pomocnik, klientka, rozmówcy i sprzedawca są lokalni. Przy dyspozytorze działa osobny punkt pracy ciężarówką (NIESPRAWDZONE).

Od 20 do 6 rano w promieniu 60 m klient rysuje do sześciu świateł. Informacja ma ciepłe światło, warsztat chłodne, a plac załadunkowy bursztynowe. W dzień i poza zasięgiem sprawdza warunki co pół sekundy.

## Zasady układu

- Test sprawdza rozłączne obrysy, pas manewrowy, dojazdy, 4 m od osi dróg i 5 m od startu, miejsc z postaciami oraz stanowisk graczy. Statyści z `people` mogą stać przy swoich rekwizytach i rozmawiać z bliska. Każdy ma wolny kwadrat o boku 0,9 m.
- Limit obejmuje 78 obiektów i pięć pojazdów. PHANTOM, MULE, BIFF, FLATBED i FORKLIFT są w `common/data/vehicles.ide`. Plik nie podaje obrysów. Rezerwa wynosi 4 × 12 m na ciężarówkę i 3,2 × 7 m na wózek. Klient sprawdza rozmiar, ustawia lakier, wyłącza silnik, blokuje drzwi, wyklucza wybór auta i zamraża je.
- Wspólna kolejka scenerii zaczyna od najbliższych, najwyżej jeden model na klatkę. Statyści używają odległości NPC. Obiekty i pojazdy pojawiają się do 90 m i znikają powyżej 110 m.
- Brak gruntu lub odchylenie większe od `drop` powoduje ponowienie próby. Przed utworzeniem klient sprawdza przez `IsAreaOccupied` bryłę od 30 cm nad gruntem do co najmniej 2 m. Prostokąt równoległy do osi świata obejmuje też narożniki po obrocie, więc może odrzucić wolny punkt. Blokada trwa do oddalenia się. W dev lub po otwarciu panelu administratora w konsoli jest podsumowanie pominięć z kolejki (numery obiektów, dalej aut, osobno crew1–crew9).
- Czytelne IPL nie zawierają wpisów `inst`. Po zmianie przez `/place` sprawdź układ ręcznie. Natyw nie gwarantuje wykrycia niewczytanej ściany.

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

W tych plikach nie ma samodzielnego budynku garażu ani narzędzi warsztatowych. Są tylko same bramy (`Garage_Door_1`) i kontenery biurowe (`CJ_PORTA_CABIN_1`, 4,6 × 4,6 m). Dlatego warsztat oznaczają budka, agregat, beczki, opona i pachołki.

Przy bazie nie ma osobnego salonu, sklepu z bronią ani baru: auta i broń sprzedaje menu bazy, więc nic ich nie oznacza.

## Poprawianie układu w grze

Tylko przy `Config.dev`:

1. Stań twarzą do miejsca i wpisz `/obj BM_CONE_1`. Model stanie 3 m przed Tobą, obrócony jak Ty.
2. Czat i dziennik klienta pokażą gotową linię do `Config.scenery.objects`.
3. Kolejne `/obj` usuwa poprzednią próbkę przed sprawdzeniem wolnego miejsca, a samo `/obj` go usuwa.

Do większych układów HappinessMP ma własny edytor mapy.
