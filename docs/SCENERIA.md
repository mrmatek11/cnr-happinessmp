# Sceneria: obiekty przy bazie

Układ jest w `Config.scenery` na końcu `shared/config.lua`. Każdy klient stawia obiekty u siebie, gdy gracz jest bliżej niż `distance`, a usuwa je, gdy odejdzie 20 m dalej. Obiekty są zamrożone i nie są sieciowe, więc serwer ich nie zna.

**Wyłączenie:** `on = false` w `Config.scenery` i restart zasobu. Żeby usunąć jeden obiekt, skasuj jego linię w `objects`.

## Zasady układu

Pilnuje ich `tests/test_scenery.lua`. Odległości liczymy od krawędzi obiektu (połowa przekątnej podstawy).

- Co najmniej 5 m od startu, ludzi z `Config.places` i miejsc z `Config.parking`.
- Co najmniej 4 m od osi pasów pętli i obu wyjazdów. Osie pochodzą z plików dróg gry.
- Każdy model jest w tabeli niżej, a obiektów nie ma więcej niż `limit`.
- Wysokość daje gra (`GetGroundZFor3dCoord`). Gdy gruntu nie ma albo różni się od `z` o więcej niż `drop`, obiekt się nie pojawia.

Po przesunięciu miejsca komendą `/place` test tego nie zobaczy. Sprawdź wtedy scenerię w grze.

## Modele

Nazwy i liczby pochodzą z plików `pc/data/maps/props/*.ide` gry, które `common/data/gta.dat` wczytuje dla całego miasta, także w TBoGT. Promień i zasięg rysowania są w metrach. Dalej niż zasięg gra obiektu nie rysuje.

| Model | Plik | Szer. × dł. × wys. (m) | Promień | Zasięg |
|---|---|---|---|---|
| `cj_SECURITY_hut_1` | `street/amenitie.ide` | 3.3 × 2.3 × 3.1 | 2.5 | 40 |
| `BM_generator_2` | `roadside/works.ide` | 2.4 × 1.4 × 1.6 | 1.6 | 60 |
| `BM_drum_1` | `industrial/drums.ide` | 0.6 × 0.6 × 0.9 | 0.6 | 40 |
| `BM_drum_10` | `industrial/drums.ide` | 0.6 × 0.6 × 0.9 | 0.6 | 70 |
| `EC_hbr_trucktyre` | `street/amenitie.ide` | 1.2 × 1.2 × 0.4 | 0.8 | 40 |
| `CJ_Pallet_trolly_2` | `roadside/rubbish.ide` | 1.4 × 2.1 × 1.2 | 1.4 | 60 |
| `CJ_IND_LIGHT_4` | `roadside/works.ide` | 1.2 × 1.3 × 3.0 | 1.7 | 40 |
| `BM_CONE_1` | `roadside/works.ide` | 0.4 × 0.4 × 0.7 | 0.4 | 50 |
| `CJ_BARRIER_8` | `roadside/works.ide` | 1.8 × 0.2 × 1.1 | 1.1 | 60 |
| `cj_parking_sign_1` | `street/amenitie.ide` | 1.9 × 0.8 × 7.0 | 3.7 | 50 |
| `NY_MAN_FD_LAMP1` | `roadside/lamppost.ide` | 1.5 × 1.5 × 3.5 | 2.0 | 150 |

W tych plikach nie ma samodzielnego budynku garażu ani narzędzi warsztatowych. Są tylko same bramy (`Garage_Door_1`) i kontenery biurowe (`CJ_PORTA_CABIN_1`, 4,6 × 4,6 m). Dlatego warsztat oznaczają budka, agregat, beczki, opona i pachołki.

Przy bazie nie ma osobnego salonu, sklepu z bronią ani baru: auta i broń sprzedaje menu bazy, więc nic ich nie oznacza.

Nie wiemy z plików, gdzie dokładnie stoją murki i krawężniki: rozmieszczenie z archiwów `*.img` jest zaszyfrowane. Każdy obiekt trzeba obejrzeć w grze.

## Poprawianie układu w grze

Tylko przy `Config.dev`:

1. Stań twarzą do miejsca i wpisz `/obj BM_CONE_1`. Model stanie 3 m przed Tobą, obrócony jak Ty.
2. Czat i dziennik klienta pokażą gotową linię do `Config.scenery.objects`.
3. Kolejne `/obj` zastępuje poprzedni obiekt, a samo `/obj` go usuwa.

Do większych układów HappinessMP ma własny edytor mapy.
