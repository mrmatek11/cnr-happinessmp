# Dane trybu: miejsca, ludzie, auta, bronie

Plik tworzy `python tools/dane_trybu.py` z `resources/cnr/shared/config.lua`. **Nie poprawiaj go ręcznie**: zmień config i uruchom skrypt.

Pełne listy tego, co jest w grze: [MODELE.md](MODELE.md), [NUMERY.md](NUMERY.md), [WNETRZA.md](WNETRZA.md).

## Miejsca

ID to numer na liście `Config.places`. Tym samym numerem posługuje się `/place ID`. **Poprawek zapisanych w grze przez `/place set` tu nie widać**, są w bazie serwera (`place_fixes`). Pokaże je `/place list`. Pozycje pochodzą z plików mapy i nie były jeszcze sprawdzone w grze.

| ID | Typ | x, y, z | Obrót | W środku | Napad | Opis |
|---|---|---|---|---|---|---|
| 1 | Sklep z ubraniami (`clothes`) | 10.8, -670.5, 14.9 | 0 | tak | $400-700, 30 s | Perseus, w głębi sklepu, twarzą do drzwi; do poprawienia w grze przez /place |
| 2 | Sklep z ubraniami (`clothes`) | 22.3, 811.5, 14.8 |  |  | $400-700, 30 s | Perseus |
| 3 | Sklep z ubraniami (`clothes`) | 888.6, -447.9, 15.9 | 0 | tak | $400-700, 30 s | rosyjski sklep z ubraniami, za CJ_SKANK_COUNTER / CJ_till_2 |
| 4 | Bar szybkiej obsługi (`food`) | -170.8, 287.4, 14.8 | 90 | tak | $200-400, 30 s | Burger Shot, punkt foodServer |
| 5 | Bar szybkiej obsługi (`food`) | 1637.9, 226.0, 25.2 | 270 | tak | $200-400, 30 s | Burger Shot, punkt foodServer |
| 6 | Bar szybkiej obsługi (`food`) | 1111.0, 1584.5, 16.9 | 46 | tak | $200-400, 30 s | Burger Shot, punkt foodServer |
| 7 | Bar szybkiej obsługi (`food`) | -1006.3, 1628.3, 24.3 | 180 | tak | $200-400, 30 s | Burger Shot, punkt foodServer |
| 8 | Bar (`bar`) | 935.8, -490.1, 15.5 | 180 | tak | $300-600, 30 s | bar Vlada, za vladbarbit2 (BM_pos) |
| 9 | Bar (`bar`) | 15.7, 981.7, 15.6 | 270 | tak | $300-600, 30 s | Superstar Cafe, za rscafe_bar |
| 10 | Bar (`bar`) | 1202.6, -673.3, 16.4 | 90 | tak | $300-600, 30 s | kręgielnia, punkt bowling_lane w recepcji |
| 11 | Klub (`club`) | -434.5, 354.9, 11.8 | 180 | tak | $600-1000, 40 s | Hercules, za E2_HercBar (BM_pos) |
| 12 | Klub (`club`) | -483.3, 159.3, 7.5 | 180 | tak | $600-1000, 40 s | Maisonette 9, za E2_cashtill |
| 13 | Klub (`club`) | -388.2, 439.6, 6.2 | 180 | tak | $600-1000, 40 s | Bahama Mamas, tylny bar, za E2_cashtill |
| 14 | Klub (`club`) | 1189.8, 1703.3, 17.7 | 135 | tak | $600-1000, 40 s | Triangle Club, w środku clambarmain |
| 15 | Klub (`club`) | 947.6, -270.4, 18.2 | 270 | tak | $600-1000, 40 s | Perestroika, za Lev3_cab_Bar01 |
| 16 | Sklep (`shop`) | 1083.3, 648.5, 38.7 | 180 | tak | $300-500, 30 s | pralnia, za CJ_SHOP_Till_1 |
| 17 | Sklep (`shop`) | -333.2, 1388.3, 12.9 | 0 | tak | $300-500, 30 s | kafejka internetowa, za CJ_SHOP_Till_1 |
| 18 | Salon aut (`dealer`) | 51.0, 808.0, 15.5 |  |  | $900-1500, 45 s | salon |
| 19 | Salon aut (`dealer`) | -1081.0, 1468.0, 24.0 |  |  | $900-1500, 45 s | salon |
| 20 | Salon aut (`dealer`) | -1487.0, 1131.0, 23.0 |  |  | $900-1500, 45 s | salon |
| 21 | Warsztat (`garage`) | 1055.5, -285.5, 21.3 |  |  | $500-900, 40 s | lakiernia |
| 22 | Bank (`bank`) | -8.4, -464.7, 15.4 | 124 | tak | $4000-7000, 60 s, tylko zdarzenie | bank ze skarbcem, kasa w środku (lev4_bank3_tills); wejście: -29.9, -468.4, 15.4 |
| 23 | Szpital (`hospital`) | 1249.4, 173.1, 33.0 |  |  |  | Schottler |
| 24 | Szpital (`hospital`) | -1372.7, 1262.5, 23.0 |  |  |  | szpital w Alderney |
| 25 | Komisariat (`police`) | -417.0, 1102.0, 11.7 |  |  |  | Varsity Heights, wjazd na parking policji |
| 26 | Punkt zadań (`point`) | -220.3, 217.9, 14.7 |  |  |  | bankomat |
| 27 | Punkt zadań (`point`) | 50.0, 1110.1, 14.7 |  |  |  | bankomat |
| 28 | Punkt zadań (`point`) | 573.8, 1399.5, 11.0 |  |  |  | bankomat |
| 29 | Punkt zadań (`point`) | 1197.9, 635.8, 38.7 |  |  |  | bankomat |
| 30 | Punkt zadań (`point`) | 1318.6, -26.5, 27.2 |  |  |  | bankomat |
| 31 | Punkt zadań (`point`) | 1158.4, -232.7, 22.0 |  |  |  | bankomat |
| 32 | Punkt zadań (`point`) | 937.2, -554.9, 13.1 |  |  |  | bankomat |
| 33 | Punkt zadań (`point`) | 213.8, -519.9, 9.1 |  |  |  | bankomat |
| 34 | Punkt zadań (`point`) | -250.1, 1372.9, 25.0 |  |  |  | bankomat |
| 35 | Punkt zadań (`point`) | -393.5, 1202.8, 14.8 |  |  |  | bankomat |
| 36 | Doki (`docks`) | 729.6, 52.6, 6.9 |  |  |  | drzwi w dokach Broker |
| 37 | Punkt zadań (`point`) | 1633.3, 437.3, 29.2 |  |  |  | bankomat |
| 38 | Punkt zadań (`point`) | 1789.7, 843.1, 16.6 |  |  |  | bankomat |
| 39 | Punkt zadań (`point`) | -1151.0, 1281.2, 23.6 |  |  |  | bankomat |
| 40 | Punkt zadań (`point`) | -1242.9, 1124.7, 19.6 |  |  |  | bankomat |
| 41 | Handlarz bronią (`guns`) | 1055.4, 86.1, 34.2 |  |  | $1000-1800, 45 s | sklep z bronią, Broker |
| 42 | Handlarz bronią (`guns`) | 71.0, -343.1, 11.2 |  |  | $1000-1800, 45 s | sklep z bronią, Chinatown |
| 43 | Baza (`base`) | -278.9, -604.8, 5.2 |  |  |  | środek strefy i cel dostaw bez zmian |
| 44 | Warsztat (`garage`) | -263.0, -627.0, 5.2 |  |  | $500-900, 40 s | warsztat przy bazie, przed stanowiskiem z autem |
| 45 | Plac ciężarówek (`yard`) | -2010.5, -444.0, 4.5 |  |  |  | plac ciężarówek w Acter, Alderney |
| 46 | Plac ciężarówek (`yard`) | -595, 267, 4.7 | 180 |  |  | zachodnie nabrzeże Algonquin |
| 47 | Plac ciężarówek (`yard`) | 2318, 83, 5.9 | 270 |  |  | magazyn na południu lotniska Francis |
| 48 | Plac ciężarówek (`yard`) | -925, 302, 4.5 | 90 |  |  | nabrzeże Alderney |
| 49 | Komisariat (`police`) | 93.5, 1212, 14.7 |  |  |  | East Holland |
| 50 | Komisariat (`police`) | 48.5, 680, 14.7 |  |  |  | Star Junction |
| 51 | Komisariat (`police`) | 212.1, -208, 10.7 |  |  |  | Lower Easton |
| 52 | Komisariat (`police`) | 992, 1876, 23.9 |  |  |  | Northern Gardens, Bohan |
| 53 | Komisariat (`police`) | -407, 281, 13.1 |  |  |  | Westminster |
| 54 | Komisariat (`police`) | 435, 1595, 16.3 |  |  |  | Fortside, Bohan |
| 55 | Komisariat (`police`) | 899, -355, 17.7 |  |  |  | Hove Beach, Broker |
| 56 | Komisariat (`police`) | 1235, 576, 38.5 |  |  |  | East Island City, Dukes |
| 57 | Komisariat (`police`) | -928, 1293, 24.6 |  |  |  | Leftwood, Alderney |
| 58 | Komisariat (`police`) | -1224, -234, 3.0 |  |  |  | Acter Industrial Park, Alderney |
| 59 | Komisariat (`police`) | 2170, 449, 6.1 |  |  |  | lotnisko Francis, Dukes |
| 60 | Komisariat (`police`) | -379, -265, 10.9 |  |  |  | Suffolk |
| 61 | Komisariat (`police`) | -1717, 277.2, 22.2 |  |  |  | Acter, Alderney |
| 62 | Komisariat (`police`) | 1231.6, -89, 28.0 |  |  |  | South Slopes, Broker |

