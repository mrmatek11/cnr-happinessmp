# Kontrakt CnR Liberty City

Jedno źródło prawdy o nazwach. Najpierw zmiana tutaj, potem w kodzie.

## 1. Zasady

1. Serwer decyduje o kasie, XP, rolach, gwiazdkach, aresztach i nagrodach. Klient zgłasza i wyświetla.
2. Każde zdarzenie klient -> serwer idzie przez `CnR.on` (server/core.lua). Zakaz gołego `Events.Subscribe(..., true)` na serwerze.
3. Zdarzenia wbudowane (`playerDisconnect`, `playerDamage`) subskrybujemy **bez** `true`, żeby klient nie mógł ich udać.
4. Klient nigdy nie wysyła kwot, XP, nagród ani liczby gwiazdek. Wysyła tylko zamiar i ID.
5. SQL tylko z `?` i tylko w server/data.lua (także `owed` i `race_records` wyścigów), server/account.lua i server/role.lua, a dla tabeli `daily` w server/progress.lua, `achievements` i `weekly` w server/achievements.lua, `bans` w server/admin.lua `place_fixes` w server/places.lua, `atms` w server/atm.lua, `drift_records` w server/drift.lua i `test_marks` w server/dev.lua. Wyjątek dla kopii bazy w server/backup.lua (`VACUUM INTO ?`).
5. SQL tylko z `?` i tylko w server/data.lua (także `owed` i `race_records` wyścigów), server/account.lua i server/role.lua, a dla tabeli `daily` w server/progress.lua, `achievements` i `weekly` w server/achievements.lua, `bans` w server/admin.lua `gangs`, `gang_members` i `turfs` w server/gang.lua, `place_fixes` w server/places.lua i `test_marks` w server/dev.lua. Wyjątek dla kopii bazy w server/backup.lua (`VACUUM INTO ?`).
6. Czas: `System.GetTime()` w ms. Każda pętla ma `Thread.Pause`.
7. Kasa, XP, gwiazdki i stan rannego zmieniają się tylko przez funkcje z punktu 4.
8. Liczby są tylko w shared/config.lua, teksty dla gracza tylko w shared/locale.lua i shared/text_*.lua (pl i en).
9. Lua 5.5: zmienna pętli `for` jest tylko do odczytu, `global` jest słowem kluczowym. Nie ma coroutine, package, require, dofile, loadfile.
10. Argumenty zdarzeń to tylko liczby, tekst i bool; tabele wolno wysyłać wyłącznie w `cnr:ui` i do strony. Liczba 3.0 dochodzi jako integer, więc klient dodaje `+ 0.0` do współrzędnych z serwera.
11. Natywy (`Game.*`) tylko u klienta i tylko z listy https://happinessmp.net/natives. Sprawdza to `tests/run.py`.
12. GUI (strona `ui/`) nic nie decyduje. Każda rzecz z GUI ma też komendę, bo strona może się nie wczytać.
13. Nagroda nie zależy od samego zgłoszenia klienta: zawsze jest cooldown, minimalny czas albo limit na parę graczy.

## 2. Pliki i właściciele

| Plik | Zawartość | Właściciel |
|---|---|---|
| shared/config.lua, util.lua, locale.lua | liczby, `CnR.distance(a, b)`, `CnR.xpFor(poziom)`, `CnR.t`, `CnR.addTexts`, teksty wspólne | wspólne |
| shared/text_<część>.lua | teksty pl/en danej części, w tym `help_<część>` | jak część |
| server/core.lua, client/main.lua, client/ui.lua | strażnik zdarzeń, pozycje, spawn, komendy, znaczniki, most do GUI | wspólne |
| server/backup.lua | dzienna kopia bazy | 1. Dane |
| server/freeroam.lua, client/freeroam.lua, shared/text_freeroam.lua | okradanie przechodniów i skrytki dnia; teksty także serii napadów, taksówki, wypłaty za grę i HUD wyścigu | 4. Auta i prace |
| server/drift.lua, client/drift.lua, shared/text_drift.lua | drift: punkty, nagrody, rekordy, konkurs i przyczepność driftowozów; `Config.drift` | 4. Auta i prace |
| server/smuggle.lua | przemyt na czas; teksty w text_work | 4. Auta i prace |
| server/waves.lua, client/waves.lua, shared/text_waves.lua | fale bandytów: serwer liczy czas i płaci, bandyci tylko u klienta | 4. Auta i prace |
| server/redzone.lua, client/redzone.lua, shared/text_redzone.lua | redzone: walki cywilów bez policji, /redzone | 2. Policja |
| server/bike.lua, client/bike.lua, shared/text_bike.lua | tor motocyklowy solo, Config.bike, rekord bike:N | wspólne |
| server/missions.lua, client/missions.lua, shared/missions.lua, shared/text_missions.lua | strzelaniny dla 1-2 osób: przeciwników prowadzi klient otwierającego, serwer pilnuje czasu, terenu i drogi | wspólne |
| server/jump.lua, client/jump.lua, shared/text_jump.lua | skoki ze spadochronem: start, lot na kliencie, ocena lądowania na serwerze | wspólne |
| server/atm.lua, client/atm.lua, shared/text_atm.lua | bankomaty z mapy gry: lista w bazie, szukanie przez klienta administratora, wpłata | wspólne |
| server/meet.lua, client/meet.lua, shared/text_meet.lua | Zlot, Config.meet. NIESPRAWDZONE w grze. Serwer zna własność, nie widzi zaparkowanego auta. | wspólne |
| server/club.lua, client/club.lua, shared/text_club.lua | noc w klubie: /club, /dance | 4. Auta i prace |
| server/race.lua, client/race.lua, shared/text_race.lua | uliczne wyścigi: zapisy, punkty, pula, nagrody | 4. Auta i prace |
| server/doublehit.lua | premia za dwa napady ekipy naraz | 2. Policja |
| server/getaway.lua | premia kierowcy na ucieczkę; teksty w text_party, zgłoszenie w client/party.lua | 6. Ekipa |
| server/radio.lua, client/radio.lua | czat policji i wezwanie wsparcia | 2. Policja |
| server/places.lua, client/places.lua, shared/text_places.lua | /place, poprawki po ID także przy wyłączonym dev | wspólne |
| server/bots.lua, client/bots.lua | przydział patroli i lokalny pościg | 2. Policja |
| server/dev.lua, client/dev.lua, shared/text_dev.lua | zakładka Test, `/test` i `/mark`: zawsze, tylko nicki z `admins.txt`; pozostałe komendy tylko przy `Config.dev` | wspólne |
| server/sha256.lua, server/data.lua, server/account.lua, server/role.lua, client/data.lua | baza, kasa i XP (data), rejestracja i logowanie (account), role i stroje (role), HUD zapasowy | 1. Dane |
| server/robbery.lua | napady: łup, wspólnicy, alarm, sprzedawca z bronią | 2. Policja |
| server/police.lua, client/police.lua | gwiazdki, mandat, areszt, obrażenia, nagroda za głowę | 2. Policja |
| server/medic.lua, client/medic.lua | śmierć, wezwania, podnoszenie, szpital | 3. Medyk |
| server/mech.lua, client/mech.lua, shared/text_mech.lua | uszkodzone auta graczy, wezwanie mechanika, naprawa, auto przy zadaniu `wreck` | 3. Medyk |
| server/work.lua, client/work.lua | zadania, eksport, zdarzenia; po stronie klienta też auta, broń, zakupy | 4. Auta i prace |
| server/shop.lua | zakup, sprzedaż i podstawienie auta, towary, broń | 4. Auta i prace |
| client/scenery.lua | lokalne dekoracje `Config.scenery.objects` i pojazdy `Config.scenery.cars` (model, x, y, z gruntu, heading). Auta mają colour, colour2 i opcjonalne bay oraz bonnet (numer otwieranej maski). Wspólny limit, półwymiary stanowiska `bay.x/y`, blokada `lock`. `people` (model, x, y, z postaci, heading, idle) to sloty crew w npc.lua bez interakcji. `lights` i `night` sterują światłem; warsztat przy bazie (miejsce 44, `atBase`) ma 15 dodatkowych obiektów w `objects` i postać w `Config.places[44].npc`; układ i modele w [SCENERIA.md](SCENERIA.md) | wspólne |
| client/workshop.lua, shared/text_workshop.lua (serwer: `cnr:car:paint` w server/shop.lua) | warsztat: podgląd i zakup wyglądu auta, komendy `/workshop /paint /respray /livery /extra`; `Config.workshop` | 4. Auta i prace |
| server/service.lua, shared/text_service.lua | zadania z etapami: transport krwi, poszukiwanie świadka i taksówka | 4. Auta i prace |
| server/director.lua, shared/text_director.lua | reżyser zdarzeń: kto aktywny, co i kiedy rusza, /events; teksty także hill i manhunt | 4. Auta i prace |
| server/hill.lua | król wzgórza i bitwa o sklep | 4. Auta i prace |
| server/manhunt.lua | obława | 2. Policja |
| server/case.lua | zdarzenie zaginiona walizka: wskazówki, znalazca, nagroda, /case | 4. Auta i prace |
| server/progress.lua, shared/text_progress.lua | wyzwania dnia, bonus dnia, mnożnik nagród, nagroda za awans | 5. Postęp |
| server/achievements.lua, shared/text_achievements.lua | osiągnięcia i ranking tygodnia | 5. Postęp |
| server/party.lua, client/party.lua, shared/text_party.lua | ekipy | 6. Ekipa |
| server/chat.lua, client/chat.lua, ui/chat.html, ui/chat.js | własny czat (`Config.chat.own`); w skryptach pisz przez `CnR.chat(tekst)`, a czy gracz pisze, mówi `CnR.chatOpen()` | 6. Ekipa |
| server/gang.lua, client/gang.lua, shared/text_gang.lua | gangi, ich bank, poziom i tereny | 6. Gang |
| server/admin.lua, client/admin.lua, shared/text_admin.lua | administracja: wyrzucenie, ban, wyciszenie, reset hasła; komenda zmiany hasła | 9. Administracja |
| client/npc.lua | ludzie w miejscach i przy celach zadań, znaczniki miejsc, napad przez celowanie | 7. Pedy |
| client/preview.lua | podgląd auta w salonie i kamera na postać | 7. Pedy |
| client/wheel.lua | koło broni pod `Config.keys.wheel` (TAB): fokus strony HUD i wybór broni przez `CnR.holdWeapon` | 8. GUI |
| ui/index.html, ui/style.css, ui/base.js, ui/tabs.js, ui/login.js, ui/hud.js, ui/app.js, ui/wheel.js, shared/text_ui.lua | strona GUI i jej teksty: base.js stan i klocki, tabs.js zakładki, login.js logowanie, hud.js HUD, app.js menu i zdarzenia, wheel.js koło broni, sterowanie i dane | 8. GUI |

Kolejność ładowania jest w meta.xml. Wszystko wisi na tabeli globalnej `CnR` (liczby: `Config`). Funkcje z innych plików wołać dopiero w trakcie działania, nie przy ładowaniu.

## 3. Stan gracza (tylko serwer): `CnR.players[serverID]`

| Pole | Typ | Znaczenie |
|---|---|---|
| id, name, lang | int, string, "pl"/"en" | nick jest bez `{` i `}` |
| rockstarId | string | zgłoszony przez klienta, niepewny; tylko informacja i bany |
| account | int/nil | id w bazie, nil = niezalogowany |
| role | "civ"/"cop"/"med"/"mech"/nil | nil do pierwszego wyboru |
| money, xp, level | int | kopia bazy; money = bank, nie da się go stracić przez areszt |
| stars | 0-6 | gwiazdki; tyle, ile linii ma `Config.wanted.levels` |
| bounty | int | gwiazdki potwierdzone przez serwer (napad, atak na gracza); podstawa nagrody za areszt i za głowę |
| lastCrimeAt, crimeAt | ms, {x,y,z} | czas i miejsce ostatniego przestępstwa, do wygasania gwiazdek |
| clubAct, clubTime, clubRoute | bool/nil, ms, bool/nil | taniec albo zakup w tej rundzie, czas zabawy, czy klient ma trasę; tylko club.lua |
| driving, ride | bool/nil, {driver, metres, at}/nil | zgłoszenie klienta, że prowadzi; wspólna droga z kierowcą z ekipy. Tylko getaway.lua |
| hideSince | ms/nil | od kiedy bez przerwy ukryty przed policją i z dala od miejsca przestępstwa; tylko police.lua |
| hitBy | {by, at}/nil | kto ostatnio trafił; do obrony i do ustalenia zabójcy |
| botLevel, botDown | int/nil, bool/nil | poziom przydzielonego patrolu i ranny bez pewnego sprawcy |
| ticket | {cop, endsAt}/nil | niezapłacony mandat |
| loot | int | gotówka w ręku (łup, eksport); przepada przy areszcie i zabiciu za gwiazdki przez gracza; po szpitalu leży `medic.dropTime` w miejscu śmierci (server/medic.lua); `/bank` zamienia ją na money |
| pos, speed, onFoot | {x,y,z,at}, m/s, bool | ostatnia przyjęta pozycja; onFoot zgłasza klient |
| dead, deadAt | bool, ms | ranny |
| orderedAt, reviver, billed, waiting | ms, table, bool, bool | tylko medic.lua: rozkaz wstania, kto podnosi, czy szpital już policzył, czy czeka na medyka |
| wreck, mechCalls | {x, y, z, since, called, fix}/nil, bool | tylko mech.lua: uszkodzone auto gracza (od kiedy, czy wezwano mechanika, fix: numer rozkazu -> kto i kiedy naprawia); czy mechanik ma niepustą listę |
| repairPaid, carPending | bool/nil, int/nil | tylko shop.lua: opłacona naprawa czeka na `cnr:car:repaired`; numer wydania czeka na `cnr:car:ready` |
| kit | table/nil | tylko shop.lua: trwająca naprawa zestawem: { car, issue, x, y, z, due }; przerwanie nie zużywa sztuki |
| garageTruck | wiersz/nil | tylko shop.lua: prywatne auto z bieżącym numerem wydania (zwykłe z garażu albo ciężarówka); szkody i naprawa dotyczą tylko jego |
| movedAt | ms | ostatni ruch; stojący policjant nie zajmuje miejsca w limicie |
| deathCop | player/nil | najbliższy żywy policjant w chwili śmierci, do rozliczenia spóźnionych obrażeń |
| arrestPaid | bool/nil | nagroda za śmierć już wypłacona, do wstania |
| rob | table/nil | trwający napad: placeId, kind, startedAt, paidAt, shownAt, total, cash, given, clerk (wspólna reakcja miejsca do odejścia ostatniego rabusia) |
| firstTruck | bool/nil | Czeka na pierwszy kurs. Przy logowaniu sprawdzamy postęp transportu w pierwszych krokach (daily, dzień 0). Start lub wznowienie kursu kasuje flagę do końca połączenia. |
| job | table/nil | zadanie: kind, x, y, z, startedAt, minTime, pay, xp. Skok (server/heist.lua): heist = true, kind = vault albo delivery, startedAt, share (łup przy dostawie). Zadanie z etapami (server/service.lua): service = true, task = blood albo witness, kind = blood, blooddrop albo witness, stop, km, legAt, minTime, deadline |
| doubleRob | table/nil | ostatni napad doprowadzony co najmniej do połowy: placeId, from, to, given. Zapisuje police.lua, zużywa albo przy resecie kasuje doublehit.lua |
| inZone, zoneCash, zoneStreak | strefa/nil, int/nil, int/nil | w redzone; kasa za zabójstwa od wejścia (przepada przy śmierci tam); seria. Tylko redzone.lua |
| zoneDeath, zoneKilled, protectUntil | miejsce/nil, bool/nil, ms | śmierć na zasadach strefy (środek koła), strefa już policzyła zabójstwo, ochrona po wstaniu; czyści je medic.lua |
| bike | tabela/nil | numer trasy, czas startu przygotowań, run i finish, następna bramka. Tylko server/bike.lua |
| race | {next, at}/nil | udział w wyścigu: numer następnego punktu trasy i czas poprzedniego; tylko server/race.lua |
| drift | {at, pos, metres}/nil | trwające combo driftu: start i droga według serwera; tylko server/drift.lua |
| hot | bool/nil | miał co najmniej 2 gwiazdki od ostatniego wyczyszczenia; tylko police.lua |
| leaving | bool/nil | właśnie wychodzi z serwera; ustawia core, czyta police |
| skin | int | numer stroju z `Config.skins[role]` dla obecnej roli |
| party | table/nil | wspólna tabela ekipy: `leader` = gracz, `members` = lista graczy; tylko party.lua |
| gang, gangRank | table/nil, int/nil | wspólny wpis gangu z bazy (`id`, `name`, `tag`, `colour`, `bank`, `xp`, `level`) i ranga 1-3; tylko gang.lua |
| cooldowns | table | nazwa -> czas; po zalogowaniu wspólne dla konta, przetrwa ponowne wejście. Wyciszenie nałożone na gościa przechodzi na konto, zostaje dłuższe |

## 4. API wewnętrzne serwera

