# Wnętrza (MLO)

Lista 184 wnętrz z GTA IV z dokumentacji HappinessMP (https://happinessmp.net/docs/game/mlos), pobrana 28.12.2026. Listy dla dodatków są na tej samej stronie, po zmianie epizodu.

**Tu nie ma współrzędnych**, dokumentacja podaje same nazwy. Współrzędne pochodzą z plików mapy gry, tak jak te w [DANE-TRYBU.md](DANE-TRYBU.md). Nazwa wnętrza pomaga znaleźć właściwy wpis w tych plikach.

Jak sprawdzić punkt w grze (funkcje klienta, żadnej jeszcze nie sprawdziłem w grze):

| Chcę wiedzieć | Funkcja |
|---|---|
| czy punkt leży we wnętrzu | `Game.GetInteriorAtCoords(x, y, z)` zwraca numer wnętrza |
| w którym wnętrzu stoi postać | `Game.GetInteriorFromChar(ped)` |
| w którym pokoju stoi postać | `Game.GetKeyForCharInRoom(ped)` zwraca skrót nazwy pokoju |
| punkt względem środka wnętrza na współrzędne świata | `Game.GetOffsetFromInteriorInWorldCoords(wnętrze, x, y, z)` |

Człowiek albo przedmiot postawiony we wnętrzu może być niewidoczny, dopóki nie dostanie pokoju: `SetRoomForCharByName(ped, "pokój")`, `AddObjectToInteriorRoomByName(obiekt, "pokój")`. To przypuszczenie z nazw funkcji i pierwsza rzecz do sprawdzenia, gdy sprzedawcy nie widać za ladą.


## bars_1

| Wnętrze | Pokoje |
|---|---|
| `Irishbargen2` | `irbargen2rm` |
| `MINGECITY` | `clammainroom`, `clamfronrm`, `clampalbkrm` |
| `VladsBar` | `vladoorbit`, `vladsbaroom` |

## bars_2

| Wnętrze | Pokoje |
|---|---|
| `hospMILO01` | `Gta_MloRoom03`, `Gta_MloRoom02`, `Gta_MloRoom04`, `Gta_MloRoom011`, `GtaMloRoom03`, `GtaMloRoom04`, `GtaMloRoom01`, `GtaMloRoom02`, `GtaMloRoom05`, `GtaMloRoom06` |
| `jamMILO01` | `Gta_MloRoom01` |

## bars_3

| Wnętrze | Pokoje |
|---|---|
| `NJ01ComedyClub` | `Gta_MloRoom02` |

## blocks

| Wnętrze | Pokoje |
|---|---|
| `Harl_Tenment` | `Room_HrlTnGn` |
| `Harl_TenmentGrnd` | `Room_HrlTGrnd`, `Room_HrlTGrndDr` |
| `Harl_TenmentTp` | `Room_HrlTnTp`, `Room_HrlTnTp2` |
| `KMSW_Mod1st` | `Room_Mod1st` |
| `KMSW_ModGrnd` | `Room_Md1st`, `Room_MdGrnd` |
| `KMSW_ModTop` | `Room_MdTp` |
| `SW_HarlDec` | `Room_HrlDec` |
| `SW_HarlDecGrnd` | `Room_HDcGrnd`, `Room_HDcGrnd2` |
| `SW_HarlDecTop` | `Room_HDcTp`, `Room_HDcTp2` |
| `SW_HarlPsh` | `Room_HPsh` |
| `SW_HarlPshGrnd` | `Room_HPshGrnd`, `Room_HPshGrnd2` |
| `SW_HarlPshTp` | `Room_HlPshTp`, `Room_HlPshTp2` |
| `Tn_OrnteGn` | `Room_OrnGen` |
| `Tn_OrnteGrnd` | `Room_OrnGrnd` |
| `Tn_OrnteTp` | `Room_OrnteTp` |
| `ten_strflr1` | `Room_ten_strflr`, `Room_strflr1Mid` |
| `ten_strgrnd1` | `Room_ten_strgrnd` |
| `ten_topflr1` | `Room_ten_topflr`, `Rm_ten_topflr1Md`, `Rm_ten_topflr1End` |

## blocks_2

| Wnętrze | Pokoje |
|---|---|
| `bkn_bsh_stair1` | `Blk2_Stair1_Rm1`, `Blk2_Stair1_Rm2` |
| `bkn_bsh_stair2` | `bkn_bshRoom01`, `bkn_bshRoom02`, `bkn_bshRoom03`, `bkn_bshRoom04` |

## blocks_3

| Wnętrze | Pokoje |
|---|---|
| `CorpMILO01` | `GtaMloRoom01` |
| `corpofficeMILO01` | `GtaMloRoom02` |

## brook_s

| Wnętrze | Pokoje |
|---|---|
| `nik_warehouse_MILO` | `nikwarehouse_room` |

## brownstones

| Wnętrze | Pokoje |
|---|---|
| `CARGO_HOLD` | `carholdrm` |
| `browner1` | `brwn1stflr` |
| `cargo_cabs` | `cargo_cabsrm`, `GtaMloRoom02` |
| `cargobridge` | `cargbridgerm` |
| `shitholesave` | `shitholerm`, `shitstairoms` |

## fastfood

| Wnętrze | Pokoje |
|---|---|
| `CJ_TINS_SHELF_1` |  |

## homes_1

| Wnętrze | Pokoje |
|---|---|
| `Deal` | `Deal_MloRoom` |

## homes_2

| Wnętrze | Pokoje |
|---|---|
| `JersSave` | `JersSaveApt`, `JersSaveHall`, `JersSaveHall2` |
| `Safe1` | `Room_Safe1` |
| `Studio_apt2` | `studapt2rm` |
| `bronxsavehouse` | `bronxsaveroom02`, `bronxsaveroom01` |
| `bronxsavstairs` | `Bronxsavstrrm`, `GtaMloRoom02` |
| `shootapt` | `shootparrm` |
| `studioapt` | `loftrm1` |

## homes_3

| Wnętrze | Pokoje |
|---|---|
| `SS_bens2MILO01` | `Room_KitchBen2`, `Room_LngeBen2`, `Room_HallBen2`, `GtaMloRoom02` |
| `jacobMILO01` | `GtaMloRoom01`, `GtaMloRoom03`, `Room_Stair` |

## indust_1

| Wnętrze | Pokoje |
|---|---|
| `Apart` | `Room_Apart`, `GtaMloRoom24` |
| `Brucie` | `BrucieMain`, `GtaMloRoom08`, `GtaMloRoom09` |
| `BurgerShot` | `BurgerShot__MloRoom`, `GtaMloRoom05`, `GtaMloRoom06` |
| `KM_CBMILO01` | `Room_CBKitchn`, `Room_CBRest`, `Room_CBTlet1`, `Room_CBTlet2`, `Room_CBRest2` |
| `Park_Toilet` | `GtaMloRoom01`, `GtaMloRoom02` |
| `Portacabin` | `Room_Portacab` |
| `SS_ware3MILO01` | `ware3main`, `GtaMloRoom03`, `GtaMloRoom04`, `GtaMloRoom07` |

## level_1

| Wnętrze | Pokoje |
|---|---|
| `Limo` | `Limo_office` |
| `Museum2` | `Museum2_Hall`, `Museum2_back`, `Museum2_entrance`, `Museum2_exit`, `Museum2_jugs`, `Museum2_loading`, `Museum2_store`, `Museum2_display2`, `Museum2_display1` |
| `pizzaMILO01` | `bakkichenMloRoom02`, `pizzaMloRoom01`, `GtaMloRoom02`, `GtaMloRoom01` |

## level_2

| Wnętrze | Pokoje |
|---|---|
| `ProjectF1` | `ProjectF1_MloRoom`, `ProjectF1B_MloRoom` |
| `ProjectRM1` | `RM1a_MloRoom`, `RM1b_MloRoom`, `RM1c_MloRoom`, `RM1d_MloRoom`, `RM1e_MloRoom` |
| `ProjectRM2` | `RM2a_MloRoom` |
| `ProjectRM3` | `RM3a_MloRoom` |
| `ProjectRM4` | `RM4a_MloRoom` |
| `ProjectSG` | `ProjectSG_MloRoom1`, `ProjectSGB_MloRoom` |
| `ProjectST` | `ProjectST_MloRoom01`, `ProjectSTB_MloRoom` |
| `Ritz` | `MloRoom_Ritz_main` |
| `RitzF3` | `MloRoom_RitzF3` |
| `RitzPEN` | `MloRoom_RitzPEN`, `MloRoom2_RitzPEN`, `MloRoom3_RitzPEN`, `MloRoom_RitzPENHALL` |

## level_3

| Wnętrze | Pokoje |
|---|---|
| `Cabaret` | `Caberet_room`, `GtaMloRoom05`, `GtaMloRoom02`, `Caberet_room01` |
| `Lobby2` | `GtaMloRoom06`, `GtaMloRoom04`, `GtaMloRoom08`, `GtaMloRoom09` |
| `Waste` | `Waste_RM` |

## level_4

| Wnętrze | Pokoje |
|---|---|
| `Bada` | `Bada_room1`, `Bada_room2`, `Bada_room1a` |
| `Factory` | `Factory_room01`, `Factory_Room02`, `Factory_Room03`, `Factory_Room04`, `Factory_Room05` |

## level_5

| Wnętrze | Pokoje |
|---|---|
| `DrugDen` | `Drugden_Floor1`, `Drugden_Floor02`, `Drugden_Floor03`, `Drugden_Floor04`, `Drugden_Floor05`, `Drugden_Floor06`, `Drugden_Floor3a`, `Drugden_Floor3b` |
| `HarlGEN` | `Room_GEN` |
| `HarlGRND` | `Room_GRND` |
| `HarlRM1` | `Hall`, `Bedroom1`, `bedroom2`, `bathroom`, `Room_Dwayne` |
| `HarlRM3` | `RoomCrckBedRm`, `RoomCrckKitch`, `RoomCrckLiving`, `RoomCrckNrsry` |
| `HarlTOP` | `Room_TOP` |

## level_6

| Wnętrze | Pokoje |
|---|---|
| `Casino` | `CasinoStair`, `CasinoHall` |
| `Prison` | `Room_Visit` |
| `Trespass` | `Tres_Room`, `Tres_sideroom`, `tresstop`, `Tresbackpassage` |
| `bowl` | `Bowl_GtaMloRoom` |

## nj_docks

| Wnętrze | Pokoje |
|---|---|
| `Boat_House_NJ` | `Boat_House_Room` |

## nj_xref

| Wnętrze | Pokoje |
|---|---|
| `Gta_MILO01_TUN1` | `GtaMloRoomTUN1` |
| `Gta_MILO01_TUN2` | `GtaMloRoomTUN2` |
| `Gta_MILO01_TUN3` | `GtaMloRoomTUN3` |
| `Gta_MILO01_TUN4` | `GtaMloRoomTUN4` |
| `Gta_MILO_Stat` | `GtaMloRoomstat` |

## public_1

| Wnętrze | Pokoje |
|---|---|
| `Firedept1` | `GtaMloRoom01` |
| `Rest` | `Room_KorKitchn`, `Room_Stairs`, `Room_Rest`, `Room_restoffice`, `Room_Bar`, `Room_phone` |

## public_2

| Wnętrze | Pokoje |
|---|---|
| `Bank3` | `Bank3_Hall`, `Bank3_Lobby`, `Bank3_VaultTop`, `Bank3_VaultStairs`, `Bank3_Vault` |
| `Chase` | `Chase_GtaMloRoom` |
| `PlayBoyX` | `PlayXroom_bed`, `PlayXroom` |
| `Subsmall` | `subwayMloRoom02` |
| `church` | `GtaMloRoom02` |
| `newmansionMILO01` | `Room_Mezz`, `Room_Basement`, `RoomLounge`, `Room_Stairs`, `Room_Kitchen` |
| `playboyIntMILO01` | `GtaMloRoom04` |
| `ss_subMILO01` | `subwayMloRoom01`, `GtaMloRoom01` |

## public_3

| Wnętrze | Pokoje |
|---|---|
| `Bernies` | `bern_L`, `BC_kitch`, `BC_Hall` |
| `BigBrowNik` | `McHall`, `Mckitchrm`, `Mcliving` |
| `Michelle` | `livingroom`, `Bedroom` |
| `Sopranos` | `GtaMlo_Sop_Lib`, `GtaMlo_Sop_Hall` |
| `Yout_Club` | `Room_YoutClub`, `RoomStudy` |
| `copshop` | `copshopMloRoom`, `Coplobby` |

## retail_1

| Wnętrze | Pokoje |
|---|---|
| `TS_RockCafe1` | `GtaMloRoom01`, `RSbalcony_GtaMloRoom` |
| `intcafe` | `Gta_MloRoom02` |

## retail_2

| Wnętrze | Pokoje |
|---|---|
| `SS_dinerMILO01` | `dinerMloRoom01` |
| `SS_sexsMILO01` | `sshop_MloRoom01`, `sshop_MloRoom02`, `sshop_MloRoom03` |

## retail_3

| Wnętrze | Pokoje |
|---|---|
| `CLOTH_RETAIL_14x10` | `C_RETAIL_14x10_Room01` |
| `CLOTH_RETAIL_CORN` | `CLOTH_RETAIL_Room01` |
| `K_CHINA_14x11` | `K_CHINA_Room01` |
| `LAUNDRY_17x6` | `LAUNDRY_17x6_Room01` |
| `RUS_RETAIL_18x13` | `C_RUS_18x12_Room02` |

## retail_4

| Wnętrze | Pokoje |
|---|---|
| `GunChinatown` | `Room_GunChina` |
| `GunShop` | `GtaMloRoom01`, `Room_GunLobby` |

## subwayxr

| Wnętrze | Pokoje |
|---|---|
| `Gta_MILO01` | `GtaMloRoom11` |
| `Gta_MILO02` | `GtaMloRoom15` |
| `Gta_MILO03` | `GtaMloRoom12` |
| `Gta_MILO04` | `GtaMloRoom13` |
| `Gta_MILO05` | `GtaMloRoom14` |
| `Gta_MILO06` | `GtaMloRoom06b` |
| `Gta_MILO07` | `GtaMloRoom39` |
| `Gta_MILO08` | `GtaMloRoom40` |
| `Gta_MILO09` | `GtaMloRoom41` |
| `Gta_MILO10` | `GtaMloRoom42` |
| `Gta_MILO11` | `GtaMloRoom11` |
| `Gta_MILO12` | `GtaMloRoom12` |
| `Gta_MILO13` | `GtaMloRoom13` |
| `Gta_MILO14` | `GtaMloRoom14` |
| `Gta_MILO15` | `GtaMloRoom15` |
| `Gta_MILO16` | `GtaMloRoom16` |
| `Gta_MILO17` | `GtaMloRoom17` |
| `Gta_MILO18` | `GtaMloRoom28` |
| `Gta_MILO19` | `GtaMloRoom27` |
| `Gta_MILO20` | `GtaMloRoom18` |
| `Gta_MILO21` | `GtaMloRoom19` |
| `Gta_MILO22` | `GtaMloRoom20` |
| `Gta_MILO24` | `GtaMloRoom25` |
| `Gta_MILO25` | `GtaMloRoom24` |
| `Gta_MILO26` | `GtaMloRoom22` |
| `Gta_MILO27` | `GtaMloRoom21` |
| `Gta_MILO28` | `GtaMloRoom23` |
| `Gta_MILO29` | `GtaMloRoom30` |
| `Gta_MILO30` | `GtaMloRoom29` |
| `Gta_MILO31` | `GtaMloRoom31` |
| `Gta_MILO32` | `GtaMloRoom32` |
| `Gta_MILO33` | `GtaMloRoom33` |
| `Gta_MILO34` | `GtaMloRoom34` |
| `Gta_MILO35` | `GtaMloRoom35` |
| `Gta_MILO36` | `GtaMloRoom36` |
| `Gta_MILO37` | `GtaMloRoom43`, `GtaMloRoom77` |
| `Gta_MILO38` | `GtaMloRoom44`, `GtaMloRoom57`, `GtaMloRoom56` |
| `Gta_MILO39` | `GtaMloRoom39`, `GtaMloRoom59`, `GtaMloRoom60`, `GtaMloRoom58` |
| `Gta_MILO40` | `GtaMloRoom40`, `GtaMloRoom61` |
| `Gta_MILO41` | `GtaMloRoom41`, `GtaMloRoom62` |
| `Gta_MILO42` | `GtaMloRoom42`, `GtaMloRoom63` |
| `Gta_MILO43` | `GtaMloRoom43`, `GtaMloRoom55`, `GtaMloRoom54` |
| `Gta_MILO44` | `GtaMloRoom44`, `GtaMloRoom64` |
| `Gta_MILO45` | `GtaMloRoom71`, `GtaMloRoom70`, `GtaMloRoom45` |
| `Gta_MILO46` | `GtaMloRoom73`, `GtaMloRoom46`, `GtaMloRoom72` |
| `Gta_MILO47` | `GtaMloRoom47`, `GtaMloRoom68`, `GtaMloRoom67` |
| `Gta_MILO48` | `GtaMloRoom48`, `GtaMloRoom65` |
| `Gta_MILO49` | `GtaMloRoom69`, `GtaMloRoom49` |
| `Gta_MILO50` | `GtaMloRoom50`, `GtaMloRoom75` |
| `Gta_MILO51` | `GtaMloRoom74`, `GtaMloRoom51` |
| `Gta_MILO52` | `GtaMloRoom52`, `GtaMloRoom76` |
| `Gta_MILO53` | `GtaMloRoom53`, `GtaMloRoom66` |
| `UNderB_MS` | `GtaMloRoom38` |
| `UnderA_MS` | `GtaMloRoom37` |
| `cornbig_MS` | `GtaMloRoom09` |
| `cornsml_MS` | `GtaMloRoom08` |
| `fork_MS` | `GtaMloRoom02` |
| `forkleft_MS` | `GtaMloRoom04` |
| `forkrght_MS` | `GtaMloRoom03` |
| `servent1_MS` | `GtaMloRoom78` |
| `servent2_MS` | `GtaMloRoom79` |
| `servent3_MS` | `GtaMloRoom80` |
| `servent4_MS` | `GtaMloRoom81`, `GtaMloRoom82` |
| `slopeend1_MS` | `GtaMloRoom07` |
| `slopeend1brx_MS` | `GtaMloRoom83` |
| `slopemid1_MS` | `GtaMloRoom06` |
| `slopemidopen_MS` | `GtaMloRoom10` |
| `slopestart1_MS` | `GtaMloRoom05` |
| `straight69` | `GtaMloRoom26` |
| `straight_MS` | `GtaMloRoom01` |
| `straight_MS99` | `GtaMloRoom84` |