## Stanowiska transportu

Obrys 13 × 5.6 m, zapas 0.5 m. Baza według skanu. Acter i osadzenie modeli NIESPRAWDZONE w grze.

| Dyspozytornia | Nr | x, y | Grunt z | Obrót |
|---|---|---|---|---|
| Baza | 1 | -291, -609 | 3.9 | 270 |
| Baza | 2 | -288.5, -617 | 3.9 | 270 |
| Baza | 3 | -285, -625 | 3.9 | 270 |
| Acter | 1 | -2008, -451.4 | 3.5 | 270 |
| Acter | 2 | -2024, -451.4 | 3.5 | 90 |

## Inne punkty w configu

| Gdzie w configu | x, y, z | Obrót |
|---|---|---|
| `Config.bike.spots[1]` | 1300.7, -708.3, 8.1 |  |
| `Config.bike.spots[2]` | -894.4, 1714.3, 18.8 |  |
| `Config.bike.spots[3]` | 2232.3, 170.6, 6.0 |  |
| `Config.bike.tracks[1].gates[1]` | 1300.7, -708.3, 8.1 |  |
| `Config.bike.tracks[1].gates[2]` | 1271.5, -709.4, 8.2 |  |
| `Config.bike.tracks[1].gates[3]` | 1243.1, -713.4, 9.1 |  |
| `Config.bike.tracks[1].gates[4]` | 1213.4, -718.7, 8.2 |  |
| `Config.bike.tracks[1].gates[5]` | 1183.1, -726.9, 6.9 |  |
| `Config.bike.tracks[1].gates[6]` | 1155.3, -735.0, 8.3 |  |
| `Config.bike.tracks[1].gates[7]` | 1124.1, -747.0, 7.7 |  |
| `Config.bike.tracks[1].gates[8]` | 1095.3, -753.7, 7.5 |  |
| `Config.bike.tracks[1].gates[9]` | 1067.2, -751.0, 6.9 |  |
| `Config.bike.tracks[1].gates[10]` | 1034.7, -751.7, 5.3 |  |
| `Config.bike.tracks[1].gates[11]` | 1005.3, -753.2, 6.4 |  |
| `Config.bike.tracks[1].gates[12]` | 972.5, -752.7, 5.8 |  |
| `Config.bike.tracks[1].gates[13]` | 938.2, -754.0, 8.7 |  |
| `Config.bike.tracks[1].gates[14]` | 911.8, -743.6, 10.8 |  |
| `Config.bike.tracks[1].gates[15]` | 902.0, -717.9, 12.4 |  |
| `Config.bike.tracks[1].gates[16]` | 896.4, -687.0, 12.8 |  |
| `Config.bike.tracks[1].gates[17]` | 884.6, -658.7, 11.4 |  |
| `Config.bike.tracks[1].gates[18]` | 871.5, -632.8, 12.5 |  |
| `Config.bike.tracks[1].gates[19]` | 864.3, -603.8, 11.1 |  |
| `Config.bike.tracks[2].gates[1]` | -894.4, 1714.3, 18.8 |  |
| `Config.bike.tracks[2].gates[2]` | -913.4, 1686.1, 23.6 |  |
| `Config.bike.tracks[2].gates[3]` | -932.2, 1674.9, 23.9 |  |
| `Config.bike.tracks[2].gates[4]` | -938.0, 1704.0, 22.3 |  |
| `Config.bike.tracks[2].gates[5]` | -932.9, 1736.4, 20.3 |  |
| `Config.bike.tracks[2].gates[6]` | -924.4, 1764.9, 19.2 |  |
| `Config.bike.tracks[2].gates[7]` | -916.4, 1792.3, 19.7 |  |
| `Config.bike.tracks[2].gates[8]` | -918.3, 1822.7, 21.8 |  |
| `Config.bike.tracks[2].gates[9]` | -936.8, 1850.6, 22.6 |  |
| `Config.bike.tracks[2].gates[10]` | -960.1, 1865.8, 22.8 |  |
| `Config.bike.tracks[2].gates[11]` | -981.4, 1840.0, 22.5 |  |
| `Config.bike.tracks[2].gates[12]` | -976.7, 1806.5, 22.5 |  |
| `Config.bike.tracks[2].gates[13]` | -960.1, 1790.1, 20.9 |  |
| `Config.bike.tracks[3].gates[1]` | 2232.3, 170.6, 6.0 |  |
| `Config.bike.tracks[3].gates[2]` | 2179.6, 170.6, 6.0 |  |
| `Config.bike.tracks[3].gates[3]` | 2154.3, 169.5, 6.0 |  |
| `Config.bike.tracks[3].gates[4]` | 2127.5, 151.3, 6.0 |  |
| `Config.bike.tracks[3].gates[5]` | 2122.9, 98.8, 6.0 |  |
| `Config.bike.tracks[3].gates[6]` | 2134.2, 80.2, 6.0 |  |
| `Config.bike.tracks[3].gates[7]` | 2186.0, 80.2, 6.0 |  |
| `Config.bike.tracks[3].gates[8]` | 2227.7, 80.2, 6.0 |  |
| `Config.bike.tracks[3].gates[9]` | 2267.7, 58.8, 6.0 |  |
| `Config.bike.tracks[3].gates[10]` | 2296.4, 27.4, 6.0 |  |
| `Config.bike.tracks[3].gates[11]` | 2300.7, 0.8, 6.0 |  |
| `Config.bike.tracks[3].gates[12]` | 2279.7, -49.6, 6.0 |  |
| `Config.bike.tracks[3].gates[13]` | 2273.3, -75.5, 6.0 |  |
| `Config.bike.tracks[3].gates[14]` | 2292.1, -124.6, 6.0 |  |
| `Config.bike.tracks[3].gates[15]` | 2304.9, -145.3, 6.0 |  |
| `Config.bike.tracks[3].gates[16]` | 2329.3, -140.5, 6.0 |  |
| `Config.bike.tracks[3].gates[17]` | 2363.9, -103.3, 6.0 |  |
| `Config.bike.tracks[3].gates[18]` | 2395.8, -61.2, 6.0 |  |
| `Config.bike.tracks[3].gates[19]` | 2426.3, -23.0, 6.0 |  |
| `Config.bike.tracks[3].gates[20]` | 2462.0, 13.2, 6.0 |  |
| `Config.bike.tracks[3].gates[21]` | 2505.1, 43.4, 6.0 |  |
| `Config.bike.tracks[3].gates[22]` | 2536.7, 79.5, 6.0 |  |
| `Config.bike.tracks[3].gates[23]` | 2565.8, 122.7, 6.0 |  |
| `Config.bike.tracks[3].gates[24]` | 2597.0, 160.5, 6.0 |  |
| `Config.bike.tracks[3].gates[25]` | 2628.5, 196.2, 6.1 |  |
| `Config.bike.tracks[3].gates[26]` | 2663.6, 232.1, 6.1 |  |
| `Config.bike.tracks[3].gates[27]` | 2697.2, 266.1, 6.1 |  |
| `Config.bike.tracks[3].gates[28]` | 2729.7, 304.0, 6.1 |  |
| `Config.bike.tracks[3].gates[29]` | 2759.2, 339.3, 6.1 |  |
| `Config.bike.tracks[3].gates[30]` | 2786.9, 374.1, 5.8 |  |
| `Config.bike.tracks[3].gates[31]` | 2825.6, 379.5, 5.8 |  |
| `Config.bike.tracks[3].gates[32]` | 2836.1, 399.0, 5.8 |  |
| `Config.bike.tracks[3].gates[33]` | 2840.3, 449.6, 6.0 |  |
| `Config.bike.tracks[3].gates[34]` | 2836.7, 474.9, 6.0 |  |
| `Config.bike.tracks[3].gates[35]` | 2815.0, 484.4, 6.0 |  |
| `Config.bike.tracks[3].gates[36]` | 2785.1, 473.7, 6.0 |  |
| `Config.bike.tracks[3].gates[37]` | 2745.1, 496.1, 6.0 |  |
| `Config.bike.tracks[3].gates[38]` | 2707.0, 528.4, 6.0 |  |
| `Config.bike.tracks[3].gates[39]` | 2670.9, 565.3, 6.0 |  |
| `Config.bike.tracks[3].gates[40]` | 2636.2, 606.3, 6.0 |  |
| `Config.bike.tracks[3].gates[41]` | 2611.1, 650.7, 6.0 |  |
| `Config.bike.tracks[3].gates[42]` | 2571.5, 674.5, 6.0 |  |
| `Config.bike.tracks[3].gates[43]` | 2532.0, 698.8, 6.0 |  |
| `Config.bike.tracks[3].gates[44]` | 2493.2, 723.8, 6.0 |  |
| `Config.bike.tracks[3].gates[45]` | 2455.2, 753.4, 6.0 |  |
| `Config.bike.tracks[3].gates[46]` | 2419.2, 794.7, 6.0 |  |
| `Config.discord` | -281.5, -600.5, 5.2 |  |
| `Config.hospital` | -275.5, -602.7, 5.2 | 122.8 |
| `Config.jail` | -275.5, -602.7, 5.2 | 122.8 |
| `Config.jump.spots[1]` | -349.0, -660.4, 5.0 |  |
| `Config.jump.spots[1].to` | -488.4, -874.8, 5.0 |  |
| `Config.jump.spots[2]` | 865.5, -608.5, 12.5 |  |
| `Config.jump.spots[2].to` | 1129.7, -745.1, 8.2 |  |
| `Config.jump.spots[3]` | -1240.6, -576.3, 3.0 |  |
| `Config.jump.spots[3].to` | -1697.0, -279.4, 2.9 |  |
| `Config.jump.spots[4]` | -931.6, 1669.6, 24.1 |  |
| `Config.jump.spots[4].to` | -756.4, 1450.9, 2.4 |  |
| `Config.jump.spots[5]` | 2383.2, 270.2, 6.3 |  |
| `Config.jump.spots[5].to` | 2393.9, 511.4, 6.3 |  |
| `Config.meet` | -1103, 651, 8.7 |  |
| `Config.parking[1]` | -282.44, -595.62, 5.22 | 210.0 |
| `Config.parking[2]` | -275.19, -591.43, 5.22 | 210.0 |
| `Config.parking[3]` | -289.85, -599.89, 5.22 | 210.0 |
| `Config.parking[4]` | -269.89, -606.88, 5.22 | 120.0 |
| `Config.parking[5]` | -275.17, -614.77, 5.22 | 120.0 |
| `Config.parking[6]` | -267.94, -587.24, 5.22 | 210.0 |
| `Config.redzone.always[1]` | -1240.0, 1884.0, 6.4 |  |
| `Config.redzone.always[1].up[1]` | -1183.5, 1904.4, 6.5 |  |
| `Config.redzone.always[1].up[2]` | -1304.3, 1916.9, 6.4 |  |
| `Config.redzone.always[1].up[3]` | -1275.3, 1843.0, 6.5 |  |
| `Config.redzone.always[2]` | -1572.0, 161.0, 13.0 |  |
| `Config.redzone.always[2].up[1]` | -1488.5, 205.5, 10.8 |  |
| `Config.redzone.always[2].up[2]` | -1630.7, 181.2, 12.5 |  |
| `Config.redzone.always[2].up[3]` | -1585.6, 67.5, 10.3 |  |
| `Config.redzone.always[3]` | 2151.0, 794.0, 5.8 |  |
| `Config.redzone.always[3].up[1]` | 2240.1, 850.0, 5.8 |  |
| `Config.redzone.always[3].up[2]` | 2038.2, 878.7, 6.9 |  |
| `Config.redzone.always[3].up[3]` | 2199.4, 660.0, 6.1 |  |
| `Config.redzone.always[4]` | 1215.0, -492.0, 14.0 |  |
| `Config.redzone.always[4].up[1]` | 1280.1, -456.9, 15.1 |  |
| `Config.redzone.always[4].up[2]` | 1183.2, -461.6, 14.0 |  |
| `Config.redzone.always[4].up[3]` | 1201.1, -553.5, 14.0 |  |
| `Config.redzone.always[5]` | 1015.0, -660.0, 14.2 |  |
| `Config.redzone.always[5].up[1]` | 1087.8, -616.5, 13.5 |  |
| `Config.redzone.always[5].up[2]` | 954.4, -622.3, 14.3 |  |
| `Config.redzone.always[5].up[3]` | 1083.2, -642.9, 13.4 |  |
| `Config.scenery.cars[1]` | -293.46, -601.97, 3.9 | 30 |
| `Config.scenery.cars[2]` | -286.14, -597.76, 3.9 | 210 |
| `Config.scenery.cars[3]` | -271.55, -589.32, 3.9 | 30 |
| `Config.scenery.cars[4]` | -253.9, -608.12, 3.9 | 270 |
| `Config.scenery.cars[5]` | -253.9, -612.29, 3.9 | 270 |
| `Config.scenery.cars[6]` | -253.5, -620.62, 3.9 | 90 |
| `Config.scenery.cars[7]` | -254.05, -629.16, 3.9 | 90 |
| `Config.scenery.cars[8]` | -301.5, -619.5, 4 |  |
| `Config.scenery.dealer.cars[1]` | 49.5, 797, 13.66 |  |
| `Config.scenery.dealer.cars[2]` | 49.5, 790.4, 13.66 |  |
| `Config.scenery.dealer.cars[3]` | 70.75, 811.6, 13.66 | 90 |
| `Config.scenery.dealer.cars[4]` | 77.4, 811.6, 13.66 | 90 |
| `Config.scenery.dealer.lights[1]` | 46.8, 797, 16.5 |  |
| `Config.scenery.dealer.lights[2]` | 70, 814.6, 16.5 |  |
| `Config.scenery.dealer.objects[1]` | 58, 810.7, 13.66 |  |
| `Config.scenery.dealer.objects[2]` | 49.5, 786.9, 13.66 | 90 |
| `Config.scenery.dealer.objects[3]` | 49.5, 793.7, 13.66 | 90 |
| `Config.scenery.dealer.objects[4]` | 49.5, 800.4, 13.66 | 90 |
| `Config.scenery.dealer.objects[5]` | 58.9, 814.4, 13.66 |  |
| `Config.scenery.dealer.objects[6]` | 74, 811.6, 13.66 |  |
| `Config.scenery.dealer.objects[7]` | 80.9, 811.6, 13.66 |  |
| `Config.scenery.dealer.people[1]` | 55.8, 811.3, 14.66 |  |
| `Config.scenery.dealer.people[2]` | 55.8, 812.7, 14.66 | 180 |
| `Config.scenery.freight.objects[1]` | -603, 270, 3.7 | 90 |
| `Config.scenery.freight.objects[2]` | -595, 270, 3.7 |  |
| `Config.scenery.freight.objects[3]` | 2315, 76, 4.9 |  |
| `Config.scenery.freight.objects[4]` | 2315, 83, 4.9 | 270 |
| `Config.scenery.freight.objects[5]` | -922, 296, 3.5 |  |
| `Config.scenery.freight.objects[6]` | -922, 302, 3.5 | 90 |
| `Config.scenery.lights[1]` | -310, -600, 7 |  |
| `Config.scenery.lights[2]` | -253, -614.4, 7 |  |
| `Config.scenery.lights[3]` | -298.2, -622, 7 |  |
| `Config.scenery.lights[4]` | -316.2, -596, 6 |  |
| `Config.scenery.lights[5]` | -306, -611.9, 6 |  |
| `Config.scenery.lights[6]` | -254.5, -626, 7 |  |
| `Config.scenery.meet.lights[1]` | -1109, 663, 12 |  |
| `Config.scenery.meet.lights[2]` | -1096, 663, 12 |  |
| `Config.scenery.meet.lights[3]` | -1112, 633, 12 |  |
| `Config.scenery.meet.lights[4]` | -1096, 633, 12 |  |
| `Config.scenery.meet.objects[1]` | -1109, 663, 7.8 |  |
| `Config.scenery.meet.objects[2]` | -1096, 663, 7.5 |  |
| `Config.scenery.meet.objects[3]` | -1112, 633, 7.88 |  |
| `Config.scenery.meet.objects[4]` | -1096, 633, 7.5 |  |
| `Config.scenery.meet.objects[5]` | -1108, 632, 7.77 | 180 |
| `Config.scenery.meet.objects[6]` | -1110, 635, 7.82 | 90 |
| `Config.scenery.meet.objects[7]` | -1112, 663, 7.88 |  |
| `Config.scenery.meet.objects[8]` | -1095, 663, 7.5 |  |
| `Config.scenery.meet.objects[9]` | -1110.5, 632, 7.84 |  |
| `Config.scenery.meet.people[1]` | -1106.8, 635, 8.74 | 340 |
| `Config.scenery.objects[1]` | -309, -618.7, 4 |  |
| `Config.scenery.objects[2]` | -305.6, -618.7, 4 |  |
| `Config.scenery.objects[3]` | -308.8, -613.8, 4 |  |
| `Config.scenery.objects[4]` | -308.4, -611.8, 4 |  |
| `Config.scenery.objects[5]` | -306.8, -613.9, 4 |  |
| `Config.scenery.objects[6]` | -305.3, -613.9, 4 |  |
| `Config.scenery.objects[7]` | -306, -611.9, 4 |  |
| `Config.scenery.objects[8]` | -298.2, -622, 4 |  |
| `Config.scenery.objects[9]` | -252.6, -623.7, 3.9 | 90 |
| `Config.scenery.objects[10]` | -252, -626, 3.9 |  |
| `Config.scenery.objects[11]` | -252, -626.7, 3.9 |  |
| `Config.scenery.objects[12]` | -254.1, -624.85, 3.9 |  |
| `Config.scenery.objects[13]` | -254.2, -626.5, 3.9 |  |
| `Config.scenery.objects[14]` | -255.3, -623.5, 3.9 |  |
| `Config.scenery.objects[15]` | -255.7, -624.8, 3.9 |  |
| `Config.scenery.objects[16]` | -256.2, -631, 3.9 |  |
| `Config.scenery.objects[17]` | -314.8, -601.7, 4 |  |
| `Config.scenery.objects[18]` | -309.5, -600, 4 | 90 |
| `Config.scenery.objects[19]` | -318, -597, 4 |  |
| `Config.scenery.objects[20]` | -318, -597.9, 4 |  |
| `Config.scenery.objects[21]` | -318, -596.1, 4 | 180 |
| `Config.scenery.objects[22]` | -314.5, -598, 4 |  |
| `Config.scenery.objects[23]` | -314.5, -598.9, 4 |  |
| `Config.scenery.objects[24]` | -314.5, -597.1, 4 | 180 |
| `Config.scenery.objects[25]` | -311, -595.5, 4 | 90 |
| `Config.scenery.objects[26]` | -310.2, -602.4, 4 |  |
| `Config.scenery.people[1]` | -302.6, -613.5, 5 | 270 |
| `Config.scenery.people[2]` | -255.7, -626.9, 4.9 | 90 |
| `Config.scenery.people[3]` | -310.9, -600, 5 | 270 |
| `Config.scenery.people[4]` | -312.6, -599.6, 5 | 250 |
| `Config.scenery.people[5]` | -317, -595, 5 | 270 |
| `Config.scenery.people[6]` | -315.9, -595.4, 5 | 90 |
| `Config.scenery.yard.cars[1]` | -2027, -441.8, 3.5 | 90 |
| `Config.scenery.yard.lights[1]` | -2036, -439, 9 |  |
| `Config.scenery.yard.lights[2]` | -1996, -439, 9 |  |
| `Config.scenery.yard.lights[3]` | -2016, -442, 7 |  |
| `Config.scenery.yard.lights[4]` | -2033.2, -441.2, 5 |  |
| `Config.scenery.yard.objects[1]` | -1986.6, -441, 3.5 | 182 |
| `Config.scenery.yard.objects[2]` | -1991.4, -444.2, 3.5 |  |
| `Config.scenery.yard.objects[3]` | -2016, -438.4, 3.5 |  |
| `Config.scenery.yard.objects[4]` | -2020.9, -438.2, 3.5 |  |
| `Config.scenery.yard.objects[5]` | -2012.7, -437.4, 3.5 |  |
| `Config.scenery.yard.objects[6]` | -2011.6, -437.4, 3.5 |  |
| `Config.scenery.yard.objects[7]` | -2009.4, -437.3, 3.5 |  |
| `Config.scenery.yard.objects[8]` | -2007.3, -437.2, 3.5 |  |
| `Config.scenery.yard.objects[9]` | -2005.2, -436.9, 3.5 | 3 |
| `Config.scenery.yard.objects[10]` | -2034.6, -436.9, 3.5 |  |
| `Config.scenery.yard.objects[11]` | -2033.2, -436.8, 3.5 | 4 |
| `Config.scenery.yard.objects[12]` | -2034.3, -438.5, 3.5 | 350 |
| `Config.scenery.yard.objects[13]` | -2031, -437.2, 3.5 | 8 |
| `Config.scenery.yard.objects[14]` | -2028.6, -436.9, 3.5 |  |
| `Config.scenery.yard.objects[15]` | -2027.2, -437.2, 3.5 | 8 |
| `Config.scenery.yard.objects[16]` | -2025.9, -438.6, 3.5 | 20 |
| `Config.scenery.yard.objects[17]` | -2024.3, -436.1, 3.5 |  |
| `Config.scenery.yard.objects[18]` | -2024.3, -436.8, 3.5 |  |
| `Config.scenery.yard.objects[19]` | -2024.95, -436.4, 3.5 |  |
| `Config.scenery.yard.objects[20]` | -2033.2, -441.2, 3.5 |  |
| `Config.scenery.yard.objects[21]` | -2038.2, -436.6, 3.5 | 45 |
| `Config.scenery.yard.objects[22]` | -1992.8, -437, 3.5 | 330 |
| `Config.scenery.yard.people[1]` | -2034.4, -441, 4.5 | 270 |
| `Config.scenery.yard.people[2]` | -2032, -441.1, 4.5 | 90 |
| `Config.spawn` | -275.5, -602.7, 5.2 | 122.8 |
| `Config.trucker.spots[1]` | -302.6, -613.5, 5 | 270 |
| `Config.trucker.spots[2]` | -2010.5, -444.0, 4.5 |  |
| `Config.trucker.spots[3]` | -595, 267, 4.7 | 180 |
| `Config.trucker.spots[4]` | 2318, 83, 5.9 | 270 |
| `Config.trucker.spots[5]` | -925, 302, 4.5 | 90 |