| Funkcja | Plik | Opis |
|---|---|---|
| `CnR.on(name, checks, opts, fn)` | core | `fn(player, ...)`; opts: `cooldown`, `role`, `alive` (nie ranny), `guest` (wolno bez konta). Odmowę z powodu konta, roli lub stanu gracz widzi na czacie |
| `CnR.int(min,max)`, `CnR.num(min,max)`, `CnR.str(maxLen)`, `CnR.oneOf(list)` | core | sprawdzanie argumentu |
| `CnR.muted(player)` | core | czy jest wyciszony; czas w `cooldowns.mute` |
| `CnR.position(player)` | core | świeża pozycja albo nil |
| `CnR.canChat(player)` | core | sprawdza wyciszenie i powiadamia wyciszonego |
| `CnR.cleanChat(text)` | core | usuwa klamry i skrajne odstępy na czacie ekipy i w radiu |
| `CnR.banned(player)` -> bool | admin | woła core przy wejściu: zbanowanego wyrzuca i zwraca true |
| `CnR.findAccount(name)` -> wiersz/nil, `CnR.resetPassword(admin, row, done)` | account | konto po nicku; po zapisie wywołuje done(hasło) i odblokowuje IP czekającego gracza |
| `CnR.near(a, b, dist)` | core | a, b = gracz albo {x,y,z}; false przy starej pozycji |
| `CnR.allowTeleport(player, x, y, z)` | core | przed każdym przeniesieniem przez serwer |
| `CnR.setOwed(account, kwota)`, `CnR.collect(player)` | data | pieniądze z wyścigu należne kontu (tabela `owed`); collect zmienia saldo i usuwa należność w jednej transakcji, zwraca false po odmowie |
| `CnR.settleRace(owed, stakes)` | data | zatwierdza podział całej puli. Po błędzie race ponawia zapis co `race.retry` i blokuje kolejne zapisy do wyścigu |
| `CnR.startRoute(player, kind, spots)`, `CnR.checkRecord(track, player, ms)` | core | najbliższy start oraz zapis i ogłoszenie rekordu |
| `CnR.crossed(player, spot, radius)` | core | przecięcie odcinka przyjętych pozycji z bramką i ułamek odcinka |
| `CnR.bikePosition(player)` | bike | po przyjęciu pozycji podczas przejazdu, kolejne bramki w jednym takcie |
| `CnR.starts(kind, cfg)` | client main | znaczniki, trasa, koło i akcja najbliższego startu skoku i toru |
| `CnR.nearRecord(player)` | race | rekord trasy z najbliższego startu dla menu |
| `CnR.driftBoard(player)` | drift | {best, top: [{name, score}]} dla menu i `/drift` |
| `CnR.raceRecord(track)`, `CnR.setRaceRecord(track, player, ms)` | data | rekord trasy |
| `CnR.collectRace(player)`, `CnR.stopPlaceRace(place)` | race | po logowaniu (chyba że trwa wyścig z wpisowym tego konta); poprawka miejsca z trasy odwołuje wyścig i zwraca wpisowe |
| `CnR.send(player, name, ...)` | core | zdarzenie do gracza |
| `CnR.sendRole(role, name, ...)` | core | zdarzenie do wszystkich z daną rolą |
| `CnR.able(player)` -> bool | core | gra swoją rolą: zalogowany, na nogach |
| `CnR.active(player)` -> bool | core | ruszał się w ciągu `police.afk` |
| `CnR.byAccount(id)` -> gracz/nil | core | zalogowany gracz z tym kontem |
| `CnR.linked(a, b)` -> bool | core | swoi albo ten sam IP: bez nagrody jednego za drugiego |
| `CnR.allies(a, b)` -> bool | core | swoi: ta sama ekipa albo ten sam gang |
| `CnR.chatText(player, text, usage)` -> string/nil | core | tekst na czat ekipy i gangu: wyciszenie, `CnR.cleanChat`, przycięcie do `party.chatLength` znaków |
| `CnR.minutesLeft(endsAt)` -> liczba | core | ile minut zostało, w górę |
| `CnR.dress(player)` | role | model, ubranie i broń roli |
| `CnR.free(player)` -> bool | core | zalogowany, na nogach, bez zadania, napadu, toru i wyścigu: może wejść w zdarzenie |
| `CnR.placesWhere(fits)` -> lista, `CnR.pick(lista)` -> element/nil | core | włączone miejsca na zewnątrz spełniające fits(place); losowy element |
| `CnR.say(player, key, ...)`, `CnR.sayRole(role, key, ...)`, `CnR.sayAll(key, ...)` | core | przetłumaczony komunikat: powiadomienie albo czat, zależnie od `CnR.onChat(key)` |
| `CnR.sendUi(player, name, data)` | core | dane prosto dla strony GUI, patrz punkt 7 |
| `CnR.ready(player, key, ms)` -> bool | core | cooldown o dowolnej nazwie: true i zapis czasu, gdy wolno |
| `CnR.pairReady(kind, earner, other)` -> bool | core | limit nagród na parę kont (`pairCooldown`) i na zarabiającego (`rewardCooldown`) |
| `CnR.every(ms, fn)` | core | pętla serwera; błąd jest logowany i pętla działa dalej |
| `CnR.onLeave(fn)` | core | `fn(player)` przed usunięciem gracza |
| `CnR.onReset(fn)`, `CnR.reset(player)` | core | przerwanie bieżących działań: śmierć, areszt, zmiana roli, wyjście |
| `CnR.pay(player, amount)` | core | Nagroda trafia na konto, a po błędzie do kolejki `pending_pay`. Serwer ponawia wypłatę co 5 s oraz przy wyjściu. Opłaty zawsze przez addMoney ze sprawdzeniem wyniku |
| `CnR.addMoney(player, delta, write?)` -> bool | data | zapis od razu w bazie, od `Config.moneyLog` w obu kierunkach log konta, zmiany i salda; false przy braku kasy albo błędzie. Opcjonalne write() wykonuje tylko SQL i zwraca true, inaczej wycofujemy także zmianę salda |
| `CnR.settleSave(account)` -> bool, broń/nil | data | przy logowaniu, przed odczytem konta. Nieudany zapis przy wyjściu (gotówka, gwiazdki, nagroda, zaległa wypłata, amunicja) czeka w pamięci pod numerem konta i jest ponawiany co 5 s, przy logowaniu i przy zatrzymaniu trybu. false = konto nadal niezapisane, logowanie odmawia (`auth_unavailable`). Sama amunicja nie blokuje wejścia: gracz dostaje broń z pamięci |
| `CnR.addXp(player, amount, own)` | data | XP i poziom; gdy baza nie zapisze, nic się nie zmienia i nie ma awansu; członkowie ekipy w pobliżu dostają część (`Config.party.share`), chyba że `own` = true |
| `CnR.levelFor(xp)`, `CnR.canBeCop(copsNow, total)` | data | copsNow bez pytającego, total = zalogowani z pytającym |
| `CnR.sendState(player)` | data | wysyła `cnr:state` |
| `CnR.rankOf(player)` | data | poziom, od którego zależą mundury i auta służbowe: w służbie osobny poziom roli (`role_xp`, `Config.rankXp`), u cywila poziom konta. Rośnie z `CnR.addXp` bez `own` |
| `CnR.loadRank(player)` | data | wczytuje XP służby po zmianie roli |
| `CnR.inBase(player)`, `CnR.atPlace(player, kind)` | data | w bazie; w bazie albo przy miejscu danego typu |
| `CnR.occupied(player)` -> klucz tekstu albo nil | work | trwa zadanie, napad albo brak świeżej pozycji; gracz dostaje powód na czat |
| `CnR.worldText(key, x, y, z, colour, alpha, scale, offset, log?)` | client main | napis nad punktem na jedną klatkę; `key` z `Text.AddEntry`. Używają go gwiazdki nad graczem i `CnR.placeLabel(place, kind, hint, colour)`: nazwa miejsca i podpowiedź; `CnR.keyHint(tekst)` dokleja klawisz akcji |
| `CnR.atWorkshop(pos)` -> bool | util | punkt przy czynnym miejscu typu `garage`; baza go nie zastępuje, inaczej niż w `CnR.atPlace` |
| `CnR.copNear(player)` -> bool | police | policjant bliżej niż `police.chaseDistance` |
| `CnR.paintCar(player, car, colour, colour2, gloss, livery, extras)` -> bool | data | zapis wyglądu auta z `CnR.carsOf`; -1 = bez zmian |
| `CnR.carsOf(player)` -> lista {car_key, colour, colour2, gloss, livery, extras, health}, `CnR.addCar(player, key, colour)` -> bool, `CnR.removeCar(player, key)` -> bool | data | auta w bazie |
| `CnR.bonus(player, kind)` -> liczba | progress | mnożnik kasy i XP: bonus dnia razy bonus poziomu; kind jak w `CnR.did` |
| `CnR.did(player, kind)` | progress | gracz zrobił rzecz, za którą serwer właśnie dał nagrodę; liczy wyzwania dnia. kind: truck, patrol, patient, export, rob, escape, arrest, revive, convoy, wreck, repair, car (tylko pierwsze kroki) |
| `CnR.dayNumber(t)` | progress | numer dnia z lokalnej daty serwera |
| `CnR.recordAction(player, kind)` | achievements | tylko z `CnR.did`, przed limitem dziennym. Nagroda raz za próg na konto. Areszty i podniesienia po limicie pary, napady jak w wyzwaniach (co najmniej połowa). Tydzień od poniedziałku, przy remisie niższe ID konta wyżej |
| `CnR.levelUp(player, level)` | progress | woła data przy każdym nowym poziomie: nagroda, `cnr:levelup` |
| `CnR.enterProgress(player)` | progress | woła data po zalogowaniu: wysyła wyzwania dnia |
| `CnR.pausedRole(player)`, `CnR.resumeJob(player)` | work | woła account po zalogowaniu: rola i zadanie przerwane rozłączeniem, czekają `Config.job.resume` (tylko w pamięci). Skok, napad i wyścig nie wracają |
| `CnR.roleFree(role)` | role | czy jest miejsce w roli; limit ma tylko policja |
| `CnR.clubAction(player)` | club | taniec albo zakup: liczy się, gdy gracz jest w dzisiejszym klubie |
| `CnR.payDriver(player, cash)` | getaway | po udanej wpłacie łupu: premia dla kierowcy z ekipy, z którym gracz uciekał |
| `CnR.sameParty(a, b)` -> bool | party | dwaj różni gracze z jednej ekipy |
| `CnR.mates(player)` -> lista | party | inni członkowie ekipy, bez niego |
| `CnR.sameGang(a, b)` -> bool | gang | dwaj różni gracze z jednego gangu, żaden nie jest policjantem |
| `CnR.turfFight(player, target)` -> bool | gang | cywile z różnych gangów na tym samym terenie; bez `target`: czy gracz stoi na terenie spornym teraz albo przed chwilą |
| `CnR.addCrime(player, crime, verified)` | police | `crime.stars = {od, do}`: podnosi co najmniej do "od", powyżej "do" nic nie dodaje; verified = potwierdził serwer, wtedy rośnie też bounty |
| `CnR.clearStars(player, keepLoot)` | police | zeruje gwiazdki; bez keepLoot przepada też gotówka z ręki |
| `CnR.arrested(player)` -> bool | police | ktoś właśnie go aresztuje |
| `CnR.addWeapon(player, key, ammo)` | data | zapis broni cywila i zapasu w transakcji `CnR.addMoney`. Po zatwierdzeniu `CnR.issueWeapon` nadaje nowy numer wydania |
| `CnR.carSlots(player)`, `CnR.sendCars(player)` | data | miejsca na auta; lista aut dla strony |
| `CnR.killed(player)` | police | woła medic przy śmierci: nagroda za głowę albo morderstwo |
| `CnR.inChase(player)` | police | poszukiwany albo policjant blisko poszukiwanego |
| `CnR.bankOpen` | police | bool ustawiany przez work: zwykły /rob w banku tylko w czasie zdarzenia |
| `CnR.robPlaceFree(placeId, limit)`, `CnR.robAlarm(player, placeId)` | robbery | sprawdzenie przerwy i liczby rabujących, alarm dla policji |
| `CnR.vaultId`, `CnR.quitHeist(player)` | heist | bank zajęty do otwarcia sejfu lub nil, przerwanie udziału gracza |
| `CnR.hotBonus(placeId, cash)` | work | dodatkowy łup przy rozliczeniu napadu, raz od faktycznie zebranej kwoty, jeśli miejsce jest wtedy w gorącej dzielnicy |
| `CnR.online()` -> {civ, cop, med, mech, total} | director | aktywni: konto, rola, ruch w ciągu `police.afk` |
| `CnR.addActivity(kind, fits, start, running, stop)` | director | `fits(online)`, `start(now)` -> true gdy ruszyło, `running()` -> czy trwa[, ms do końca], `stop(now)` kończy przed czasem (panel testowy). Jedna rzecz naraz, po końcu przerwa `director.pause`, bez powtórki, jeśli pasuje coś innego; nic przy zerze aktywnych. Nazwa do /events: tekst `activity_<kind>` |
| `CnR.skipActivity()` | director | ruszone zdarzenie się nie odbyło (brak zgody): od razu inne |
| `CnR.crowd()` -> liczba | director | mnożnik nagród zdarzeń (konwój, walizka, gorąca dzielnica, bank ze zdarzenia, wzgórze, obława, fale i wyścig z reżysera): +`perPlayer` za aktywnego ponad `freePlayers`, najwyżej `maxBonus` |
| `CnR.sendEvent(kind, x, y, z, msLeft, radius)` | director | `cnr:event` do zalogowanych |
| `CnR.runner` -> gracz/nil | manhunt | uciekający w obławie; playerDamage traktuje go jak cel z `hunt.stars` |
| `CnR.case` | work | trwające zdarzenie walizki (z prawdziwym punktem) albo nil |
| `CnR.caseHint(event)` -> x, y, z, promień; `CnR.caseFinder(event)`, `CnR.takeCase(player)` | case | wskazówka (promień 0 = dokładny punkt), najbliższy gracz z rolą w `event.radius`, wypłata: cywil łup do ręki i gwiazdki, policjant i medyk mniejsza nagroda na konto |
| `CnR.today()`, `CnR.claimDaily(player, day, key)`, `CnR.claimedDaily(player, day, prefix)` | progress | numer lokalnego dnia, wpis w daily (true tylko za pierwszym razem na konto, dzień i klucz) i odebrane klucze z prefiksem |
| `CnR.atMarket(player)` | market | świeża pozycja przy dzisiejszym handlarzu |
| `CnR.wavesSafe(player, kind)` -> bool | waves | uczestnik fal w kole: police pomija zgłoszone `shooting` i `assault`. `player.keptLoot` (waves ustawia przy śmierci) = tyle łupu zostaje po szpitalu, setDead go czyści |
| `CnR.inHill(player)` -> bool | hill | cywil ze świeżą pozycją w kole wzgórza albo bitwy o sklep |
| `CnR.battleCut(robber, placeId, cash)` | hill | woła robbery po napadzie doprowadzonym co najmniej do połowy (nie przy wyjściu z gry): udział właściciela sklepu |
| `CnR.inRedzone(player)` -> bool | redzone | cywil ze świeżą pozycją w czynnej strefie |
| `CnR.redzoneKill(killer, target)`, `CnR.redzoneDeath(player)` -> miejsce/nil, `CnR.redzoneSpot(środek)` -> miejsce/nil, `CnR.redzoneShield(attacker, target)` -> bool | redzone | wołają police.lua (zabójstwo, ochrona) i medic.lua (śmierć, wstanie) |
| `CnR.setDead(player, bool)` | medic | jedyna droga zmiany stanu rannego |
| `CnR.revive(player)` | medic | rozkaz wstania w miejscu, bez nagrody |

Wspólne u klienta (client/main.lua): `CnR.loop(fn)` = wątek z pętlą na całą grę (po błędzie rusza od nowa), `CnR.thread(fn)` = wątek jednorazowy, `CnR.try(fn, ...)` = `pcall`, który zgłasza błąd; gołego `Thread.Create` u klienta nie używamy, bo jego błąd kończy wątek po cichu. Zgłoszenie idzie do logu serwera zdarzeniem `cnr:error`. `CnR.onStop(fn)` (sprzątanie po zatrzymaniu trybu; znaczniki z `CnR.marker` znikają same), `CnR.show(key, ...)`, `CnR.roadSpot(me, cfg, fits)` (losowy punkt na drodze co najmniej `cfg.minSpawn` od gracza), `CnR.raise(x,y,z,heading)`, `CnR.spawn()`, `CnR.command(name, fn)` gdzie `fn(arg1, arg2, ...)` dostaje słowa po komendzie, `CnR.sends(komenda, zdarzenie, ...)` = komenda, która tylko wysyła zdarzenie z tymi argumentami, `CnR.hear(name, fn)` = zdarzenie z serwera, `CnR.marker(key, x, y, z, sprite, route, colour)` i `CnR.unmark(key)` = znacznik na mapie, `CnR.me()` -> playerId, char, `CnR.here()` -> {x,y,z}, `CnR.loadModel(name, hash?)` -> hash albo nil po błędzie lub przekroczeniu `Config.modelTimeout`, `CnR.setModel(name)` -> bool (oba tylko z wątku), `CnR.giveWeapon(id, ammo)` (client/data.lua), `CnR.state` = ostatnie `cnr:state` (role, money, xp, level, stars, loot).

GUI u klienta (client/ui.lua): `CnR.ui(name, data)` = dane dla strony (punkt 7), `CnR.openMenu(name)`, `CnR.closeMenu()`, `CnR.menu` = nazwa otwartego menu albo nil, `CnR.timer(key, msLeft)` = odliczanie na ekranie (tekst `timer_<key>`, 0 kończy), `CnR.onPage(name, fn)` = zdarzenie ze strony, `CnR.addAction(fn)` = podpowiedź przy klawiszu akcji: `fn()` zwraca nil albo `{ text = "...", run = function }`, `CnR.uiReady()`. Klawisze apteczki i kamizelki (domyślnie `Config.keys.medkit` J i `Config.keys.vest` K) działają przy zalogowaniu i po zrespieniu, pieszo i w aucie, tylko poza menu, czatem, kołem broni, pauzą i aresztem: apteczka wysyła `cnr:medkit:use` (przy pełnym zdrowiu tylko komunikat), kamizelka zakłada najlepszą z zapasu lepszą niż obecna przez `cnr:vest:wear` (bez zapasu albo bez lepszej tylko komunikat). W M → Ustawienia gracz zmienia je spośród `Config.bindable`; strona wysyła wybór zdarzeniem `keys`, klient sprawdza nazwy w `Config.bindable` i trzyma wybór lokalnie, a serwer nic o nim nie wie. Klawisz wybrany w menu jest zużywany i nie działa zaraz po zamknięciu menu. NIESPRAWDZONE w grze.

