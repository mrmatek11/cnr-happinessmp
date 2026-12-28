# Modele: ludzie i auta

Spis wszystkich modeli z dokumentacji HappinessMP, pobrany 28.12.2026. Na podanych stronach przy większości modeli jest zdjęcie.

- **Nazwa** idzie do configu i do `Game.GetHashKey("nazwa")`. Wielkość liter nie ma znaczenia.
- **Numer** to skrót tej nazwy (hash), którym posługują się funkcje gry. Każdy numer poniżej przeliczyłem algorytmem gry i zgadza się z nazwą.
- W kodzie wpisuj nazwę, nie numer: widać wtedy, co to jest.
- Przed użyciem model trzeba wczytać: `RequestModel`, potem poczekać na `HasModelLoaded`. W trybie robi to już `client/preview.lua` i `client/main.lua`, nie pisz tego od nowa.
- Nasz serwer ma epizod 0, więc bierz modele z pierwszej części. Dokumentacja dzieli je według epizodów; czy model z dodatku wczyta się w epizodzie 0, nie sprawdzałem.
- Początek nazwy człowieka: `M`/`F` = mężczyzna/kobieta, druga litera = wiek (`Y` młody, `M` w średnim wieku, `O` starszy). `IG_` i `CS_` to postacie z fabuły i z przerywników.

Które modele są użyte w trybie i od jakiego poziomu: [DANE-TRYBU.md](DANE-TRYBU.md).