## Ludzie w miejscach i zadaniach

Gra wybiera jeden model z listy, zawsze ten sam dla danego miejsca.

| Typ | Model | Numer |
|---|---|---|
| Bank (`bank`) | `F_Y_BANK_01` | `0x516F7106` |
| Bar (`bar`) | `M_Y_BARMAN_01` | `0x80807842` |
| Baza (`base`) | `M_M_LAWYER_01` | `0x918DD1CF` |
| Sklep z ubraniami (`clothes`) | `F_Y_SHOP_03` | `0x5E8CD2B8` |
| Sklep z ubraniami (`clothes`) | `F_Y_SHOP_04` | `0x6E2671EB` |
| Klub (`club`) | `M_Y_BOUNCER_01` | `0x95DCB0F5` |
| Klub (`club`) | `M_Y_BOUNCER_02` | `0xE79AD470` |
| Salon aut (`dealer`) | `M_Y_BUSINESS_02` | `0x2924DBD8` |
| Salon aut (`dealer`) | `M_M_BUSINESS_03` | `0x976C0D95` |
| Doki (`docks`) | `M_Y_DODGY_01` | `0xBE9A3CD6` |
| Bar szybkiej obsługi (`food`) | `M_M_SHORTORDER` | `0x6FF14E0F` |
| Bar szybkiej obsługi (`food`) | `F_Y_WAITRESS_01` | `0x0171C5D1` |
| Warsztat (`garage`) | `M_Y_MECHANIC_02` | `0xEABA11B9` |
| Handlarz bronią (`guns`) | `M_M_GUNNUT_01` | `0x1CFC648F` |
| Szpital (`hospital`) | `F_Y_NURSE` | `0xB8D8632B` |
| Pacjent (`patient`) | `M_M_GENBUM_01` | `0xBF963CE7` |
| Pacjent (`patient`) | `F_O_MAID_01` | `0xD33B8FE9` |
| Cel patrolu (`patrol`) | `M_Y_STREETPUNK_04` | `0x8D1CBD36` |
| Komisariat (`police`) | `M_M_FATCOP_01` | `0xE9EC3678` |
| Sklep (`shop`) | `M_Y_SHOPASST_01` | `0x15556BF3` |
| Sklep (`shop`) | `M_M_KOREACOOK_01` | `0x959D9B8A` |
| Taksówka (`taxi`) | `F_Y_BUSINESS_01` | `0x1B0DCC86` |
| Taksówka (`taxi`) | `M_Y_BUSINESS_02` | `0x2924DBD8` |
| Świadek (`witness`) | `M_M_GENBUM_01` | `0xBF963CE7` |
| Świadek (`witness`) | `F_O_MAID_01` | `0xD33B8FE9` |
| Kierowca zepsutego auta (`wreck`) | `M_Y_BUSINESS_02` | `0x2924DBD8` |
| Kierowca zepsutego auta (`wreck`) | `F_Y_BUSINESS_01` | `0x1B0DCC86` |
| Plac ciężarówek (`yard`) | `M_M_TRUCKER_01` | `0xFD3979FD` |