Patrol korzysta z /job. Serwer proponuje punkt przy bankomacie (player.offer), po przyjęciu job.metres liczy drogę, job.last ostatnią próbkę, job.since pobyt na miejscu. Wynik NPC zna tylko klient. Poszukiwany przerywa zgłoszenie. Lokalny licznik `patrol` odmierza `Config.jobs.patrol.limit`. Po rozłączeniu patrol przepada. /cuff lub akcja po wycelowaniu zatrzymuje podejrzanego.

Pedy (client/npc.lua): `CnR.npcAt(kind, x, y, z)` stawia człowieka przy celu zadania (kind: patient, patrol, wreck), `CnR.npcAt(nil)` go zabiera.

Podgląd (client/preview.lua): `CnR.closePreview()`, a dla pętli z npc.lua `CnR.checkPreview()`, `CnR.characterView()` i `CnR.updateCharacter()`.

### Co wolno przy danej liczbie gwiazdek

| Gwiazdki | Policja | Inni gracze |
|---|---|---|
| 0 | nic, obrażenia od policji są blokowane | atak to przestępstwo |
| 1 | tylko mandat; niezapłacony daje 2 gwiazdki | jak wyżej |
| 2 | areszt, bez strzelania | jak wyżej |
| 3-5 | areszt albo broń; zabicie płaci gorzej | jak wyżej |
| 6 | jak wyżej | każdy widzi go na mapie i może upolować za nagrodę |

Oddanie napastnikowi przez `hitMemory` to obrona, nie przestępstwo. Medyk i mechanik nie zadają obrażeń nikomu poniżej `hunt.stars` (5) gwiazdek. Do 6 prowadzą tylko atak na policjanta, morderstwo, konwój i napad na bank oraz zabicie uzbrojonego sprzedawcy.

### Reżyser, wzgórze, obława

Rodzaje z `event.kinds`: walizka (ktokolwiek aktywny), gorąca dzielnica i bank (co najmniej 1 cywil), konwój (co najmniej 2 aktywnych). Do tego `hill`, `battle`, `manhunt`, `waves`, `race` i `drift`.

Wzgórze: co najmniej 2 aktywnych cywilów i 0 policji na starcie, włączone miejsce poza bazą, `hill.radius`, `hill.duration`. Punkt za sekundę dostaje żywy cywil, który jest w kole sam albo tylko z ekipą; obcy w kole = nikt. Medyk i policjant ani nie zbierają, ani nie blokują. Na końcu pierwsza trójka z co najmniej `minScore` punktów dostaje łup do ręki i XP, tylko jeśli w kole był też ktoś spoza jej ekipy.

W kole wzgórza i bitwy o sklep (`CnR.inHill`) trafienie cywila w cywila, gdy obaj są w środku, nie daje gwiazdek ani za obrażenia, ani za śmierć, i nie daje obrony na zewnątrz; zgłoszone strzały i bicie też nie (kradzież auta nadal). Nie ma tam nagród ani zasad redzone: śmierć idzie zwykłą drogą (medyk, szpital), gwiazdki zostają. Nagrody za poszukiwanego i ściganego działają jak wszędzie. Policjant na służbie w trakcie niczego nie zmienia.

Drift (server/drift.lua): kąt poślizgu i prędkość zna tylko klient, więc zgłasza początek combo i punkty na końcu. Serwer mierzy czas między zgłoszeniami i drogę z przyjętych pozycji, wymaga `drift.minTime` i `drift.minPath`, a punkty tnie do `rate × sekundy × mnożnik możliwy w tym czasie`, najwyżej za `drift.maxTime`. Wypłata ma limit na combo, przerwę i limit konta na godzinę (w pamięci serwera). Wynik bez wypłaty nadal liczy się do rekordu i konkursu. Konkurs `drift` potrzebuje 2 aktywnych w dowolnych rolach; wygrywa najlepsze combo, ale tylko, gdy wynik ma też ktoś spoza ekipy zwycięzcy i z innego IP. Zdarzenie nie używa `cnr:event`, tylko odliczania `timer_drift`.

Driftowozy to osobne pozycje w `Config.cars` (grupa `drift`, klucze `drift_*`) z modelem zwykłego auta. Wszystko po stronie serwera idzie po kluczu, więc zwykłe i driftowe Futo to dwa auta w garażu. Przyczepność ustawia klient właściciela, gdy sam prowadzi; inny kierowca ma zwykłą. Modeli z `export.models` nie wolno tu użyć, bo eksport rozpoznaje auto po modelu.
Kierowca na ucieczkę (server/getaway.lua, `getaway`): cywil z łupem albo gwiazdkami jedzie jako pasażer z członkiem ekipy, który zgłosił, że prowadzi. Serwer dodaje wspólne metry, gdy obaj nie są pieszo, a ich pozycje dzieli najwyżej `getaway.distance`. Wpłata co najmniej `minLoot` w ciągu `window` od wspólnej jazdy (`minDistance` metrów) daje kierowcy stałe `money` i `xp`. Bez premii: to samo IP, limit `CnR.pairReady("getaway")`, śmierć albo areszt pasażera. Zmowa może udać wspólne auto (dwa auta obok siebie, fałszywe `cnr:driving`), dlatego kwota jest mała i ma limit pary.

Noc w klubie (server/club.lua, `club`): codziennie od `hour` przez `hours` godzin czasu serwera jeden włączony klub, wybrany z numeru dnia. Nie jest aktywnością reżysera, bo ma stałą porę i nie blokuje innych zdarzeń. Runda to `every` ms zabawy w promieniu `radius`; zaczyna ją taniec albo zakup, a czas płynie tylko, gdy gracz ruszał się w ciągu `every`. Za rundę `xp`, najwyżej `rounds` na dobę (wiersze `club:<n>` w `daily`, więc ponowne wejście nie zeruje limitu).

Bitwa o sklep (`battle`, server/hill.lua): co najmniej `battle.civs` aktywnych cywilów i 0 policji na starcie. Miejsce to włączone miejsce na zewnątrz z typu z `robbery.kinds` poza bankiem; `battle.radius`, `battle.duration`. Punkty i warunek obcego w kole jak na wzgórzu (`/hill` pokazuje też bitwę). Wygrywa jeden z co najmniej `battle.minScore` punktów: `battle.cash` do ręki i XP, z mnożnikami jak wzgórze (dzień "hill"). Potem przez `battle.own` jest właścicielem sklepu: po udanym napadzie kogoś innego w tym miejscu dostaje do ręki dodatkowo `battle.cut` z łupu rabusia (rabuś nic nie traci), razem najwyżej `battle.cap` za jedno przejęcie. Tylko gdy właściciel jest w grze jako cywil; nigdy z jego ekipy (także byłej z bitwy), nigdy z tego samego IP i tylko w limicie `CnR.pairReady("battle")`. Własność jest w pamięci serwera. Komunikaty: start i czas od klienta (`event_battle`, bez `event_end`), na końcu zwycięzca albo brak zwycięzcy, zwycięzcy wypłata, właścicielowi udział.

Obława: co najmniej `manhunt.players` aktywnych. Losowy aktywny cywil bez gwiazdek, zadania i napadu, którego ekipa nie jest połową aktywnych, dostaje zaproszenie; bez `/manhunt` reżyser bierze co innego. Atak na uciekającego jest dozwolony wszystkim i nie daje gwiazdek. Zatrzymujący (trafienie jak w `CnR.killed`) dostaje nagrodę na konto, raz na parę (`CnR.pairReady`). Przetrwanie płaci do ręki, a ten sam gracz może uciekać raz na `manhunt.cooldown`. Przegrywa: wyjście, areszt, zmiana roli, bez ruchu lub w bazie przez `manhunt.still`, ekipa w większości. Śmierć bez sprawcy kończy bez nagród po `lateHit`.

### Śmierć

Po 5 s bez aktywnego policjanta do 150 m serwer przydziela lokalny patrol według Config.bots. Przy `bots.native = true` klient zamiast naszych botów włącza policję z gry: gwiazdki gry równe naszym, przy poziomie 0 wyłączone. Przy `false` jadą nasze boty. Po przejęciu przez policjanta potrzeba 30 s jego nieobecności. Patrol nie wpływa na wygasanie gwiazdek. Podczas patrolu nie da się potwierdzić sprawcy śmierci, więc nie ma nagrody za zabicie ani zarzutu zabójstwa. Świeże trafienie gracza wyklucza też wypłatę za śmierć w pobliżu. Przy wycofaniu patrolu wcześniejsze trafienie pozostaje tylko do obrony. Obowiązuje zwykłe `cnr:med:down` i utrata łupu w szpitalu.

Areszt trwa 2 s w promieniu 5 m. Serwer porównuje świeże pozycje, przy przesunięciu próbek pieszych interpoluje do wspólnej chwili. Wyjście podczas skutecznego zatrzymania także kasuje kurs, gwiazdki i gotówkę. Nie ma kary czasowej. W trakcie aresztu i po śmierci zamykamy menu gry i blokujemy M, panel zadań oraz zwykłe E. Zostają logowanie, czat, mandat i dostępny szpital.

Areszt płaci 1,5 × podstawy pieniężnej, XP bez podwyżki. `CnR.arrestFactor` pilnuje przerwy 30 s dla zarabiającego i 10 min dla pary. W oknie bounty tej samej pary kont kolejne wypłaty wynoszą połowę i dwie ćwiartki, dalej zero. Śmierć bez sprawcy wśród graczy daje najbliższemu żywemu policjantowi do 100 m połowę według tych samych zasad, bez zmiany łupu. Szpital raz pobiera 2% banku i zachowanej gotówki, do $2000.

Mandat wymaga pełnych $150 z banku i gotówki razem. Brak środków nie zmienia salda ani terminu. Od chwili `endsAt` wpłata odpada i dochodzi gwiazdka.

Ranny leży `respawnDelay`, a potem serwer sam odsyła go do szpitala. Wyjątek: gdy w promieniu `nearDistance` jest medyk, który może pomóc (przytomny, wolny, ze świeżą pozycją), albo trwa areszt rannego. Wtedy ranny czeka, a gdy medyk odejdzie lub zniknie, jedzie do szpitala od razu. Po `respawnAfter` może wybrać szpital sam, także przy medyku.

### Redzone

Stałe strefy (`redzone.always`: kasyno, fabryka Sprunka, lotnisko, huśtawki, wesołe miasteczko, Castle Gardens, Fishmarket South, The Meat Quarter) działają zawsze, także przy policji, z tymi samymi zasadami; wstaje się na punktach `up`. Klient rysuje je z configu. Nowe strefy na Algonquin nie nachodzą na strefę bezpieczną, bazę, szpitale ani tereny gangów. Reszta akapitu o starcie i zamykaniu dotyczy strefy ruchomej.

Startuje sama, gdy `redzone.quiet` nie ma policji (wg `CnR.online()`) i jest co najmniej `redzone.civs` cywilów. Środek to miejsce z `redzone.places`, promień `redzone.radius`, nowe co `redzone.move`. Policjant na służbie albo za mało cywilów: ostrzeżenie i zamknięcie po `redzone.closing`.

Obrażenia i zabójstwa cywil-cywil nie dają gwiazdek ani morderstwa tylko, gdy w chwili trafienia obaj są w środku (`hitBy.zone`). Takie trafienie nie daje prawa do obrony na zewnątrz. Zgłoszenia klienta `shooting` i `assault` cywila w środku są ignorowane, `theft` się liczy. Istniejące gwiazdki zostają, ekipa się nie rani, zadanie i napad nie chronią.

Nagroda za zabójstwo (kasa do ręki, XP, seria, mnożniki `redzone.streaks`, nagroda za lidera) tylko przez `CnR.pairReady("redzone")` i nigdy za gracza z tego samego IP. Śmierć bez gwiazdek w środku: bez rachunku i czekania na medyka, wstanie po `redzone.respawn` w miejscu z `Config.places` przy brzegu koła (`redzone.edge`), inaczej w środku, a w ostateczności w szpitalu; przepada tylko kasa za zabójstwa od wejścia. Poszukiwany i aresztowany umierają zwykłymi zasadami. Po wstaniu `redzone.protect` ochrony przed graczami, kończy ją własne trafienie. Przy wejściu pistolet raz na strefę i `redzone.gun.cooldown`.

### Firmy transportowe

server/company.lua wykonuje SQL z parametrami tylko dla companies (nazwa, klucz, właściciel, bank, XP, udział), company_members (konto jako klucz) i company_log oraz odczytu nazw kont. Migracja wyłącznie CREATE IF NOT EXISTS. CnR.addMoney z funkcją zapisu obejmuje też dziennik i rozliczenie kursu. CnR.groupName w core sprawdza nazwy gangów i firm.
cnr:company przez CnR.on (akcja z listy, tekst argumentu lub "-"). /company w client/trucker.lua. Kwota tylko dla przelewu jak w gangu. Dane trucker.company zawierają ranking, zaproszenie lub stan firmy, członków, historię i następny próg Config.company. Serwer przy przyjęciu blokuje stawkę i udział, po rozładunku księguje udział i XP dla tej samej firmy. Zmiana członkostwa nie przenosi kursu. Po rozwiązaniu firmy jej część przepada. Zlecenia firmowe we wszystkich bazach i w serii. Kolor z company.colours według ID firmy.

### Gang

Gang jest w bazie i trwa po wyjściu z gry; ekipa (niżej) żyje tylko w pamięci i służy do wspólnej gry tu i teraz. Najwyżej `gang.size` osób, konto jest w jednym gangu. Rangi: 3 szef (dokładnie jeden), 2 oficer, 1 członek. Zaprasza oficer i szef, wyrzuca tylko osoby niższej rangi, awans, degradację, przekazanie i rozwiązanie robi tylko szef. Zarządza się po nicku, więc działa też na członków poza grą. Szef nie może odejść, dopóki nie przekaże gangu albo go nie rozwiąże.

- Bank: wpłaca każdy z konta, wypłaca szef. Obie strony zmieniają się w jednej transakcji `CnR.addMoney(..., write)` z warunkiem `bank + ? >= 0`. Rozwiązanie usuwa gang, członków i tereny, a bank wraca do szefa w tej samej transakcji.
- `player.gang` to wspólny wpis w pamięci; zmienia się dopiero po udanym zapisie.
- XP gangu to XP zdobyte przez członków w czasie członkostwa. Każdy poziom ponad pierwszy mnoży `CnR.bonus` o `gang.levelBonus`.
- Swoi (`CnR.allies`, ekipa albo gang) nie ranią się nawzajem i nie są sobie obcymi na wzgórzu. Policjant z gangu nie jest swój: zatrzymuje i strzela jak każdy.
- Tereny: stała lista `gang.turf.places`. Cywile z gangu pieszo w promieniu `radius` przez `time` ms przejmują teren; obecność innego gangu wstrzymuje odliczanie. Co `payEvery` każdy teren wpłaca `pay` do banku gangu, jeśli ktoś z niego gra i nie stoi bez ruchu dłużej niż `police.afk`. Członek gangu widzi każdy teren na mapie: koło, pole w kolorze właściciela albo `gang.turf.freeColour` (promień pola co najmniej `gang.turf.mapRadius`) i ikonę `gang.turf.sprite` z nazwą (`turf_blip_own` na własnym, `turf_blip_take` na cudzym i niczyim). Bez gangu zostaje samo koło.
- Walka cywilów z różnych gangów na tym samym terenie (`CnR.turfFight`) ma zasady wzgórza: bez gwiazdek, bez nagród. Zgłoszone strzały i bicie nie liczą się, dopóki teren jest sporny i jeszcze `hot` ms po tym. Atak na osobę bez gangu jest zwykłym przestępstwem.
- Nazwa: 3-20 znaków, litery łacińskie (także z ogonkami), cyfry, spacje i `- ' . ! &`. Tag: 2-4 litery ASCII lub cyfry, zapisany wielkimi literami. Obie wartości są niepowtarzalne. Wyciszony gracz nie założy gangu.

### Ekipa

Najwyżej `party.size` osób, tylko zalogowani, w pamięci serwera (wyjście z gry = wyjście z ekipy). Członkowie: widzą się na mapie z każdej odległości, nie zadają sobie obrażeń, mają swój czat, dzielą XP w pobliżu i mogą razem rabować. Nie ma nagród za aresztowanie lub zabicie kogoś z własnej ekipy. Gdy lider wychodzi, liderem zostaje następny; ekipa jednoosobowa znika.

## 5. Zdarzenia klient -> serwer

Serwer co `Config.tick` sprawdza, czy może zaproponować pierwszy kurs przez `CnR.firstTruck`: raz na połączenie, zdarzeniem `cnr:trucker:first` (ms, zapłata) do klienta. Kurs rusza dopiero po odpowiedzi `cnr:trucker:first` (bez argumentów) przed upływem `Config.trucker.firstWait`, a brak odpowiedzi znaczy "nie". Propozycja wychodzi, gdy cywil spełnia `CnR.free`, ma świeżą pozycję, nie ma gwiazdek i minęła przerwa. Czat podaje zapłatę, XP i `/quit`. Po rezygnacji lub porażce kolejny kurs w tej sesji tylko na żądanie.

CnR.ownedCar(p, key) zwraca wiersz lub nil. CnR.damageTruck(p, car, value) obniża stan (tylko w dół), CnR.fixTruck(p, issue) cofa szkody właściwego auta po naprawie, CnR.restoreTruck(p, key) przywraca tylko wrak ciężarówki. Stan zwykłych aut: `Config.carHealth` (`full`, `wreckBelow`, `insuranceRate`, `insuranceMin`, `insuranceMax`, `limp`, `kitHealth`, `kitTime`, `kitDistance`); `CnR.carWrecked(health)`, `CnR.insuranceFee(key)`, `CnR.insureCar(p, key)`. Zestawy naprawcze: `Config.kitLimit`, tabela `kits`, `CnR.kitsOf(p)`, `CnR.addKit(p, key)`, `CnR.useKit(p, key, carKey, health)` (sztuka i stan auta w jednej transakcji), `CnR.sendKits(p)`. Apteczki i zestawy dzielą tabelę `kits` (klucze `medkit` i `repairkit`): `CnR.kitsOf(p)` zwraca mapę i sumę, a limity oraz sprawdzenie zestawu liczą tylko swój klucz; `Config.medkitLimit`, `Config.medkitCooldown`, `CnR.takeKit(p, key)` (jedna sztuka jednym UPDATE). Uszkodzenie silnika jest liczbowo tym samym stanem co karoseria (klient bierze mniejsze z obu). CnR.truckDesk(p) zwraca pobliski punkt.

