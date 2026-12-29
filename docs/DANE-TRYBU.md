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
| 25 | Komisariat (`police`) | -411.7, 1125.7, 13.4 |  |  |  | parking komisariatu |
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
| 43 | Baza (`base`) | -278.9, -604.8, 5.2 |  |  |  | 4 m przed startem |
| 44 | Warsztat (`garage`) | -269.0, -627.0, 5.2 |  |  | $500-900, 40 s | warsztat przy bazie, wyspa między jezdniami pętli przed ratuszem |
| 45 | Plac ciężarówek (`yard`) | -2010.5, -444.0, 4.5 |  |  |  | plac ciężarówek w Acter, Alderney |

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
| `Config.parking[1]` | -282.05, -596.25, 5.22 | 30.0 |
| `Config.parking[2]` | -274.74, -592.4, 5.22 | 40.0 |
| `Config.parking[3]` | -289.12, -600.44, 5.22 | 215.0 |
| `Config.parking[4]` | -269.05, -606.15, 5.22 | 304.2 |
| `Config.parking[5]` | -275.85, -615.24, 5.22 | 305.0 |
| `Config.parking[6]` | -267.71, -588.33, 5.22 | 210.0 |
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
| `Config.scenery.cars[1]` | -301, -621.5, 4.1 | 5 |
| `Config.scenery.cars[2]` | -307, -621.5, 4.1 | 180 |
| `Config.scenery.cars[3]` | -313, -621.5, 4.1 | 355 |
| `Config.scenery.cars[4]` | -319, -621.5, 4.1 |  |
| `Config.scenery.cars[5]` | -325.5, -619, 4.1 | 90 |
| `Config.scenery.lights[1]` | -298, -603, 7 |  |
| `Config.scenery.lights[2]` | -304, -598, 7 |  |
| `Config.scenery.lights[3]` | -267.9, -613.2, 7 |  |
| `Config.scenery.lights[4]` | -298, -615, 7 |  |
| `Config.scenery.lights[5]` | -322, -615, 7 |  |
| `Config.scenery.lights[6]` | -341, -620, 7 |  |
| `Config.scenery.objects[1]` | -268.8, -619.2, 4.1 |  |
| `Config.scenery.objects[2]` | -266.1, -619.2, 4.1 | 90 |
| `Config.scenery.objects[3]` | -270.3, -617.4, 4.1 |  |
| `Config.scenery.objects[4]` | -269.6, -616.9, 4.1 |  |
| `Config.scenery.objects[5]` | -266.2, -617.3, 4.1 |  |
| `Config.scenery.objects[6]` | -269.6, -613.2, 4.1 |  |
| `Config.scenery.objects[7]` | -267.9, -613.2, 4.1 |  |
| `Config.scenery.objects[8]` | -271.3, -618.7, 4.1 |  |
| `Config.scenery.objects[9]` | -271.6, -621.6, 4.1 |  |
| `Config.scenery.objects[10]` | -264.9, -618.0, 4.1 |  |
| `Config.scenery.objects[11]` | -265.1, -621.8, 4.1 |  |
| `Config.scenery.objects[12]` | -280.6, -588.9, 4.1 | 30 |
| `Config.scenery.objects[13]` | -292.0, -606, 4.1 |  |
| `Config.scenery.objects[14]` | -296, -601, 4.1 | 120 |
| `Config.scenery.objects[15]` | -293, -596, 4.1 | 30 |
| `Config.scenery.objects[16]` | -291.2, -595, 4.1 |  |
| `Config.scenery.objects[17]` | -296, -597.7, 4.1 | 120 |
| `Config.scenery.objects[18]` | -296.6, -596.6, 4.1 | 120 |
| `Config.scenery.objects[19]` | -298, -603, 4.1 |  |
| `Config.scenery.objects[20]` | -285, -590, 4.1 | 30 |
| `Config.scenery.objects[21]` | -283.3, -589, 4.1 |  |
| `Config.scenery.objects[22]` | -273, -585, 4.1 |  |
| `Config.scenery.objects[23]` | -271, -583.2, 4.1 | 30 |
| `Config.scenery.objects[24]` | -269, -582.1, 4.1 | 30 |
| `Config.scenery.objects[25]` | -266.2, -615.8, 4.1 |  |
| `Config.scenery.objects[26]` | -269.4, -615.3, 4.1 |  |
| `Config.scenery.objects[27]` | -254.732, -599.196, 4.1 | 30 |
| `Config.scenery.objects[28]` | -253.606, -598.546, 4.1 | 30 |
| `Config.scenery.objects[29]` | -251.268, -597.196, 4.1 | 30 |
| `Config.scenery.objects[30]` | -260.732, -588.804, 4.1 | 30 |
| `Config.scenery.objects[31]` | -259.606, -588.154, 4.1 | 30 |
| `Config.scenery.objects[32]` | -257.268, -586.804, 4.1 | 30 |
| `Config.scenery.objects[33]` | -301, -599, 4.1 | 90 |
| `Config.scenery.objects[34]` | -302, -593, 4.1 | 30 |
| `Config.scenery.objects[35]` | -299, -595, 4.1 |  |
| `Config.scenery.objects[36]` | -305, -594, 4.1 |  |
| `Config.scenery.objects[37]` | -299, -600, 4.1 |  |
| `Config.scenery.objects[38]` | -294, -594, 4.1 |  |
| `Config.scenery.objects[39]` | -300, -589, 4.1 | 30 |
| `Config.scenery.objects[40]` | -295, -590, 4.1 | 210 |
| `Config.scenery.objects[41]` | -298, -588, 4.1 |  |
| `Config.scenery.objects[42]` | -301, -602, 4.1 |  |
| `Config.scenery.objects[43]` | -304, -598, 4.1 |  |
| `Config.scenery.objects[44]` | -296, -605, 4.1 | 90 |
| `Config.scenery.objects[45]` | -296, -615, 4.1 | 90 |
| `Config.scenery.objects[46]` | -295, -605, 4.1 |  |
| `Config.scenery.objects[47]` | -295, -615, 4.1 |  |
| `Config.scenery.objects[48]` | -293, -606, 4.1 |  |
| `Config.scenery.objects[49]` | -293, -614, 4.1 |  |
| `Config.scenery.objects[50]` | -298, -615, 4.1 | 20 |
| `Config.scenery.objects[51]` | -322, -615, 4.1 | 330 |
| `Config.scenery.objects[52]` | -338, -624, 4.1 |  |
| `Config.scenery.objects[53]` | -334.6, -624, 4.1 |  |
| `Config.scenery.objects[54]` | -331.5, -619, 4.1 |  |
| `Config.scenery.objects[55]` | -330, -619, 4.1 |  |
| `Config.scenery.objects[56]` | -331.5, -617.5, 4.1 |  |
| `Config.scenery.objects[57]` | -339, -616, 4.1 | 330 |
| `Config.scenery.objects[58]` | -341, -620, 4.1 | 310 |
| `Config.scenery.objects[59]` | -344, -595, 4.1 |  |
| `Config.scenery.objects[60]` | -332, -623, 4.1 |  |
| `Config.scenery.objects[61]` | -331.2, -623, 4.1 |  |
| `Config.scenery.objects[62]` | -332, -622.2, 4.1 |  |
| `Config.scenery.objects[63]` | -331.2, -622.2, 4.1 |  |
| `Config.scenery.objects[64]` | -337, -616, 4.1 |  |
| `Config.scenery.objects[65]` | -337, -618, 4.1 |  |
| `Config.scenery.objects[66]` | -335, -616, 4.1 |  |
| `Config.scenery.objects[67]` | -335, -618, 4.1 |  |
| `Config.scenery.objects[68]` | -333, -616, 4.1 |  |
| `Config.scenery.objects[69]` | -333, -618, 4.1 |  |
| `Config.scenery.objects[70]` | -302, -629, 4.1 |  |
| `Config.scenery.objects[71]` | -303, -613.8, 4.1 |  |
| `Config.scenery.objects[72]` | -308, -629, 4.1 |  |
| `Config.scenery.objects[73]` | -309, -613.8, 4.1 |  |
| `Config.scenery.objects[74]` | -314, -629, 4.1 |  |
| `Config.scenery.objects[75]` | -315, -613.8, 4.1 |  |
| `Config.scenery.objects[76]` | -320, -629, 4.1 |  |
| `Config.scenery.objects[77]` | -321, -613.8, 4.1 |  |
| `Config.scenery.objects[78]` | -297, -613.8, 4.1 |  |
| `Config.scenery.people[1]` | -299, -605, 5.1 | 180 |
| `Config.scenery.people[2]` | -335, -614, 5.1 | 230 |
| `Config.scenery.people[3]` | -330, -616, 5.1 | 120 |
| `Config.scenery.people[4]` | -310, -615, 5.1 | 40 |
| `Config.scenery.people[5]` | -265.5, -613, 5.1 | 110 |
| `Config.scenery.people[6]` | -294.7, -597, 5.1 | 118 |
| `Config.scenery.people[7]` | -303, -604, 5.1 | 270 |
| `Config.scenery.people[8]` | -301, -604, 5.1 | 90 |
| `Config.scenery.people[9]` | -302.4, -599, 5.1 | 270 |
| `Config.scenery.yard.cars[1]` | -2022, -461.2, 3.5 | 60 |
| `Config.scenery.yard.cars[2]` | -2027, -441.8, 3.5 | 90 |
| `Config.scenery.yard.lights[1]` | -2036, -439, 9 |  |
| `Config.scenery.yard.lights[2]` | -1996, -439, 9 |  |
| `Config.scenery.yard.lights[3]` | -1991, -462, 9 |  |
| `Config.scenery.yard.lights[4]` | -2016, -442, 7 |  |
| `Config.scenery.yard.lights[5]` | -2033.2, -441.2, 5 |  |
| `Config.scenery.yard.objects[1]` | -2039.3, -459.2, 3.5 | 240 |
| `Config.scenery.yard.objects[2]` | -2032.6, -459.1, 3.5 | 238 |
| `Config.scenery.yard.objects[3]` | -2018.2, -459.2, 3.5 | 242 |
| `Config.scenery.yard.objects[4]` | -2003.5, -463.9, 3.5 | 90 |
| `Config.scenery.yard.objects[5]` | -2003.2, -460.9, 3.5 | 87 |
| `Config.scenery.yard.objects[6]` | -1995.3, -462.3, 3.5 | 108 |
| `Config.scenery.yard.objects[7]` | -1987.5, -462, 3.5 | 357 |
| `Config.scenery.yard.objects[8]` | -2007.6, -457.4, 3.5 |  |
| `Config.scenery.yard.objects[9]` | -1999, -457.2, 3.5 |  |
| `Config.scenery.yard.objects[10]` | -1997.1, -457.9, 3.5 | 40 |
| `Config.scenery.yard.objects[11]` | -2009.3, -457.3, 3.5 |  |
| `Config.scenery.yard.objects[12]` | -2010.4, -458.6, 3.5 |  |
| `Config.scenery.yard.objects[13]` | -2041.5, -457, 3.5 |  |
| `Config.scenery.yard.objects[14]` | -1986.6, -441, 3.5 | 182 |
| `Config.scenery.yard.objects[15]` | -1991.4, -444.2, 3.5 |  |
| `Config.scenery.yard.objects[16]` | -2016, -438.4, 3.5 |  |
| `Config.scenery.yard.objects[17]` | -2020.9, -438.2, 3.5 |  |
| `Config.scenery.yard.objects[18]` | -2012.7, -437.4, 3.5 |  |
| `Config.scenery.yard.objects[19]` | -2011.6, -437.4, 3.5 |  |
| `Config.scenery.yard.objects[20]` | -2009.4, -437.3, 3.5 |  |
| `Config.scenery.yard.objects[21]` | -2007.3, -437.2, 3.5 |  |
| `Config.scenery.yard.objects[22]` | -2005.2, -436.9, 3.5 | 3 |
| `Config.scenery.yard.objects[23]` | -2034.6, -436.9, 3.5 |  |
| `Config.scenery.yard.objects[24]` | -2033.2, -436.8, 3.5 | 4 |
| `Config.scenery.yard.objects[25]` | -2034.3, -438.5, 3.5 | 350 |
| `Config.scenery.yard.objects[26]` | -2031, -437.2, 3.5 | 8 |
| `Config.scenery.yard.objects[27]` | -2028.6, -436.9, 3.5 |  |
| `Config.scenery.yard.objects[28]` | -2027.2, -437.2, 3.5 | 8 |
| `Config.scenery.yard.objects[29]` | -2025.9, -438.6, 3.5 | 20 |
| `Config.scenery.yard.objects[30]` | -2024.3, -436.1, 3.5 |  |
| `Config.scenery.yard.objects[31]` | -2024.3, -436.8, 3.5 |  |
| `Config.scenery.yard.objects[32]` | -2024.95, -436.4, 3.5 |  |
| `Config.scenery.yard.objects[33]` | -2033.2, -441.2, 3.5 |  |
| `Config.scenery.yard.objects[34]` | -2038.2, -436.6, 3.5 | 45 |
| `Config.scenery.yard.objects[35]` | -1992.8, -437, 3.5 | 330 |
| `Config.scenery.yard.objects[36]` | -1990.8, -465, 3.5 | 180 |
| `Config.scenery.yard.people[1]` | -2012.2, -439.2, 4.5 |  |
| `Config.scenery.yard.people[2]` | -2034.4, -441, 4.5 | 270 |
| `Config.scenery.yard.people[3]` | -2032, -441.1, 4.5 | 90 |
| `Config.spawn` | -275.5, -602.7, 5.2 | 122.8 |
| `Config.trucker.spots[1]` | -299, -605, 5.1 | 180 |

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
| `Config.jump` | `E2_Parachute` ⚠ | `0x58D6A0A0` |
| `Config.scenery.cars[1]` | `PHANTOM` | `0x809AA4CB` |
| `Config.scenery.cars[2]` | `MULE` | `0x35ED670B` |
| `Config.scenery.cars[3]` | `BIFF` | `0x32B91AE8` |
| `Config.scenery.cars[4]` | `FLATBED` | `0x50B0215A` |
| `Config.scenery.cars[5]` | `FORKLIFT` | `0x58E49664` |
| `Config.scenery.objects[1]` | `cj_SECURITY_hut_1` ⚠ | `0x31EE5E2B` |
| `Config.scenery.objects[2]` | `BM_generator_2` ⚠ | `0xC4F70037` |
| `Config.scenery.objects[3]` | `BM_drum_1` ⚠ | `0x5985A1D2` |
| `Config.scenery.objects[4]` | `BM_drum_10` ⚠ | `0xF1D1EE6A` |
| `Config.scenery.objects[5]` | `EC_hbr_trucktyre` ⚠ | `0xF40BE44B` |
| `Config.scenery.objects[6]` | `CJ_Pallet_trolly_2` ⚠ | `0x27229EAF` |
| `Config.scenery.objects[7]` | `CJ_IND_LIGHT_4` ⚠ | `0x388E3D03` |
| `Config.scenery.objects[8]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[9]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[10]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[11]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[12]` | `cj_parking_sign_1` ⚠ | `0xD3B52D51` |
| `Config.scenery.objects[13]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.objects[14]` | `cj_SECURITY_hut_1` ⚠ | `0x31EE5E2B` |
| `Config.scenery.objects[15]` | `EC_hbr_bench_1` ⚠ | `0x383A7589` |
| `Config.scenery.objects[16]` | `CJ_BIN_1` ⚠ | `0x94A8F60F` |
| `Config.scenery.objects[17]` | `BM_vend_soda1` ⚠ | `0x86CEB6CC` |
| `Config.scenery.objects[18]` | `BM_vend_snak` ⚠ | `0xAA9FA0ED` |
| `Config.scenery.objects[19]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.objects[20]` | `EC_hbr_bench_1` ⚠ | `0x383A7589` |
| `Config.scenery.objects[21]` | `CJ_BIN_1` ⚠ | `0x94A8F60F` |
| `Config.scenery.objects[22]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.objects[23]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.objects[24]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.objects[25]` | `EC_hbr_trucktyre` ⚠ | `0xF40BE44B` |
| `Config.scenery.objects[26]` | `CJ_IND_CRATE_2` ⚠ | `0xC94E6B80` |
| `Config.scenery.objects[27]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.objects[28]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.objects[29]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[30]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.objects[31]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.objects[32]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[33]` | `GB_hotdogstand01` ⚠ | `0x1F5BA936` |
| `Config.scenery.objects[34]` | `BM_newskiosk` ⚠ | `0x9D5BD895` |
| `Config.scenery.objects[35]` | `GB_plantpotext01` ⚠ | `0xE2961248` |
| `Config.scenery.objects[36]` | `GB_plantpotext01` ⚠ | `0xE2961248` |
| `Config.scenery.objects[37]` | `GB_plantpotext03` ⚠ | `0x59007F07` |
| `Config.scenery.objects[38]` | `GB_plantpotext01` ⚠ | `0xE2961248` |
| `Config.scenery.objects[39]` | `EC_hbr_bench_1` ⚠ | `0x383A7589` |
| `Config.scenery.objects[40]` | `EC_hbr_bench_1` ⚠ | `0x383A7589` |
| `Config.scenery.objects[41]` | `CJ_BIN_1` ⚠ | `0x94A8F60F` |
| `Config.scenery.objects[42]` | `CJ_BIN_1` ⚠ | `0x94A8F60F` |
| `Config.scenery.objects[43]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.objects[44]` | `cj_parking_sign_1` ⚠ | `0xD3B52D51` |
| `Config.scenery.objects[45]` | `cj_parking_sign_1` ⚠ | `0xD3B52D51` |
| `Config.scenery.objects[46]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.objects[47]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.objects[48]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[49]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[50]` | `CJ_IND_LIGHT_4` ⚠ | `0x388E3D03` |
| `Config.scenery.objects[51]` | `CJ_IND_LIGHT_4` ⚠ | `0x388E3D03` |
| `Config.scenery.objects[52]` | `BM_cont_blue` ⚠ | `0x6005BC67` |
| `Config.scenery.objects[53]` | `BM_cont_Red` ⚠ | `0x54DF5524` |
| `Config.scenery.objects[54]` | `BM_cratepallate` ⚠ | `0xDA87E2AA` |
| `Config.scenery.objects[55]` | `BM_cratepallate` ⚠ | `0xDA87E2AA` |
| `Config.scenery.objects[56]` | `BM_cratepallate` ⚠ | `0xDA87E2AA` |
| `Config.scenery.objects[57]` | `CJ_Pallet_trolly_2` ⚠ | `0x27229EAF` |
| `Config.scenery.objects[58]` | `CJ_IND_LIGHT_4` ⚠ | `0x388E3D03` |
| `Config.scenery.objects[59]` | `NY_MAN_FD_LAMP1` ⚠ | `0x517FD33A` |
| `Config.scenery.objects[60]` | `BM_drum_1` ⚠ | `0x5985A1D2` |
| `Config.scenery.objects[61]` | `BM_drum_10` ⚠ | `0xF1D1EE6A` |
| `Config.scenery.objects[62]` | `BM_drum_10` ⚠ | `0xF1D1EE6A` |
| `Config.scenery.objects[63]` | `BM_drum_1` ⚠ | `0x5985A1D2` |
| `Config.scenery.objects[64]` | `CJ_IND_CRATE_2` ⚠ | `0xC94E6B80` |
| `Config.scenery.objects[65]` | `CJ_IND_CRATE_2` ⚠ | `0xC94E6B80` |
| `Config.scenery.objects[66]` | `CJ_IND_CRATE_2` ⚠ | `0xC94E6B80` |
| `Config.scenery.objects[67]` | `CJ_IND_CRATE_2` ⚠ | `0xC94E6B80` |
| `Config.scenery.objects[68]` | `CJ_IND_CRATE_2` ⚠ | `0xC94E6B80` |
| `Config.scenery.objects[69]` | `CJ_IND_CRATE_2` ⚠ | `0xC94E6B80` |
| `Config.scenery.objects[70]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.objects[71]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[72]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.objects[73]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[74]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.objects[75]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[76]` | `CJ_BARRIER_8` ⚠ | `0xF0BC89EB` |
| `Config.scenery.objects[77]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.objects[78]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.people[1]` | `M_M_BUSINESS_03` | `0x976C0D95` |
| `Config.scenery.people[2]` | `M_Y_CONSTRUCT_01` | `0xD4F6DA2A` |
| `Config.scenery.people[3]` | `M_Y_CONSTRUCT_02` | `0xC371B720` |
| `Config.scenery.people[4]` | `M_M_TRUCKER_01` | `0xFD3979FD` |
| `Config.scenery.people[5]` | `M_Y_MECHANIC_02` | `0xEABA11B9` |
| `Config.scenery.people[6]` | `F_Y_BUSINESS_01` | `0x1B0DCC86` |
| `Config.scenery.people[7]` | `M_Y_BUSINESS_01` | `0x5B404032` |
| `Config.scenery.people[8]` | `M_M_SELLER_01` | `0x1916A97C` |
| `Config.scenery.people[9]` | `M_Y_VENDOR` | `0xF4E8205B` |
| `Config.scenery.yard.cars[1]` | `PHANTOM` | `0x809AA4CB` |
| `Config.scenery.yard.cars[2]` | `FORKLIFT` | `0x58E49664` |
| `Config.scenery.yard.objects[1]` | `EC_trailer_side_LSD` ⚠ | `0x181F4BE2` |
| `Config.scenery.yard.objects[2]` | `EC_trailer_Pipe` ⚠ | `0x7E1BBB83` |
| `Config.scenery.yard.objects[3]` | `EC_trailer_side2` ⚠ | `0xFF1FA752` |
| `Config.scenery.yard.objects[4]` | `BM_cont_blue_Low` ⚠ | `0x0B5B5094` |
| `Config.scenery.yard.objects[5]` | `BM_cont_Red_low` ⚠ | `0xB3E2D8C0` |
| `Config.scenery.yard.objects[6]` | `BM_cont_yellow_low` ⚠ | `0x64EF87D6` |
| `Config.scenery.yard.objects[7]` | `BM_bigskip_Y` ⚠ | `0x0FFA453B` |
| `Config.scenery.yard.objects[8]` | `CJ_BARRIER_7b` ⚠ | `0x5E654B6B` |
| `Config.scenery.yard.objects[9]` | `EC_hbr_trucktyre` ⚠ | `0xF40BE44B` |
| `Config.scenery.yard.objects[10]` | `EC_hbr_trucktyre` ⚠ | `0xF40BE44B` |
| `Config.scenery.yard.objects[11]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.yard.objects[12]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.yard.objects[13]` | `BM_CONE_1` ⚠ | `0x1F925137` |
| `Config.scenery.yard.objects[14]` | `EC_trailer_Ptank1` ⚠ | `0x72624C72` |
| `Config.scenery.yard.objects[15]` | `CJ_IND_WOODPILE_5` ⚠ | `0xCEDACBCF` |
| `Config.scenery.yard.objects[16]` | `CJ_PORTA_CABIN_1` ⚠ | `0x4C3399C2` |
| `Config.scenery.yard.objects[17]` | `CJ_PORTA_CABIN_1` ⚠ | `0x4C3399C2` |
| `Config.scenery.yard.objects[18]` | `BM_vend_soda1` ⚠ | `0x86CEB6CC` |
| `Config.scenery.yard.objects[19]` | `BM_vend_snak` ⚠ | `0xAA9FA0ED` |
| `Config.scenery.yard.objects[20]` | `EC_hbr_bench_1` ⚠ | `0x383A7589` |
| `Config.scenery.yard.objects[21]` | `CJ_BIN_1` ⚠ | `0x94A8F60F` |
| `Config.scenery.yard.objects[22]` | `GB_portaloo01` ⚠ | `0x2D6A9CC9` |
| `Config.scenery.yard.objects[23]` | `BM_IND_CRATE_03` ⚠ | `0x67EE9727` |
| `Config.scenery.yard.objects[24]` | `BM_IND_CRATE_02` ⚠ | `0x81B5CAB5` |
| `Config.scenery.yard.objects[25]` | `BM_IND_CRATE_02` ⚠ | `0x81B5CAB5` |
| `Config.scenery.yard.objects[26]` | `BM_IND_CRATE_01` ⚠ | `0x8DAAE29F` |
| `Config.scenery.yard.objects[27]` | `BM_cratepallate` ⚠ | `0xDA87E2AA` |
| `Config.scenery.yard.objects[28]` | `BM_cratepallate` ⚠ | `0xDA87E2AA` |
| `Config.scenery.yard.objects[29]` | `CJ_Pallet_trolly_2` ⚠ | `0x27229EAF` |
| `Config.scenery.yard.objects[30]` | `BM_drum_1` ⚠ | `0x5985A1D2` |
| `Config.scenery.yard.objects[31]` | `BM_drum_10` ⚠ | `0xF1D1EE6A` |
| `Config.scenery.yard.objects[32]` | `BM_drum_10` ⚠ | `0xF1D1EE6A` |
| `Config.scenery.yard.objects[33]` | `CJ_BRIAZER` ⚠ | `0x1AE7947B` |
| `Config.scenery.yard.objects[34]` | `CJ_IND_LIGHT_1` ⚠ | `0x42945123` |
| `Config.scenery.yard.objects[35]` | `CJ_IND_LIGHT_1` ⚠ | `0x42945123` |
| `Config.scenery.yard.objects[36]` | `CJ_IND_LIGHT_2` ⚠ | `0x386B3CD1` |
| `Config.scenery.yard.people[1]` | `M_M_TRUCKER_01` | `0xFD3979FD` |
| `Config.scenery.yard.people[2]` | `M_Y_CONSTRUCT_01` | `0xD4F6DA2A` |
| `Config.scenery.yard.people[3]` | `M_Y_CONSTRUCT_02` | `0xC371B720` |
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
| `blista` | Blista | `BLISTA` | `0xEB70965F` | cars | 1 | $2500 |
| `caddy` | Caddy | `CADDY` | `0x44623884` | cars | 2 | $3000 |
| `sanchez` | Sanchez | `SANCHEZ` | `0x2EF89E46` | bikes | 2 | $4000 |
| `peyote` | Peyote | `PEYOTE` | `0x6D19CCBC` | cars | 3 | $4500 |
| `futo` | Futo | `FUTO` | `0x7836CE2F` | sport | 3 | $5000 |
| `voodoo` | Voodoo | `VOODOO` | `0x779B4F2D` | cars | 4 | $6000 |
| `pcj` | PCJ-600 | `PCJ` | `0xC9CEAF06` | bikes | 4 | $7000 |
| `ruiner` | Ruiner | `RUINER` | `0xF26CEFF9` | cars | 4 | $7000 |
| `drift_futo` | Futo Drift | `FUTO` | `0x7836CE2F` | drift | 4 | $8000 |
| `buccaneer` | Buccaneer | `BUCCANEER` | `0xD756460C` | cars | 5 | $8000 |
| `vigero` | Vigero | `VIGERO` | `0xCEC6B9B7` | cars | 5 | $9500 |
| `vader` | Vader | `VADER` | `0xF79A00F7` | bikes | 5 | $10000 |
| `stallion` | Stallion | `STALION` | `0x72A4C31E` | cars | 6 | $10500 |
| `sabre` | Sabre | `SABRE` | `0xE53C7459` | cars | 6 | $12000 |
| `zombie` | Zombie | `ZOMBIEB` | `0xDE05FB87` | bikes | 6 | $13000 |
| `landstalker` | Landstalker | `LANDSTALKER` | `0x4BA4E8DC` | suv | 6 | $14000 |
| `dukes` | Dukes | `DUKES` | `0x2B26F456` | cars | 7 | $15000 |
| `nrg` | NRG 900 | `NRG900` | `0x47B9138A` | bikes | 7 | $16000 |
| `sentinel` | Sentinel | `SENTINEL` | `0x50732C82` | sport | 7 | $17000 |
| `rebla` | Rebla | `REBLA` | `0x04F48FC4` | suv | 7 | $19000 |
| `slamvan` | Slamvan | `SLAMVAN` | `0x2B7F9DE3` | cars | 8 | $18000 |
| `sultan` | Sultan | `SULTAN` | `0x39DA2754` | sport | 8 | $20000 |
| `bobber` | Bobber | `BOBBER` | `0x92E56A2C` | bikes | 8 | $21000 |
| `drift_sentinel` | Sentinel Drift | `SENTINEL` | `0x50732C82` | drift | 8 | $24000 |
| `sabregt` | Sabre GT | `SABREGT` | `0x9B909C94` | cars | 9 | $22000 |
| `cavalcade` | Cavalcade | `CAVALCADE` | `0x779F23AA` | suv | 9 | $27000 |
| `bati` | Bati 800 | `BATI2` | `0xCADD5D2D` | bikes | 9 | $28000 |
| `tampa` | Tampa | `TAMPA` | `0x39F9C898` | cars | 10 | $26000 |
| `drift_sabregt` | Sabre GT Drift | `SABREGT` | `0x9B909C94` | drift | 10 | $30000 |
| `schafter` | Schafter | `SCHAFTER3` | `0xA774B5A6` | sport | 10 | $30000 |
| `huntley` | Huntley Sport | `HUNTLEY` | `0x1D06D681` | suv | 10 | $32000 |
| `akuma` | Akuma | `AKUMA` | `0x63ABADE7` | bikes | 11 | $34000 |
| `patriot` | Patriot | `PATRIOT` | `0xCFCFEB3B` | suv | 11 | $35000 |
| `buffalo` | Buffalo | `BUFFALO` | `0xEDD516C6` | sport | 11 | $38000 |
| `hexer` | Hexer | `HEXER` | `0x11F76C14` | bikes | 12 | $42000 |
| `feltzer` | Feltzer | `FELTZER` | `0xBE9075F1` | sport | 12 | $43000 |
| `serrano` | Serrano | `SERRANO` | `0x4FB1A214` | suv | 13 | $46000 |
| `drift_buffalo` | Buffalo Drift | `BUFFALO` | `0xEDD516C6` | drift | 13 | $50000 |
| `sultanrs` | Sultan RS | `SULTANRS` | `0xEE6024BC` | sport | 14 | $50000 |
| `double` | Double T | `DOUBLE` | `0x9C669788` | bikes | 14 | $52000 |
| `banshee` | Banshee | `BANSHEE` | `0xC1E908D2` | sport | 15 | $58000 |
| `cavalcade2` | Cavalcade FXT | `CAVALCADE2` | `0xD0EB2BE5` | suv | 15 | $60000 |
| `supergt` | SuperGT | `SUPERGT` | `0x6C9962A9` | sport | 16 | $65000 |
| `hakuchou` | Hakuchou | `HAKUCHOU` | `0x4B6C568A` | bikes | 17 | $70000 |
| `coquette` | Coquette | `COQUETTE` | `0x067BC037` | sport | 17 | $72000 |
| `drift_banshee` | Banshee Drift | `BANSHEE` | `0xC1E908D2` | drift | 17 | $74000 |
| `comet` | Comet | `COMET` | `0x3F637729` | sport | 18 | $80000 |
| `hellfury` | Hellfury | `HELLFURY` | `0x22DC8E7F` | bikes | 19 | $90000 |
| `cognoscenti` | Cognoscenti | `COGNOSCENTI` | `0x86FE0B60` | cars | 20 | $100000 |
| `drift_comet` | Comet Drift | `COMET` | `0x3F637729` | drift | 20 | $100000 |
| `f620` | F620 | `F620` | `0xDCBCBE48` | sport | 21 | $110000 |
| `turismo` | Turismo | `TURISMO` | `0x8EF34547` | sport | 22 | $125000 |
| `infernus` | Infernus | `INFERNUS` | `0x18F25AC7` | sport | 25 | $150000 |
| `superd` | Super Diamond | `SUPERD` | `0x42F2ED16` | cars | 27 | $180000 |
| `bullet` | Bullet GT | `BULLET` | `0x9AE6DDA1` | sport | 28 | $200000 |
| `stretch` | Stretch | `STRETCH` | `0x8B13F083` | cars | 30 | $250000 |