## Pozostałe modele

| Gdzie w configu | Model | Numer |
|---|---|---|
| `Config.bike` | `SANCHEZ` | `0x2EF89E46` |
| `Config.bike.tracks[3]` | `SULTANRS` | `0xEE6024BC` |
| `Config.company.cargo[1]` | `FLATBED` | `0x50B0215A` |
| `Config.company.cargo[2]` | `PACKER` | `0x21EEE87D` |
| `Config.jump` | `E2_Parachute` ⚠ | `0x58D6A0A0` |
| `Config.scenery.cars[1]` | `BLISTA` | `0xEB70965F` |
| `Config.scenery.cars[2]` | `SULTAN` | `0x39DA2754` |
| `Config.scenery.cars[3]` | `FUTO` | `0x7836CE2F` |
| `Config.scenery.cars[4]` | `HAKUMAI` | `0xEB9F21D3` |
| `Config.scenery.cars[5]` | `INGOT` | `0xB3206692` |
| `Config.scenery.cars[6]` | `SENTINEL` | `0x50732C82` |
| `Config.scenery.cars[7]` | `RUINER` | `0xF26CEFF9` |
| `Config.scenery.cars[8]` | `FORKLIFT` | `0x58E49664` |
| `Config.scenery.dealer.cars[1]` | `COMET` | `0x3F637729` |
| `Config.scenery.dealer.cars[2]` | `ISSI` ⚠ | `0x730CE01F` |
| `Config.scenery.dealer.cars[3]` | `TURISMO` | `0x8EF34547` |
| `Config.scenery.dealer.cars[4]` | `COMET2` ⚠ | `0xC1AE4D16` |
| `Config.scenery.dealer.objects[1]` | `EC_hbr_bench_1` ⚠ | `0x383A7589` |
| `Config.scenery.dealer.objects[2]` | `GB_plantpotext01` ⚠ | `0xE2961248` |
| `Config.scenery.dealer.objects[3]` | `GB_plantpotext01` ⚠ | `0xE2961248` |
| `Config.scenery.dealer.objects[4]` | `GB_plantpotext01` ⚠ | `0xE2961248` |
| `Config.scenery.dealer.objects[5]` | `GB_plantpotext01` ⚠ | `0xE2961248` |
| `Config.scenery.dealer.objects[6]` | `GB_plantpotext01` ⚠ | `0xE2961248` |
| `Config.scenery.dealer.objects[7]` | `GB_plantpotext01` ⚠ | `0xE2961248` |
| `Config.scenery.dealer.people[1]` | `M_Y_BUSINESS_01` | `0x5B404032` |
| `Config.scenery.dealer.people[2]` | `F_Y_BUSINESS_01` | `0x1B0DCC86` |
| `Config.scenery.freight.objects[1]` | `BM_cont_blue_Low` ⚠ | `0x0B5B5094` |
| `Config.scenery.freight.objects[2]` | `cj_SECURITY_hut_1` ⚠ | `0x31EE5E2B` |
| `Config.scenery.freight.objects[3]` | `BM_cont_Red_low` ⚠ | `0xB3E2D8C0` |
| `Config.scenery.freight.objects[4]` | `cj_SECURITY_hut_1` ⚠ | `0x31EE5E2B` |
| `Config.scenery.freight.objects[5]` | `BM_cont_blue_Low` ⚠ | `0x0B5B5094` |
| `Config.scenery.freight.objects[6]` | `cj_SECURITY_hut_1` ⚠ | `0x31EE5E2B` |
| `Config.scenery.meet.objects[1]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.meet.objects[2]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.meet.objects[3]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.meet.objects[4]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.meet.objects[5]` | `EC_hbr_bench_1` ⚠ | `0x383A7589` |
| `Config.scenery.meet.objects[6]` | `EC_hbr_bench_1` ⚠ | `0x383A7589` |
| `Config.scenery.meet.objects[7]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.meet.objects[8]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.meet.objects[9]` | `GB_plantpotext01` ⚠ | `0xE2961248` |
| `Config.scenery.meet.people[1]` | `M_M_LAWYER_01` | `0x918DD1CF` |
| `Config.scenery.objects[1]` | `BM_cont_blue` ⚠ | `0x6005BC67` |
| `Config.scenery.objects[2]` | `BM_cont_Red` ⚠ | `0x54DF5524` |
| `Config.scenery.objects[3]` | `CJ_IND_CRATE_2` ⚠ | `0xC94E6B80` |
| `Config.scenery.objects[4]` | `BM_IND_CRATE_01` ⚠ | `0x8DAAE29F` |
| `Config.scenery.objects[5]` | `BM_cratepallate` ⚠ | `0xDA87E2AA` |
| `Config.scenery.objects[6]` | `BM_cratepallate` ⚠ | `0xDA87E2AA` |
| `Config.scenery.objects[7]` | `CJ_IND_LIGHT_2` ⚠ | `0x386B3CD1` |
| `Config.scenery.objects[8]` | `CJ_IND_LIGHT_4` ⚠ | `0x388E3D03` |
| `Config.scenery.objects[9]` | `BM_generator_2` ⚠ | `0xC4F70037` |
| `Config.scenery.objects[10]` | `BM_drum_1` ⚠ | `0x5985A1D2` |
| `Config.scenery.objects[11]` | `BM_drum_10` ⚠ | `0xF1D1EE6A` |
| `Config.scenery.objects[12]` | `EC_hbr_trucktyre` ⚠ | `0xF40BE44B` |
| `Config.scenery.objects[13]` | `CJ_Pallet_trolly_2` ⚠ | `0x27229EAF` |
| `Config.scenery.objects[14]` | `CJ_IND_LIGHT_4` ⚠ | `0x388E3D03` |
| `Config.scenery.objects[15]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[16]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[17]` | `BM_newskiosk` ⚠ | `0x9D5BD895` |
| `Config.scenery.objects[18]` | `GB_hotdogstand01` ⚠ | `0x1F5BA936` |
| `Config.scenery.objects[19]` | `GB_CAFEtable1` ⚠ | `0x991C53E3` |
| `Config.scenery.objects[20]` | `GB_CAFEchair1` ⚠ | `0x1D4C9CC3` |
| `Config.scenery.objects[21]` | `GB_CAFEchair1` ⚠ | `0x1D4C9CC3` |
| `Config.scenery.objects[22]` | `GB_CAFEtable1` ⚠ | `0x991C53E3` |
| `Config.scenery.objects[23]` | `GB_CAFEchair1` ⚠ | `0x1D4C9CC3` |
| `Config.scenery.objects[24]` | `GB_CAFEchair1` ⚠ | `0x1D4C9CC3` |
| `Config.scenery.objects[25]` | `EC_hbr_bench_2` ⚠ | `0x5EBC4290` |
| `Config.scenery.objects[26]` | `CJ_BIN_1` ⚠ | `0x94A8F60F` |
| `Config.scenery.people[1]` | `M_M_BUSINESS_03` | `0x976C0D95` |
| `Config.scenery.people[2]` | `M_Y_MECHANIC_02` | `0xEABA11B9` |
| `Config.scenery.people[3]` | `M_Y_VENDOR` | `0xF4E8205B` |
| `Config.scenery.people[4]` | `F_Y_BUSINESS_01` | `0x1B0DCC86` |
| `Config.scenery.people[5]` | `M_Y_BUSINESS_01` | `0x5B404032` |
| `Config.scenery.people[6]` | `M_M_SELLER_01` | `0x1916A97C` |
| `Config.scenery.yard.cars[1]` | `FORKLIFT` | `0x58E49664` |
| `Config.scenery.yard.objects[1]` | `EC_trailer_Ptank1` ⚠ | `0x72624C72` |
| `Config.scenery.yard.objects[2]` | `CJ_IND_WOODPILE_5` ⚠ | `0xCEDACBCF` |
| `Config.scenery.yard.objects[3]` | `CJ_PORTA_CABIN_1` ⚠ | `0x4C3399C2` |
| `Config.scenery.yard.objects[4]` | `CJ_PORTA_CABIN_1` ⚠ | `0x4C3399C2` |
| `Config.scenery.yard.objects[5]` | `BM_vend_soda1` ⚠ | `0x86CEB6CC` |
| `Config.scenery.yard.objects[6]` | `BM_vend_snak` ⚠ | `0xAA9FA0ED` |
| `Config.scenery.yard.objects[7]` | `EC_hbr_bench_1` ⚠ | `0x383A7589` |
| `Config.scenery.yard.objects[8]` | `CJ_BIN_1` ⚠ | `0x94A8F60F` |
| `Config.scenery.yard.objects[9]` | `GB_portaloo01` ⚠ | `0x2D6A9CC9` |
| `Config.scenery.yard.objects[10]` | `BM_IND_CRATE_03` ⚠ | `0x67EE9727` |
| `Config.scenery.yard.objects[11]` | `BM_IND_CRATE_02` ⚠ | `0x81B5CAB5` |
| `Config.scenery.yard.objects[12]` | `BM_IND_CRATE_02` ⚠ | `0x81B5CAB5` |
| `Config.scenery.yard.objects[13]` | `BM_IND_CRATE_01` ⚠ | `0x8DAAE29F` |
| `Config.scenery.yard.objects[14]` | `BM_cratepallate` ⚠ | `0xDA87E2AA` |
| `Config.scenery.yard.objects[15]` | `BM_cratepallate` ⚠ | `0xDA87E2AA` |
| `Config.scenery.yard.objects[16]` | `CJ_Pallet_trolly_2` ⚠ | `0x27229EAF` |
| `Config.scenery.yard.objects[17]` | `BM_drum_1` ⚠ | `0x5985A1D2` |
| `Config.scenery.yard.objects[18]` | `BM_drum_10` ⚠ | `0xF1D1EE6A` |
| `Config.scenery.yard.objects[19]` | `BM_drum_10` ⚠ | `0xF1D1EE6A` |
| `Config.scenery.yard.objects[20]` | `CJ_BRIAZER` ⚠ | `0x1AE7947B` |
| `Config.scenery.yard.objects[21]` | `CJ_IND_LIGHT_1` ⚠ | `0x42945123` |
| `Config.scenery.yard.objects[22]` | `CJ_IND_LIGHT_1` ⚠ | `0x42945123` |
| `Config.scenery.yard.people[1]` | `M_Y_CONSTRUCT_01` | `0xD4F6DA2A` |
| `Config.scenery.yard.people[2]` | `M_Y_CONSTRUCT_02` | `0xC371B720` |
| `Config.spawn` | `M_Y_MULTIPLAYER` | `0x879495E2` |
| `Config.trucker.cargo[1]` | `BURRITO` | `0xAFBB2CA4` |
| `Config.trucker.cargo[2]` | `MULE` | `0x35ED670B` |
| `Config.trucker.cargo[3]` | `BURRITO` | `0xAFBB2CA4` |
| `Config.trucker.cargo[4]` | `MULE` | `0x35ED670B` |
| `Config.trucker.cargo[5]` | `BURRITO` | `0xAFBB2CA4` |
| `Config.trucker.spots[1]` | `M_M_BUSINESS_03` | `0x976C0D95` |
| `Config.waves.levels[1]` | `M_Y_GALB_LO_01` | `0xE1F6A366` |
| `Config.waves.levels[2]` | `M_Y_GJAM_LO_01` | `0xA691BED3` |
| `Config.waves.levels[3]` | `M_Y_GTRI_LO_01` | `0xBF635A9F` |
| `Config.waves.levels[4]` | `M_Y_GMAF_LO_01` | `0x03DBB737` |
| `Config.waves.levels[5]` | `M_Y_GMAF_HI_01` | `0xEDFA50E3` |