Własne ciężarówki (0.6.0, NIESPRAWDZONE w grze). Grupa trucks, klucz = model małymi literami. cnr:car:buy także u każdego dyspozytora. cnr:trucker:own (ID oferty) jak cnr:trucker:load, ale wymaga sprawnego auta z cars. W serii zostaje ten sam najem lub job.own. orders.pay to najem (pierwsza dostawa bez potrącenia według truck_stats), ownPay przed potrąceniem, key wskazuje auto. Potrącenie przed premią firmy.
cnr:trucker:recover (klucz) przy dyspozytorze przywraca wrak ciężarówki w transakcji z opłatą. cnr:car:health (numer wydania garażowego, stan) i raporty kursu mogą tylko obniżać stan wydanego auta. Serwer nie widzi uszkodzeń bez raportu klienta. Spawn garażowy dodaje stan i numer (także zwykłym autom), spawn kursu własnym autem dodaje klucz, stan i wygląd z warsztatu. /load ID own i /recover KLUCZ.

Transport ciężarowy. Klucz courier pozostaje w daily i achievements. Ranking weekly dodaje truck. Klient dostaje wyłącznie klucz truck. CnR.firstTruck uruchamia najłatwiejszy kurs pieszo przy spawnie. CnR.resumeTruck przyjmuje też dawny wpis z pamięci (bez zapisu zadań w SQLite). server/data.lua obsługuje truck_stats przez CnR.truckStats i CnR.recordTruck. Tablica trucker z cnr:ui ma orders (id, cargo, from, to, metres, pay, level, left, limit), stats, run, ready, back i open. Klient odświeża przez cnr:trucker:poll. ID oferty wspólne dla punktu, jednorazowe.
Transport (NIESPRAWDZONE w grze). server/trucker.lua i client/trucker.lua używają Config.trucker, CnR.starts, text_work i player.job. Od klienta przez CnR.on dla żywego cywila
- `cnr:trucker` prowadzi do najbliższego dyspozytora, `cnr:trucker:start` (id) otwiera menu trucker, `cnr:trucker:load` (id oferty) zaczyna kurs lub serię przy ostatnim rozładunku.
- `cnr:trucker:state` (kierowca, zdrowie auta, numer wydania) potwierdza postój. Tylko klient zna auto, zajętość pasa i uszkodzenia. Serwer pilnuje czasu, pozycji, prędkości i najgorszego stanu. CnR.truckStopped sprawdza postój również w tick work.lua. `cnr:job:reach` ignorowane.
- Do klienta `cnr:trucker:route` (id), `cnr:trucker:bay` (dyspozytornia, numer stanowiska: rezerwacja, klient pokazuje je na zielono i na mapie; pusty cnr:job ją kasuje), `cnr:trucker:spawn` (to samo stanowisko, model, dyspozytornia: 1 = baza, 2 = plac w Acter, kolejne według Config.trucker.sites, numer wydania, opcjonalny kolor firmy), wysyłane dopiero, gdy kierowca jest pieszo do `arrive` metrów od stanowiska i nie stoi na nim. `cnr:trucker:blocked` (numer wydania) odkłada stanowisko na `lease` i daje inne wolne albo czoło kolejki. Serwer przydziela pas, ogranicza czas dojścia i wymiany, odrzuca stare raporty. Pusty cnr:job usuwa auto. Komendy /trucker, /kurier, /courier, /job cywila i /load ID.
- job.cargo, count i health wracają przez CnR.resumeTruck. Etapy truckload (załadunek na stanowiskach przy dyspozytorze, tylko pierwszy kurs; `job.load` do chwili załadunku, w serii towar czeka na miejscu), truck (dostawa), truckback (powrót lub kolejny kurs), truckcheck (po rozłączeniu po wypłacie najpierw odwiedź ostatni punkt). Brak drugiej wypłaty za ten sam kurs.
- `cnr:trucker:inspect` () od policjanta pieszo: serwer bierze najbliższego kierowcę z załadowanym towarem (etap `truck`) w `inspect.distance`, raz na `inspect.cooldown`. Załadowana kontrabanda (`cargo.illegal`) kończy kurs, daje gwiazdki `smuggling` i nagrodę przez `CnR.pairReady`.
- Od 0.7.2 (NIESPRAWDZONE w grze) `Config.trucker.sites[id].lane` zawiera x, y oraz opcjonalny obrót. Z to przybliżony grunt. Klient mierzy model i grunt, sprawdza zapas `margin` oraz zajętość. Od 0.7.7 stanowisko jest zarezerwowane dla kursu przez `wait` (czas na dojście; pierwszy kurs nowego gracza `firstWait`, `job.first`), po wydaniu auta jeszcze `lease`; pełne stanowiska = kolejka FIFO na dyspozytornię (numer na czacie tylko przy zmianie, odejście dalej niż `startRadius` z niej usuwa), wymiana co `replace`. `CnR.tickTruck` obsługuje dojście do stanowiska i porzucenie po `abandon`; kolejkę rozdaje osobny tick w server/trucker.lua. Czasy w ms.
- Numer wydania wiąże raport z pojazdem w bieżącym kursie gracza. Serwer odrzuca zdrowie poza zakresem i przyjmuje tylko pogorszenie stanu. Nie ma niezależnego pomiaru uszkodzeń ani dostępu do fotela kierowcy. Sprawdza świeżą pozycję z ograniczeniem prędkości, czas i postój. Drzwi zamknięte, właściciel wsiada przez E. `CnR.removeRide` czeka na pusty pojazd, przy zatrzymaniu zasobu oddaje zajęty grze. Rozłączenie wznawia kurs z pamięci, restart serwera czyści kursy i rezerwacje.
- Ładunek ma `model`: małe paczki BURRITO, duże MULE; w serii tylko ładunki na to samo auto. `cnr:trucker:lost` (wrak czy samo zniknięcie, numer wydania) i śmierć zmieniają etap truck na trucklost (`CnR.truckLost`): kurs czeka w bazie, stan spada o połowę, a `cnr:trucker:start` pieszo daje nowe auto. Zniknięcie auta z gry nie robi z niego wraka i nie obniża stanu ładunku.

Przemyt: `/smuggle`, odbiór w miejscu typu point (do `smuggle.pickup`), potem dostawa do innego punktu co najmniej `smuggle.minDistance` dalej. Etapy sprawdza serwer sam, w `player.job` z `smuggle = true` (kind pickup albo smuggle, deadline, minTime, km, rushed). Odbiór daje gwiazdki potwierdzone (`crimes.smuggling`). Płaci łup do ręki: baza i droga plus premia za szybkość; kto dotrze przed `minTime`, czeka i premii nie dostaje. Po terminie, przy areszcie, śmierci, /quit i wyjściu przemyt przepada.

Seria napadów: każdy napad doprowadzony co najmniej do połowy podnosi `player.chain` i odnawia `robbery.chain.window`. Kolejny napad ma łup i XP większe o `step` za każdy poprzedni, najwyżej `max` razy. Wpłata w banku i `CnR.reset` (śmierć, areszt, zmiana roli) kończą serię.

Taksówka: zadanie `taxi` w server/service.lua, na zmianę etapy `taxi` (pasażer) i `taxidrop` (cel) aż do `/quit`. Serwer zalicza etap tylko w aucie wolniejszym niż `service.taxi.stop`. Płaci za kilometr w linii prostej, więcej za kolejny kurs i napiwek za tempo. Gwiazdki przy odbiorze kończą zmianę. `job.timeout` liczy się od nowa po każdym kursie.

Okradanie przechodniów: przechodniów widzi tylko klient, więc zgłoszenie da się podrobić. Zysk ogranicza serwer: `mug.cooldown`, co najmniej `mug.move` od poprzedniego miejsca i mała kwota do ręki. Przestępstwo jest niepotwierdzone, więc nie podnosi nagrody za głowę.

Skrytki dnia: `stash.count` miejsc z `Config.places`, wspólnych dla wszystkich i wybranych z numeru dnia. Klient dostaje współrzędne dopiero w promieniu `stash.show`. Odbiór sprawdza serwer z pozycji, pieszo, raz na konto i dzień (`daily`, klucz `stash:<id>`, komplet `stash:all`). Bez udanego wpisu skrytka zostaje nieznaleziona, a odbiór i premia za komplet się ponawiają.

Wypłata za grę: co `playPay.minutes` minut, w których gracz się ruszał. Stanie w miejscu nie liczy się i nie zeruje licznika.

Podwójne uderzenie: dwaj z ekipy, dwa różne miejsca, napady nakładające się w czasie, oba co najmniej do połowy. Obaj dostają `doubleHit.bonus` swojego łupu do ręki, raz na parę napadów i najwyżej raz na `doubleHit.cooldown` na konto. Śmierć, areszt, zmiana roli i wyjście kasują czekający napad. `/heist` się nie liczy.

`/heist` działa też poza zdarzeniem. Serwer ustala skład przy starcie i od razu nalicza przerwy serwera i kont. Alarm i gwiazdki jak za bank, nagrody policji przez istniejący limit pary bounty. Odejście od sejfu wyklucza z podziału, pusty bank kończy skok. Pozostali dzielą jeden łup. Śmierć, areszt, wyjście z gry lub ekipy i /quit przerywają udział i odbierają niesiony udział. Serwer sam sprawdza czas przejazdu i pozycję w dokach. Po terminie przepada tylko premia.

Wyścigi (server/race.lua): jeden naraz. `/race` cywila otwiera wyścig (wpisowe `race.fee` z banku) albo do niego dołącza przez `race.join` ms; reżyser otwiera darmowy z nagrodą `race.prize` razy `CnR.crowd()` z chwili otwarcia. W helikopterze po starcie klient sam wysyła `cnr:race:quit`. Start to najbliższe włączone miejsce od otwierającego (do `race.startMax`), potem 3–5 punktów i meta z włączonych miejsc, odcinki `race.legMin`–`race.legMax`. Po zapisach jest `race.gather` na dojazd autem na start, potem odliczanie; kogo tam nie ma, wypada z zwrotem. Punkty serwer sprawdza w tick na odcinku między dwiema ostatnimi `cnr:pos` (w aucie, `race.radius`); przejazd szybszy niż odległość przy `job.maxSpeed` wyklucza. Śmierć, areszt, zmiana roli, wyjście, zadanie, skok i napad wykluczają: przed startem wpisowe wraca, po starcie zostaje w puli. `CnR.occupied` odmawia zadań. Pula: procenty z `race.shares` według liczby na starcie, niezajęte miejsca i reszta dla zwycięzcy, wypłata po mecie wszystkich, po limicie czasu albo `race.overtime` po pierwszym na mecie. Nikt nie dojechał albo wyścig odwołany: wszystkie wpisowe wracają. Jeden na starcie: wpisowe wraca, na mecie `race.solo` raz na `race.soloCooldown`. Nagroda serwera wymaga dwóch na mecie z różnych IP, inaczej zwycięzca dostaje tyle, co solo; zwycięzca przez `CnR.pairReady`, dalsi przez `CnR.ready`. Bez gwiazdek i XP. Wpisowe i niewypłacone kwoty leżą w tabeli `owed`, więc po awarii serwera wracają przy logowaniu.