## Auta służbowe

| Rola | Model | Numer | Od poziomu |
|---|---|---|---|
| cop | `POLICE` | `0x79FBB0C5` | 1 |
| cop | `POLICE2` | `0x9F05F101` | 5 |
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

## ⚠ Modele spoza list GTA IV i TBoGT (42)

`BM_CONE_1`, `BM_IND_CRATE_01`, `BM_IND_CRATE_02`, `BM_IND_CRATE_03`, `BM_bigskip_Y`, `BM_cont_Red`, `BM_cont_Red_low`, `BM_cont_blue`, `BM_cont_blue_Low`, `BM_cont_yellow_low`, `BM_cratepallate`, `BM_drum_1`, `BM_drum_10`, `BM_generator_2`, `BM_newskiosk`, `BM_vend_snak`, `BM_vend_soda1`, `CJ_BARRIER_7b`, `CJ_BARRIER_8`, `CJ_BIN_1`, `CJ_BRIAZER`, `CJ_IND_CRATE_2`, `CJ_IND_LIGHT_1`, `CJ_IND_LIGHT_2`, `CJ_IND_LIGHT_4`, `CJ_IND_WOODPILE_5`, `CJ_PORTA_CABIN_1`, `CJ_Pallet_trolly_2`, `E2_Parachute`, `EC_hbr_bench_1`, `EC_hbr_trucktyre`, `EC_trailer_Pipe`, `EC_trailer_Ptank1`, `EC_trailer_side2`, `EC_trailer_side_LSD`, `GB_hotdogstand01`, `GB_plantpotext01`, `GB_plantpotext03`, `GB_portaloo01`, `NY_MAN_FD_LAMP1`, `cj_SECURITY_hut_1`, `cj_parking_sign_1`

Serwer ma epizod 2 (TBoGT), a dokumentacja HappinessMP nie wymienia ich ani przy GTA IV, ani przy TBoGT. **Mogą się nie wczytać.** W grze wystarczy podejść do sprzedawcy w salonie i wybrać takie auto: jeśli obok menu nic się nie pojawi, a w logu gry jest `Nie wczytano modelu`, trzeba je usunąć albo podmienić. Kupno auta, którego gra nie ma, i tak pobierze pieniądze.