## Skiny graczy

Numer stroju to pozycja na liście roli.

### Cywil

| Nr | Nazwa | Model | Numer | Poziom | Cena |
|---|---|---|---|---|---|
| 1 | Przybysz | `M_Y_MULTIPLAYER` | `0x879495E2` | 1 | $0 |
| 2 | Przybyszka | `F_Y_MULTIPLAYER` | `0xD9BDC03A` | 1 | $0 |
| 3 | Chłopak z dzielnicy | `M_Y_GENSTREET_11` | `0xD7A357ED` | 1 | $100 |
| 4 | Dziewczyna z ulicy | `F_Y_STREET_02` | `0xCA5194CB` | 1 | $100 |
| 5 | Skater | `M_Y_SKATEBIKE_01` | `0x68A019EE` | 2 | $200 |
| 6 | Luźny styl | `F_Y_PCOOL_01` | `0x9568444C` | 3 | $300 |
| 7 | Punk | `M_Y_STREETPUNK_02` | `0xD3E34ABA` | 4 | $400 |
| 8 | Złodziejaszek | `M_Y_THIEF` | `0xB2F9C1A1` | 6 | $700 |
| 9 | Bizneswoman | `F_Y_BUSINESS_01` | `0x1B0DCC86` | 8 | $1200 |
| 10 | Biznesmen | `M_Y_BUSINESS_01` | `0x5B404032` | 8 | $1200 |
| 11 | Twardziel | `M_Y_HARDMAN_01` | `0xAB537AD4` | 11 | $2000 |
| 12 | Handlarz | `M_Y_DEALER` | `0xB380C536` | 14 | $3000 |
| 13 | Dama z towarzystwa | `F_Y_SOCIALITE` | `0x4680C12E` | 17 | $5000 |
| 14 | Gangster w garniturze | `M_Y_GMAF_HI_01` | `0xEDFA50E3` | 20 | $8000 |
| 15 | Człowiek ze Wschodu | `M_M_GRU2_HI_01` | `0x6F31C4B4` | 24 | $12000 |
| 16 | Boss mafii | `M_O_MPMOBBOSS` | `0x463E4B5D` | 30 | $25000 |