| Zdarzenie | Argumenty | Opts | Serwer sprawdza |
|---|---|---|---|
| `cnr:join` | rockstarId:string, lang | guest | jedno wejście na połączenie; przy ustawionym haśle serwera od tej chwili liczy się `account.guestTime` na zalogowanie, także gdy strona GUI się nie wczyta |
| `cnr:pos` | x, y, z:num, onFoot:bool lub insideFoot/insideCar | guest | zakres mapy i prędkość, we wnętrzu tekst zamiast bool |
| `cnr:lang` | "pl"/"en" | guest | - |
| `cnr:hello` | - | guest | strona GUI jest gotowa: serwer odsyła `account` i, po zalogowaniu, cały stan |
| `cnr:access` | hasło serwera:string | guest | tuż przed rejestracją; zgodne z `haslo-serwera.txt`, wspólny z logowaniem limit prób na IP |
| `cnr:key` | klucz:string | guest | jedna próba na wejście; nick, IP, data, ban, nie administrator; wspólny z logowaniem limit prób na IP |
| `cnr:lobby` | - | guest | co `login.refresh`; odsyła `cnr:ui` `lobby`: liczebność ról i zdarzenie, bez nicków i pozycji |
| `cnr:forget` | - | - | kasuje klucz tego komputera |
| `cnr:auth` | "login"/"register"/"loginSave"/"registerSave", hasło:string | guest | próby na IP, jedna sesja na konto; nowe konto wymaga hasła serwera, gdy jest ustawione |
| `cnr:achievements` | "menu"/"achievements"/"top" | - | tylko odczyt dla zalogowanego. Zakładka Osiągnięcia w `main` albo czat (`/achievements`, `/top`) |
| `cnr:password` | stare, nowe:string | - | długość, stare hasło, wspólny z logowaniem limit prób na IP |
| `cnr:admin` | akcja, kto:string, liczba:int, powód:string (może być "") | - | nick zalogowanego jest w `admins.txt`; akcje: kick, mute (minuty, 0 zdejmuje), ban (dni, 0 na zawsze), unban, reset; "kto" z samych cyfr = ID gracza na serwerze, inaczej nick; innego administratora nie da się wyrzucić, wyciszyć ani zbanować |
| `cnr:role:pick` | role | alive | baza, a dla cywila i policji też "police"; mechanik także w warsztacie ("garage"), brak pościgu i gwiazdek, brak zadania, limit policji |
| `cnr:radio` | tekst:string | cop, cooldown | bez wyciszenia, do party.chatLength znaków, po oczyszczeniu niepusty; czat tylko zalogowanych policjantów |
| `cnr:backup` | - | cop, alive, cooldown | bez wyciszenia, świeża pozycja serwera; wiadomość i znacznik dla pozostałych zalogowanych policjantów |
| `cnr:gear` | - | cop, alive | baza albo "police", cooldown; oddaje nóż, pistolet i broń z police.arms według poziomu służby oraz kamizelkę; kupiona broń należy tylko do cywila |
| `cnr:look` | jeden tekst: części C:D:T rozdzielone przecinkiem | civ, alive | Config.look: limit długości, różne części 0–10, wariant 0–15, tekstura 0–25, liczby dziesiętne bez zer wiodących. Bez gwiazdek, sklep z ubraniami lub baza, stała cena |
| `cnr:bank` | - | alive | bank albo baza, brak gwiazdek, ma gotówkę |
| `cnr:heist` | - | civ, alive | przy wolnym banku z innym wolnym (`CnR.free`, więc nie w wyścigu, na torze ani w misji) cywilem z ekipy, przerwy obu kont i serwera |
| `cnr:rob:start` | placeId:int | civ, alive | typ do obrabowania, odległość, cooldown miejsca i gracza, najwyżej `robbers` naraz; łup liczy serwer |
| `cnr:dev:clerk` | placeId:int | civ, alive | tylko Config.dev, jak rob:start, wymusza obronę przy nowym napadzie w miejscu z Config.clerk.kinds |
| `cnr:clerk:dead` | id napadu:int | civ, alive | uczestnik w zasięgu, po dobyciu broni, raz na wspólny napad, +1 gwiazdka bez bounty |
| `cnr:crime:report` | rodzaj z `Config.crimes` z `report = true` | civ, alive | cooldown rodzaju; bez nagrody |
| `cnr:ticket:give` | target:int | cop, alive | cel z gwiazdkami poniżej `arrestStars`, blisko, bez innego mandatu |
| `cnr:ticket:pay` | - | konto | przed terminem, pełna kwota z banku i ręki, również ranny |
| `cnr:arrest:start` | target:int | cop, alive | cel z co najmniej `arrestStars`, blisko i wolno przez cały czas; ranny też |
| `cnr:med:down` | - | konto | pomija spóźnione zgłoszenie przy teleporcie po areszcie |
| `cnr:med:up` | - | - | tylko po rozkazie serwera (revived albo hospital) |
| `cnr:med:revive` | target:int | med, alive | cel ranny, blisko, nie on sam |
| `cnr:med:respawn` | - | - | ranny od `respawnAfter`; zdrowy bez gwiazdek dostaje `cnr:med:fall` i umiera |
| `cnr:mech:broken` | x, y, z:num | - | uszkodzone auto najwyżej `mech.carDistance` od gracza; klient kierowcy ponawia co 3 s. Serwer nie widzi aut i ufa klientowi, nagrodę ogranicza `CnR.pairReady` |
| `cnr:mech:fixed` | rozkaz:int, issue:int | - | zawsze kasuje zgłoszenie. rozkaz = numer z `cnr:mech:fix`: klient naprawił zgłoszone auto, płaci mechanikowi z tego rozkazu do 10 s po nim. rozkaz = 0: samo odwołanie (auto sprawne, zniszczone, zostawione albo gracz przesiadł się do innego), bez zapłaty i naprawy w bazie. issue jak w `cnr:car:repaired` |
| `cnr:mech:repair` | target:int | mech, alive | cudze zgłoszone auto do `mech.repairDistance`, mechanik pieszo. Nagroda od `mech.minBroken` po uszkodzeniu, płaci serwer |
| `cnr:mech:request` | - | alive | /mechanic: ma zgłoszone auto, jest mechanik, który może pomóc, `mech.callCooldown` |
| `cnr:skin` | numer:int | alive | rola; cywil w sklepie z ubraniami lub bazie, służby w bazie, policja też w "police"; poziom, kasa |
| `cnr:car:starter` | carKey z Config.starterCars | civ, alive | w dowolnym miejscu, wolne miejsce w garażu, auto nieposiadane, raz na konto (także stare) |
| `cnr:car:buy` | carKey, colour:int | civ, alive | salon albo baza, poziom, wolne miejsce, kasa, jeszcze nie ma. Dla cnr_auta2 wymagany wpis w settings.xml i pliki dodatku |
| `cnr:car:sell` | carKey | civ, alive | salon albo baza, właściciel, wyłącznie auta kupione |
| `cnr:goods:buy` | goodsKey | alive | typ miejsca z `places` albo baza, poziom, kasa. Apteczka (`medkit`) i zestaw trafiają do ekwipunku (`kits`, limity `Config.medkitLimit` i `Config.kitLimit` liczone osobno); przekąska i naprawa działają od razu. Naprawa zapisuje stan prywatnego auta (zwykłego albo ciężarówki) dopiero po `cnr:car:repaired` |
| `cnr:car:repaired` | issue:int | bez cooldownu | po `cnr:goods:give` z naprawą: numer wydania naprawionego prywatnego auta (zwykłego z garażu albo ciężarówki z kursu), 0 = inne auto. Jedno na opłatę; zgodny numer cofa zapisane szkody (`CnR.fixTruck`), wraka nie rusza |
| `cnr:vest:wear` | goodsKey z `armour` | alive | zakłada kamizelkę z ekwipunku (tabela `vests`), raz na 2 s; klient dostaje `cnr:goods:give` |
| `cnr:kit:use` | issue:int, x, y, z:num | alive | zestaw z ekwipunku (tabela `kits`), pieszo, bez aresztu i poza redzone, do `Config.carHealth.kitDistance` od własnego przywołanego auta z garażu (`player.garageTruck.issue`, nie ciężarówka z kursu), nie wrak (poniżej `wreckBelow`) i stan poniżej `kitHealth`; serwer mierzy `kitTime` i wysyła `cnr:kit:start`. Sztuka schodzi dopiero przy końcu, w transakcji z zapisem stanu (`CnR.useKit`). Klient podaje tylko numer wydania i pozycję auta |
| `cnr:kit:cancel` | issue:int | - | przerwanie naprawy zestawem (odejście od auta, wejście do auta, śmierć); sztuka zostaje |
| `cnr:medkit:use` | - | alive | apteczka z ekwipunku (tabela `kits`, klucz `medkit`), bez aresztu, także w redzone; sztuka schodzi jednym UPDATE z `count > 0`, potem serwer wysyła `cnr:goods:give` "medkit" (leczenie jak po zakupie). Cooldown `Config.medkitCooldown` (30 s), wcześniej komunikat `wait` |
| `cnr:goods:buy` | goodsKey | alive | Kamizelka trafia do ekwipunku, razem najwyżej `Config.vestLimit`. typ miejsca z `places` albo baza, poziom, kasa. Naprawa zapisuje stan ciężarówki dopiero po `cnr:car:repaired` |
| `cnr:car:repaired` | issue:int | bez cooldownu | po `cnr:goods:give` z naprawą: numer wydania naprawionej własnej ciężarówki (z garażu albo z kursu), 0 = inne auto. Jedno na opłatę; zgodny numer cofa zapisane szkody (`CnR.fixTruck`), wraka nie rusza |
| `cnr:car:ready` | issue:int | - | klient postawił auto z `cnr:car:spawn`; 0 = wydanie bez numeru. Raz na wydanie zalicza odbiór auta (`CnR.did` "car") |
| `cnr:car:health` | issue:int, stan:num | - | bez warunku roli, bo prywatne auto stoi także, gdy właściciel jest na służbie; tylko bieżące wydanie i tylko w dół |
| `cnr:car:wreck` | issue:int | konto | jednorazowo dla ostatniego wydania, może tylko wydłużyć oczekiwanie |
| `cnr:car:call` | carKey | civ, alive | właściciel, także poza bazą, bez pościgu, kolejka jak poniżej. Ciężarówka w stanie 0 odmawia (`/recover`); zniszczone zwykłe auto wzywa się z pełną kolejką i przyjeżdża z `Config.carHealth.limp`, jeśli nie zostało ubezpieczone |
| `cnr:car:insure` | carKey:string | civ, alive | zwykłe (nie ciężarówka) własne auto zniszczone (stan 0 albo poniżej `Config.carHealth.wreckBelow`); opłata 10% ceny z granicami z `Config.carHealth`; płatność i zapis pełnego stanu w jednej transakcji; po zapłacie stare wydanie przestaje być śledzone, więc stary wrak nie zostaje drugim autem. Dobre auto albo ciężarówka: odmowa bez opłaty |
| `cnr:car:park` | carKey | civ, alive | właściciel, świeża pozycja przy bazie, salonie lub warsztacie, bez gwiazdek, napadu i wyścigu |
| `cnr:car:paint` | carKey albo "-", colour, colour2, gloss: z `carColours` lub -1, livery:int -1..31, extras:int -1..511, hide: 0 lub 1 | alive | warsztat (`CnR.atWorkshop`), właściciel przy kluczu, kasa, cooldown 1 s. -1 = bez zmian, płaci się za zmienione rzeczy z `Config.workshop`. `hide` = 1 zdejmuje gwiazdki: nowy kolor, cywil w aucie, do `stars.max`, bez policjanta w pobliżu, napadu, skoku, wyścigu, obławy i aresztu, cooldown `stars.cooldown`. Odmowa nie pobiera opłaty |
| `cnr:nitro:buy` | numerSieciowyAuta:int | alive | warsztat (`CnR.atWorkshop`), kierowca w aucie (`onFoot`), kasa i pełne strzały: pełne odrzuca bez opłaty. Ustawia `Config.nitro.shots` strzałów dla auta i wysyła `cnr:nitro:state` |
| `cnr:nitro:use` | numerSieciowyAuta:int | alive | kierowca w aucie, nie w wyścigu, drifcie ani skoku, ma strzały i minął `Config.nitro.cooldown`; zdejmuje strzał i wysyła `cnr:nitro:start` do wszystkich |
| `cnr:nitro:query` | numerSieciowyAuta:int | - | odczyt: odsyła `cnr:nitro:state` z liczbą strzałów (0 = brak) |
| `cnr:patrol:take` | indeks Config.places, indeks patrol (od 1) | cop, alive | pieszo przy wolnym miejscu czynnego komisariatu, model i poziom w polu car miejsca (przydziela koniec config.lua z Config.serviceCars.cop), wspólny cooldown car. Serwer rezerwuje miejsce na Config.patrol.respawn przed wysłaniem auta |
| `cnr:car:failed` | issue:int, reason: garage_failed \| car_blocked \| garage_busy \| cancelled | konto | klient nie wystawił auta z tego wydania. Serwer wraca do śledzenia poprzedniej ciężarówki (w każdej roli), zapisuje do logu numer gracza, powód i zaokrągloną pozycję (bez nicku i IP), i ponawia do `Config.carCall.retries` razy co `retryDelay`; `cancelled` nie ponawia |
| `cnr:car:failed` | issue:int, reason: garage_failed \| car_blocked \| garage_busy \| cancelled | konto | Klient nie wystawił auta. Serwer przyjmuje odmowę tylko raz dla zapamiętanego numeru wydania i tej samej roli. Przywraca śledzenie poprzedniej ciężarówki, jeśli cywil nadal ją ma. Zapisuje numer gracza, powód, zaokrągloną pozycję i liczbę ponowień. Zasady ponawiania poniżej |
| `cnr:car:parked` | carKey | civ | Potwierdza wcześniejszą zgodę na schowanie. Kończy bieżące wydanie tego auta i zachowuje nowe wezwanie. |
| `cnr:patrol:failed` | - | zalogowany | klient nie postawił auta z ostatniego `cnr:patrol:take`. Serwer zwalnia miejsce, a przerwę skraca do Config.patrol.retry |
| `cnr:car:service` | model z serviceCars albo "best" | alive | policja także na ulicy, bez testu gwiazdek, pozostałe służby w bazie lub dla medyka "hospital", dla mechanika "garage"; cywil tylko na zmianie taksówkowej; cooldown |
| `cnr:weapon:buy` | weaponKey | civ, alive | poziom i kasa; baza lub "guns" bez gwiazdek, albo dzisiejszy handlarz (tylko cywil do market.stars, zniżka). Kolejny zakup według `CnR.weaponOffer` |
| `cnr:weapon:ammo` | weaponKey, issue, ammo | civ, alive | tylko spadek dla własnej broni z aktualnym numerem wydania. Liczby całkowite, issue dodatnie, ammo od zera. Bez wspólnego cooldownu, bo kilka slotów może zgłaszać zużycie jednocześnie |
| `cnr:redzone:info` | "menu" \| "chat" | - | stan ruchomej strefy, czas, odległości i pierwsza trójka; "chat" (/redzone) pisze wiersze, "menu" (otwarcie Rozrywki) odsyła `cnr:ui` `redzones` |
| `cnr:hot` | - | - | /hot podaje czas i premię albo brak zdarzenia |
| `cnr:case` | - | - | /case: promień koła, odległość do jego środka (nie do walizki) i czas, albo brak zdarzenia. Walizkę serwer przyznaje sam z pozycji, klient niczego nie zgłasza |
| `cnr:events` | "menu" \| "chat" | - | co trwa i ile zostało albo za ile następne; "chat" (/events) pisze wiersz, "menu" (otwarcie Rozrywki) odsyła `cnr:ui` `events` |
| `cnr:hill` | - | - | /hill: odległość, własne punkty, czas. Punkty liczy serwer z pozycji |
| `cnr:manhunt` | - | - | /manhunt: przyjęcie zaproszenia w `manhunt.accept` (tylko zaproszony, warunki sprawdzane ponownie), inaczej stan obławy |
| `cnr:blackmarket` | - | - | /blackmarket daje wskazówkę raz na konto i dzień |
| `cnr:job:start` | kind z `Config.jobs` albo `Config.service` | alive | rola, brak zadania, brak gwiazdek. Czat: `/job`, `/blood`, `/witness`, `/taxi` |
| `cnr:patrol` | arrest albo force | cop, alive | wynik lokalnego starcia. Tylko patrol, bez poszukiwanych. Serwer sprawdza drogę z kolejnych pozycji, czas, pieszo na miejscu i przerwę konta. |
| `cnr:job:reach` | - | alive | odległość do celu i minimalny czas, przy `onFoot` w `Config.jobs` także pieszo; dla patrolu i zadań z etapami ignorowane, bo serwer sam sprawdza w tick pozycję, minimalny czas etapu i termin |
| `cnr:job:quit` | - | - | ma zadanie |
| `cnr:smuggle` | - | civ, alive | bez gwiazdek, zadania i napadu, świeża pozycja, przerwa konta (`smuggle.cooldown`) |
| `cnr:race` | - | civ, alive | `/race`: bez zadania i napadu, świeża pozycja; otwarcie: kasa, `race.cooldown`; dołączenie: trwają zapisy, kasa |
| `cnr:mug` | - | civ, alive | pieszo, bez zadania, napadu, wyścigu i fal, `mug.cooldown`, `mug.move` od poprzedniego miejsca |
| `cnr:stash` | - | - | `/stash`: ile znalezionych i odległość do najbliższej skrytki |
| `cnr:drift:start` | - | alive | początek combo: w aucie, świeża pozycja |
| `cnr:drift:stop` | points:int od `drift.minScore` | alive | koniec combo: trwa od `cnr:drift:start`, minimalny czas i droga według serwera; punkty są cięte |
| `cnr:drift:cancel` | - | - | koniec combo bez wyniku (za mało punktów, zderzenie, wyjście z auta). Tylko kasuje `player.drift`, który blokuje nitro i zamówienie auta |
| `cnr:drift:info` | - | - | `/drift`: własny rekord i najlepsi |
| `cnr:meet` | - | - | `/meet` i Rozrywka, trasa lub lista aut i czas rundy |
| `cnr:meet:start` | 1 | alive | lista przy organizatorze |
| `cnr:meet:enter` | klucz auta | alive | `/enter klucz` przy organizatorze, własność z bazy |
| `cnr:meet:vote` | ID gracza | alive | `/vote ID` na zlocie, raz na konto i IP |
| `cnr:club` | - | - | `/club`: godziny albo odległość i trasa do dzisiejszego klubu |
| `cnr:dance` | - | alive | `/dance`: w promieniu `club.radius` od włączonego klubu, pieszo, przerwa `club.dance` |
| `cnr:race:quit` | - | - | `/race quit`: bierze udział |
| `cnr:export:start` | - | civ, alive | wolny, daleko od doków, przerwa po poprzedniej dostawie |
| `cnr:party:invite` | target:int | - | zalogowany, wolne miejsce, cel bez ekipy; zapraszać może tylko lider; bez ekipy powstaje nowa |
| `cnr:party:accept` | - | - | ważne zaproszenie, wolne miejsce |
| `cnr:party:leave` | - | - | ma ekipę |
| `cnr:driving` | bool | guest | zmiana: prowadzi albo nie. Tylko zawęża, kto mógł być kierowcą, sama niczego nie daje |
| `cnr:party:kick` | target:int | - | lider, cel w jego ekipie |
| `cnr:chat` | tekst:string | cooldown `chat.cooldown` | zwykły czat do wszystkich zalogowanych; bez wyciszenia, przycięty jak czat ekipy. Wraca do graczy jako `cnr:chat` (gotowy wiersz z kolorem roli, plakietka: rola albo `admin`) |
| `cnr:party:chat` | tekst:string | cooldown 1000 | ma ekipę; bez `{` i `}` |
| `cnr:gang` | "menu"/"chat"/"top"/"turfs" | - | tylko odczyt: zakładka Gang albo czat (`/gang`, `/gang top`, `/gang turfs`) |
| `cnr:company` | akcja:string, argument:string | - | info, top, create, invite, accept, leave, kick, boss, close, share, deposit, withdraw. Zamknięcie wymaga nazwy, zaproszenie ID, zarządzanie członkiem nicku. |
| `cnr:gang:create` | nazwa:string, tag:string, kolor:string | - | bez gangu i wyciszenia, poprawna i wolna nazwa oraz tag, `gang.cost` w banku; kolor z `gang.colours` |
| `cnr:gang:invite` | target:int | - | oficer lub szef, wolne miejsce, cel zalogowany i bez gangu |
| `cnr:gang:accept` | - | - | ważne zaproszenie, zapraszający nadal w tym gangu, wolne miejsce |
| `cnr:gang:leave` | - | - | ma gang i nie jest szefem |
| `cnr:gang:member` | nick:string, "kick"/"promote"/"demote"/"boss" | - | cel w tym samym gangu i niższej rangi, także poza grą; "kick" oficer lub szef, reszta szef |
| `cnr:gang:bank` | "deposit"/"withdraw", kwota:int > 0 | - | wpłata: tyle na koncie; wypłata: szef i tyle w banku gangu |
| `cnr:gang:disband` | tag:string | - | szef; tag potwierdza zamiar |
| `cnr:gang:chat` | tekst:string | cooldown 1000 | jak czat ekipy, do członków gangu |
| `cnr:place` | akcja (go/next/prev/set/off/list), id:int, heading:num | alive, dev i administrator, wybór na serwerze, set włącza miejsce ze świeżą przyjętą pozycją |
| `cnr:place:ready` | id:int | alive, dev i administrator, jednorazowo po wczytaniu celu przed upływem limitu |
| `cnr:test` | akcja, cel:int (ID gracza), wartość:string (do 240 bajtów, może być ""), heading:num | - | tylko administrator, co 100 ms; `/admin car NAZWA` wywołuje akcję `car` na sobie według klucza z `Config.cars`; każda akcja trafia do server.log z `[TEST]` |
| `cnr:bike` | - | - | /bike lub kafelek Rozrywki, GPS do najbliższego startu |
| `cnr:bike:start` | numer trasy | alive | pieszo przy pierwszej bramce, bez gwiazdek, CnR.free |
| `cnr:bike:run` | - | alive | raz przy starcie po odliczaniu |
| `cnr:bike:finish` | - | alive | czas odbioru, do 3 s na potwierdzenie pozycji, minimum z job.maxSpeed |
| `cnr:bike:cancel` | - | - | brak lub zniszczenie motocykla |
| `cnr:mission` | - | - | `/mission`: trasa do najbliższej strzelaniny |
| `cnr:mission:start` | numer 1..#`missions.spots` | civ, alive | pieszo przy starcie, bez gwiazdek i zajęcia; dołącza jeden partner z ekipy w `missions.gather` |
| `cnr:mission:clear` | - | civ, alive | tylko otwierający; wygrana nie wcześniej niż po `perEnemy` na przeciwnika |
| `cnr:mission:peds` | numery sieciowe w kolejności enemies, 0 dla brakujących | civ, alive | tylko otwierający; serwer podaje je partnerowi |
| `cnr:jump` | - | - | `/jump`: trasa do najbliższego skoku |
| `cnr:jump:start` | numer 1..#`jump.spots` | alive | pieszo przy starcie, bez gwiazdek i zajęcia; serwer dopuszcza teleport w górę |
| `cnr:jump:land` | - | alive | tylko po starcie, między `jump.minTime` a `jump.time`; odległość od celu serwer liczy ze swojej pozycji. Po `jump.time` bez zgłoszenia serwer sam kasuje skok |
| `cnr:atm:found` | x, y, z:num | - | tylko administrator, blisko niego i dalej niż `atm.range` od znanych; pozostałym cicho odmawia |
| `cnr:test:ready` | - | - | tylko administrator, jednorazowo po wczytaniu terenu, przed upływem limitu |
| `cnr:waves` | - | civ, alive | /waves: bez gwiazdek, zadania i napadu, świeża pozycja, przerwa na konto, limit bandytów; koło wokół gracza |
| `cnr:waves:clear` | fala:int | civ, alive | trwa ta fala; tylko przyspiesza koniec, nie wcześniej niż `min` fali |
| `cnr:dev:self` | - | - | tylko przy `Config.dev`; jest ranny |
| `cnr:dev:bots` | poziom:int | civ, alive | tylko Config.dev, /testbots N bez gwiazdek, 0 kończy próbę, wspólne limity |