- [Ludzie](#ludzie)
- [Auta](#auta)

## Ludzie

### GTA IV (epizod 0, nasz serwer)

Źródło: https://happinessmp.net/docs/game/models/peds

#### Postacie z fabuły (62)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `player` | `0x6F0783F5` | `M_Y_Multiplayer` | `0x879495E2` | `F_Y_Multiplayer` | `0xD9BDC03A` |
| `superlod` | `0xAE4B15D6` | `ig_Anna` | `0x6E7BF45F` | `ig_Anthony` | `0x9DD666EE` |
| `ig_Badman` | `0x5927A320` | `ig_Bernie_Crane` | `0x596FB508` | `ig_Bledar` | `0x6734C2C8` |
| `ig_Brian` | `0x192BDD4A` | `ig_Brucie` | `0x98E29920` | `ig_Bulgarin` | `0x0E28247F` |
| `ig_Charise` | `0x0548F609` | `ig_CharlieUC` | `0xB0D18783` | `ig_Clarence` | `0x500EC110` |
| `ig_Dardan` | `0x5786C78F` | `ig_Darko` | `0x1709B920` | `ig_Derrick_Mc` | `0x45B445F9` |
| `ig_Dmitri` | `0x0E27ECC1` | `ig_Dwayne` | `0xDB354C19` | `ig_EddieLow` | `0xA09901F1` |
| `ig_Faustin` | `0x03691799` | `ig_Francis_Mc` | `0x65F4D88D` | `ig_French_Tom` | `0x54EABEE4` |
| `ig_Gordon` | `0x7EED7363` | `ig_Gracie` | `0xEAAEA78E` | `ig_Hossan` | `0x3A7556B2` |
| `ig_Ilyena` | `0xCE3779DA` | `ig_Isaac` | `0xE369F2A6` | `ig_Ivan` | `0x458B61F3` |
| `ig_Jay` | `0x15BCAD23` | `ig_Jason` | `0x0A2D8896` | `ig_Jeff` | `0x17446345` |
| `ig_Jimmy` | `0xEA28DB14` | `ig_JohnnyBiker` | `0xC9AB7F1C` | `ig_KateMc` | `0xD1E17FCA` |
| `ig_Kenny` | `0x3B574ABA` | `ig_LilJacob` | `0x58A1E271` | `ig_LilJacobW` | `0xB4008E4D` |
| `ig_Luca` | `0xD75A60C8` | `ig_Luis` | `0xE2A57E5E` | `ig_Mallorie` | `0xC1FE7952` |
| `ig_MaMc` | `0xECC3FBA7` | `ig_Manny` | `0x5629F011` | `ig_Marnie` | `0x188232D0` |
| `ig_Mel` | `0xCFE0FB92` | `ig_Michael` | `0x2BD27039` | `ig_Michelle` | `0xBF9672F4` |
| `ig_Mickey` | `0xDA0D3182` | `ig_Packie_Mc` | `0x64C74D3B` | `ig_Pathos` | `0xF6237664` |
| `ig_Petrovic` | `0x8BE8B7F2` | `ig_Phil_Bell` | `0x932272CA` | `ig_Playboy_X` | `0x6AF081E8` |
| `IG_Ray_Boccino` | `0x38E02AB6` | `ig_Ricky` | `0xDCFE251C` | `ig_Roman` | `0x89395FC9` |
| `ig_RomanW` | `0x2145C7A5` | `ig_Sarah` | `0xFEF00775` | `ig_Tuna` | `0x528AE104` |
| `ig_Vinny_Spaz` | `0xC380AE97` | `ig_Vlad` | `0x356E1C42` |  |  |

#### Gangi (44)

| Nazwa | Numer | Opis |
|---|---|---|
| `M_Y_GAfr_Lo_01` | `0xEE0BB2A4` | African American Gang |
| `M_Y_GAfr_Lo_02` | `0xBBD14E30` | African American Gang |
| `M_Y_GAfr_Hi_01` | `0x33D38899` | African American Gang |
| `M_Y_GAfr_Hi_02` | `0x25B4EC5C` | African American Gang |
| `M_Y_GAlb_Lo_01` | `0xE1F6A366` | Albanian Gang |
| `M_Y_GAlb_Lo_02` | `0xF1F54363` | Albanian Gang |
| `M_Y_GAlb_Lo_03` | `0x0C61783B` | Albanian Gang |
| `M_Y_GALB_LO_04` | `0x1EA71CCE` | Albanian Gang |
| `M_M_GBik_Lo_03` | `0x029035B4` | Biker Gang 1 |
| `M_Y_GBik_Hi_01` | `0x5044865F` | Biker Gang 1 |
| `M_Y_GBik_Hi_02` | `0x9C071DE3` | Biker Gang 1 |
| `M_Y_GBik02_Lo_02` | `0xA8E69DBF` | Biker Gang 1 |
| `M_Y_GBik_Lo_01` | `0x5DDE4F9B` | Biker Gang 2 |
| `M_Y_GBik_Lo_02` | `0x8B932B00` | Biker Gang 2 |
| `M_Y_GIRI_Lo_01` | `0x10B7B44B` | Irish Gang |
| `M_Y_GIRI_Lo_02` | `0xFEDA1090` | Irish Gang |
| `M_Y_GIRI_Lo_03` | `0x6DF3EEC6` | Irish Gang |
| `M_M_GJam_Hi_01` | `0x5FF2E9AF` | Jamaican Gang |
| `M_M_GJam_Hi_02` | `0xEC4D0269` | Jamaican Gang |
| `M_M_GJam_Hi_03` | `0x4295AEF5` | Jamaican Gang |
| `M_Y_GJam_Lo_01` | `0xA691BED3` | Jamaican Gang |
| `M_Y_GJam_Lo_02` | `0xCB77889E` | Jamaican Gang |
| `M_Y_GKor_Lo_01` | `0x5BD063B5` | Korean Gang |
| `M_Y_GKor_Lo_02` | `0x2D8D8730` | Korean Gang |
| `M_Y_GLAT_Lo_01` | `0x1D55921C` | Puerto Rican Gang |
| `M_Y_GLAT_Lo_02` | `0x8D32F1D9` | Puerto Rican Gang |
| `M_Y_GLAT_Hi_01` | `0x45A43081` | Puerto Rican Gang |
| `M_Y_GLAT_Hi_02` | `0x97E25504` | Puerto Rican Gang |
| `M_Y_GMaf_Hi_01` | `0xEDFA50E3` | Italian Gang |
| `M_Y_GMaf_Hi_02` | `0x9FA03430` | Italian Gang |
| `M_Y_GMaf_Lo_01` | `0x03DBB737` | Italian Gang |
| `M_Y_GMaf_Lo_02` | `0x1E6BEC57` | Italian Gang |
| `M_O_GRus_Hi_01` | `0x9290C4A3` | Russian Gang |
| `M_Y_GRus_Lo_01` | `0x83892528` | Russian Gang |
| `M_Y_GRus_Lo_02` | `0x75CF09B4` | Russian Gang |
| `M_Y_GRus_Hi_02` | `0x5BFE7C54` | Russian Gang |
| `M_M_GRu2_Hi_01` | `0x6F31C4B4` | Russian Gang 2 |
| `M_M_GRu2_Hi_02` | `0x19BB19C8` | Russian Gang 2 |
| `M_M_GRu2_Lo_02` | `0x66CB1E64` | Russian Gang 2 |
| `M_Y_GRu2_Lo_01` | `0xB9A05501` | Russian Gang 2 |
| `M_M_GTri_Hi_01` | `0x33EEB47F` | Chinese/Japanese Gang |
| `M_M_GTri_Hi_02` | `0x28C09E23` | Chinese/Japanese Gang |
| `M_Y_GTri_Lo_01` | `0xBF635A9F` | Chinese/Japanese Gang |
| `M_Y_GTri_Lo_02` | `0xF62B4836` | Chinese/Japanese Gang |

#### Zawody i ważniejsi przechodnie (103)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `F_O_Maid_01` | `0xD33B8FE9` | `F_O_Binco` | `0xF97D04E6` | `F_Y_Bank_01` | `0x516F7106` |
| `F_Y_Doctor_01` | `0x14A4B50F` | `F_Y_Gymgal_01` | `0x507AAC5B` | `F_Y_FF_Burger_R` | `0x37214098` |
| `F_Y_FF_Cluck_R` | `0xEB5AB08B` | `F_Y_FF_RSCafe` | `0x8292BFB5` | `F_Y_FF_TwCafe` | `0x0CB09BED` |
| `F_Y_FF_WSPIZZa_R` | `0xEEB5DE91` | `F_Y_hooker_01` | `0x20EF1FEB` | `F_Y_hooker_03` | `0x3B61D4D0` |
| `F_Y_nurse` | `0xB8D8632B` | `F_Y_STRIPPERC01` | `0x42615D12` | `F_Y_STRIPPERC02` | `0x50AFF9AF` |
| `F_Y_waitress_01` | `0x0171C5D1` | `M_M_Alcoholic` | `0x97093869` | `M_M_ARMOURED` | `0x401C1901` |
| `M_M_busdriver` | `0x07FDDC3F` | `M_M_Chinatown_01` | `0x2D243DEF` | `M_M_Crackhead` | `0x9313C198` |
| `M_M_doc_scrubs_01` | `0x0D13AEF5` | `M_M_doctor_01` | `0xB940B896` | `M_M_DODGYDOC` | `0x16653776` |
| `M_M_EECook` | `0x7D77FE8D` | `M_M_Enforcer` | `0xF410AB9B` | `M_M_Factory_01` | `0x2FB107C1` |
| `M_M_FatCop_01` | `0xE9EC3678` | `M_M_FBI` | `0xC46CBC16` | `M_M_FedCo` | `0x89275CA8` |
| `M_M_Firechief` | `0x24696C93` | `M_M_GunNut_01` | `0x1CFC648F` | `M_M_Helipilot_01` | `0xD19BD6D0` |
| `M_M_HPorter_01` | `0x2536480C` | `M_M_KoreaCook_01` | `0x959D9B8A` | `M_M_Lawyer_01` | `0x918DD1CF` |
| `M_M_Lawyer_02` | `0xBC5DA76E` | `M_M_LoonyBlack` | `0x1699B3B8` | `M_M_pilot` | `0x8C0F140E` |
| `M_M_PIndus_01` | `0x301D7295` | `M_M_Postal_01` | `0xEF0CF791` | `M_M_SaxPlayer_01` | `0xB92CCD03` |
| `M_M_securityman` | `0x907AF88D` | `M_M_Seller_01` | `0x1916A97C` | `M_M_shortorder` | `0x6FF14E0F` |
| `M_M_streetfood_01` | `0x0881E67C` | `M_M_Sweeper` | `0xD6D5085C` | `M_M_Taxidriver` | `0x0085DCEE` |
| `M_M_Telephone` | `0x46B50EAA` | `M_M_Tennis` | `0xE96555E2` | `M_M_Train_01` | `0x452086C4` |
| `M_M_trampblack` | `0xF7835A1A` | `M_M_Trucker_01` | `0xFD3979FD` | `M_O_Janitor` | `0xB376FD38` |
| `M_O_Hotel_Foot` | `0x015E1A07` | `M_O_MPMobBoss` | `0x463E4B5D` | `M_Y_airworker` | `0xA8B24166` |
| `M_Y_barman_01` | `0x80807842` | `M_Y_bouncer_01` | `0x95DCB0F5` | `M_Y_bouncer_02` | `0xE79AD470` |
| `M_Y_Bowl_01` | `0xD05CB843` | `M_Y_Bowl_02` | `0xE61EE3C7` | `M_Y_chinvend_01` | `0x2DCD7F4C` |
| `M_Y_clubfit` | `0x2851C93C` | `M_Y_construct_01` | `0xD4F6DA2A` | `M_Y_construct_02` | `0xC371B720` |
| `M_Y_construct_03` | `0xD56DDB14` | `M_Y_Cop` | `0xF5148AB2` | `M_Y_Cop_Traffic` | `0xA576D885` |
| `M_Y_courier` | `0xAE46285D` | `M_Y_Cowboy_01` | `0xDDCCAF85` | `M_Y_dealer` | `0xB380C536` |
| `M_Y_Drug_01` | `0x565A4099` | `M_Y_FF_Burger_R` | `0x000F192D` | `M_Y_FF_Cluck_R` | `0xC3B54549` |
| `M_Y_FF_RSCafe` | `0x75FDB605` | `M_Y_FF_TwCafe` | `0xD11FBA8B` | `M_Y_FF_WSPizza_R` | `0x0C55ACF1` |
| `M_Y_Fireman` | `0xDBA0B619` | `M_Y_Garbage` | `0x43BD9C04` | `M_Y_Goon_01` | `0x358464B5` |
| `M_Y_Gymguy_01` | `0x8E96352C` | `M_Y_Mechanic_02` | `0xEABA11B9` | `M_Y_Modo` | `0xC10A9D57` |
| `M_Y_NHelipilot` | `0x479F2007` | `M_Y_Perseus` | `0xF6FFEBB2` | `M_Y_PIndus_01` | `0x1DDEBBCF` |
| `M_Y_PIndus_02` | `0x0B1F9651` | `M_Y_PIndus_03` | `0xF958F2C4` | `M_Y_pmedic` | `0xB9F5BEA0` |
| `M_Y_prison` | `0x9C0BF5CC` | `M_Y_prisonAOM` | `0x0CD38A07` | `M_Y_RomanCab` | `0x5C907185` |
| `M_Y_runner` | `0xA7ABA2BA` | `M_Y_shopAsst_01` | `0x15556BF3` | `M_Y_STROOPER` | `0xFAAD5B99` |
| `M_Y_Swat` | `0xC41C88BE` | `M_Y_SwordSwallow` | `0xFC2BE1B8` | `M_Y_Thief` | `0xB2F9C1A1` |
| `M_Y_Valet` | `0x102B77F0` | `M_Y_Vendor` | `0xF4E8205B` | `M_Y_FrenchTom` | `0x87DB1287` |
| `M_Y_Jim_Fitz` | `0x75E29A7D` |  |  |  |  |

#### Zwykli przechodnie (137)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `F_O_PEastEuro_01` | `0xF3D9C032` | `F_O_PEastEuro_02` | `0x0B50EF20` | `F_O_PHarbron_01` | `0xEB320486` |
| `F_O_PJersey_01` | `0xF92630A4` | `F_O_POrient_01` | `0x9AD4BE64` | `F_O_Rich_01` | `0x0600A909` |
| `F_M_Business_01` | `0x093E163C` | `F_M_Business_02` | `0x1780B2C1` | `F_M_CHINATOWN` | `0x51FFF4A5` |
| `F_M_Pbusiness` | `0xEF0F006B` | `F_M_PEastEuro_01` | `0x2864B0DC` | `F_M_PHarBron_01` | `0xB92CE9DD` |
| `F_M_PJersey_01` | `0x844EA438` | `F_M_PJersey_02` | `0xAF1EF9D8` | `F_M_PLatin_01` | `0x3067DA63` |
| `F_M_PLatin_02` | `0xF84BEA2C` | `F_M_PManhat_01` | `0x32CEF1D1` | `F_M_PManhat_02` | `0x04901554` |
| `F_M_POrient_01` | `0x81BA39A8` | `F_M_PRich_01` | `0x605DF31F` | `F_Y_Business_01` | `0x1B0DCC86` |
| `F_Y_Cdress_01` | `0x3120FC7F` | `F_Y_PBronx_01` | `0xAECAC8C7` | `F_Y_PCool_01` | `0x9568444C` |
| `F_Y_PCool_02` | `0xA52AE3D1` | `F_Y_PEastEuro_01` | `0xC760585B` | `F_Y_PHarBron_01` | `0x8D2AC355` |
| `F_Y_PHarlem_01` | `0x0A047A8F` | `F_Y_PJersey_02` | `0x0006BC78` | `F_Y_PLatin_01` | `0x0339B6D8` |
| `F_Y_PLatin_02` | `0xEE8D8D80` | `F_Y_PLatin_03` | `0x67F08048` | `F_Y_PManhat_01` | `0x6392D986` |
| `F_Y_PManhat_02` | `0x50B8B3D2` | `F_Y_PManhat_03` | `0x3EFE105D` | `F_Y_POrient_01` | `0xB8DA98D7` |
| `F_Y_PQueens_01` | `0x2A8A0FF0` | `F_Y_PRich_01` | `0x95E177F9` | `F_Y_Pvillbo_02` | `0xC73ECED1` |
| `F_Y_shop_03` | `0x5E8CD2B8` | `F_Y_shop_04` | `0x6E2671EB` | `F_Y_shopper_05` | `0x9A8CFCFD` |
| `F_Y_Socialite` | `0x4680C12E` | `F_Y_street_02` | `0xCA5194CB` | `F_Y_street_05` | `0x110C2243` |
| `F_Y_street_09` | `0x57D62FD6` | `F_Y_street_12` | `0x91AFE421` | `F_Y_street_30` | `0x4CEF5CF5` |
| `F_Y_street_34` | `0x6F96222E` | `f_Y_Tourist_01` | `0x6892A334` | `F_Y_villbo_01` | `0x2D6795BA` |
| `M_M_business_02` | `0xDA0E92D1` | `M_M_Business_03` | `0x976C0D95` | `M_M_EE_Heavy_01` | `0xA59C6FD2` |
| `M_M_EE_Heavy_02` | `0x9371CB7D` | `M_M_FatMob_01` | `0x74636532` | `M_M_GayMid` | `0x894A8CB2` |
| `M_M_Genbum_01` | `0xBF963CE7` | `M_M_Loonywhite` | `0x1D88B92A` | `M_M_Midtown_01` | `0x89BC811F` |
| `M_M_PBusiness_01` | `0x3F688D84` | `M_M_PeastEuro_01` | `0x0C717BCE` | `M_M_PHarBron_01` | `0xC3306A8C` |
| `M_M_PIndus_02` | `0x6A3B66CC` | `M_M_PItalian_01` | `0xAC686EC9` | `M_M_PItalian_02` | `0x9EF053D9` |
| `M_M_PLatin_01` | `0x450E5DBF` | `M_M_PLatin_02` | `0x75633E74` | `M_M_PLatin_03` | `0x60AD1508` |
| `M_M_PManhat_01` | `0xD8CF835D` | `M_M_PManhat_02` | `0xB217B5E2` | `M_M_POrient_01` | `0x2BC50FD3` |
| `M_M_PRich_01` | `0x6F2AE4DB` | `M_O_EastEuro_01` | `0xE6372469` | `M_O_Hasid_01` | `0x9E495AD7` |
| `M_O_Mobster` | `0x62B5E24B` | `M_O_PEastEuro_02` | `0x793F36B1` | `M_O_PHarbron_01` | `0x4E76BDF6` |
| `M_O_PJersey_01` | `0x3A78BA45` | `M_O_street_01` | `0xB29788AB` | `M_O_suited` | `0x0E86251C` |
| `M_Y_BoHo_01` | `0x7C54115F` | `M_Y_BoHoguy_01` | `0x0D2FF2BF` | `M_Y_Bronx_01` | `0x031EE9E3` |
| `M_Y_business_01` | `0x5B404032` | `M_Y_business_02` | `0x2924DBD8` | `M_Y_chinatown_03` | `0xBB784DE6` |
| `M_Y_chopshop_01` | `0xED4319C3` | `M_Y_chopshop_02` | `0xDF0C7D56` | `M_Y_dodgy_01` | `0xBE9A3CD6` |
| `M_Y_dork_02` | `0x962996E4` | `M_Y_Downtown_01` | `0x47F77FC9` | `M_Y_Downtown_02` | `0x5971A2B9` |
| `M_Y_Downtown_03` | `0x236BB6B2` | `M_Y_GayYoung` | `0xD36D1B5D` | `M_Y_GenStreet_11` | `0xD7A357ED` |
| `M_Y_GenStreet_16` | `0x9BF260A8` | `M_Y_GenStreet_20` | `0x3AF39D6C` | `M_Y_GenStreet_34` | `0x4658B34E` |
| `M_Y_Hardman_01` | `0xAB537AD4` | `M_Y_Harlem_01` | `0xB71B0F29` | `M_Y_Harlem_02` | `0x97EBD0CB` |
| `M_Y_Harlem_04` | `0x7D701BD4` | `M_Y_Hasid_01` | `0x90442A67` | `M_Y_LEastSide_01` | `0xC1181556` |
| `M_Y_PBronx_01` | `0x22522444` | `M_Y_PCool_01` | `0xFBB5AA01` | `M_Y_PCool_02` | `0xF45E1B4E` |
| `M_Y_PEastEuro_01` | `0x298F268A` | `M_Y_PHarbron_01` | `0x27F5967B` | `M_Y_PHarlem_01` | `0x01961E02` |
| `M_Y_PJersey_01` | `0x5BF734C6` | `M_Y_PLatin_01` | `0x944D1A30` | `M_Y_PLatin_02` | `0xC30777A4` |
| `M_Y_PLatin_03` | `0xB0F0D377` | `M_Y_PManhat_01` | `0x243BD606` | `M_Y_PManhat_02` | `0x7554785A` |
| `M_Y_POrient_01` | `0xEB7CE59F` | `M_Y_PQueens_01` | `0x21673B90` | `M_Y_PRich_01` | `0x509627D1` |
| `M_Y_PVillbo_01` | `0x0D55CAAC` | `M_Y_PVillbo_02` | `0xB5559AAD` | `M_Y_PVillbo_03` | `0xA2E575D9` |
| `M_Y_Queensbridge` | `0x48E8EE31` | `M_Y_shady_02` | `0xB73D062F` | `M_Y_skatebike_01` | `0x68A019EE` |
| `M_Y_soho_01` | `0x170C6DAE` | `M_Y_street_01` | `0x03B99DE1` | `M_Y_street_03` | `0x1F3854DE` |
| `M_Y_street_04` | `0x3082F773` | `M_Y_Streetblk_02` | `0xA37B1794` | `M_Y_Streetblk_03` | `0xD939030F` |
| `M_Y_Streetpunk_02` | `0xD3E34ABA` | `M_Y_Streetpunk_04` | `0x8D1CBD36` | `M_Y_Streetpunk_05` | `0x51E946D0` |
| `M_Y_Tough_05` | `0xBC0DDE62` | `M_Y_Tourist_02` | `0x303963D0` |  |  |

#### Postacie z przerywników (90)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `CS_Andrei` | `0x3977107D` | `CS_Angie` | `0xF866DC66` | `CS_Badman` | `0xFC012F67` |
| `CS_Bledar` | `0xA2DDDBA7` | `CS_Bulgarin` | `0x009E4F3E` | `CS_BulgarinHench` | `0x1F32DB93` |
| `CS_CIA` | `0x4B13F8D4` | `CS_Dardan` | `0xF4386436` | `CS_DaveTheMate` | `0x1A5B22F0` |
| `CS_Dmitri` | `0x030B4624` | `CS_EdTheMate` | `0xC74969B0` | `CS_Faustin` | `0xA776BDC7` |
| `CS_Francis` | `0x4AA2E9EA` | `CS_Hossan` | `0x2B578C90` | `CS_Ilyena` | `0x2EB3F295` |
| `CS_Ivan` | `0x4A85C1C4` | `CS_Jay` | `0x96E9F99A` | `CS_Jimmy_Pegorino` | `0x7055C230` |
| `CS_Mel` | `0x298ACEC3` | `CS_Michelle` | `0x70AEB9C8` | `CS_Mickey` | `0xA1DFB431` |
| `CS_Official` | `0x311DB819` | `CS_Ray_Boccino` | `0xD09ECB11` | `CS_Sergei` | `0xDBAC6805` |
| `CS_Vlad` | `0x7F5B9540` | `CS_WhippingGirl` | `0x5A6C9C5F` | `CS_manny` | `0xD0F8F893` |
| `CS_Anthony` | `0x6B941ABA` | `CS_Ashley` | `0x26C3D079` | `CS_Assistant` | `0x394C11AD` |
| `CS_Captain` | `0xE6829281` | `CS_CharlieUC` | `0xEC96EE3A` | `CS_Darko` | `0xC4B4204C` |
| `CS_Dwayne` | `0xFB9190AC` | `CS_Eli_Jester` | `0x3D47C135` | `CS_Elizabeta` | `0xAED416AF` |
| `CS_GayTony` | `0x04F78844` | `CS_GerryMc` | `0x26DE3A8A` | `CS_Gordon` | `0x49D3EAD3` |
| `CS_Issac` | `0xB93A5686` | `CS_JohnnyTheBiker` | `0x2E009A8D` | `CS_JonGravelli` | `0xD7D47612` |
| `CS_Jorge` | `0x5906B7A5` | `CS_Kat` | `0x71A11E4C` | `CS_Killer` | `0xB4D0F581` |
| `CS_Luis` | `0x5E730218` | `CS_Magician` | `0x1B508682` | `CS_MaMc` | `0xA17C3253` |
| `CS_Melody` | `0xEA01EFDC` | `CS_MitchCop` | `0xD8BA6C47` | `CS_Mori` | `0x9B333E73` |
| `CS_PBXGirl2` | `0xE9C3C332` | `CS_PhilB` | `0x5BEB1A2D` | `CS_PlayboyX` | `0xE9F368C6` |
| `CS_Priest` | `0x4D6DE57E` | `CS_Ricky` | `0x88F35A20` | `CS_Tommy` | `0x626C3F77` |
| `CS_Tramp` | `0x553CBE07` | `CS_Brian` | `0x2AF6831D` | `CS_Charise` | `0x7AE0A064` |
| `CS_Clarence` | `0xE7AC8418` | `CS_EddieLow` | `0x6463855D` | `CS_Gracie` | `0x999B9B33` |
| `CS_Jeff` | `0x17C32FB4` | `CS_Marnie` | `0x574DE134` | `CS_Marshal` | `0x8B0322AF` |
| `CS_Pathos` | `0xD77D71DF` | `CS_Sarah` | `0xEFF3F84D` | `CS_Roman_D` | `0x42F6375E` |
| `CS_Roman_T` | `0x6368F847` | `CS_Roman_W` | `0xE37B786A` | `CS_Brucie_B` | `0x0E37C613` |
| `CS_Brucie_T` | `0x0E1B45E6` | `CS_Brucie_W` | `0x765C9667` | `CS_Bernie_CraneC` | `0x7183C75F` |
| `CS_Bernie_CraneT` | `0x4231E7AC` | `CS_Bernie_CraneW` | `0x1B4899DE` | `CS_LilJacob_B` | `0xB0B4BC37` |
| `CS_LilJacob_J` | `0x7EF858B3` | `CS_Mallorie_D` | `0x5DF63F45` | `CS_Mallorie_J` | `0xCC381BCB` |
| `CS_Mallorie_W` | `0x45768E2E` | `CS_DerrickMc_B` | `0x8469C377` | `CS_DerrickMc_D` | `0x2FBC9A1E` |
| `CS_Michael_B` | `0x7D0BADD3` | `CS_Michael_D` | `0xCF5FD27A` | `CS_PackieMc_B` | `0x4DFB1B0C` |
| `CS_PackieMc_D` | `0x68EED0F3` | `CS_KateMc_D` | `0xAF3F2AC0` | `CS_KateMc_W` | `0x4ABDE1C7` |

### The Lost and Damned (epizod 1)

Źródło: https://happinessmp.net/docs/game/models/peds-tlad

#### Postacie z fabuły (23)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `player` | `0x6F0783F5` | `M_Y_Multiplayer` | `0x879495E2` | `F_Y_Multiplayer` | `0xD9BDC03A` |
| `IG_Niko` | `0x6032264F` | `IG_AshleyA` | `0xD49C2B16` | `IG_Clay` | `0x6CCFE08A` |
| `IG_Malc` | `0xF1BCA919` | `IG_Billy` | `0xE5135137` | `IG_Jim_Fitz` | `0x33E8C374` |
| `IG_BrianJ` | `0x14DA2838` | `IG_Evan` | `0xD07B6195` | `IG_Terry` | `0x67000B94` |
| `IG_dave_grossman` | `0xB634B03C` | `IG_LostGirl` | `0xCF8E5838` | `IG_BillyPrison` | `0xCCC15E4E` |
| `IG_Marta` | `0xA0367380` | `IG_Desean` | `0xFB9A0BD0` | `IG_Matthews` | `0xF60A3CF3` |
| `IG_McCornish` | `0x1609B707` | `IG_PGirl_01` | `0xA47978B5` | `IG_PGirl_02` | `0x4BC8C755` |
| `IG_Roman_E1` | `0xD31529F3` | `IG_STrooper` | `0x95D15467` |  |  |

#### Gangi (24)

| Nazwa | Numer | Opis |
|---|---|---|
| `M_Y_GAngels_01` | `0x3A432BB8` | Angels of Death |
| `M_Y_GAngels_02` | `0xBAE8AD11` | Angels of Death |
| `M_Y_GAngels_03` | `0x1C997071` | Angels of Death |
| `M_Y_GAngels_04` | `0x0D7ED23C` | Angels of Death |
| `M_Y_GAngels_05` | `0x00F3B926` | Angels of Death |
| `M_Y_GAngels_06` | `0x82613BFF` | Angels of Death |
| `F_Y_GAngels_01` | `0xF7055110` | Angels of Death |
| `F_Y_GAngels_02` | `0x292B355B` | Angels of Death |
| `F_Y_GAngels_03` | `0xE1F526F0` | Angels of Death |
| `M_Y_GLost_01` | `0x55CEC30B` | The Lost |
| `M_Y_GLost_02` | `0x678B6684` | The Lost |
| `M_Y_GLost_03` | `0xE776E65D` | The Lost |
| `M_Y_GLost_04` | `0x81041975` | The Lost |
| `M_Y_GLost_05` | `0x92C5BCF8` | The Lost |
| `M_Y_GLost_06` | `0x9C70D04E` | The Lost |
| `F_Y_GLost_01` | `0x0B3AE9B8` | The Lost |
| `F_Y_GLost_02` | `0x5453FBF5` | The Lost |
| `F_Y_GLost_03` | `0x25911E70` | The Lost |
| `F_Y_GLost_04` | `0x6677A03C` | The Lost |
| `M_Y_GRyders_01` | `0x0E1BA167` | Ruff Ryders |
| `M_Y_GRyders_02` | `0x5EC9C2C2` | Ruff Ryders |
| `F_Y_GRyders_01` | `0xB3E305FD` | Ruff Ryders |
| `M_Y_GTriad_Hi_01` | `0x4B0BC9FA` | Triad |
| `M_Y_GTri_02` | `0x9EF03294` | Triad |

#### Przechodnie (23)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `F_Y_BikeStripper_01` | `0x86BF8536` | `F_Y_EMidtown_01` | `0x1DE2861D` | `M_M_Spretzer` | `0x81F47D63` |
| `M_Y_CIAdlc_01` | `0xE82B8B50` | `M_Y_CIAdlc_02` | `0xFA832FFF` | `M_Y_Doorman_01` | `0xFAF80EF6` |
| `M_Y_PrisonDLC_01` | `0xCEDC662A` | `M_Y_Prisonguard` | `0x8DC7AE18` | `F_Y_Uptown_01` | `0x04E5D55F` |
| `M_M_Smartblack` | `0x9607A6C2` | `M_Y_HipMale_01` | `0xD1A697ED` | `M_Y_BUSIASIAN` | `0xF2200C7B` |
| `M_M_UpEast_01` | `0x01A25B7E` | `F_Y_BusiAsian` | `0xE4CADE41` | `M_O_Hispanic_01` | `0xC2700A81` |
| `M_Y_BusiMidEast` | `0x836DCFB6` | `M_Y_Hispanic_01` | `0x5A99A8C0` | `M_Y_Bikemech` | `0xFB504807` |
| `M_M_Uptown_01` | `0x38D04A7D` | `M_Y_GayGang_01` | `0x636CDA80` | `M_Y_Hip_02` | `0xE58A26AC` |
| `M_Y_PrisonBlack` | `0xA97ED37B` | `F_Y_Uptown_CS` | `0x8ED1E138` |  |  |

#### Motocykliści z gangu (13)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `LostBuddy_01` | `0x721B6514` | `LostBuddy_02` | `0x808A01F1` | `LostBuddy_03` | `0x487511C8` |
| `LostBuddy_04` | `0x65BE4C5A` | `LostBuddy_05` | `0x2AC45667` | `LostBuddy_06` | `0x3985F3EA` |
| `LostBuddy_07` | `0x295D53B5` | `LostBuddy_08` | `0x1B1AB730` | `LostBuddy_09` | `0x540128FC` |
| `LostBuddy_10` | `0x2DBE5DAB` | `LostBuddy_11` | `0x64894B40` | `LostBuddy_12` | `0x725066CE` |
| `LostBuddy_13` | `0x192F348D` |  |  |  |  |

#### Postacie z przerywników (34)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `CS_Niko` | `0xF88260C2` | `CS_Andreas` | `0xE7565327` | `CS_Angelguy` | `0x577BC88F` |
| `CS_Angus` | `0x8BC6A2D3` | `CS_AshleyA` | `0x9A1DD05C` | `CS_Billy` | `0x64E196FE` |
| `CS_BikeStripper` | `0xC3709E91` | `CS_BrianJ` | `0xF54AEE52` | `CS_Clay` | `0xDBCB9834` |
| `CS_Dave_Grossman` | `0x3D0E2E09` | `CS_Desean` | `0x19BCAE55` | `CS_ElizabetaT` | `0xE83DE099` |
| `CS_Frankie` | `0x549E6E7B` | `CS_Jason` | `0xD4C6DAAD` | `CS_Jim_Fitz` | `0xAD24C399` |
| `CS_Maitre_d` | `0x43778033` | `CS_Malc` | `0x037DF2C9` | `CS_Mitchb` | `0xB72CBF92` |
| `CS_Marta` | `0xC87AA743` | `CS_Masseuse` | `0xA771945A` | `CS_Matthews` | `0xA6CA5E6D` |
| `CS_McCornish` | `0xA394626B` | `CS_Paul_Lamont` | `0x65F93B1E` | `CS_PrisonDLC_01` | `0xAA6012BB` |
| `CS_Prisonguard` | `0x6C7A638E` | `CS_RayGoon` | `0x90C767F3` | `CS_Ray_Leather` | `0xF8AD9C83` |
| `CS_Roncero` | `0x1A546487` | `CS_Russian_Goon` | `0x6AC02DF9` | `CS_RussianGoon2` | `0x732FEF9B` |
| `CS_Terry` | `0x3A5201C5` | `CS_Skank` | `0x75377B4B` | `CS_Stubbs` | `0x7CA428FC` |
| `CS_Stubbs_suit` | `0x201D6C6E` |  |  |  |  |

### The Ballad of Gay Tony (epizod 2)

Źródło: https://happinessmp.net/docs/game/models/peds-tbogt

#### Postacie z fabuły (35)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `player` | `0x6F0783F5` | `M_Y_Multiplayer` | `0x879495E2` | `F_Y_Multiplayer` | `0xD9BDC03A` |
| `IG_Ahmad` | `0xE2F65127` | `IG_Armando` | `0x51AD1CE3` | `IG_ArmsDealer` | `0x47471B9B` |
| `IG_Arnaud` | `0x2A96AA6B` | `IG_Banker` | `0x1BBAF430` | `IG_Brucie2` | `0xE80E9160` |
| `IG_Bulgarin2` | `0x0E860DFB` | `IG_Daisy` | `0x26F2283E` | `IG_DeeJay` | `0xA94AF89C` |
| `IG_Dessie` | `0xA9C24CEF` | `IG_Evan` | `0xD07B6195` | `IG_Gracie2` | `0x780C8ADA` |
| `IG_Henrique` | `0x7193DD41` | `IG_Issac2` | `0xA7356B14` | `IG_Johnny2` | `0x007D372B` |
| `IG_Luis2` | `0x75CCCC60` | `IG_Margot` | `0x6B34A006` | `IG_Mori_K` | `0x63138CCC` |
| `IG_Mr_Santos` | `0x26582854` | `IG_Niko` | `0x6032264F` | `IG_Oyvey` | `0x7C89F307` |
| `IG_Rocco` | `0xC9869CCA` | `IG_Tahir` | `0xE7BCA666` | `IG_Timur` | `0x8BCF3DEB` |
| `IG_Tony` | `0xEFA2695D` | `IG_Tramp2` | `0xC5F4F8A5` | `IG_Triad` | `0x00249488` |
| `IG_Troy` | `0x6317546B` | `IG_Vic` | `0xF6A7A434` | `IG_VicGirl` | `0xE4C07993` |
| `IG_Vince` | `0x5285B57B` | `IG_Yusef` | `0xE5497381` |  |  |

#### Gangi (6)

| Nazwa | Numer | Opis |
|---|---|---|
| `M_Y_GAngels_02` | `0xBAE8AD11` | Biker |
| `M_Y_GAngels_04` | `0x0D7ED23C` | Biker |
| `M_Y_GLost_01` | `0x55CEC30B` | Biker |
| `M_Y_GLost_02` | `0x678B6684` | Biker |
| `M_Y_GTriad_Hi_01` | `0x4B0BC9FA` | Biker |
| `M_Y_GTri_02` | `0x9EF03294` | Chinese/Japanese |

#### Przechodnie (41)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `F_Y_AsianClub_01` | `0x66C81C17` | `F_Y_AsianClub_02` | `0x7511B8AA` | `F_Y_Clubeuro_01` | `0x37771AD5` |
| `F_Y_DomGirl_01` | `0x520CBA78` | `F_Y_EMidTown_02` | `0xC08ACB5F` | `F_Y_Hostess` | `0x7A1ECAD7` |
| `F_Y_HotChick_01` | `0xEE4335C2` | `F_Y_HotChick_02` | `0x93D400CD` | `F_Y_HotChick_03` | `0x12BEFEB9` |
| `F_Y_PGirl_01` | `0xCDAE3E7C` | `F_Y_PGirl_02` | `0x9B9F5A57` | `F_Y_SMid_01` | `0xA01941EC` |
| `F_Y_Trendy_01` | `0x2D874100` | `M_M_E2Maf_01` | `0xD7FC02CB` | `M_M_E2Maf_02` | `0x30F234C2` |
| `M_Y_AmirGuard_01` | `0x273BE7AE` | `M_Y_Bathroom` | `0x5537808C` | `M_Y_BarMaison` | `0x9AE100DF` |
| `M_Y_CIAdlc_01` | `0xE82B8B50` | `M_Y_CIAdlc_02` | `0xFA832FFF` | `M_Y_ClubBlack_01` | `0xD37434B0` |
| `M_Y_Clubeuro_01` | `0x10F4BD43` | `M_Y_Clubeuro_02` | `0xFF5219FE` | `M_Y_Clubeuro_03` | `0x2562661E` |
| `M_Y_ClubWhite_01` | `0x29A3192E` | `M_Y_Domdrug_01` | `0x0EC2D21A` | `M_Y_Domguy_01` | `0x2BFEE7EE` |
| `M_Y_Domguy_02` | `0x61BFD373` | `M_Y_Doorman_02` | `0x68B66A71` | `M_Y_E2Russian_01` | `0xB12754CD` |
| `M_Y_E2Russian_02` | `0xDEDA3016` | `M_Y_E2Russian_03` | `0xD5241CAA` | `M_Y_GayBlack_01` | `0x218F4947` |
| `M_Y_GayDancer` | `0xAA47E132` | `M_Y_GayGang_01` | `0x636CDA80` | `M_Y_GayGeneral_01` | `0xE0AAAB26` |
| `M_Y_GayWhite_01` | `0xD6511833` | `M_Y_Guido_01` | `0x3A895123` | `M_Y_Guido_02` | `0x68D7ADC7` |
| `M_Y_MidEast_01` | `0x2D654515` | `M_Y_Uptown_01` | `0xCD8C3F20` |  |  |

#### Zawodnicy (8)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `M_Y_FightClub_01` | `0x0B3D17A7` | `M_Y_FightClub_02` | `0xA7F4D114` | `M_Y_FightClub_03` | `0xBA4775B9` |
| `M_Y_FightClub_04` | `0xCEA49E73` | `M_Y_FightClub_05` | `0xDE623DEE` | `M_Y_FightClub_06` | `0x531D2766` |
| `M_Y_FightClub_07` | `0x64D34AD2` | `M_Y_FightClub_08` | `0x7586EC39` |  |  |

#### Postacie z misji (13)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `F_Y_CloeParker` | `0xA7114B68` | `F_Y_Dancer_01` | `0xCFC9B096` | `F_Y_Joni` | `0xCB6CD993` |
| `M_M_MafUnion` | `0x27369312` | `M_Y_CelebBlog` | `0x94CBBAF8` | `M_Y_ExSports` | `0x1E10313A` |
| `M_Y_MobParty` | `0x432DABA9` | `M_Y_Paparazzi_01` | `0xABC3DCD5` | `IG_BlueBros` | `0xA91DABD1` |
| `IG_Jackson` | `0xC1379A94` | `IG_Napoli` | `0xCE2077E6` | `IG_Royal` | `0xDBF72AD6` |
| `IG_Spade` | `0x671E6D91` |  |  |  |  |

#### Postacie z przerywników (47)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `CS_Baz` | `0x784C7AE2` | `CS_Jeremy` | `0x32CE14A5` | `CS_Niko` | `0xF88260C2` |
| `CS_Abdul` | `0x36D9C53F` | `CS_Abodyguard` | `0x150ADC68` | `CS_Adriana` | `0x57E44134` |
| `CS_Ahmad` | `0x3BACB937` | `CS_Armando` | `0x791C0452` | `CS_Arnaud` | `0x542AC02C` |
| `CS_Bathroom` | `0x87DB2548` | `CS_Billy2` | `0x30056FCD` | `CS_Bulgarin2` | `0x6822E705` |
| `CS_Brucie2` | `0x1E0180C6` | `CS_Daisy` | `0x24B7B6CE` | `CS_Derrick2` | `0xA9490E36` |
| `CS_Dessie` | `0x8DD679BB` | `CS_DockGoon` | `0x8E74579A` | `CS_Eugene` | `0xA6D50A1F` |
| `CS_Evan2` | `0x710748D4` | `CS_Gparty_01` | `0xE04ECC4A` | `CS_Gracie2` | `0x7E02613E` |
| `CS_Henrique` | `0xAC51A735` | `CS_Issac2` | `0x5C595F55` | `CS_Johnny2` | `0x5434CD19` |
| `CS_Margot` | `0x2303395D` | `CS_Maurice` | `0x08DB9CAA` | `CS_Mori_k` | `0x82AF0010` |
| `CS_Mr_Santos` | `0x2DDCB581` | `CS_Niko2` | `0x886CB02B` | `CS_Oyvey` | `0xE4B4E738` |
| `CS_Packie2` | `0x2636B0A5` | `CS_Papi` | `0x6CAC345C` | `CS_Rocco` | `0xA61754F0` |
| `CS_Roman2` | `0xDB380BA7` | `CS_Rus_KN` | `0x03FEE54B` | `CS_Sharon` | `0x399A54CD` |
| `CS_Tahir` | `0xE44CD169` | `CS_Timur` | `0x3131F62C` | `CS_Tony` | `0x9F271661` |
| `CS_TonyAq` | `0xA5852E77` | `CS_Tramp2` | `0x51E9A3F0` | `CS_Triad` | `0x43DB1571` |
| `CS_Troy` | `0x33FAFED6` | `CS_Vic` | `0xFC97EB6E` | `CS_VicGirl` | `0xDA6F3D87` |
| `CS_Vince` | `0x76D39A51` | `CS_Yusef` | `0x1A097018` |  |  |

## Auta

### GTA IV (epizod 0, nasz serwer)

Źródło: https://happinessmp.net/docs/game/models/vehicles

#### Samochody (105)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `admiral` | `0x4B5C5320` | `airtug` | `0x5D0AAC8F` | `ambulance` | `0x45D56ADA` |
| `banshee` | `0xC1E908D2` | `benson` | `0x7A61B330` | `biff` | `0x32B91AE8` |
| `blista` | `0xEB70965F` | `bobcat` | `0x4020325C` | `boxville` | `0x898ECCEA` |
| `buccaneer` | `0xD756460C` | `burrito` | `0xAFBB2CA4` | `burrito2` | `0xC9E8FF76` |
| `bus` | `0xD577C962` | `cabby` | `0x705A3E41` | `cavalcade` | `0x779F23AA` |
| `chavos` | `0xFBFD5B62` | `cognoscenti` | `0x86FE0B60` | `comet` | `0x3F637729` |
| `coquette` | `0x067BC037` | `df8` | `0x09B56631` | `dilettante` | `0xBC993509` |
| `dukes` | `0x2B26F456` | `e109` | `0x8A765902` | `emperor` | `0xD7278283` |
| `emperor2` | `0x8FC3AADC` | `esperanto` | `0xEF7ED55D` | `faction` | `0x81A9CDDF` |
| `fbi` | `0x432EA949` | `feltzer` | `0xBE9075F1` | `feroci` | `0x3A196CEA` |
| `feroci2` | `0x3D285C4A` | `firetruk` | `0x73920F8E` | `flatbed` | `0x50B0215A` |
| `fortune` | `0x255FC509` | `forklift` | `0x58E49664` | `futo` | `0x7836CE2F` |
| `fxt` | `0x28420460` | `habanero` | `0x34B7390F` | `hakumai` | `0xEB9F21D3` |
| `huntley` | `0x1D06D681` | `infernus` | `0x18F25AC7` | `ingot` | `0xB3206692` |
| `intruder` | `0x34DD8AA1` | `landstalker` | `0x4BA4E8DC` | `lokus` | `0xFDCAF758` |
| `manana` | `0x81634188` | `marbella` | `0x4DC293EA` | `merit` | `0xB4D8797E` |
| `minivan` | `0xED7EADA4` | `moonbeam` | `0x1F52A43F` | `mrtasty` | `0x22C16A2F` |
| `mule` | `0x35ED670B` | `noose` | `0x08DE2A8B` | `nstockade` | `0x71EF6313` |
| `oracle` | `0x506434F6` | `packer` | `0x21EEE87D` | `patriot` | `0xCFCFEB3B` |
| `perennial` | `0x84282613` | `perennial2` | `0xA1363020` | `peyote` | `0x6D19CCBC` |
| `phantom` | `0x809AA4CB` | `pinnacle` | `0x07D10BDC` | `pmp600` | `0x5208A519` |
| `police` | `0x79FBB0C5` | `police2` | `0x9F05F101` | `polpatriot` | `0xEB221FC2` |
| `pony` | `0xF8DE29A8` | `premier` | `0x8FB66F9B` | `pres` | `0x8B0D2BA6` |
| `primo` | `0xBB6B404F` | `pstockade` | `0x8EB78F5A` | `rancher` | `0x52DB01E0` |
| `rebla` | `0x04F48FC4` | `ripley` | `0xCD935EF9` | `romero` | `0x2560B2FC` |
| `rom` | `0x8CD0264C` | `ruiner` | `0xF26CEFF9` | `sabre` | `0xE53C7459` |
| `sabre2` | `0x4B5D021E` | `sabregt` | `0x9B909C94` | `schafter` | `0xECC96C3F` |
| `sentinel` | `0x50732C82` | `solair` | `0x50249008` | `speedo` | `0xCFB3870C` |
| `stalion` | `0x72A4C31E` | `steed` | `0x63FFE6EC` | `stockade` | `0x6827CF72` |
| `stratum` | `0x66B4FC45` | `stretch` | `0x8B13F083` | `sultan` | `0x39DA2754` |
| `sultanrs` | `0xEE6024BC` | `supergt` | `0x6C9962A9` | `taxi` | `0xC703DB5F` |
| `taxi2` | `0x480DAF95` | `trash` | `0x72435A19` | `turismo` | `0x8EF34547` |
| `uranus` | `0x5B73F5B7` | `vigero` | `0xCEC6B9B7` | `vigero2` | `0x973141FC` |
| `vincent` | `0xDD3BD501` | `virgo` | `0xE2504942` | `voodoo` | `0x779B4F2D` |
| `washington` | `0x69F06B57` | `willard` | `0x737DAEC2` | `yankee` | `0xBE6FF06A` |

#### Motocykle (7)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `bobber` | `0x92E56A2C` | `faggio` | `0x9229E4EB` | `hellfury` | `0x22DC8E7F` |
| `nrg900` | `0x47B9138A` | `pcj` | `0xC9CEAF06` | `sanchez` | `0x2EF89E46` |
| `zombieb` | `0xDE05FB87` |  |  |  |  |

#### Helikoptery (4)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `annihilator` | `0x31F0B376` | `maverick` | `0x9D0450CA` | `polmav` | `0x1517D4D9` |
| `tourmav` | `0x78D70477` |  |  |  |  |

#### Łodzie (8)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `dinghy` | `0x3D961290` | `jetmax` | `0x33581161` | `marquis` | `0xC1CE1183` |
| `predator` | `0xE2E7D4AB` | `reefer` | `0x68E27CB6` | `squalo` | `0x17DF5EC2` |
| `tuga` | `0x3F724E66` | `tropic` | `0x1149422F` |  |  |

#### Pociągi (3)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `cablecar` | `0xC6C3242D` | `subway_lo` | `0x2FBC4D30` | `subway_hi` | `0x8B887FDB` |

### The Lost and Damned (epizod 1)

Źródło: https://happinessmp.net/docs/game/models/vehicles-tlad

#### Samochody (9)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `gburrito` | `0x97FA4F36` | `slamvan` | `0x2B7F9DE3` | `towtruck` | `0xB12314E0` |
| `packer2` | `0x0C5E290F` | `pbus` | `0x885F3671` | `yankee2` | `0x8EDCFA90` |
| `rhapsody` | `0x322CF98F` | `regina` | `0xFF22D208` | `tampa` | `0x39F9C898` |

#### Motocykle (16)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `angel` | `0xDDF716D8` | `bati` | `0xF9300CC5` | `bati2` | `0xCADD5D2D` |
| `daemon` | `0x77934CEE` | `diabolus` | `0xE7AD9DF9` | `double` | `0x9C669788` |
| `double2` | `0x971AB25B` | `hakuchou` | `0x4B6C568A` | `hakuchou2` | `0xF0C2A91F` |
| `hexer` | `0x11F76C14` | `innovation` | `0xF683EACA` | `lycan` | `0x2FCECEB7` |
| `nightblade` | `0xA0438767` | `revenant` | `0xEA9789D1` | `wayfarer` | `0xFB5D56B8` |
| `wolfsbane` | `0xDB20A373` |  |  |  |  |

### The Ballad of Gay Tony (epizod 2)

Źródło: https://happinessmp.net/docs/game/models/vehicles-tbogt

#### Samochody (19)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `slamvan` | `0x2B7F9DE3` | `caddy` | `0x44623884` | `apc` | `0x2189D250` |
| `superd` | `0x42F2ED16` | `superd2` | `0x61A3B9BA` | `serrano` | `0x4FB1A214` |
| `serrano2` | `0x3EA948D6` | `buffalo` | `0xEDD516C6` | `avan` | `0xEF1E8F88` |
| `schafter2` | `0xB52B5113` | `schafter3` | `0xA774B5A6` | `bullet` | `0x9AE6DDA1` |
| `tampa` | `0x39F9C898` | `cavalcade2` | `0xD0EB2BE5` | `f620` | `0xDCBCBE48` |
| `limo2` | `0xF92AEC4D` | `police3` | `0x71FA16EA` | `policew` | `0x36299F36` |
| `police4` | `0x8A63C7B9` |  |  |  |  |

#### Motocykle (8)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `policeb` | `0xFDEFAEC3` | `hexer` | `0x11F76C14` | `faggio2` | `0x0350D1AB` |
| `bati2` | `0xCADD5D2D` | `vader` | `0xF79A00F7` | `akuma` | `0x63ABADE7` |
| `hakuchou` | `0x4B6C568A` | `double` | `0x9C669788` |  |  |

#### Helikoptery (3)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `buzzard` | `0x2F03547B` | `swift` | `0xEBC24DF2` | `skylift` | `0x3E48BF23` |

#### Łodzie (3)

| Nazwa | Numer | Nazwa | Numer | Nazwa | Numer |
|---|---|---|---|---|---|
| `smuggler` | `0x38527DEC` | `floater` | `0x98CC6F33` | `blade` | `0xB820ED5E` |