### Policjant

| Nr | Nazwa | Model | Numer | Poziom | Cena |
|---|---|---|---|---|---|
| 1 | Patrolowy | `M_Y_COP` | `0xF5148AB2` | 1 | $0 |
| 2 | Sierżant przy kości | `M_M_FATCOP_01` | `0xE9EC3678` | 2 | $0 |
| 3 | Drogówka | `M_Y_COP_TRAFFIC` | `0xA576D885` | 4 | $0 |
| 4 | Policja stanowa | `M_Y_STROOPER` | `0xFAAD5B99` | 8 | $0 |
| 5 | Agent federalny | `M_M_FBI` | `0xC46CBC16` | 12 | $0 |
| 6 | Antyterrorysta | `M_Y_SWAT` | `0xC41C88BE` | 18 | $0 |

### Medyk

| Nr | Nazwa | Model | Numer | Poziom | Cena |
|---|---|---|---|---|---|
| 1 | Ratownik | `M_Y_PMEDIC` | `0xB9F5BEA0` | 1 | $0 |
| 2 | Pielęgniarka | `F_Y_NURSE` | `0xB8D8632B` | 2 | $0 |
| 3 | Chirurg | `M_M_DOC_SCRUBS_01` | `0x0D13AEF5` | 4 | $0 |
| 4 | Lekarka | `F_Y_DOCTOR_01` | `0x14A4B50F` | 7 | $0 |
| 5 | Ordynator | `M_M_DOCTOR_01` | `0xB940B896` | 10 | $0 |