## 6. Zdarzenia serwer -> klient

| Zdarzenie | Argumenty | Znaczenie |
|---|---|---|
| `cnr:place:update` | id, x, y, z, heading (-1 = brak), disabled | przy wejściu i po zmianie, stałe ID, przerwanie napadów, zadań i zdarzeń w tym miejscu |
| `cnr:place:load`, `cnr:place:go` | id | wczytaj teren, potem przenieś po zgodzie serwera |
| `cnr:place:line` | tekst | wiersz do logu i na czat administratora |
| `cnr:test:load`, `cnr:test:go` | x, y, z[, heading (-1 = brak)] | jak `cnr:place:load` i `cnr:place:go`, dla dowolnego punktu |
| `cnr:test:do` | co (heal/kill/god/free), włącz:bool | tylko z panelu testowego |
| `cnr:say` | tekst, chat:bool, klucz | gotowy komunikat: powiadomienie na ekranie, a przy chat = true czat (rozmowy, pomoc, listy; `CnR.onChat(key)`) |
| `cnr:ui` | name, data:table | dane dla strony, bez zmian (punkt 7) |
| `cnr:mute` | ms | tyle nie wolno pisać na czacie; 0 = już wolno |
| `cnr:state` | role, money, xp, level, stars, loot, rank, rankXp | cały HUD; role = "" przed logowaniem; rank = poziom służby, 0 u cywila |
| `cnr:role` | role, model, look | po zmianie modelu załóż ubrania ("" = brak), potem daj darmową broń roli |
| `cnr:look:saved` | look | potwierdzenie zakupu. Klient cofa podgląd przy wysłaniu, zakłada dopiero potwierdzone ubrania |
| `cnr:levelup` | level, reward | awans: klient sam wylicza z configu, co się odblokowało |
| `cnr:party` | id, name, x, y, z, active | pozycja członka ekipy na mapę; active = false usuwa |
| `cnr:turf` | id, x, y, z, promień, kolor, tryb | teren na mapie; tryb 0 = bez gangu (tylko koło), 1 = członek gangu, teren cudzy albo niczyj (koło, pole i ikona „Do przejęcia”), 2 = własny teren gangu (koło, pole i ikona „Nasz teren”); po wejściu na konto i po każdej zmianie składu gangu; promień 0 usuwa |
| `cnr:turf:timer` | msLeft | odliczanie przejęcia (`timer_turf`); 0 kończy |
| `cnr:wanted` | target, name, stars, visible, x, y, z, bounty, [huntPrize], [colour] | Przy `Config.playerMap` co 2 s o każdym graczu do każdego: colour = kolor znacznika na radarze i dużej mapie (kolor gwiazdek albo `Config.playerColours` roli), nie zmienia `visible`. Bez colour (ranny u medyka, wezwanie u mechanika, ekipa) działają ich własne znaczniki. huntPrize to nagroda za głowę niezależna od kwoty za areszt. Do wszystkich (kolor nicku i poziom nad nim dla widocznych, żywych graczy w zasięgu `Config.wanted.tag.distance`, bez siebie; od `hunt.stars` czerwony napis z nagrodą); visible i pozycja tylko dla policji, a od `hunt.stars` dla każdego; bez świeżej pozycji (`pos.maxAge`) visible = false i zera; stars = 0 bez colour usuwa |
| `cnr:ticket` | msLeft | mandat do zapłaty; 0 = koniec |
| `cnr:bots` | poziom, uzupełnij:bool | tylko do ściganego, 0 usuwa patrol. Serwer odnawia przydział, pozwala uzupełnić straty co 45 s. Brak odnowienia po zerwaniu połączenia usuwa patrol |
| `cnr:waves` | fala, ilu, x, y, z, msLeft | do uczestnika co `waves.renew`: środek koła i fala; ilu = 0 to przerwa, fala = 0 koniec. Cisza przez `waves.expiry` usuwa bandytów. Zapłata tylko za przeżyty czas w kole i przejście `waves.move` m pieszo |
| `cnr:waves:site` | x, y, z, msLeft | do cywilów: miejsce fal ogłoszone przez reżysera, kto wejdzie w `waves.radius`, bierze udział; msLeft = 0 usuwa |
| `cnr:backup` | id, x, y, z | wezwanie wsparcia na mapie przez `Config.radio.duration` |
| `cnr:alarm` | placeId, active | napad trwa albo się skończył |
| `cnr:rob` | placeId, msLeft, id napadu, ms do obrony, zabity | obrona lokalna, -1 bez broni, msLeft = 0 kończy (tylko dwa pierwsze argumenty) |
| `cnr:clerk:down` | id napadu | usuń obrońcę u wszystkich uczestników do końca napadu |
| `cnr:loot:route` | - | gwiazdki zniknęły, a gracz ma łup: trasa do najbliższego bankomatu, banku lub bazy |
| `cnr:escape` | msLeft | tyle ukrywania się do spadku gwiazdki (`wanted.decayTime`). Zaczyna się od nowa po każdej gwiazdce i przestępstwie. 0 = przerwane: policjant w `police.chaseDistance`, trafienie przez policjanta, miejsce przestępstwa w `wanted.decayDistance`, napad, ranny albo stara pozycja |
| `cnr:arrest` | otherId, msLeft | do obu stron; 0 = koniec lub przerwanie |
| `cnr:jailed` | x, y, z, heading | postaw w Config.jail i od razu oddaj sterowanie |
| `cnr:med:call` | target, name, x, y, z, active | wezwanie: dodaj albo usuń |
| `cnr:med:revived` | - | wstań w miejscu |
| `cnr:med:wait` | msLeft, name | medyk jest obok: czekaj, a po msLeft możesz wybrać szpital |
| `cnr:med:hospital` | x, y, z, heading | odródź się w szpitalu |
| `cnr:med:fall` | - | `/respawn` zdrowego gracza: gra go zabija, dalej zwykła śmierć i szpital |
| `cnr:mech:calls` | lista {id, x, y, z, called} | do mechanika, co 2 s i po zmianie, zawsze cała: wezwania (called, znacznik na mapie) i uszkodzone auta do `mech.nearDistance` |
| `cnr:mech:fix` | rozkaz | do właściciela: napraw auto, jeśli to nadal to zgłoszone, i odpowiedz `cnr:mech:fixed` z tym numerem |
| `cnr:patrol:empty` | indeks Config.places, maska pustych miejsc | bit i−1 oznacza zabrane auto. Stan początkowy i zmiany dla policjantów oraz graczy w zasięgu Config.patrol.sync. Klient stawia zamknięte lokalne auta tylko przy wolnym obrysie. NIESPRAWDZONE w grze |
| `cnr:car:wait` | ms | timer car, zero kończy |
| `cnr:car:spawn` | model, colour, key, colour2?, gloss?, livery?, extras?, health?, issue?, station?, bay? | Przy station i bay użyj pozycji i kierunku Config.places[station].patrol[bay]. W pozostałych przypadkach obowiązuje zwykły wybór miejsca. Klucz prywatnego auta albo pusty tekst dla służbowego. Postaw auto na najbliższej drodze, a w bazie na wolnym miejscu z `Config.parking`; gdy parking bazy zajęty, spróbuj węzłów ulicy. Najpierw utwórz nowe auto i ustaw je na ziemi. Dopiero wtedy usuń poprzednie. Jeśli sprawne auto nie znika, wycofaj nowe i zgłoś `garage_busy`. Wrak, który nie znika, oddaj grze i zachowaj nowe auto. Przy colour = -1 zostaw fabryczny, przy colour2 = -1 daj drugi kolor taki jak pierwszy, pozostałe -1 = bez zmian. extras: bit i-1 = dodatek i. health = zapisany stan prywatnego auta (`-1` = pełny; zniszczone zwykłe auto dostaje `Config.carHealth.limp`), ustawiany na karoserii i silniku. Postawione auto potwierdź `cnr:car:ready` |
| `cnr:car:spawn` | model, colour, key, colour2?, gloss?, livery?, extras?, health?, issue?, station?, bay? | Przy station i bay użyj pozycji i kierunku Config.places[station].patrol[bay]. W pozostałych przypadkach obowiązuje zwykły wybór miejsca. Klucz prywatnego auta albo pusty tekst dla służbowego. Postaw auto na najbliższej drodze, a w bazie na wolnym miejscu z `Config.parking`; gdy parking bazy zajęty, spróbuj węzłów ulicy. Najpierw utwórz nowe auto i ustaw je na ziemi. Dopiero wtedy usuń poprzednie. Jeśli sprawne auto nie znika, wycofaj nowe i zgłoś `garage_busy`. Wrak, który nie znika, oddaj grze i zachowaj nowe auto. Przy colour = -1 zostaw fabryczny, przy colour2 = -1 daj drugi kolor taki jak pierwszy, pozostałe -1 = bez zmian. extras: bit i-1 = dodatek i |
| `cnr:car:paint` | colour, colour2, gloss, livery, extras | opłacony wygląd auta z ostatniego zamówienia; -1 = bez zmian |
| `cnr:nitro:state` | numerSieciowyAuta, strzały | znana liczba strzałów auta (0 = brak) |
| `cnr:nitro:start` | numerSieciowyAuta, pozostałeStrzały | do wszystkich: płomień z wydechu, kierowca przyspiesza auto przez `Config.nitro.burst` ms |
| `cnr:car:park` | key | schowaj zgodne prywatne auto, jeśli jest puste i do 12 m od gracza przy garażu |
| `cnr:car:sold` | key | anuluj ładowanie albo usuń puste sprzedane auto. Zajęte oddaj grze |
| `cnr:goods:give` | goodsKey | dodaj zdrowie, pancerz albo napraw i umyj auto (używane, a pieszo to, którym gracz przyjechał do warsztatu). Po naprawie odpowiedz `cnr:car:repaired` |
| `cnr:weapon:give` | weaponId, ammo, issue?, count? | liczba docelowa. Tylko prywatna broń cywila ma numer wydania. Broń służbowa, redzone i admin są poza rozliczeniem |
| `cnr:vest` | armour | kamizelka służbowa: dopełnia do tej wartości, 0 zdejmuje |
| `cnr:kit:start` | issue, ms | timer kit: naprawa zestawem trwa |
| `cnr:kit:cancel` | issue | przerwanie bez zużycia sztuki; timer kit zero |
| `cnr:kit:done` | issue, health | ustaw `Game.SetCarHealth` i `Game.SetEngineHealth` na health (skonfigurowane `kitHealth`, np. 600), bez `FixCar` |
| `cnr:job` | kind, x, y, z, [msLeft] | cel zadania, dla vault, delivery, blooddrop, pickup, truck i smuggle także czas etapu, kind = "" usuwa |
| `cnr:bike:route` | numer | GPS do toru |
| `cnr:bike:go` | numer | Sanchez, odliczanie, lokalne przeszkody i timery gold, silver, bronze |
| `cnr:bike:stop` | - | sprzątanie po zakończeniu lub przerwaniu próby |
| `cnr:mission:alarm` | numer, active | do policji: strzelanina trwa albo się skończyła |
| `cnr:mission:route` | numer | trasa do startu strzelaniny |
| `cnr:mission:go` | numer, miejsce 1-2, ID partnera albo 0, msLeft | początek; miejsce 1 prowadzi przeciwników |
| `cnr:mission:peds` | numery po przecinku | partner przypisuje kropki i pokoje według indeksu w enemies |
| `cnr:mission:end` | numer, wyjście:bool | koniec; true = przeniesienie z wnętrza na start |
| `cnr:jump:route` | numer | trasa do startu skoku |
| `cnr:jump:go` | numer | przeniesienie nad start i znacznik celu |
| `cnr:atms` | lista {x, y, z} | bankomaty do dopisania obok miejsc `point` z configu: całość przy wejściu, potem po jednym |
| `cnr:drop` | x, y, z, active | własna gotówka w miejscu śmierci; active = false usuwa znacznik |
| `cnr:atms` | lista {x, y, z} | bankomaty do dopisania: całość przy wejściu, potem po jednym |
| `cnr:drop` | x, y, z, active, cash, msLeft | własna gotówka w miejscu śmierci (w każdej roli, także po powrocie do gry); active = false usuwa znacznik i licznik |
| `cnr:stash` | x, y, z, near | skrytka w pobliżu; near = false usuwa znacznik |
| `cnr:meet:route` | ID | trasa do organizatora z Config.scenery.meet.people[1] |
| `cnr:club` | x, y, z, active | znacznik i trasa do dzisiejszego klubu; active = false usuwa |
| `cnr:dance` | - | zatańcz przez `club.dance` ms |
| `cnr:export` | model | poszukiwane auto, tylko dla cywilów |
| `cnr:race` | kind, x, y, z, msLeft | cel wyścigu: "start", "cp" albo "finish" i czas etapu; "" usuwa |
| `cnr:redzone` | x, y, z, radius, msLeft, inside | co `redzone.broadcast` i przy wejściu lub wyjściu; koło na radarze, w środku odliczanie; msLeft = 0 kończy |
| `cnr:event` | kind, x, y, z, msLeft, radius | bank, convoy, hot (środek koła o promieniu event.hotRadius) case (radius > 0: koło z przesuniętym środkiem i z = 0; radius = 0: dokładny punkt), hill i battle (znacznik i koło na ziemi o promieniu radius) lub manhunt (pozycja uciekającego co `manhunt.update`, bez koła); hill, battle i manhunt mają odliczanie `timer_<kind>`; msLeft = 0 kończy. `event_end` mówi serwer i tylko, gdy bank, konwój, gorąca dzielnica albo walizka wygasną bez zwycięzcy; powiadomienie `event_<kind>` nie dotyczy obławy (ogłasza ją `manhunt_start`) |
| `cnr:market` | placeId | tylko w pobliżu pokaż handlarza bez znacznika; 0 usuwa. /weapons pokazuje ceny, /weapon kupuje |

## 7. Strona GUI

Jedna przezroczysta strona na cały ekran: HUD i menu. Klient woła `WebUI.CallEvent(page, "cnr", { name, data })`, a strona subskrybuje **jedno** zdarzenie: `Events.Subscribe("cnr", (name, data) => ...)`. Strona odpowiada `Events.Call("cnr:ui:page", [name, ...])`.
Pusta tabela Lua może przyjść jako `{}`, `[]` albo `null`; strona ma to znieść wszędzie, gdzie jest lista. Każde dane mogą przyjść wiele razy i w dowolnej kolejności. Nicki graczy to obcy tekst: tylko `textContent`, nigdy `innerHTML`.

