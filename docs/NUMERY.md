# Numery: bronie, klawisze, ikony, kolory

Spis z dokumentacji HappinessMP, pobrany 28.12.2026. Nazwy zostawiłem po angielsku, tak jak są w dokumentacji i w grze. Ludzie i auta są w [MODELE.md](MODELE.md), wnętrza w [WNETRZA.md](WNETRZA.md), animacje w [ANIMACJE.md](ANIMACJE.md).

- [Bronie](#bronie) · [Klawisze](#klawisze) · [Akcje sterowania](#akcje-sterowania) · [Pad](#pad)
- [Ikony na mapie](#ikony-na-mapie) · [Znaczniki na ziemi](#znaczniki-na-ziemi)
- [Ubranie i kości postaci](#ubranie-i-kości-postaci) · [Auto: drzwi, zamki, lakiery](#auto-drzwi-zamki-lakiery)
- [Pogoda](#pogoda) · [HUD gry](#hud-gry)

## Bronie

https://happinessmp.net/docs/game/weapons

Numer idzie do `GiveWeaponToChar` i do `Config.weapons`. Bronie spoza GTA IV (z dodatków) są oznaczone w nazwie typu jako `EPISODIC`.

| Numer | Typ | Miejsce | Nazwa |
|---|---|---|---|
| 0 | `UNARMED` | MELEE | Fist |
| 1 | `BASEBALLBAT` | MELEE | Baseball Bat |
| 2 | `POOLCUE` | MELEE | Pool Cue |
| 3 | `KNIFE` | MELEE | Knife |
| 4 | `GRENADE` | THROWN | Grenade |
| 5 | `MOLOTOV` | THROWN | Molotov |
| 6 | `ROCKET` | THROWN | RPG Rocket |
| 7 | `PISTOL` | HANDGUN | Pistol |
| 8 | `UNUSED0` | HANDGUN | Silenced Pistol |
| 9 | `DEAGLE` | HANDGUN | Combat Pistol |
| 10 | `SHOTGUN` | SHOTGUN | Combat Shotgun |
| 11 | `BARETTA` | SHOTGUN | Pump Shotgun |
| 12 | `MICRO_UZI` | SMG | Micro-SMG |
| 13 | `MP5` | SMG | SMG |
| 14 | `AK47` | RIFLE | Assault Rifle |
| 15 | `M4` | RIFLE | Carbine Rifle |
| 16 | `SNIPERRIFLE` | SNIPER | Combat Sniper |
| 17 | `M40a1` | SNIPER | Sniper Rifle |
| 18 | `RLAUNCHER` | HEAVY | RPG |
| 19 | `FTHROWER` | HEAVY | Flamethrower |
| 20 | `MINIGUN` | HEAVY | Minigun |
| 21 | `EPISODIC_1` | HEAVY | Grenade Launcher |
| 22 | `EPISODIC_2` | SHOTGUN | Sweeper Shotgun |
| 23 | `EPISODIC_3` |  |  |
| 24 | `EPISODIC_4` | MELEE | Pool Cue |
| 25 | `EPISODIC_5` | THROWN | Grenade for Grenade Launcher |
| 26 | `EPISODIC_6` | SHOTGUN | Sawnoff Shotgun |
| 27 | `EPISODIC_7` | HANDGUN | Semi-Auto Pistol (cz75) |
| 28 | `EPISODIC_8` | THROWN | Pipe Bomb |
| 29 | `EPISODIC_9` | HANDGUN | Pistol 44 Automag |
| 30 | `EPISODIC_10` | SHOTGUN | Explosive Round Firing Shotgun |
| 31 | `EPISODIC_11` | SHOTGUN | Auto Assault Shotgun |
| 32 | `EPISODIC_12` | SMG | P90 |
| 33 | `EPISODIC_13` | SMG | Solid Gold Uzi |
| 34 | `EPISODIC_14` | RIFLE | M249 Automatic Weapon |
| 35 | `EPISODIC_15` | SNIPER | DSR-1 Sniper Rifle |
| 36 | `EPISODIC_16` | THROWN | Sticky Bomb |
| 37 | `EPISODIC_17` | HEAVY | Buzzard (Heli) Rocket Launcher |
| 38 | `EPISODIC_18` | THROWN | Buzzard (Heli) Rocket for Buzzard Rocket Launcher |
| 39 | `EPISODIC_19` | RIFLE | Buzzard (Heli) Minigun |
| 40 | `EPISODIC_20` | HEAVY | APC Cannon |
| 41 | `EPISODIC_21` | PARACHUTE | Parachute |
| 42 | `EPISODIC_22` |  |  |
| 43 | `EPISODIC_23` |  |  |
| 44 | `EPISODIC_24` |  |  |
| 45 | `CAMERA` |  |  |
| 46 | `OBJECT` | SPECIAL |  |
| 47 | `LAST_WEAPONTYPE` |  |  |
| 48 | `ARMOUR` |  |  |
| 49 | `RAMMEDBYCAR` |  |  |
| 50 | `RUNOVERBYCAR` |  |  |
| 51 | `EXPLOSION` |  |  |
| 52 | `UZI_DRIVEBY` |  |  |
| 53 | `DROWNING` |  |  |
| 54 | `FALL` |  |  |
| 55 | `UNIDENTIFIED` |  |  |
| 56 | `ANYMELEE` |  |  |
| 57 | `ANYWEAPON` |  |  |

Miejsca na broń: 0 UNARMED, 1 MELEE, 2 HANDGUN, 3 SHOTGUN, 4 SMG, 5 RIFLE, 6 SNIPER, 7 HEAVY, 8 THROWN, 9 SPECIAL, 10 GIFT, 11 PARACHUTE, 12 DETONATORUNKNOWN.

## Klawisze

https://happinessmp.net/docs/game/keys

Numer idzie do `IsGameKeyboardKeyPressed` / `IsGameKeyboardKeyJustPressed` i do `Config.keys`. Zajęte w trybie: E = 18, M = 50, F7 = 65.

| Numer | Klawisz | Numer | Klawisz | Numer | Klawisz | Numer | Klawisz |
|---|---|---|---|---|---|---|---|
| 1 | Escape | 2 | 1 | 3 | 2 | 4 | 3 |
| 5 | 4 | 6 | 5 | 7 | 6 | 8 | 7 |
| 9 | 8 | 10 | 9 | 11 | 0 | 12 | Minus |
| 13 | Equal | 14 | Backspace | 15 | Tab | 16 | Q |
| 17 | W | 18 | E | 19 | R | 20 | T |
| 21 | Y | 22 | U | 23 | I | 24 | O |
| 25 | P | 26 | Left Square Bracket | 27 | Right Square Bracket | 28 | Enter |
| 29 | Left Ctrl | 30 | A | 31 | S | 32 | D |
| 33 | F | 34 | G | 35 | H | 36 | J |
| 37 | K | 38 | L | 39 | Semicolon | 40 | Apostrophe |
| 41 | Grave | 42 | Left Shift | 43 | Backslash | 44 | Z |
| 45 | X | 46 | C | 47 | V | 48 | B |
| 49 | N | 50 | M | 51 | Comma | 52 | Period |
| 53 | Forward Slash | 54 | Right Shift | 55 | Asterisk | 56 | Left Alt |
| 57 | Space | 58 | Caps Lock | 59 | F1 | 60 | F2 |
| 61 | F3 | 62 | F4 | 63 | F5 | 64 | F6 |
| 65 | F7 | 66 | F8 | 67 | F9 | 68 | F10 |
| 69 | Num Lock | 70 | Scroll Lock | 71 | Numpad 7 | 72 | Numpad 8 |
| 73 | Numpad 9 | 74 | Numpad Minus | 75 | Numpad 4 | 76 | Numpad 5 |
| 77 | Numpad 6 | 78 | Numpad Plus | 79 | Numpad 1 | 80 | Numpad 2 |
| 81 | Numpad 3 | 82 | Numpad 0 | 83 | Numpad Period | 87 | F11 |
| 88 | F12 | 91 | Left Windows | 92 | Right Windows | 93 | Menu |
| 100 | F13 (NEC PC98) | 101 | F14 (NEC PC98) | 102 | F15 (NEC PC98) | 112 | Kana (Japanese Keyboard) |
| 119 | Pause | 121 | Convert (Japanese Keyboard) | 123 | No Convert (Japanese Keyboard) | 125 | Yen (Japanese Keyboard) |
| 141 | Numpad Equal (NEC PC98) | 144 | Circumflex (Japanese Keyboard) | 145 | At (NEC PC98) | 146 | Colon (NEC PC98) |
| 147 | Underline (NEC PC98) | 148 | Kanji (Japanese Keyboard) | 149 | Stop (NEC PC98) | 150 | Ax (Japan AX) |
| 151 | Unlabeled (J3100) | 156 | Numpad Enter | 157 | Right Ctrl | 179 | Comma (NEC PC98) |
| 181 | Numpad Forward Slash | 183 | Prt Sc | 184 | Right Alt | 199 | Home |
| 200 | Up Arrow | 201 | Page Up | 203 | Left Arrow | 205 | Right Arrow |
| 207 | End | 208 | Down Arrow | 209 | Page Down | 210 | Insert |
| 211 | Delete | 219 | Left Windows | 220 | Right Windows | 221 | App Menu |

## Akcje sterowania

Numer akcji, nie klawisza: działa też, gdy gracz zmienił sterowanie. Grupy: 0 Player, 1 Camera, 2 Frontend.

| Numer | Akcja | Opis |
|---|---|---|
| 0 | `Next_Camera` |  |
| 1 | `Sprint` | On Foot - Sprint |
| 2 | `Jump` | On Foot - Jump |
| 3 | `Enter` |  |
| 4 | `Attack` | On Foot - Attack |
| 5 | `Attack2` | On Foot - Lock On 1 |
| 6 | `Aim` | On Foot - Lock On 2 |
| 7 | `Look_Behind` | General - Look Behind |
| 8 | `Next_Weapon` | On Foot - Next Weapon |
| 9 | `Prev_Weapon` | On Foot - Previous Weapon |
| 10 | `Next_Target_Left` |  |
| 11 | `Next_Target_Right` |  |
| 12 | `Move_Left` | On Foot - Move Left |
| 13 | `Move_Right` | On Foot - Move Right |
| 14 | `Move_Up` | On Foot - Move Forward |
| 15 | `Move_Down` | On Foot - Move Backwards |
| 16 | `Look_Left` |  |
| 17 | `Look_Right` |  |
| 18 | `Look_Up` |  |
| 19 | `Look_Down` |  |
| 20 | `Duck` | On Foot - Crouch |
| 21 | `Phone_Take_Out` | On Foot - Take Phone Out |
| 22 | `Phone_Put_Away` |  |
| 23 | `Pickup` | On Foot - Action |
| 24 | `Sniper_Zoom_In` | On Foot - Sniper Zoom In |
| 25 | `Sniper_Zoom_Out` | On Foot - Sniper Zoom Out |
| 26 | `Sniper_Zoom_In_Alternate` |  |
| 27 | `Sniper_Zoom_Out_Alternate` |  |
| 28 | `Cover` |  |
| 29 | `Reload` | On Foot - Reload |
| 30 | `Veh_Move_Left` | In Vehicle - Steer Left |
| 31 | `Veh_Move_Right` | In Vehicle - Steer Right |
| 32 | `Veh_Move_Up` | In Vehicle - Lean Forward |
| 33 | `Veh_Move_Down` | In Vehicle - Lean Back |
| 34 | `Veh_Gun_Left` |  |
| 35 | `Veh_Gun_Right` |  |
| 36 | `Veh_Gun_Up` |  |
| 37 | `Veh_Gun_Down` |  |
| 38 | `Veh_Attack` | In Vehicle - Drive By |
| 39 | `Veh_Attack2` | In Vehicle - Helicoptor Primary Fire |
| 40 | `Veh_Accelerate` | In Vehicle - Accelerate |
| 41 | `Veh_Brake` | In Vehicle - Reverse |
| 42 | `Veh_Headlight` | In Vehicle - Headlight |
| 43 | `Veh_Exit` |  |
| 44 | `Veh_Handbrake` | In Vehicle - Handbrake 1 |
| 45 | `Veh_Handbrake_Alt` | In Vehicle - Handbrake 2 |
| 46 | `Veh_Hotwire_Left` | In Vehicle - Hotwire 1 |
| 47 | `Veh_Hotwire_Right` | In Vehicle - Hotwire 2 |
| 48 | `Veh_Look_Left` |  |
| 49 | `Veh_Look_Right` |  |
| 50 | `Veh_Look_Behind` | In Vehicle - Look Behind |
| 51 | `Veh_Cin_Cam` | In Vehicle - Cinematic Camera |
| 52 | `Veh_Next_Radio` |  |
| 53 | `Veh_Prev_Radio` |  |
| 54 | `Veh_Horn` | In Vehicle - Horn |
| 55 | `Veh_Fly_Throttle_Up` | Helicoptor - Throttle Up |
| 56 | `Veh_Fly_Throttle_Down` | Helicoptor - Throttle Down |
| 57 | `Veh_Fly_Yaw_Left` | Helicoptor - Rotate Left |
| 58 | `Veh_Fly_Yaw_Right` | Helicoptor - Rotate Right |
| 59 | `Melee_Attack1` | On Foot - Combat Punch 1 |
| 60 | `Melee_Attack2` | On Foot - Combat Punch 2 |
| 61 | `Melee_Attack3` |  |
| 62 | `Melee_Kick` | On Foot - Combat Kick |
| 63 | `Melee_Block` | On Foot - Combat Block |
| 64 | `Frontend_Down` |  |
| 65 | `Frontend_Up` |  |
| 66 | `Frontend_Left` |  |
| 67 | `Frontend_Right` |  |
| 68 | `Frontend_Rdown` |  |
| 69 | `Frontend_Rup` |  |
| 70 | `Frontend_Rleft` |  |
| 71 | `Frontend_Rright` |  |
| 72 | `Frontend_Axis_X` |  |
| 73 | `Frontend_Axis_Y` |  |
| 74 | `Frontend_Right_Axis_X` |  |
| 75 | `Frontend_Right_Axis_Y` |  |
| 76 | `Frontend_Pause` |  |
| 77 | `Frontend_Accept` |  |
| 78 | `Frontend_Cancel` |  |
| 79 | `Frontend_X` |  |
| 80 | `Frontend_Y` |  |
| 81 | `Frontend_Lb` |  |
| 82 | `Frontend_Rb` |  |
| 83 | `Frontend_Lt` | Page Down |
| 84 | `Frontend_Rt` | Page Up |
| 85 | `Melee_Attack4` |  |
| 86 | `Zoom_Radar` | General - Radar Zoom |
| 87 | `Free_Aim` | On Foot - Lock On 3 |
| 88 | `Mouse_Ud` |  |
| 89 | `Mouse_Lr` |  |
| 90 | `Move_Key_Fb` |  |
| 91 | `Move_Key_Lr` |  |
| 92 | `Move_Key_Stuntjump` |  |
| 93 | `Mouse_Wheel_Up` |  |
| 94 | `Mouse_Wheel_Down` |  |
| 95 | `Frontend_Axis_Ud` |  |
| 96 | `Frontend_Axis_Lr` |  |
| 97 | `Frontend_Legend` |  |
| 98 | `Frontend_Apply` |  |
| 99 | `Frontend_Showscore` |  |
| 100 | `Weapon_Unarmed` | Weapons - Unarmed |
| 101 | `Weapon_Melee` | Weapons - Melee |
| 102 | `Weapon_Handgun` | Weapons - Handgun |
| 103 | `Weapon_Shotgun` | Weapon - Shotgun |
| 104 | `Weapon_Smg` | Weapons - Sub Machine Gun |
| 105 | `Weapon_Rifle` | Weapons - Automatic Rifle |
| 106 | `Weapon_Sniper` | Weapons - Sniper Rifle |
| 107 | `Weapon_Heavy` | Weapons - Heavy Weapon |
| 108 | `Weapon_Thrown` | Weapons - Grenade/Molotov |
| 109 | `Weapon_Special` | Weapons - Special |
| 110 | `Veh_Key_Ud` |  |
| 111 | `Veh_Key_Lr` |  |
| 112 | `Veh_Next_Weapon` | In Vehicle - Next Weapon |
| 113 | `Veh_Prev_Weapon` | In Vehicle - Previous Weapon |
| 114 | `Turn_Off_Radio` | In Vehicle - Turn Off Radio |
| 115 | `Frontend_Minigame_1` |  |
| 116 | `Frontend_Minigame_2` |  |
| 117 | `Frontend_Minigame_3` |  |
| 118 | `Frontend_Minigame_4` |  |
| 119 | `Frontend_Model_Screen` |  |
| 120 | `Frontend_Vehicle_Toggle` |  |
| 121 | `Frontend_Delete_Filter` |  |
| 122 | `Frontend_Refresh` |  |
| 123 | `Frontend_Player_List` |  |
| 124 | `Text_Chat_Toggle` |  |
| 125 | `Text_Chat_Team` | General - Team Chat Team |
| 126 | `Text_Chat_Universal` | General - Team Chat All |
| 127 | `Text_Chat_Results_Toggle` |  |
| 128 | `Text_Chat_Y` |  |
| 129 | `Frontend_Lock_Lobby` |  |
| 130 | `Kb_Up` | General - Phone Up |
| 131 | `Kb_Down` | General - Phone Down |
| 132 | `Kb_Left` | General - Phone Left |
| 133 | `Kb_Right` | General - Phone Right |
| 134 | `Next_Track` | In Vehicle - Next Song |
| 135 | `Prev_Track` | In Vehicle - Previous Song |
| 136 | `Drop_Weapon` | In Vehicle - Drop Weapon |
| 137 | `Mouse_Lmb` |  |
| 138 | `Mouse_Rmb` |  |
| 139 | `Fe_Mouse_Ud` |  |
| 140 | `Fe_Mouse_Lr` |  |
| 141 | `Veh_Fly_Pitch_Up` | Helicopter - Pitch Forward |
| 142 | `Veh_Fly_Pitch_Down` | Helicopter - Pitch Back |
| 143 | `Veh_Fly_Roll_Left` | Helicopter - Bank Left |
| 144 | `Veh_Fly_Roll_Right` | Helicopter - Bank Right |
| 145 | `Replay_Play` | F1 |
| 146 | `Replay_Save_To_Hdd` | F2 |
| 147 | `Replay_Load_From_Hdd` | F3 |
| 148 | `Replay_Exit` |  |
| 149 | `Frontend_Marker_Delete` |  |
| 150 | `Frontend_Replay_Pause` |  |
| 151 | `Frontend_Replay_Rewind` |  |
| 152 | `Frontend_Replay_Ffwd` |  |
| 153 | `Frontend_Replay_Newmarker` |  |
| 154 | `Frontend_Replay_Record` |  |
| 155 | `Frontend_Replay_Screenshot` |  |
| 156 | `Frontend_Replay_Hidehud` | H |
| 157 | `Frontend_Replay_Startpoint` | [ |
| 158 | `Frontend_Replay_Endpoint` | ] |
| 159 | `Frontend_Replay_Advance` |  |
| 160 | `Frontend_Replay_Back` |  |
| 161 | `Frontend_Replay_Showhotkey` |  |
| 162 | `Frontend_Replay_Tools` |  |
| 163 | `Frontend_Replay_Restart` | K |
| 164 | `Frontend_Replay_Cyclemarkerleft` | , |
| 165 | `Frontend_Replay_Cyclemarkerright` | . |
| 166 | `Frontend_Axis_Fwd` |  |
| 167 | `Frontend_Axis_Back` |  |
| 168 | `Frontend_Axis_Left` |  |
| 169 | `Frontend_Axis_Right` |  |
| 170 | `Frontend_Definition` | General - Toggle Definition |
| 171 | `Frontend_F6` |  |
| 172 | `Fe_Replay_Toggletime` |  |
| 173 | `Fe_Replay_Toggletips` |  |
| 174 | `Fe_Replay_Preview` |  |
| 175 | `Frontend_Paste` |  |
| 176 | `Frontend_Cut` |  |
| 177 | `Frontend_Copy` |  |
| 178 | `Voice_Chat` |  |
| 179 | `Sniper_Zoom_In_Kb` | On Foot - Sniper Zoom In Alt |
| 180 | `Sniper_Zoom_Out_Kb` | On Foot - Sniper Zoom Out Alt |
| 181 | `Kb_Phone_Accept` | General - Phone Accept |
| 182 | `Kb_Phone_Cancel` | General - Phone Cancel |
| 183 | `Veh_Attack3_Kb` | Helicopter - Shoot Secondary |
| 184 | `Detonate` | On Foot - Detonate |
| 185 | `Veh_Move_Left_2` |  |
| 186 | `Veh_Move_Right_2` |  |
| 187 | `Count` |  |

## Pad

| Numer | Przycisk | Numer | Przycisk | Numer | Przycisk | Numer | Przycisk |
|---|---|---|---|---|---|---|---|
| 0 | Left Stick X | 1 | Left Stick Y | 2 | Right Stick X | 3 | Right Stick Y |
| 4 | Left Shoulder 1 | 5 | Left Shoulder 2 | 6 | Right Shoulder 1 | 7 | Right Shoulder 2 |
| 8 | D-Pad Up | 9 | D-Pad Down | 10 | D-Pad Left | 11 | D-Pad Right |
| 12 | Start | 13 | Select | 14 | Square | 15 | Triangle |
| 16 | Cross | 17 | Circle | 18 | Left Shock | 19 | Right Shock |

## Ikony na mapie

https://happinessmp.net/docs/game/blips (z obrazkami)

Numer idzie do `ChangeBlipSprite`.

### GTA IV (95)

| Numer | Ikona | Numer | Ikona | Numer | Ikona | Numer | Ikona |
|---|---|---|---|---|---|---|---|
| 0 | Destination | 1 | Destination | 2 | Destination | 3 | Objective |
| 4 | Objective | 5 | Objective | 6 | Player | 7 | North |
| 8 | Waypoint | 9 | Pistol | 10 | Shotgun | 11 | SMG |
| 12 | Rifle | 13 | Rocket | 14 | Grenade | 15 | Molotov |
| 16 | Sniper | 17 | Baseball Bat | 18 | Knife | 19 | Health |
| 20 | Armor | 21 | Burger Shot | 22 | Cluckin' Bell | 23 | Vlad |
| 24 | Internet | 25 | Manny | 26 | Little Jacob | 27 | Roman |
| 28 | Faustin | 29 | Safehouse | 30 | Taxi Rank | 31 | Bernie |
| 32 | Brucie | 33 | Unknown Contact | 34 | Dwayne | 35 | Elizabeta |
| 36 | Gambetti | 37 | Jimmy Pegorino | 38 | Derrick | 39 | Francis |
| 40 | Gerry | 41 | Katie | 42 | Packie | 43 | Phil Bell |
| 44 | Playboy X | 45 | Ray Boccino | 46 | 8 Ball | 47 | Bar |
| 48 | Boat Tour | 49 | Bowling | 50 | Clothes Shop | 51 | Club |
| 52 | Darts | 53 | Dwayne | 54 | Date | 55 | Playboy X |
| 56 | Helitour | 57 | Restaurant | 58 | Station | 59 | Weapons |
| 60 | Police Station | 61 | Fire Station | 62 | Hospital | 63 | Male |
| 64 | Female | 65 | Finish Line | 66 | Strip Club | 67 | Console Game |
| 68 | Cop Car | 69 | Dimitri | 70 | Comedy Club | 71 | Cabaret Club |
| 72 | Ransom | 73 | Cop Chopper | 74 | Michelle | 75 | Pay 'n' Spray |
| 76 | Assassin | 77 | Revenge | 78 | Deal | 79 | Garage |
| 80 | Lawyer | 81 | Trophy | 82 | Multiplayer Tutorial | 83 | Station 3 |
| 84 | Station 8 | 85 | Station A | 86 | Station B | 87 | Station C |
| 88 | Station E | 89 | Station J | 90 | Station K | 91 | Car Wash |
| 92 | United Liberty Paper | 93 | Boss | 94 | Base |  |  |

### The Lost and Damned (34)

| Numer | Ikona | Numer | Ikona | Numer | Ikona | Numer | Ikona |
|---|---|---|---|---|---|---|---|
| 95 | Terry | 96 | Clay | 97 | Billy | 98 | Corrupt Politician |
| 99 | Jim | 100 | Leila | 101 | Billy | 102 | Stubbs |
| 103 | Elizabeta | 104 | Ray Boccino | 105 | Ashley | 106 | Jim |
| 107 | Contact | 108 | Contact | 109 | Lost Eagle | 110 | Arm wrestling |
| 111 | Race | 112 | Hi-Lo Card Game | 113 | Air hockey | 114 | Gang War |
| 115 | Pool Cue | 116 | Pipe Bomb | 117 | Grenade Launcher | 118 | Terry |
| 119 | Clay | 120 | Territory 1 | 121 | Territory 2 | 122 | Territory 3 |
| 123 | Territory 4 | 124 | Territory 5 | 125 | Territory 6 | 126 | Clay's Vehicle |
| 127 | Jim's Weapon | 129 | Grocery |  |  |  |  |

### The Ballad of Gay Tony (22)

| Numer | Ikona | Numer | Ikona | Numer | Ikona | Numer | Ikona |
|---|---|---|---|---|---|---|---|
| 95 | Bulgarin | 96 | Mori | 97 | Tony (available) | 98 | Henrique |
| 99 | Rocco | 100 | Yusuf | 101 | MP Group | 102 | Mom's House |
| 103 | Tony (absent) | 104 | (unused) | 105 | Armando | 106 | Base Jumping |
| 107 | Booty Call | 108 | Drug Wars | 109 | Golf | 113 | Air hockey |
| 117 | Grenade Launcher | 120 | L.C. Cage Fighter | 121 | Club Management | 122 | Base Jumping |
| 128 | Sticky Bombs | 129 | Grocery |  |  |  |  |

## Znaczniki na ziemi

https://happinessmp.net/docs/game/checkpoints (z obrazkami)

| Numer | Typ | Wygląd |
|---|---|---|
| 2 | `CHECKPOINT_TYPE_ARROW_TUBE` | Cylinder with arrow |
| 3 | `CHECKPOINT_TYPE_FLAG_TUBE` | Cylinder with flag |
| 4 | `CHECKPOINT_TYPE_ARROW_CORONA` | Circle with arrow |
| 5 | `CHECKPOINT_TYPE_FLAG_CORONA` | Circle with flag |
| 6 | `CHECKPOINT_TYPE_ARROW` | The arrow itself |
| 7 | `CHECKPOINT_TYPE_FLAG` | The flag itself |
| 8 | `CHECKPOINT_TYPE_CORONA` | The circle itself |

## Ubranie i kości postaci

https://happinessmp.net/docs/game/ped

Części ubrania (`SetCharComponentVariation`): 0 Head, 1 Uppr, 2 Lowr, 3 Suse, 4 Hand, 5 Feet, 6 Jack, 7 Hair, 8 Sus2, 9 Teef, 10 Face.

Dodatki (`SetCharPropIndex`): 0 P_Head, 1 P_Eyes, 2 P_Ears, 3 P_Mouth, 4 P_Lhand, 5 P_Rhand, 6 P_Lwrist, 7 P_Rwrist, 8 P_Lhip, 9 P_Lfoot, 10 P_Rfoot.

### Kości

| Kość | Numer | Kość | Numer | Kość | Numer |
|---|---|---|---|---|---|
| `Root` | `0` | `Pelvis` | `0x1a1` | `Left_Thigh` | `0x1a2` |
| `Left_Calf` | `0x1a3` | `Left_Foot` | `0x1a4` | `Left_Toe` | `0x1a5` |
| `Right_Calf` | `0x1a8` | `Right_Foot` | `0x1a9` | `Right_Thigh` | `0x1a7` |
| `Right_Toe` | `0x4b0` | `Spine` | `0x4b2` | `Spine1` | `0x4b3` |
| `Neck` | `0x4b4` | `Head` | `0x4b5` | `Left_Clavicle` | `0x4c0` |
| `Left_Upperarm` | `0x4c1` | `Left_Forearm` | `0x4c2` | `Left_Hand` | `0x4c3` |
| `Right_Clavicle` | `0x4c7` | `Right_Upperarm` | `0x4c8` | `Right_Forearm` | `0x4c9` |
| `Right_Hand` | `0x4d0` | `Right_Finger0` | `0x35b0` | `Right_Finger01` | `0x35b1` |
| `Right_Finger02` | `0x35b2` | `Right_Finger1` | `0x35b3` | `Right_Finger11` | `0x35b4` |
| `Right_Finger12` | `0x35b5` | `Right_Finger2` | `0x35b6` | `Right_Finger21` | `0x35b7` |
| `Right_Finger22` | `0x35b8` | `Right_Finger3` | `0x35b9` | `Right_Finger31` | `0x35c0` |
| `Right_Finger32` | `0x35c1` | `Right_Finger4` | `0x35c2` | `Right_Finger41` | `0x35c3` |
| `Right_Finger42` | `0x35c4` | `Left_Finger0` | `0x35d0` | `Left_Finger01` | `0x35d1` |
| `Left_Finger02` | `0x35d2` | `Left_Finger1` | `0x35d3` | `Left_Finger11` | `0x35d4` |
| `Left_Finger12` | `0x35d5` | `Left_Finger2` | `0x35d6` | `Left_Finger21` | `0x35d7` |
| `Left_Finger22` | `0x35d8` | `Left_Finger3` | `0x35d9` | `Left_Finger31` | `0x35e0` |
| `Left_Finger32` | `0x35e1` | `Left_Finger4` | `0x35e2` | `Left_Finger41` | `0x35e3` |
| `Left_Finger42` | `0x35e4` | `Spine2` | `0x36a0` | `Spine3` | `0x36a1` |
| `Neck_Roll` | `0x37a0` | `Left_Upperarm_Roll` | `0x38a0` | `Left_Forearm_Twist` | `0x38a1` |
| `Left_Forearm_Twist1` | `0x38a2` | `Left_Calf_Roll` | `0x38b0` | `Right_Upperarm_Roll` | `0x39a0` |
| `Right_Forearm_Twist` | `0x39a1` | `Right_Forearm_Twist1` | `0x39a2` | `Right_Calf_Roll` | `0x39b0` |
| `Left_Arm_Roll` | `0x3df1` | `Right_Arm_Roll` | `0x3e01` | `Face_Left_Brow_Joint_A` | `0x78f7` |
| `Face_Left_Brow_Joint_B` | `0x78f8` | `Face_Left_Lid_Joint` | `0x78f9` | `Face_Central_Low_Lid_Joint` | `0x78fa` |
| `Face_Left_Cheek_Joint` | `0x78fb` | `Face_Left_Eye_Joint` | `0x78fc` | `Face_Left_Corner_Joint_A` | `0x7903` |
| `Face_Left_Jaw_Joint_A` | `0x7904` | `Face_Left_Jaw_Joint_B` | `0x7905` | `Face_Left_Lip_Up_Joint_A` | `0x7906` |
| `Face_Right_Brow_Joint_A` | `0x7907` | `Face_Right_Brow_Joint_B` | `0x7908` | `Face_Right_Lid_Joint` | `0x7909` |
| `Face_Right_Cheek_Joint` | `0x790a` | `Face_Right_Eye_Joint` | `0x790b` | `Face_Right_Corner_Joint_A` | `0x790c` |
| `Face_Right_Jaw_Joint_A` | `0x7913` | `Face_Right_Jaw_Joint_B` | `0x7914` | `Face_Right_Lip_Up_Joint_A` | `0x7915` |
| `Face_Central_Jaw_Joint_A` | `0x7916` | `Face_Right_Corner_Joint_B` | `0x79f3` | `Face_Left_Corner_Joint_B` | `0x79f4` |
| `Hd_Face_Central_Brow` | `0x7f94` | `Hd_Face_Right_Brow` | `0x7f95` | `Hd_Face_Right_Eyelid` | `0x7f96` |
| `Hd_Face_Right_Eyeball` | `0x7f97` | `Hd_Face_Left_Eyeball` | `0x7f98` | `Hd_Face_Left_Eyelid` | `0x7f99` |
| `Hd_Face_Left_Brow` | `0x7f9a` | `Hd_Face_Central_Jaw` | `0x7f9b` | `Hd_Face_Right_Upper_Lip` | `0x7f9c` |
| `Hd_Face_Left_Upper_Lip` | `0x7f9d` | `Hd_Face_Right_Mouth_Corner` | `0x7fa4` | `Hd_Face_Left_Mouth_Corner` | `0x7fa5` |
| `Hd_Face_Right_Lower_Lip` | `0x7fa6` | `Hd_Face_Left_Lower_Lip` | `0x7fa7` | `Hd_Face_Togue_Joint_B` | `0xa8f4` |
| `Hd_Face_Togue_Joint_A` | `0xa8f5` | `Hd_Face_Forehead` | `0xa8f6` | `Hd_Face_Left_Eye_Joint` | `0xa8f7` |
| `Hd_Face_Left_Upper_Cheek_Joint` | `0xa8f8` | `Hd_Face_Left_Lip_Corner_Joint` | `0xa8f9` | `Hd_Face_Left_Low_Cheek_Joint` | `0xa8fa` |
| `Hd_Face_Left_Upper_Lip_Joint` | `0xa8fb` | `Hd_Face_Left_Upper_Lid_Joint` | `0xa8fc` | `Hd_Face_Left_Lower_Lid_Joint` | `0xa903` |
| `Hd_Face_Right_Brow_Joint_A` | `0xa904` | `Hd_Face_Left_Brow_Joint_A` | `0xa905` | `Hd_Face_Right_Upper_Lid_Joint` | `0xa906` |
| `Hd_Face_Right_Lower_Lid_Joint` | `0xa907` | `Hd_Face_Right_Brow_Joint_B` | `0xa908` | `Hd_Face_Right_Upper_Cheek_Joint` | `0xa909` |
| `Hd_Face_Right_Upper_Lip_Joint` | `0xa90a` | `Hd_Face_Right_Lip_Corner_Joint` | `0xa90b` | `Hd_Face_Right_Low_Cheek_Joint` | `0xa90c` |
| `Hd_Face_Right_Lower_Lip_Joint` | `0xa914` | `Hd_Face_Left_Lower_Lip_Joint` | `0xa915` | `Hd_Face_Right_Eye_Joint` | `0xa916` |
| `Hd_Face_Left_Brow_Joint_B` | `0xa917` | `Hd_Face_Central_Jaw_Joint` | `0xa913` | `Extra1` | `0xb064` |
| `Extra2` | `0xb065` | `Extra3` | `0xb066` | `Hd_Face_Central_Jaw_Point` | `0xc944` |
| `Hd_Face_Right_Upper_Lip_Point` | `0xc945` | `Hd_Face_Left_Upper_Lip_Point` | `0xc946` | `Hd_Face_Right_Lower_Lip_Point` | `0xc947` |
| `Hd_Face_Left_Lower_Lip_Point` | `0xc948` |  |  |  |  |

## Auto: drzwi, zamki, lakiery

https://happinessmp.net/docs/game/vehicle

Drzwi: 0 Left Front, 1 Right Front, 2 Left Rear, 3 Right Rear, 4 Hood, 5 Trunk.

| Zamek | Nazwa | Opis |
|---|---|---|
| 0 | `NONE` |  |
| 1 | `UNLOCKED` | unlocked car |
| 2 | `LOCKED` | the player and characters refuses to enter the car |
| 3 | `LOCKOUT_PLAYER_ONLY` | locked for the player, not locked for NPCs |
| 4 | `LOCKED_PLAYER_INSIDE` | locked, the player is stuck in the car |
| 5 | `LOCKED_INITIALLY` | for police cars and suchlike |
| 6 | `FORCE_SHUT_DOORS` | not locked, but force player to shut door after they getout |
| 7 | `LOCKED_BUT_CAN_BE_DAMAGED` | locked, player can break in |

### Lakiery GTA IV (134)

| Nr | Kolor | Nr | Kolor | Nr | Kolor | Nr | Kolor | Nr | Kolor | Nr | Kolor |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | `#0A0A0A` | 1 | `#252527` | 2 | `#656A79` | 3 | `#58595A` | 4 | `#9CA1A3` | 5 | `#96918C` |
| 6 | `#515459` | 7 | `#3F3E45` | 8 | `#A5A9A7` | 9 | `#979592` | 10 | `#767B7C` | 11 | `#5A5752` |
| 12 | `#ADB0B0` | 13 | `#848988` | 14 | `#949D9F` | 15 | `#A4A7A5` | 16 | `#585853` | 17 | `#A4A096` |
| 18 | `#AFB1B1` | 19 | `#6D6C6E` | 20 | `#64686A` | 21 | `#525661` | 22 | `#8C929A` | 23 | `#5B5D5E` |
| 24 | `#BDBEC6` | 25 | `#B6B6B6` | 26 | `#646464` | 27 | `#E20606` | 28 | `#960800` | 29 | `#6B0000` |
| 30 | `#611009` | 31 | `#4A0A0A` | 32 | `#730B0B` | 33 | `#570707` | 34 | `#260306` | 35 | `#9E0000` |
| 36 | `#140002` | 37 | `#0F0404` | 38 | `#0F080A` | 39 | `#39191D` | 40 | `#552725` | 41 | `#4C2929` |
| 42 | `#741D28` | 43 | `#6D2837` | 44 | `#730A27` | 45 | `#640D1B` | 46 | `#620B1C` | 47 | `#731827` |
| 48 | `#AB988F` | 49 | `#20202C` | 50 | `#44624F` | 51 | `#2E5B20` | 52 | `#1E2E32` | 53 | `#304F45` |
| 54 | `#4D6268` | 55 | `#5E7072` | 56 | `#193826` | 57 | `#2D3A35` | 58 | `#335F3F` | 59 | `#47783C` |
| 60 | `#93A396` | 61 | `#9AA790` | 62 | `#263739` | 63 | `#4C75B7` | 64 | `#46597A` | 65 | `#5D7E8D` |
| 66 | `#3B4E78` | 67 | `#3D4A68` | 68 | `#6D7A88` | 69 | `#162248` | 70 | `#272F4B` | 71 | `#4E6881` |
| 72 | `#6A7A8C` | 73 | `#6F8297` | 74 | `#0E316D` | 75 | `#395A83` | 76 | `#204B6B` | 77 | `#2B3E57` |
| 78 | `#364155` | 79 | `#6C8495` | 80 | `#4D5D60` | 81 | `#406C8F` | 82 | `#134573` | 83 | `#105082` |
| 84 | `#385694` | 85 | `#001C32` | 86 | `#596E87` | 87 | `#223457` | 88 | `#20202C` | 89 | `#F5890F` |
| 90 | `#917347` | 91 | `#8E8C46` | 92 | `#AAAD8E` | 93 | `#AE9B7F` | 94 | `#96816C` | 95 | `#7A7560` |
| 96 | `#9D9872` | 97 | `#989586` | 98 | `#9C8D71` | 99 | `#691E3B` | 100 | `#722A3F` | 101 | `#7C1B44` |
| 102 | `#221918` | 103 | `#7F6956` | 104 | `#473532` | 105 | `#695853` | 106 | `#624428` | 107 | `#7D6256` |
| 108 | `#AA9D84` | 109 | `#7B715E` | 110 | `#AB9276` | 111 | `#635C5A` | 112 | `#C9C9C9` | 113 | `#D6DAD6` |
| 114 | `#9F9D94` | 115 | `#93A396` | 116 | `#9C9C98` | 117 | `#A7A28F` | 118 | `#0F6A89` | 119 | `#A19983` |
| 120 | `#A3ADC6` | 121 | `#9B8B80` | 122 | `#8494AB` | 123 | `#9EA4AB` | 124 | `#86446E` | 125 | `#E20606` |
| 126 | `#47783C` | 127 | `#D78E10` | 128 | `#2A77A1` | 129 | `#421F21` | 130 | `#6F675F` | 131 | `#FC2600` |
| 132 | `#FC6D00` | 133 | `#FFFFFF` |  |  |  |  |  |  |  |  |

### Lakiery z The Ballad of Gay Tony (3)

| Nr | Kolor | Nr | Kolor | Nr | Kolor | Nr | Kolor | Nr | Kolor | Nr | Kolor |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 134 | `#F5B400` | 135 | `#050505` | 136 | `#BD954B` |  |  |  |  |  |  |

## Pogoda

https://happinessmp.net/docs/game/weather

0 Extra Sunny, 1 Sunny, 2 Sunny and Windy, 3 Cloudy, 4 Raining, 5 Drizzle, 6 Foggy, 7 Thunderstorm, 8 Extra Sunny 2, 9 Sunny and Windy 2.

## HUD gry

https://happinessmp.net/docs/game/hud

### Elementy

| Numer | Element | Numer | Element |
|---|---|---|---|
| 0 | `HUD_BIG_MESSAGE_COMPLETE` | 1 | `HUD_BIG_MESSAGE_TITLE` |
| 2 | `HUD_BIG_MESSAGE_WASTED` | 3 | `HUD_BIG_MESSAGE_4` |
| 4 | `HUD_BIG_MESSAGE_5` | 5 | `HUD_BIG_MESSAGE_6` |
| 6 | `HUD_BIG_MESSAGE_7` | 7 | `HUD_SUBITILES` |
| 8 | `HUD_RADAR` | 9 | `HUD_RADAR_BLIP_SIZE` |
| 10 | `HUD_MAP_BLIP_SIZE` | 11 | `HUD_HELP_MESSAGE` |
| 12 | `HUD_HELP_MESSAGE_ICON` | 13 | `HUD_LOADING_BAR` |
| 14 | `HUD_MP_NAME_TEXT` | 15 | `HUD_MP_NAME_ICON` |
| 16 | `HUD_CUTSCENE_BATTERY` | 17 | `HUD_CUTSCENE_REC` |
| 18 | `HUD_CUTSCENE_CORNER` | 19 | `HUD_CUTSCENE_METER` |
| 20 | `HUD_CREDITS_JOB_BIG` | 21 | `HUD_CREDITS_JOB_MED` |
| 22 | `HUD_CREDITS_JOB_SMALL` | 23 | `HUD_CREDITS_NAME_BIG` |
| 24 | `HUD_CREDITS_NAME_MED` | 25 | `HUD_CREDITS_NAME_SMALL` |
| 26 | `HUD_CREDITS_SPACE_BIG` | 27 | `HUD_CREDITS_SPACE_MED` |
| 28 | `HUD_CREDITS_SPACE_SMALL` | 29 | `HUD_MP_CLOCK` |
| 30 | `HUD_MP_CASH` | 31 | `HUD_REPLAY_MOUSE` |
| 32 | `HUD_WANTED_FRONT` | 33 | `HUD_WANTED_BACK` |
| 34 | `HUD_CASH` | 35 | `HUD_MISSION_PASSED_CASH` |
| 36 | `HUD_AMMO` | 37 | `HUD_WEAPON_ICON` |
| 38 | `HUD_AREA_NAME` | 39 | `HUD_STREET_NAME` |
| 40 | `HUD_VEHICLE_NAME` | 41 | `HUD_PHONE_MESSAGE_ICON` |
| 42 | `HUD_PHONE_MESSAGE_NUMBER` | 43 | `HUD_PHONE_MESSAGE_BOX` |
| 44 | `HUD_TEXT_MESSAGE_ICON` | 45 | `HUD_SLEEP_MODE_ICON` |
| 46 | `HUD_WEAPON_CROSSHAIR` | 47 | `HUD_WEAPON_HEALTH_TARGET` |
| 48 | `HUD_WEAPON_ARMOUR_TARGET` | 49 | `HUD_WEAPON_DOT` |
| 50 | `HUD_MISSION_CLOCK` | 51 | `HUD_MISSION_COUNTER_NAME_1` |
| 52 | `HUD_MISSION_COUNTER_NUMBER_1` | 53 | `HUD_MISSION_COUNTER_NAME_2` |
| 54 | `HUD_MISSION_COUNTER_NUMBER_2` | 55 | `HUD_MISSION_COUNTER_NAME_3` |
| 56 | `HUD_MISSION_COUNTER_NUMBER_3` | 57 | `HUD_MISSION_COUNTER_NAME_4` |
| 58 | `HUD_MISSION_COUNTER_NUMBER_4` | 59 | `HUD_WEAPON_SCOPE` |
| 60 | `HUD_WEAPON_SCOPE_BIT_1` | 61 | `HUD_WEAPON_SCOPE_BIT_2` |
| 62 | `HUD_REPLAY_CONTROLLER` | 63 | `HUD_LOWERRIGHT_MESSAGE` |

### Kolory (GTA IV)

**Znaczniki i pola mapy mają inną numerację** (sprawdzone w grze 31.12 komendą `/palette`): `ChangeBlipColour` i kolor w `AddBlipForGangTerritory` biorą numer z tej tabeli minus 20, od 6 (`NET_PLAYER1`) do 37 (`NET_PLAYER32`). Czerwony to 9, pomarańczowy 6, zielony 8, żółty 26, niebieski 27. Numery 0-5 to biały, czerwony przygaszony, ciemnozielony, niebieski, szary i różowy.

| Numer | Nazwa | Kolor | Numer | Nazwa | Kolor |
|---|---|---|---|---|---|
| 0 | `HUD_COLOUR_PURE_WHITE` | `#FFFFFF` | 1 | `HUD_COLOUR_WHITE` | `#E1E1E1` |
| 2 | `HUD_COLOUR_BLACK` | `#000000` | 3 | `HUD_COLOUR_GREY` | `#646464` |
| 4 | `HUD_COLOUR_RED` | `#994545` | 5 | `HUD_COLOUR_REDLIGHT` | `#CE9B9B` |
| 6 | `HUD_COLOUR_REDDARK` | `#6D2929` | 7 | `HUD_COLOUR_BLUE` | `#4A94A0` |
| 8 | `HUD_COLOUR_BLUELIGHT` | `#97C9CE` | 9 | `HUD_COLOUR_BLUEDARK` | `#336972` |
| 10 | `HUD_COLOUR_YELLOW` | `#CEA90D` | 11 | `HUD_COLOUR_YELLOWLIGHT` | `#D7C579` |
| 12 | `HUD_COLOUR_YELLOWDARK` | `#7F6A12` | 13 | `HUD_COLOUR_ORANGE` | `#BC824A` |
| 14 | `HUD_COLOUR_ORANGELIGHT` | `#EAB87D` | 15 | `HUD_COLOUR_ORANGEDARK` | `#825727` |
| 16 | `HUD_COLOUR_GREEN` | `#577C58` | 17 | `HUD_COLOUR_GREENLIGHT` | `#9FC9A6` |
| 18 | `HUD_COLOUR_GREENDARK` | `#405E4B` | 19 | `HUD_COLOUR_PURPLE` | `#986F9E` |
| 20 | `HUD_COLOUR_PURPLELIGHT` | `#D5B2D8` | 21 | `HUD_COLOUR_PURPLEDARK` | `#724F77` |
| 22 | `HUD_COLOUR_PINK` | `#E2B0D1` | 23 | `HUD_COLOUR_STAR` | `#E1E1E1` |
| 24 | `HUD_COLOUR_STARLIGHT` | `#E1E1E1` | 25 | `HUD_COLOUR_STARDARK` | `#787878` |
| 26 | `HUD_COLOUR_NET_PLAYER1` | `#E66E00` | 27 | `HUD_COLOUR_NET_PLAYER2` | `#8000D2` |
| 28 | `HUD_COLOUR_NET_PLAYER3` | `#09AF00` | 29 | `HUD_COLOUR_NET_PLAYER4` | `#B41D00` |
| 30 | `HUD_COLOUR_NET_PLAYER5` | `#B96363` | 31 | `HUD_COLOUR_NET_PLAYER6` | `#904F15` |
| 32 | `HUD_COLOUR_NET_PLAYER7` | `#29978B` | 33 | `HUD_COLOUR_NET_PLAYER8` | `#96FFFF` |
| 34 | `HUD_COLOUR_NET_PLAYER9` | `#D8CF82` | 35 | `HUD_COLOUR_NET_PLAYER10` | `#036448` |
| 36 | `HUD_COLOUR_NET_PLAYER11` | `#4338A5` | 37 | `HUD_COLOUR_NET_PLAYER12` | `#BD99E9` |
| 38 | `HUD_COLOUR_NET_PLAYER13` | `#C46E44` | 39 | `HUD_COLOUR_NET_PLAYER14` | `#ACBF19` |
| 40 | `HUD_COLOUR_NET_PLAYER15` | `#70662E` | 41 | `HUD_COLOUR_NET_PLAYER16` | `#891C67` |
| 42 | `HUD_COLOUR_NET_PLAYER17` | `#8D87F2` | 43 | `HUD_COLOUR_NET_PLAYER18` | `#FFBC46` |
| 44 | `HUD_COLOUR_NET_PLAYER19` | `#5500FF` | 45 | `HUD_COLOUR_NET_PLAYER20` | `#9BEA67` |
| 46 | `HUD_COLOUR_NET_PLAYER21` | `#FFFF4B` | 47 | `HUD_COLOUR_NET_PLAYER22` | `#3DA6EB` |
| 48 | `HUD_COLOUR_NET_PLAYER23` | `#FF00FF` | 49 | `HUD_COLOUR_NET_PLAYER24` | `#CB9F72` |
| 50 | `HUD_COLOUR_NET_PLAYER25` | `#014B00` | 51 | `HUD_COLOUR_NET_PLAYER26` | `#1919FF` |
| 52 | `HUD_COLOUR_NET_PLAYER27` | `#FFAFE1` | 53 | `HUD_COLOUR_NET_PLAYER28` | `#FF6FF6` |
| 54 | `HUD_COLOUR_NET_PLAYER29` | `#6F732D` | 55 | `HUD_COLOUR_NET_PLAYER30` | `#9BE88E` |
| 56 | `HUD_COLOUR_NET_PLAYER31` | `#6E7891` | 57 | `HUD_COLOUR_NET_PLAYER32` | `#533719` |
| 58 | `HUD_COLOUR_SIMPLEBLIP_DEFAULT` | `#9FC9A6` | 59 | `HUD_COLOUR_MENU_BLUE` | `#8C8C8C` |
| 60 | `HUD_COLOUR_MENU_GREY_LIGHT` | `#8C8C8C` | 61 | `HUD_COLOUR_MENU_BLUE_EXTRA_DARK` | `#282828` |
| 62 | `HUD_COLOUR_MENU_YELLOW` | `#F0A000` | 63 | `HUD_COLOUR_MENU_YELLOW_DARK` | `#F0A000` |
| 64 | `HUD_COLOUR_MENU_GREEN` | `#F0A000` | 65 | `HUD_COLOUR_MENU_GREY` | `#8C8C8C` |
| 66 | `HUD_COLOUR_MENU_GREY_DARK` | `#3C3C3C` | 67 | `HUD_COLOUR_MENU_HIGHLIGHT` | `#1E1E1E` |
| 68 | `HUD_COLOUR_MENU_STANDARD` | `#8C8C8C` | 69 | `HUD_COLOUR_MENU_DIMMED` | `#4B4B4B` |
| 70 | `HUD_COLOUR_MENU_EXTRA_DIMMED` | `#323232` | 71 | `HUD_COLOUR_BRIEF_TITLE` | `#5F5F5F` |
| 72 | `HUD_COLOUR_MID_GREY_MP` | `#646464` |  |  |  |