### Mechanik

| Nr | Nazwa | Model | Numer | Poziom | Cena |
|---|---|---|---|---|---|
| 1 | Mechanik | `M_Y_MECHANIC_02` | `0xEABA11B9` | 1 | $0 |
| 2 | Pomoc drogowa | `M_M_TRUCKER_01` | `0xFD3979FD` | 2 | $0 |
| 3 | Majster | `M_Y_CONSTRUCT_01` | `0xD4F6DA2A` | 4 | $0 |
| 4 | Mechanik lotniczy | `M_Y_AIRWORKER` | `0xA8B24166` | 7 | $0 |
| 5 | Kierownik warsztatu | `M_M_FACTORY_01` | `0x2FB107C1` | 10 | $0 |

## Auta w salonie

| Klucz | Nazwa | Model | Numer | Grupa | Poziom | Cena |
|---|---|---|---|---|---|---|
| `faggio` | Faggio | `FAGGIO` | `0x9229E4EB` | bikes | 1 | $800 |
| `faggio2` | Faggio Classic | `FAGGIO2` | `0x0350D1AB` | bikes | 1 | $1500 |
| `manana` | Manana | `MANANA` | `0x81634188` | cars | 1 | $1800 |
| `panto` | Panto | `PANTO` ⚠ | `0xE644E480` | cars | 1 | $2100 |
| `blista` | Blista | `BLISTA` | `0xEB70965F` | cars | 1 | $2500 |
| `burrito` | Burrito | `BURRITO` | `0xAFBB2CA4` | trucks | 1 | $6000 |
| `caddy` | Caddy | `CADDY` | `0x44623884` | cars | 2 | $3000 |
| `asea` | Asea | `ASEA` ⚠ | `0x94204D89` | cars | 2 | $3200 |
| `issi` | Issi 1959 | `ISSI` ⚠ | `0x730CE01F` | cars | 2 | $3500 |
| `sanchez` | Sanchez | `SANCHEZ` | `0x2EF89E46` | bikes | 2 | $4000 |
| `peyote` | Peyote | `PEYOTE` | `0x6D19CCBC` | cars | 3 | $4500 |
| `futo` | Futo | `FUTO` | `0x7836CE2F` | sport | 3 | $5000 |
| `tornado` | Tornado | `TORNADO` ⚠ | `0x1BB290BC` | cars | 3 | $5200 |
| `mule` | Mule | `MULE` | `0x35ED670B` | trucks | 3 | $12000 |
| `voodoo` | Voodoo | `VOODOO` | `0x779B4F2D` | cars | 4 | $6000 |
| `pcj` | PCJ-600 | `PCJ` | `0xC9CEAF06` | bikes | 4 | $7000 |
| `ruiner` | Ruiner | `RUINER` | `0xF26CEFF9` | cars | 4 | $7000 |
| `drift_futo` | Futo Drift | `FUTO` | `0x7836CE2F` | drift | 4 | $8000 |
| `buccaneer` | Buccaneer | `BUCCANEER` | `0xD756460C` | cars | 5 | $8000 |
| `vigero` | Vigero | `VIGERO` | `0xCEC6B9B7` | cars | 5 | $9500 |
| `vader` | Vader | `VADER` | `0xF79A00F7` | bikes | 5 | $10000 |
| `boor` | Boor | `BOOR` ⚠ | `0x3B639C8D` | suv | 5 | $12500 |
| `flatbed` | Flatbed | `FLATBED` | `0x50B0215A` | trucks | 5 | $24000 |
| `stallion` | Stallion | `STALION` | `0x72A4C31E` | cars | 6 | $10500 |
| `picador` | Picador | `PICADOR` ⚠ | `0x59E0FBF3` | cars | 6 | $11500 |
| `sabre` | Sabre | `SABRE` | `0xE53C7459` | cars | 6 | $12000 |
| `zombie` | Zombie | `ZOMBIEB` | `0xDE05FB87` | bikes | 6 | $13000 |
| `kanjo` | Blista Kanjo | `KANJO` ⚠ | `0x18619B7E` | sport | 6 | $13500 |
| `landstalker` | Landstalker | `LANDSTALKER` | `0x4BA4E8DC` | suv | 6 | $14000 |
| `dukes` | Dukes | `DUKES` | `0x2B26F456` | cars | 7 | $15000 |
| `nrg` | NRG 900 | `NRG900` | `0x47B9138A` | bikes | 7 | $16000 |
| `sentinel` | Sentinel | `SENTINEL` | `0x50732C82` | sport | 7 | $17000 |
| `sultan2` | Sultan 1998 | `SULTAN2` ⚠ | `0x3404691C` | sport | 7 | $18000 |
| `rebla` | Rebla | `REBLA` | `0x04F48FC4` | suv | 7 | $19000 |
| `packer` | Packer | `PACKER` | `0x21EEE87D` | trucks | 7 | $36000 |
| `slamvan` | Slamvan | `SLAMVAN` | `0x2B7F9DE3` | cars | 8 | $18000 |
| `phoenix` | Phoenix | `PHOENIX` ⚠ | `0x831A21D5` | cars | 8 | $20000 |
| `sultan` | Sultan | `SULTAN` | `0x39DA2754` | sport | 8 | $20000 |
| `bobber` | Bobber | `BOBBER` | `0x92E56A2C` | bikes | 8 | $21000 |
| `yosemite2` | Yosemite | `YOSEMITE2` ⚠ | `0x64F49967` | suv | 8 | $22000 |
| `drift_sentinel` | Sentinel Drift | `SENTINEL` | `0x50732C82` | drift | 8 | $24000 |
| `sabregt` | Sabre GT | `SABREGT` | `0x9B909C94` | cars | 9 | $22000 |
| `gauntlet` | Gauntlet 1970 | `GAUNTLET` ⚠ | `0x94B395C5` | cars | 9 | $24000 |
| `cavalcade` | Cavalcade | `CAVALCADE` | `0x779F23AA` | suv | 9 | $27000 |
| `remus` | Remus Drift | `REMUS` ⚠ | `0x5216AD5E` | drift | 9 | $27000 |
| `bati` | Bati 800 | `BATI2` | `0xCADD5D2D` | bikes | 9 | $28000 |
| `tampa` | Tampa | `TAMPA` | `0x39F9C898` | cars | 10 | $26000 |
| `kuruma` | Kuruma | `KURUMA` ⚠ | `0xAE2BFE94` | sport | 10 | $27500 |
| `drift_sabregt` | Sabre GT Drift | `SABREGT` | `0x9B909C94` | drift | 10 | $30000 |
| `schafter` | Schafter | `SCHAFTER3` | `0xA774B5A6` | sport | 10 | $30000 |
| `huntley` | Huntley Sport | `HUNTLEY` | `0x1D06D681` | suv | 10 | $32000 |
| `akuma` | Akuma | `AKUMA` | `0x63ABADE7` | bikes | 11 | $34000 |
| `patriot` | Patriot | `PATRIOT` | `0xCFCFEB3B` | suv | 11 | $35000 |
| `z190` | 190Z Drift | `Z190` ⚠ | `0x3201DD49` | drift | 11 | $37000 |
| `buffalo` | Buffalo | `BUFFALO` | `0xEDD516C6` | sport | 11 | $38000 |
| `rocoto` | Rocoto | `ROCOTO` ⚠ | `0x7F5C91F1` | suv | 12 | $39000 |
| `elegy2` | Elegy 1989 | `ELEGY2` ⚠ | `0xDE3D9D22` | sport | 12 | $40000 |
| `hexer` | Hexer | `HEXER` | `0x11F76C14` | bikes | 12 | $42000 |
| `feltzer` | Feltzer | `FELTZER` | `0xBE9075F1` | sport | 12 | $43000 |
| `serrano` | Serrano | `SERRANO` | `0x4FB1A214` | suv | 13 | $46000 |
| `drift_buffalo` | Buffalo Drift | `BUFFALO` | `0xEDD516C6` | drift | 13 | $50000 |
| `sultanrs` | Sultan RS | `SULTANRS` | `0xEE6024BC` | sport | 14 | $50000 |
| `baller` | Baller | `BALLER` ⚠ | `0xCFCA3668` | suv | 14 | $52000 |
| `double` | Double T | `DOUBLE` | `0x9C669788` | bikes | 14 | $52000 |
| `elegy` | Elegy RH8 | `ELEGY` ⚠ | `0x0BBA2261` | sport | 14 | $54000 |
| `banshee` | Banshee | `BANSHEE` | `0xC1E908D2` | sport | 15 | $58000 |
| `cavalcade2` | Cavalcade FXT | `CAVALCADE2` | `0xD0EB2BE5` | suv | 15 | $60000 |
| `comet2` | Comet 1975 | `COMET2` ⚠ | `0xC1AE4D16` | sport | 15 | $60000 |
| `rt3000` | RT3000 Drift | `RT3000` ⚠ | `0xE505CF99` | drift | 15 | $62000 |
| `supergt` | SuperGT | `SUPERGT` | `0x6C9962A9` | sport | 16 | $65000 |
| `hakuchou` | Hakuchou | `HAKUCHOU` | `0x4B6C568A` | bikes | 17 | $70000 |
| `coquette` | Coquette | `COQUETTE` | `0x067BC037` | sport | 17 | $72000 |
| `drift_banshee` | Banshee Drift | `BANSHEE` | `0xC1E908D2` | drift | 17 | $74000 |
| `comet` | Comet | `COMET` | `0x3F637729` | sport | 18 | $80000 |
| `felon` | Felon | `FELON` ⚠ | `0xE8A8BDA8` | cars | 19 | $85000 |
| `hellfury` | Hellfury | `HELLFURY` | `0x22DC8E7F` | bikes | 19 | $90000 |
| `torero` | Torero | `TORERO` ⚠ | `0x59A9E570` | sport | 19 | $95000 |
| `cognoscenti` | Cognoscenti | `COGNOSCENTI` | `0x86FE0B60` | cars | 20 | $100000 |
| `drift_comet` | Comet Drift | `COMET` | `0x3F637729` | drift | 20 | $100000 |
| `f620` | F620 | `F620` | `0xDCBCBE48` | sport | 21 | $110000 |
| `turismo2` | Turismo 1987 | `TURISMO2` ⚠ | `0xC575DF11` | sport | 21 | $115000 |
| `turismo` | Turismo | `TURISMO` | `0x8EF34547` | sport | 22 | $125000 |
| `cheetah1` | Cheetah 1984 | `CHEETAH1` ⚠ | `0x1D19FEF0` | sport | 23 | $135000 |
| `infernus` | Infernus | `INFERNUS` | `0x18F25AC7` | sport | 25 | $150000 |
| `vacca` | Vacca | `VACCA` ⚠ | `0x142E0DC3` | sport | 26 | $165000 |
| `superd` | Super Diamond | `SUPERD` | `0x42F2ED16` | cars | 27 | $180000 |
| `bullet` | Bullet GT | `BULLET` | `0x9AE6DDA1` | sport | 28 | $200000 |
| `adder` | Adder | `ADDER` ⚠ | `0xB779A091` | sport | 30 | $230000 |
| `stretch` | Stretch | `STRETCH` | `0x8B13F083` | cars | 30 | $250000 |