| name | data | Kto wysyła |
|---|---|---|
| `texts` | {lang, list = {klucz: tekst}}; w tekstach `%s` i `%d` po kolei, `%%` = %, `{RRGGBB}` = kolor dalszej części | ui.lua |
| `catalog` | {cars, weapons, goods: [{key, kind, price, level, group?, episode?, places?: {typ: true}}], starterCars, carGroups, skins: {civ, cop, med: [{id, model, price, level}]}, colours: [[numer, "RRGGBB"]], sell, slots: {base, every}, maxLevel, maxStars, partySize, passwordMin, passwordMax, menuKey, useKey} | ui.lua |
| `account` | {name, exists, access: czy rejestracja wymaga hasła serwera} | serwer data |
| `catalog` | {cars, weapons, goods: [{key, kind, price, level, group?, episode?, places?: {typ: true}}], starterCars, carGroups, skins: {civ, cop, med: [{id, model, price, level}]}, colours: [[numer, "RRGGBB"]], sell, slots: {base, every}, maxLevel, maxStars, partySize, passwordMin, passwordMax, menuKey, useKey, padMenuKey, tasksKey, wheelKey, medkitLimit, medkitKey, vestKey, bindable} (nazwy klawiszy z configu; bindable = lista nazw dozwolonych klawiszy z `Config.bindable`, medkitKey i vestKey = aktualne nazwy) | ui.lua |
| `catalog` | {cars, weapons, goods: [{key, kind, price, level, group?, episode?, places?: {typ: true}}], starterCars, carGroups, skins: {civ, cop, med, mech: [{id, model, price, level}]}, colours: [[numer, "RRGGBB"]], sell, slots: {base, every}, maxLevel, maxStars, partySize, passwordMin, passwordMax, menuKey, useKey} | ui.lua |
| `catalog` | {cars, weapons, goods: [{key, kind, price, level, group?, episode?, places?: {typ: true}}], starterCars, carGroups, skins: {civ, cop, med: [{id, model, price, level}]}, colours: [[numer, "RRGGBB"]], sell, slots: {base, every}, maxLevel, maxStars, partySize, gang: {cost, size, nameMax, colours: [{key, hex}], bonus, hold, pay, payMinutes}, passwordMin, passwordMax, menuKey, useKey} | ui.lua |
| `account` | {name, exists} | serwer data |
| `state` | {role, money, cash, xp, level, stars, levelXp, nextXp, rank?, rankXp?, rankLevelXp?, rankNextXp?}; pierwszy `state` = zalogowany; pola rank tylko w służbie | ui.lua |
| `achievements` | {tasks: [{key, tier, progress, goal, money, xp}], top: [{key, rows: [{name, score}]}]} najbliższy lub ostatni próg i pierwsza piątka tygodnia przy otwarciu zakładki | serwer achievements |
| `events` | {kind, ms, hour, bonus, record?: {name, time}, drift?: {best, top: [{name, score}]}} = trwa i tyle zostało; bez kind: za ms następne; hour i bonus (%) = godzina zdarzeń; record = rekord najbliższej trasy wyścigu, puste name = brak; przy otwarciu Rozrywki | serwer director |
| `vests` | {list: {light?, heavy?}}: ile kamizelek w ekwipunku; po wejściu, zakupie i założeniu | serwer data, shop |
| `kits` | {list: {repairkit?, medkit?}}: ile zestawów naprawczych i apteczek w ekwipunku; po wejściu, zakupie i użyciu | serwer data, shop |
| `redzones` | {ms?, closing?, metres?, always: [{key, metres}], top: [{name, kills}]}; bez ms ruchoma zamknięta, metres "?" bez pozycji; przy otwarciu Rozrywki | serwer redzone |
| `garage` | {active?: klucz auta} po zmianie aktywnego prywatnego pojazdu. Przycisk `garage` przełącza GPS, `park` prosi o schowanie | klient work |
| `workshop` | {car: klucz albo "-", look: [kolor, drugi, połysk, malowanie, dodatki], liveries, extras: [numery]}; {} = brak auta. Strona woła `workshop` z "open", "off", "look" i pięcioma liczbami (podgląd, -1 = bez zmian) albo "buy" i 0/1 (zgubienie policji) | klient workshop |
| `nitro` | {shots, max, key} dla auta z nitro; {} = schowaj. Strona woła lokalne `nitro` (kupno w warsztacie) | klient nitro |
| `cars` | {list: [{key, colour, health, insurance?}], slots, starter?: klucz odebranego auta}; health = stan w procentach (0-100), insurance = opłata ubezpieczalni tylko dla zniszczonego zwykłego auta | serwer data |
| `skin` | {role, id} obecny strój | serwer data |
| `look` | {price, parts: [{id, drawable, texture, options: [{id, count}]}]} tylko części z wyborem, count = liczba tekstur | klient data |
| `ammo` | mapa klucz broni → {count, price, market, reason?} z liczbą dokupowanych sztuk, cenami zwykłą i u handlarza oraz ewentualnym kluczem odmowy | klient data |
| `inventory` | {armour, weapons: [{key, ammo, held}]}; strona woła `inventory` przy otwarciu zakładki Ekwipunek i `hold` z kluczem broni (klient sprawdza posiadanie, woła `SetCurrentCharWeapon` i odsyła stan) | klient ui |
| `daily` | {day: {key, bonus}, left: sekundy do północy, streak, tasks: [{key, progress, goal, money, xp}], all: {money, xp, done}, first?: {tasks, money, xp}} (first = pierwsze kroki, dopóki nieskończone) | serwer progress |
| `party` | {me: id, leader: id, members: [{id, name, role, level, stars, dead, distance}]}; bez ekipy {} | serwer party |
| `gang` | {name, tag, colour: "RRGGBB", bank, xp, level, levelXp, nextXp (0 = najwyższy), rank, members: [{name, rank, online}]}; bez gangu {} | serwer gang |
| `gangs` | {top: [{name, tag, colour, level, members, turfs}], turfs: [{id, name?, tag?, colour?}]} przy otwarciu zakładki | serwer gang |
| `ganginvite` | {from, name, tag, ms}; {} = koniec | serwer gang |
| `invite` | {id, name, ms}; {} = koniec | serwer party |
| `board` | {on: bool} = tabela graczy, dopóki trzymany jest `Config.keys.board` | ui.lua |
| `wheel` | {on: true, weapons: [{key, ammo, held}]} = koło broni pod TAB; {release: true} = strona ma wybrać broń pod kursorem; {} = koniec | klient wheel |
| `players` | [{id, name, role, level, party: bool, gang: bool, tag?, stars, kills, deaths, runs, ping}] wszyscy zalogowani, co 5 s | serwer party |
| `admin` | {players: [{id, name, guest, muted}], bans: [{name, reason, left: sekundy, 0 = na zawsze}]} tylko do administratorów, co 5 s; odsłania zakładkę Admin | serwer admin |
| `wanted` | [{id, name, stars, colour: "RRGGBB", text, distance?, bounty?, huntPrize?, tracked}] | police.lua |
| `job` | {kind, text} albo {} | work.lua |
| `race` | {place, of, cp, cps, ms} = miejsce, liczba na starcie, zaliczone punkty z metą i czas od startu; tylko przy zmianie; {} = koniec | serwer race |
| `drift` | {points, mult, left, link} = trwające combo; left z link ms do jego końca; {} = koniec | drift.lua |
| `driftEnd` | {score, money, xp, note?, best} = wynik po cięciu, na 5 s; note = "wait" albo "limit", gdy bez nagrody; best = własny rekord | serwer drift |
| `export` | {model, reward} | work.lua |
| `open` | {menu, pad}; {} = zamknij; pad = gracz używa pada, więc podpowiedzi pokazują jego przyciski | ui.lua |
| `pad` | {key} = naciśnięty przycisk pada jako nazwa klawisza (`Config.pad.keys`); strona obsługuje go tak jak klawiaturę | ui.lua |
| `prompt` | {text, key, pad}; bez text = schowaj; pad = gracz używa pada, więc klawisze na HUD pokazują jego przyciski | ui.lua |
| `tasks` | {} = schowaj albo pokaż panel zadań (klawisz `Config.keys.tasks`, `/tasks`); strona pomija to, gdy panelu i tak nie byłoby widać | ui.lua |
| `timer` | {key, ms}; tekst = `timer_<key>`; ms = 0 kończy. key: rob, arrest, ticket, vault, delivery, blooddrop, pickup, truck, smuggle, waves, redzone, race, hill, battle, manhunt, chain, mug | ui.lua |
| `prompt` | {text, key}; bez text = schowaj | ui.lua |
| `timer` | {key, ms}; tekst = `timer_<key>`; ms = 0 kończy. key: rob, arrest, ticket, vault, delivery, blooddrop, pickup, truck, smuggle, waves, redzone, race, hill, battle, manhunt, chain, mug, drift | ui.lua |
| `prompt` | {text, key}; bez text = schowaj | ui.lua |
| `timer` | {key, ms}; tekst = `timer_<key>`; ms = 0 kończy. key: rob, arrest, ticket, vault, delivery, blooddrop, pickup, truck, smuggle, waves, redzone, race, hill, battle, manhunt, chain, mug, escape | ui.lua |
| `prompt` | {text, key}; bez text = schowaj | ui.lua |
| `timer` | {key, ms}; tekst = `timer_<key>`; ms = 0 kończy. key: rob, arrest, ticket, vault, delivery, blooddrop, pickup, truck, smuggle, waves, redzone, race, hill, battle, manhunt, chain, mug, turf, car | ui.lua |
| `rob` | {cash} = łup z trwającego napadu; {} = koniec | serwer police |
| `drop` | {cash, ms, total, distance} = gotówka po śmierci: ile, ile zostało, z ilu i jak daleko; {} = koniec | freeroam.lua |
| `dead` | {text, ms} = nakładka rannego z odliczaniem (ms może nie być); {} = koniec | medic.lua |
| `command` | {text} komenda do użycia w tym miejscu, na dole ekranu; bez tekstu znika | npc.lua |
| `toast` | {text, key} ikonę wybiera początek klucza (`TOPICS` w ui/base.js), kolor kafelka pierwszy kod w tekście; powiadomienie na ekranie i w menu, z kodami `{RRGGBB}`; kilka naraz układa się w stos, a powtórka i kolejna liczba odliczania (`3...`) zastępują starą | main.lua |
| `levelup` | {level, reward, new: [{key, kind}]}; kind: car, weapon, goods, skin | ui.lua |

Ze strony: `["send", zdarzenie, argumenty...]` = zdarzenie do serwera z punktu 5, `["close"]`, `["lang", "pl"|"en"]`, `["preview", carKey, colour]` i `["preview"]` = pokaż lub schowaj auto w salonie. `["keys", medkit, vest]` = wybór klawiszy z Ustawień przy starcie (po katalogu) i po zmianie; klient odrzuca nazwy spoza `Config.bindable` i równe nazwy.
Ze strony: `["wheel", key]` = wybór broni z koła pod TAB (pusty tekst = bez wyboru, tylko zamknij). Koło otwiera i zamyka `client/wheel.lua` przez ten sam fokus strony HUD co menu (`CnR.focusPage`), bez ustawiania `CnR.menu`. Fokus wraca do gry po puszczeniu TAB, utracie fokusu strony, śmierci, areszcie, wejściu do auta, zatrzymaniu zasobu i po 10 s.

Ze strony: `["look", "drawable"|"texture", część, krok]` (krok ±1), `["look", "save"|"cancel"]`. Komendy: `/look C D T`, `/look save`. Przy zamknięciu menu klient woła `CnR.cancelLook()`.

Lokalnie: `["camera", akcja, wartość?]` na kartach outfits i look w base, clothes i police. Akcje: outfits (cała postać), look (numer części opcjonalny), left/right, in/out, drag (przesunięcie w pikselach), off. Z czatu `/camera outfits|look [część]|left|right|in|out|off`. Jedna kamera z salonem, bez zmiany modelu. Koniec po utracie fokusu, obrażeniach, śmierci, areszcie, wejściu do auta lub zdobyciu gwiazdek.

WebUI wysyła lokalne `["track", id]` do klienta policji. GPS przełącza się na istniejącym znaczniku. Działa tylko dla policjanta z widocznym celem. Znika przy utracie widoczności, przedawnieniu celu lub zmianie roli. Odległość jest w metrach, a `huntPrize` to publiczna nagroda od pięciu gwiazdek, a `bounty` to podstawowa kwota za areszt przed premiami i limitami. Serwer przesyła 0 dla osób bez uprawnień, pozycji lub podstaw do aresztu. Rozliczenie pozostaje na serwerze.

WebUI trzyma rozmiar, kontrast tła, szczegółowość HUD i widoczność panelu zadań w `localStorage` pod kluczem `cnr.hud`, jeśli klient pozwala na zapis. Przy braku dostępu działają w pamięci strony. Wybór klawiszy apteczki i kamizelki jest pod kluczem `cnr.keys` jako `{medkit: "J", vest: "K"}`; zapis i odczyt sprawdzają tylko dozwolone nazwy i różność, inaczej wracają domyślne. Pasek na dole ekranu pokazuje aktualne klawisze i liczby sztuk (także ×0) i zawija się do drugiego wiersza przy wąskim ekranie. Klawisze można zmienić w M → Ustawienia (Esc albo Backspace anuluje, klawisz zajęty przez drugą rzecz zamienia się miejscami, niedozwolony pokazuje listę dozwolonych i nadal czeka).

Przy zablokowanej broni i autach menu pokazuje brakujące XP z progów `state` i źródła XP. Odmowa zakupu na czacie podaje różnicę między `CnR.xpFor(level)` a XP konta.

Panel zadań na HUD bierze dane z `daily`: `first`, dopóki nieskończone, potem `tasks` z nagrodą `all`. Nie ma go, gdy wszystko zrobione, menu jest otwarte, trwa wyścig, napad lub odliczanie, gracz jest ranny albo HUD jest minimalny. Gdy brakuje miejsca pod portfelem, ekipą i powiadomieniami, zostaje samo bieżące zadanie, a potem panel i klawisze znikają na ten czas.

`main` zaczyna od listy działów na środku ekranu (góra i dół o jeden, cyfry 1–9 otwierają dział), a Moje auta to tabela na środku. Reszta menu stoi przy lewej krawędzi, pozostałe menu od pierwszej zakładki. Otwarte menu jest nad czatem (`WebUI.SetZIndex`). Fokus strony nie blokuje pada, więc krzyżak przy otwartym menu działa też w grze. Nie wołać `SetPlayerControlForTextChat`: w 0.2 po zamknięciu menu gracz zostawał bez sterowania.

Menu (`open.menu`) i zakładki: `login`; `main` (profil z poziomem i odblokowaniami, wyzwania dnia, praca, rozrywka (na górze co trwa, na dole redzone z odległościami i pierwszą trójką; dane tylko przy otwarciu zakładki, przez `cnr:events` i `cnr:redzone:info` z "menu"; przyciski wysyłają te same zdarzenia co komendy: `cnr:race`, `cnr:race:quit`, `cnr:waves`, `cnr:hill`, `cnr:manhunt`, `cnr:stash`, `cnr:club`, `cnr:meet`, `cnr:case`, `cnr:blackmarket`), auta, ekipa, poszukiwani, ustawienia ze zmianą hasła i pomoc, dla administratora także Admin); `base` (rola, auta, moje auta, broń, stroje, ubrania (`look`), bank); `dealer` (auta, moje auta); `guns` (broń, zakupy); `clothes` (stroje, ubrania (`look`)); `bank`; `food`, `shop`, `bar`, `club`, `hospital`, `police`, `garage` (zakupy; `garage` także moje auta; `police` i `hospital` także auto służbowe, a `police` też rola, stroje i broń służbowa; `club` także taniec, `cnr:dance`); `market` (broń u handlarza z czarnego rynku). W bazie są też zakupy, w menu `bank` skok na sejf, a u policjanta w Poszukiwanych wezwanie wsparcia.
Menu (`open.menu`) i zakładki: `login`; `main` (profil z poziomem i odblokowaniami, wyzwania dnia, praca, rozrywka (na górze co trwa, na dole redzone z odległościami i pierwszą trójką; dane tylko przy otwarciu zakładki, przez `cnr:events` i `cnr:redzone:info` z "menu"; przyciski wysyłają te same zdarzenia co komendy: `cnr:race`, `cnr:race:quit`, `cnr:waves`, `cnr:hill`, `cnr:manhunt`, `cnr:stash`, `cnr:case`, `cnr:blackmarket`), auta, ekipa, poszukiwani, ustawienia ze zmianą hasła i pomoc, dla administratora także Admin); `base` (rola, auta, moje auta, broń, stroje, ubrania (`look`), bank); `dealer` (auta, moje auta); `guns` (broń, zakupy); `clothes` (stroje, ubrania (`look`)); `bank`; `food`, `shop`, `bar`, `club`, `hospital`, `police`, `garage` (zakupy; `garage` zamiast nich warsztat z naprawą, a także moje auta; `police` i `hospital` także auto służbowe, a `police` też rola, stroje i broń służbowa); `market` (broń u handlarza z czarnego rynku). W bazie są też zakupy, w menu `bank` skok na sejf, a u policjanta w Poszukiwanych wezwanie wsparcia.
Nazwy: auto = `item_<key>`, broń i zakupy = `item_<key>`, strój = `skin_<MODEL>`, rola = `role_<rola>`, wyzwanie = `daily_<key>`, bonus dnia = `day_<key>`, miejsce = `place_<typ>`.

## 8. Baza (SQLite, `cnr.db`)

```sql
CREATE TABLE IF NOT EXISTS truck_stats (
  account_id INTEGER PRIMARY KEY, runs INTEGER, metres INTEGER, earned INTEGER, best INTEGER
);
CREATE TABLE IF NOT EXISTS owed (account_id INTEGER PRIMARY KEY, amount INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS atms (
  id INTEGER PRIMARY KEY AUTOINCREMENT, x REAL NOT NULL, y REAL NOT NULL, z REAL NOT NULL
);
CREATE TABLE IF NOT EXISTS place_fixes (
  id INTEGER PRIMARY KEY, x REAL NOT NULL, y REAL NOT NULL, z REAL NOT NULL,
  heading REAL NOT NULL, disabled INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS accounts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE COLLATE NOCASE,
  rockstar_id TEXT NOT NULL,
  salt TEXT NOT NULL, hash TEXT NOT NULL,
  money INTEGER NOT NULL CHECK (money >= 0),
  xp INTEGER NOT NULL DEFAULT 0,
  stars INTEGER NOT NULL DEFAULT 0, bounty INTEGER NOT NULL DEFAULT 0,
  cash INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL, seen_at INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS login_keys ( -- zmiana hasła i ban kasują wiersze konta (triggery)
  id INTEGER PRIMARY KEY, account_id INTEGER NOT NULL,
  digest TEXT NOT NULL UNIQUE, expires INTEGER NOT NULL -- digest = sha256(klucz|IP)
);
CREATE TABLE IF NOT EXISTS bans (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL COLLATE NOCASE,
  account_id INTEGER NOT NULL, rockstar_id TEXT NOT NULL, -- 0 i '' = nie dotyczy
  until INTEGER NOT NULL,                                 -- 0 = na zawsze
  reason TEXT NOT NULL, admin TEXT NOT NULL, created_at INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS vests (
  account_id INTEGER NOT NULL, vest TEXT NOT NULL, count INTEGER NOT NULL,
  PRIMARY KEY (account_id, vest)
);
CREATE TABLE IF NOT EXISTS kits (
  account_id INTEGER NOT NULL, kit TEXT NOT NULL, count INTEGER NOT NULL,
  PRIMARY KEY (account_id, kit)
);
CREATE TABLE IF NOT EXISTS starter_cars (
  account_id INTEGER PRIMARY KEY,
  car_key TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS cars (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL,
  car_key TEXT NOT NULL,
  colour INTEGER NOT NULL DEFAULT 0,
  -- z warsztatu; -1 = fabryczne, a colour2 wtedy = colour
  colour2 INTEGER NOT NULL DEFAULT -1, gloss INTEGER NOT NULL DEFAULT -1,
  livery INTEGER NOT NULL DEFAULT -1, extras INTEGER NOT NULL DEFAULT -1, health INTEGER NOT NULL DEFAULT -1, -- -1 = pełny (także auto sprzed zapisu), 0 = wrak; wspólne dla karoserii i silnika
  UNIQUE (account_id, car_key)
);
CREATE TABLE IF NOT EXISTS looks (
  account_id INTEGER NOT NULL, skin INTEGER NOT NULL, parts TEXT NOT NULL,
  PRIMARY KEY (account_id, skin)
);
CREATE TABLE IF NOT EXISTS weapons (        -- kupiona broń
  account_id INTEGER NOT NULL, weapon TEXT NOT NULL, ammo INTEGER,
  PRIMARY KEY (account_id, weapon)
);
CREATE TABLE IF NOT EXISTS role_xp (        -- XP służby, osobno dla policjanta, medyka i mechanika
  account_id INTEGER NOT NULL, role TEXT NOT NULL, xp INTEGER NOT NULL,
  PRIMARY KEY (account_id, role)
)
CREATE TABLE IF NOT EXISTS skins (          -- ostatni strój dla każdej roli
  account_id INTEGER NOT NULL, role TEXT NOT NULL, skin INTEGER NOT NULL,
  PRIMARY KEY (account_id, role)
);
CREATE TABLE IF NOT EXISTS achievements (
  account_id INTEGER NOT NULL, key TEXT NOT NULL, progress INTEGER NOT NULL,
  PRIMARY KEY (account_id, key)
);
CREATE TABLE IF NOT EXISTS weekly (
  week INTEGER NOT NULL, key TEXT NOT NULL, account_id INTEGER NOT NULL, score INTEGER NOT NULL,
  PRIMARY KEY (week, key, account_id)
);
CREATE TABLE IF NOT EXISTS gangs (
  id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE COLLATE NOCASE, tag TEXT NOT NULL UNIQUE COLLATE NOCASE,
  colour TEXT NOT NULL, bank INTEGER NOT NULL DEFAULT 0 CHECK (bank >= 0), xp INTEGER NOT NULL DEFAULT 0, created INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS gang_members (   -- rank: 3 szef, 2 oficer, 1 członek
  account_id INTEGER PRIMARY KEY, gang_id INTEGER NOT NULL, rank INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS turfs (place INTEGER PRIMARY KEY, gang_id INTEGER NOT NULL, since INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS race_records (   -- track = numery miejsc trasy i jej długość albo bike:N
  track TEXT PRIMARY KEY, account_id INTEGER NOT NULL, ms INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS drift_records (  -- najlepsze combo konta
  account_id INTEGER PRIMARY KEY, score INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS daily (          -- key = wyzwanie, a "all" = komplet; day 0 = pierwsze kroki
  account_id INTEGER NOT NULL, day INTEGER NOT NULL, key TEXT NOT NULL,
  progress INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (account_id, day, key)
);
```