Najem od drugiej dostawy kosztuje 30% stawki przed premią firmy. Odzyskanie wraku u dyspozytora: BURRITO $600, MULE $1200, FLATBED $2400, PACKER $3600.

## Auta służbowe

| Rola | Model | Numer | Od poziomu |
|---|---|---|---|
| cop | `POLICE` | `0x79FBB0C5` | 1 |
| cop | `POLICE3` | `0x71FA16EA` | 1 |
| cop | `POLICEB` | `0xFDEFAEC3` | 3 |
| cop | `POLICE2` | `0x9F05F101` | 5 |
| cop | `POLICEW` | `0x36299F36` | 6 |
| cop | `POLICE4` | `0x8A63C7B9` | 8 |
| cop | `POLPATRIOT` | `0xEB221FC2` | 10 |
| cop | `FBI` | `0x432EA949` | 15 |
| cop | `NOOSE` | `0x08DE2A8B` | 20 |
| mech | `BOBCAT` | `0x4020325C` | 1 |
| med | `AMBULANCE` | `0x45D56ADA` | 1 |
| taxi | `TAXI` | `0xC703DB5F` | 1 |

## Auta do kradzieży na eksport

| Model | Numer |
|---|---|
| `FEROCI` | `0x3A196CEA` |
| `ORACLE` | `0x506434F6` |
| `PRES` | `0x8B0D2BA6` |
| `SCHAFTER` | `0xECC96C3F` |
| `ADMIRAL` | `0x4B5C5320` |
| `INTRUDER` | `0x34DD8AA1` |
| `CHAVOS` | `0xFBFD5B62` |
| `LOKUS` | `0xFDCAF758` |
| `PMP600` | `0x5208A519` |
| `WASHINGTON` | `0x69F06B57` |

## Bronie w sklepie

| Klucz | Nazwa | Numer w grze | Amunicja | Poziom | Cena |
|---|---|---|---|---|---|
| `bat` | Kij bejsbolowy | 1 | 1 | 1 | $100 |
| `knife` | Nóż | 3 | 1 | 1 | $150 |
| `pistol` | Pistolet | 7 | 120 | 2 | $600 |
| `shotgun` | Strzelba pompowa | 11 | 40 | 4 | $1500 |
| `uzi` | Mikro pistolet maszynowy | 12 | 300 | 6 | $2500 |
| `deagle` | Pistolet bojowy | 9 | 80 | 8 | $3000 |
| `mp5` | Pistolet maszynowy | 13 | 300 | 10 | $4500 |
| `molotov` | Koktajl Mołotowa | 5 | 5 | 12 | $5000 |
| `ak47` | Karabin szturmowy | 14 | 240 | 14 | $8000 |
| `m4` | Karabinek | 15 | 240 | 16 | $10000 |
| `sniper` | Karabin snajperski | 17 | 30 | 20 | $15000 |

## ⚠ Modele spoza list GTA IV i TBoGT (63)

`ADDER`, `ASEA`, `BALLER`, `BM_CONE_1`, `BM_IND_CRATE_01`, `BM_IND_CRATE_02`, `BM_IND_CRATE_03`, `BM_cont_Red`, `BM_cont_Red_low`, `BM_cont_blue`, `BM_cont_blue_Low`, `BM_cratepallate`, `BM_drum_1`, `BM_drum_10`, `BM_generator_2`, `BM_newskiosk`, `BM_vend_snak`, `BM_vend_soda1`, `BOOR`, `CHEETAH1`, `CJ_BARRIER_8`, `CJ_BIN_1`, `CJ_BRIAZER`, `CJ_IND_CRATE_2`, `CJ_IND_LIGHT_1`, `CJ_IND_LIGHT_2`, `CJ_IND_LIGHT_4`, `CJ_IND_WOODPILE_5`, `CJ_PORTA_CABIN_1`, `CJ_Pallet_trolly_2`, `COMET2`, `E2_Parachute`, `EC_hbr_bench_1`, `EC_hbr_bench_2`, `EC_hbr_trucktyre`, `EC_trailer_Ptank1`, `ELEGY`, `ELEGY2`, `FELON`, `GAUNTLET`, `GB_CAFEchair1`, `GB_CAFEtable1`, `GB_hotdogstand01`, `GB_plantpotext01`, `GB_portaloo01`, `ISSI`, `KANJO`, `KURUMA`, `NY_MAN_FD_LAMP1`, `PANTO`, `PHOENIX`, `PICADOR`, `REMUS`, `ROCOTO`, `RT3000`, `SULTAN2`, `TORERO`, `TORNADO`, `TURISMO2`, `VACCA`, `YOSEMITE2`, `Z190`, `cj_SECURITY_hut_1`

Serwer ma epizod 2 (TBoGT), a dokumentacja HappinessMP nie wymienia ich ani przy GTA IV, ani przy TBoGT. **Mogą się nie wczytać.** W grze wystarczy podejść do sprzedawcy w salonie i wybrać takie auto: jeśli obok menu nic się nie pojawi, a w logu gry jest `Nie wczytano modelu`, trzeba je usunąć albo podmienić. Kupno auta, którego gra nie ma, i tak pobierze pieniądze.