Przy starcie i po zmianie lokalnej daty serwer tworzy `cnr-YYYY-MM-DD.db`. Nie nadpisuje ani nie usuwa kopii. Błąd trafia do konsoli.

Przy odbiorze serwer zapisuje w jednej transakcji wpis w `starter_cars` i zwykłe auto w `cars`. Błąd cofa oba zapisy. Sprzedaż blokują obsługa zdarzenia i warunek DELETE. Przypomnienie przychodzi przy każdym wejściu, aż gracz odbierze auto.

Baza z pierwszej paczki nie ma kolumny `cars.colour`, a starsze od warsztatu nie mają `colour2`, `gloss`, `livery` i `extras`; data.lua dodaje brakujące przy starcie, a dotychczasowe wiersze zostają bez zmian. Kolumna `health` jest dodawana z wartością -1, więc istniejące auta są sprawne; stan zapisują wszystkie prywatne auta cywila (uszkodzenie silnika idzie za ogólnym stanem jako mniejsza wartość).

Poziom wynika z XP. Gwiazdki, bounty i gotówka z ręki (`cash`) zapisują się przy wyjściu, więc rozłączenie nie jest ucieczką. Po wejściu `cash` w bazie jest zerowane: awaria serwera może zabrać gotówkę z ręki, ale jej nie podwoi. Pieniądze w banku zapisują się od razu.

### Zapas cywila od 0.7.10

Migracja sprawdza `pragma_table_info`, dodaje brakującą kolumnę `weapons.ammo` i zastępuje NULL jednym kompletem znanej broni. Zero pozostaje zerem. Serwer trzyma stan w `player.guns` także podczas służby. Zakup i przebranie nadają nowy numer wydania, więc starszy raport nie nadpisze zakupu. Zapisywane są tylko zmiany, co 30 s oraz przy wyjściu i zatrzymaniu zasobu.

Klient sprawdza zużycie co 2 s (`Config.ammo.report` w ms), także przed zakupem, zmianą roli, stroju i wymianą broni w slocie. Wysyła tylko spadki. Przy śmierci lub zerwaniu połączenia może brakować ostatniego interwału. Serwer nie widzi strzałów i nie wykryje przemilczanego zużycia.

NIESPRAWDZONE w grze. Podczas zmiany modelu i odrodzenia odczyt jest wstrzymany. Po wydaniu modelu klient sprawdza żywą postać, `HasCharGotWeapon` i identyfikator z `GetCharWeaponInSlot`. Brak broni nie oznacza zera. Ekwipunek i koło pozwalają ponownie wydać wypartą broń z jej własnym zapasem przez `SetCharAmmo`. Misje uzbrajają NPC.

## 9. Zaufanie i konto

- **Konto = nick + hasło** (`/register`, `/login`). Rockstar ID służy też do banów. Klient może podać cudzy identyfikator, dlatego nie potwierdza on tożsamości. Nick zna sam serwer (`Player.GetName`), a bez hasła nikt nie wejdzie na cudze konto.
- **Klucz komputera:** po logowaniu z zaznaczonym „Zapamiętaj mnie” serwer losuje 256 bitów (`cnr_auth.py`, ścieżka `/token`), a strona trzyma klucz w `localStorage`. W bazie jest tylko sha256(klucz\|IP), więc klucz wykradziony na inny adres nie działa. Każde użycie wymienia klucz. Ważny `account.keyDays` dni, najwyżej `account.keyLimit` na konto. Administrator zawsze podaje hasło.
- Publiczny serwer używa Argon2id z lokalnego procesu [cnr_auth.py](WDROZENIE.md). Starszy zapis SHA-256 × `hashRounds` migruje po poprawnym logowaniu. Pole `player.authPending` wiąże odpowiedź z sesją i limitem czasu. 5 błędnych haseł blokuje adres IP, nie konto, więc nikt nie zablokuje cudzego konta.
- Hasło idzie przez sieć tak, jak wszystkie zdarzenia HappinessMP, a dokumentacja nie obiecuje szyfrowania. Gracz ma użyć hasła, którego nie używa nigdzie indziej.
- Skok szybszy niż `pos.maxSpeed` jest odrzucany, stara pozycja starzeje się i wszystko, co wymaga odległości, odmawia.
- Najwyżej `newPerIp` nowych kont z jednego IP na `newWindow`, żeby nie opłacało się farmić na świeżych kontach.
- Przyjęte ograniczenia: kto raz trafi gracza, a ten zaraz zgłosi śmierć, dostaje gwiazdki za zabójstwo, nawet gdy ofiara kłamie. Ktoś z wieloma wcześniej założonymi kontami może farmić areszty co `rewardCooldown`. Stojące konta podnoszą limit policji.
- Model auta na eksport zna tylko klient. Chroni minimalny czas dojazdu i przerwa po dostawie.
- Warsztat: serwer nie widzi auta ani kierowcy. Fałszywy klient zapłaci i zapisze lakier własnego auta, którego nie ma obok, albo zgubi gwiazdki bez auta. Miejsce, opłatę, limit gwiazdek, policjanta i przerwę sprawdza serwer.
- Tor motocyklowy (NIESPRAWDZONE): tylko klient rozpoznaje konkretny motocykl. Serwer sprawdza kolejność bramek i czas, płaci raz na bike.cooldown dla obu tras łącznie.
- Drift: serwer nie widzi kąta, kierowcy ani zderzeń. Oszust jadący prosto dostanie najwyżej `drift.hourMoney` na godzinę, ale może wpisać się do rekordów i wygrać konkurs wynikiem do granicy.
- Pierwsza pozycja po wejściu jest przyjmowana bez sprawdzania, więc oszust może się przenieść przez ponowne wejście.
- Ograniczenie: oszust może "jechać" do limitu prędkości bez auta i może kłamać, że nie jest ranny. Nagrody mają dlatego minimalny czas i cooldown.

- Zlot (NIESPRAWDZONE w grze) działa całą dobę, noc według `scenery.night` zmienia oświetlenie. Pierwsze zgłoszenie uruchamia rundę. Przy organizatorze do 6 m zgłaszasz jedno auto, na placu do 27 m od środka głosujesz. Liczą się obecni, jedno konto i IP głosuje raz. Serwer wyklucza głosy powiązanych przez `CnR.linked`. Reset i opuszczenie terenu usuwają zgłoszenie i unieważniają głos bez zwrotu prawa głosowania. Remis lub brak głosów kończy rundę bez zwycięzcy. Warunki wypłaty w [EKONOMIA.md](EKONOMIA.md).

## 10. Do potwierdzenia w grze

| Pytanie | Co zależy od odpowiedzi |
|---|---|
| Czy `IsPlayerDead` zmienia się od razu po śmierci w multiplayerze? | wykrywanie rannych |
| Czy `ResurrectNetworkPlayer` działa w miejscu śmierci i czy inni to widzą? | rola medyka |
| Czy gra sama odradza gracza i po ilu sekundach? (w przykładzie robi to skrypt) | czas na dojazd medyka |
| Czy po podniesieniu zostaje broń? | trzeba ją oddać albo nie |
| Czy współrzędne z `Config.places` są trafne i czy da się wejść do środka? | napady; promień to na razie 10 m |
| Czy własna projekcja z kamery trafia nad postać? | sprawdź projekcję przez `/tag N` nad własną głową (`Config.dev`, `/tag 0` wyłącza podgląd), odstęp nad nickiem i zasłanianie przez ściany |
| Jakie numery kolorów daje `SetPlayerColour` i `ChangeBlipColour`? (`/colour N`) | kolor nicku i znacznika; kolor w `/wanted` działa niezależnie |
| Czy po ulicach jeżdżą auta z `Config.export.models` i czy `IsCharInModel` je rozpoznaje? | eksport |
| Czy do doków z `Config.export.docks` da się dojechać? | eksport |
| Jaką skalę ma `SetCarTraction` i czy ustawienie trzyma się do końca jazdy? (`/traction N`) | `drift.traction`, driftowozy |
| Czy `GetCarSpeedVector(auto, false)` daje wektor w układzie świata? | kąt driftu; jeśli w układzie auta, jazda na wprost dawałaby punkty zależnie od kierunku świata |
| Czy inni gracze widzą lakier, połysk (`SetExtraCarColours`), malowanie, dodatki i mycie zmienione w warsztacie? Czy podgląd bez zakupu też widzą? | warsztat |
| Co zwraca `GetNumCarLiveries` i od ilu liczy `SetCarLivery`? Zakładamy 0 dla modelu bez malowań i numery od 0 | warsztat, `/livery` |
| Czy obiekty z `CreateObject` stoją na gruncie, mają kolizję i nie blokują parkingu ani wyjazdu? Czy `GetGroundZFor3dCoord` trafia w grunt, a nie w koronę drzewa? | sceneria; wyłącznik: `Config.scenery.on` |
| Czy koła przy miejscach widać z 40 m i czy stoją na ziemi, a napis nad warsztatem trafia nad mechanika? | `Config.markers` |
| Czy `IsPedJacking` łapie kradzież auta? | gwiazdka za kradzież |
| Czy czat i napis na ekranie pokazują polskie znaki? | teksty |
| Co robi etykieta "STRING" i flaga 1 w `PrintStringWithLiteralStringNow`? | HUD |
| Czy strona GUI się wczytuje, a klawisze E i M działają przez `IsGameKeyboardKeyJustPressed`? | całe GUI; zapas: komendy |
| Czy gra widzi TAB (`IsGameKeyboardKeyPressed`) przy fokusie strony HUD i czy `SetFocus(-1)` oddaje klawiaturę grze? | koło broni pod TAB; zapas: keyup strony i bezpiecznik 10 s |
| Czy `IsButtonPressed(0, ...)` widzi pada przy otwartym menu i czy krzyżak nie otwiera wtedy telefonu? | menu na padzie; zapas: klawiatura |
| Czy ped z `CreateChar(1, ..., false)` stoi na ziemi i we właściwym miejscu? | ludzie za ladą |
| Czy `IsPlayerFreeAimingAtChar` i `IsPlayerTargettingChar` widzą celowanie w peda? | napad przez celowanie; zapas: /rob |
| Czy kamera ze skryptu pokazuje auto w salonie i wraca do gracza? | podgląd; wyłącznik: `Config.preview` |
| Czy 200 to pełne zdrowie? (przykład: /heal ustawia 200, /kill 99) | zdrowie po podniesieniu |
| Czy powód z `Player.Kick` widać u wyrzuconego gracza? | tekst bana; zapas: wpis w logu serwera |
| Czy własny czat otwiera się na T i `/`, bierze polskie litery i oddaje klawiaturę po Enter i Esc? | cały czat |
| Czy `Events.Cancel` w `chatSubmit` zatrzymuje wiadomość? | wyciszenie na zwykłym czacie |

## Przywołanie 0.7.11 (NIESPRAWDZONE w grze)

Jedno player.carCall dla /car KLUCZ i policyjnego /service z menu lub czatu. Serwer sprawdza CnR.able, kurs ciężarówką, wyścig, misję, napad i rolę (zwykłe zadanie nie blokuje, walka odsuwa wydanie o Config.carCall.combat, wrak nie blokuje wymiany), przy wydaniu także świeżą pozycję, własność ze stanem albo rangę. Reset, sprzedaż i parkowanie anulują zamówienie. Config.carCall.wait od zamówienia i wreck od raportu (ms), obowiązuje najpóźniejszy termin łącznie z pozostałą przerwą po odbiorze na parkingu. Termin wraku w cooldowns konta. Zwykłe wydanie z komisariatu zachowuje carCooldown i rezerwację, nie omija kolejki ani kary za wrak.
Przywołane auto prywatne i radiowóz z `/service` dostają numer `issue` przy każdej próbie. Radiowóz ma pusty klucz. Odbiór z miejsca pod komisariatem (`station`, `bay`) ma osobną obsługę odmowy przez `cnr:patrol:failed`, bez automatycznych ponowień.

Po `cnr:car:failed` serwer ponawia wezwanie najwyżej `Config.carCall.retries` razy (3). Każdą próbę planuje po `Config.carCall.retryDelay` (5 s), wysyła `cnr:car:wait` i ponownie sprawdza warunki wydania. Po wyczerpaniu prób podaje graczowi powód odmowy. Nie ponawia po `cancelled` ani gdy czeka już nowe wezwanie. Nowe zamówienie zeruje licznik.

Gracz w poprzednim sprawnym aucie lub obecność pasażera blokuje wymianę. Sam przechodzień za kierownicą, martwy kierowca ani wrak z pasażerem jej nie blokują. Jeśli nowego auta nie uda się ustawić na ziemi, klient wycofuje je bez usuwania starego.

Auto czekające na usunięcie blokuje kolejne wydania. Klient sprawdza je co `Config.pos.interval` i czeka na opróżnienie sprawnego auta. Gdy `DeleteCar` zawodzi przez `Config.carCall.giveUp` (10 s od pierwszej nieudanej próby), klient wywołuje `MarkCarAsNoLongerNeeded` i usuwa auto z kolejki. Dalsze sprzątanie należy do gry.

Stan zapisują wszystkie prywatne auta cywila (`cars.health`); uszkodzenie silnika idzie za ogólnym stanem (klient wysyła mniejsze z karoserii i silnika). Zwykłe auto zniszczone (0 albo poniżej `Config.carHealth.wreckBelow`) naprawia ubezpieczalnia w M → Moje auta za 10% ceny, min. $200, maks. $2000 (`Config.carHealth`), w jednej transakcji z płatnością; bez opłaty zniszczone zwykłe auto przyjeżdża z `Config.carHealth.limp` (NIESPRAWDZONE w grze: próg podpalenia). Ciężarówki korzystają z `/recover` u dyspozytora jak dotąd. Mechanik i warsztat (po opłacie) cofają zapisane szkody właściwego auta po numerze wydania (`CnR.fixTruck`), a wzrost stanu przyjmuje też tylko ubezpieczalnia; powtórne wezwanie, zamiana, /quit, wyjście i śmierć stanu nie zmieniają. Zestaw naprawczy z warsztatu ($300, limit `Config.kitLimit`) podnosi stan przywołanego auta z garażu do `Config.carHealth.kitHealth` po `kitTime` ms stania do `kitDistance` m, w jednej transakcji z zużyciem sztuki (`kits`); przerwanie, wrak i stan >= progu nie zużywają sztuki. Klient po `cnr:kit:done` ustawia karoserię i silnik bez `FixCar`. Apteczka ze sklepu i szpitala ($120, limit `Config.medkitLimit`, klucz `medkit` w `kits`) trafia do ekwipunku; użycie z M → Ekwipunek albo klawiszem J leczy jak po zakupie, z przerwą `Config.medkitCooldown`; klawisz K zakłada najlepszą lepszą kamizelkę z zapasu (NIESPRAWDZONE w grze). Klient sprawdza wnętrze, pasażerów i wolne węzły drogi. Serwer widzi trafienia graczy, nie widzi auta ani przemilczanego wraku.

## Pokoje postaci 0.7.12 (NIESPRAWDZONE w grze)

Klient otwierającego i partner po odebraniu postaci używają lokalnego `room` z konfiguracji. `CnR.pedRoom` sprawdza wnętrze przez `GetInteriorAtCoords` metr nad punktem przeciwnika lub na wysokości NPC. Przy dodatnim numerze wnętrza i zerowym kluczu postaci wywołuje `SetRoomForCharByKey(ped, GetHashKey(room))`. Po 500 ms ponawia zapis najwyżej raz, jeśli klucz nadal wynosi 0. Nie przywraca pokoju po przejściu przez portal. NPC oznaczony `inside` bez znanego pokoju może przejąć niezerowy klucz gracza w tym samym wnętrzu do 5 m i przy różnicy wysokości do 1,5 m. Po zmianie współrzędnych przez administratora stary pokój traci ważność.

Źródłem przypisań są lokalne granice i portale MLO po odjęciu pozycji instancji i obrocie do osi wnętrza. W E2_Office start pierwszego gracza metr nad podłogą wypada w przybliżeniu w (−6,24 m, 12,75 m, −15,84 m), między portalami 0–17 i 17–16. Klucz GtaMloRoom19 wynosi −860971145. Pokoje schodów i punkty na granicach wymagają próby w grze.
