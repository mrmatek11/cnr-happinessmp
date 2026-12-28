# Kontrakt CnR Liberty City

Jedno źródło prawdy o nazwach. Najpierw zmiana tutaj, potem w kodzie.

## 1. Zasady

1. Serwer decyduje o kasie, XP, rolach, gwiazdkach, aresztach i nagrodach. Klient zgłasza i wyświetla.
2. Każde zdarzenie klient -> serwer idzie przez `CnR.on` (server/core.lua). Zakaz gołego `Events.Subscribe(..., true)` na serwerze.
3. Zdarzenia wbudowane (`playerDisconnect`, `playerDamage`) subskrybujemy **bez** `true`, żeby klient nie mógł ich udać.
4. Klient nigdy nie wysyła kwot, XP, nagród ani liczby gwiazdek. Wysyła tylko zamiar i ID.
5. SQL tylko z `?` i tylko w server/data.lua.
6. Czas: `System.GetTime()` w ms. Każda pętla ma `Thread.Pause`.
7. Kasa, XP, gwiazdki i stan rannego zmieniają się tylko przez funkcje z punktu 4.
8. Liczby są tylko w shared/config.lua, teksty dla gracza tylko w shared/locale.lua i shared/text_*.lua (pl i en).
9. Lua 5.5: zmienna pętli `for` jest tylko do odczytu, `global` jest słowem kluczowym. Nie ma coroutine, package, require, dofile, loadfile.
10. Argumenty zdarzeń to tylko liczby, tekst i bool. Liczba 3.0 dochodzi jako integer, więc klient dodaje `+ 0.0` do współrzędnych z serwera.
11. Natywy (`Game.*`) tylko u klienta i tylko z listy https://happinessmp.net/natives. Sprawdza to `tests/run.py`.
12. Nagroda nie zależy od samego zgłoszenia klienta: zawsze jest cooldown, minimalny czas albo limit na parę graczy.

## 2. Pliki i właściciele

| Plik | Zawartość | Właściciel |
|---|---|---|
| shared/config.lua, shared/util.lua, shared/locale.lua | liczby, `CnR.distance(a, b)`, `CnR.t`, `CnR.addTexts`, teksty wspólne | wspólne |
| shared/text_data.lua, text_police.lua, text_medic.lua, text_work.lua | teksty pl/en danej części, w tym `help_<część>` | jak część |
| server/core.lua, client/main.lua | strażnik zdarzeń, pozycje, spawn, komendy, znaczniki | wspólne |
| server/dev.lua, client/dev.lua | komendy testowe, działają tylko przy `Config.dev` | wspólne |
| server/sha256.lua, server/data.lua, client/data.lua | baza, konto, role, kasa, XP, HUD | 1. Dane |
| server/police.lua, client/police.lua | gwiazdki, napady, areszt | 2. Policja |
| server/medic.lua, client/medic.lua | śmierć, wezwania, podnoszenie, szpital | 3. Medyk |
| server/work.lua, client/work.lua | auta, broń, zadania, zdarzenia | 4. Auta i prace |

Kolejność ładowania: shared, core, sha256, data, police, medic, work, dev. Wszystko wisi na tabeli globalnej `CnR` (liczby: `Config`). Funkcje z innych plików wołać dopiero w trakcie działania, nie przy ładowaniu.

## 3. Stan gracza (tylko serwer): `CnR.players[serverID]`

| Pole | Typ | Znaczenie |
|---|---|---|
| id, name, lang | int, string, "pl"/"en" | nick jest bez `{` i `}` |
| rockstarId | string | zgłoszony przez klienta, niepewny; tylko informacja |
| account | int/nil | id w bazie, nil = niezalogowany |
| role | "civ"/"cop"/"med"/nil | nil do pierwszego wyboru |
| money, xp, level | int | kopia bazy |
| stars | 0-6 | gwiazdki |
| bounty | int | gwiazdki potwierdzone przez serwer (napad, atak na gracza); podstawa nagrody za areszt |
| lastCrimeAt | ms | do wygasania gwiazdek |
| loot | int | łup; przepada przy areszcie i w szpitalu, staje się kasą, gdy gwiazdki spadną do 0 |
| pos, speed, onFoot | {x,y,z,at}, m/s, bool | ostatnia przyjęta pozycja; onFoot zgłasza klient |
| dead, deadAt | bool, ms | ranny |
| orderedAt, reviver, billed | ms, table, bool | tylko medic.lua: rozkaz wstania, kto podnosi, czy szpital już policzył |
| jailedUntil | ms/nil | w więzieniu do tego czasu |
| rob | table/nil | trwający napad: placeId, endsAt |
| job | table/nil | zadanie: kind, x, y, z, startedAt, minTime, pay, xp |
| cooldowns | table | nazwa -> czas; po zalogowaniu wspólne dla konta, przetrwa ponowne wejście |

## 4. API wewnętrzne serwera

| Funkcja | Plik | Opis |
|---|---|---|
| `CnR.on(name, checks, opts, fn)` | core | `fn(player, ...)`; opts: `cooldown`, `role`, `alive` (nie ranny i nie w więzieniu), `guest` (wolno bez konta). Odmowę z powodu konta, roli lub stanu gracz widzi na czacie |
| `CnR.int(min,max)`, `CnR.num(min,max)`, `CnR.str(maxLen)`, `CnR.oneOf(list)` | core | sprawdzanie argumentu |
| `CnR.jailed(player)` | core | czy siedzi w więzieniu |
| `CnR.near(a, b, dist)` | core | a, b = gracz albo {x,y,z}; false przy starej pozycji |
| `CnR.allowTeleport(player, x, y, z)` | core | przed każdym przeniesieniem przez serwer |
| `CnR.send(player, name, ...)` | core | zdarzenie do gracza |
| `CnR.sendRole(role, name, ...)` | core | zdarzenie do wszystkich z daną rolą |
| `CnR.say(player, key, ...)`, `CnR.sayAll(key, ...)` | core | przetłumaczony czat |
| `CnR.ready(player, key, ms)` -> bool | core | cooldown o dowolnej nazwie: true i zapis czasu, gdy wolno |
| `CnR.pairReady(kind, a, b)` -> bool | core | limit nagród na parę kont (`Config.pairCooldown`) |
| `CnR.every(ms, fn)` | core | pętla serwera; błąd jest logowany i pętla działa dalej |
| `CnR.onLeave(fn)` | core | `fn(player)` przed usunięciem gracza |
| `CnR.onReset(fn)`, `CnR.reset(player)` | core | przerwanie bieżących działań: śmierć, areszt, zmiana roli, wyjście |
| `CnR.addMoney(player, delta)` -> bool | data | zapis od razu w bazie; false, jeśli zabrakłoby kasy |
| `CnR.addXp(player, amount)` | data | XP i poziom, komunikat o awansie |
| `CnR.levelFor(xp)`, `CnR.canBeCop(copsNow, total)` | data | copsNow bez pytającego, total = zalogowani z pytającym |
| `CnR.sendState(player)` | data | wysyła `cnr:state` |
| `CnR.inBase(player)` | data | czy stoi w bazie |
| `CnR.carsOf(player)` -> lista {id, car_key}, `CnR.addCar(player, key)` -> bool | data | auta w bazie |
| `CnR.addStars(player, n, verified)` | police | verified = potwierdził serwer; wtedy rośnie też bounty |
| `CnR.clearStars(player, keepLoot)` | police | keepLoot = true zamienia łup na kasę, inaczej łup przepada |
| `CnR.inChase(player)` | police | poszukiwany albo policjant blisko poszukiwanego |
| `CnR.bankOpen` | police | bool ustawiany przez work: bank można obrabować tylko w czasie zdarzenia |
| `CnR.setDead(player, bool)` | medic | jedyna droga zmiany stanu rannego |
| `CnR.revive(player)` | medic | rozkaz wstania w miejscu, bez nagrody |

Wspólne u klienta (client/main.lua): `CnR.show(key, ...)`, `CnR.raise(x,y,z,heading)`, `CnR.spawn()`, `CnR.command(name, fn)` gdzie `fn(arg1, arg2, ...)` dostaje słowa po komendzie, `CnR.hear(name, fn)` = zdarzenie z serwera, `CnR.marker(key, x, y, z, sprite, route)` i `CnR.unmark(key)` = znacznik na mapie, `CnR.me()` -> playerId, char, `CnR.here()` -> {x,y,z}, `CnR.loadModel(name)` -> hash i `CnR.setModel(name)` (oba tylko z wątku), `CnR.giveWeapon(id, ammo)` (client/data.lua), `CnR.state` = ostatnie `cnr:state` (role, money, xp, level, stars, loot).

## 5. Zdarzenia klient -> serwer

| Zdarzenie | Argumenty | Opts | Serwer sprawdza |
|---|---|---|---|
| `cnr:join` | rockstarId:string, lang | guest | jedno wejście na połączenie |
| `cnr:pos` | x, y, z:num, onFoot:bool | guest | zakres mapy i prędkość |
| `cnr:lang` | "pl"/"en" | guest | - |
| `cnr:auth` | "login"/"register", hasło:string | guest | próby na IP, jedna sesja na konto |
| `cnr:role:pick` | role | alive | baza, brak pościgu i gwiazdek, brak zadania, limit policji |
| `cnr:rob:start` | placeId:int | civ, alive | typ do obrabowania, odległość, cooldown miejsca i gracza; koniec liczy serwer |
| `cnr:crime:report` | rodzaj z `Config.crimes` | civ, alive | cooldown rodzaju; bez nagrody |
| `cnr:arrest:start` | target:int | cop, alive | cel z gwiazdkami, blisko i wolno przez cały czas |
| `cnr:med:down` | - | - | nie jest już ranny |
| `cnr:med:up` | - | - | tylko po rozkazie serwera (revived albo hospital) |
| `cnr:med:revive` | target:int | med, alive | cel ranny, blisko, nie on sam |
| `cnr:med:respawn` | - | - | ranny od `respawnAfter` |
| `cnr:car:buy` | carKey | civ, alive | baza, poziom, kasa, jeszcze nie ma |
| `cnr:car:call` | carKey | civ, alive | właściciel w bazie, cooldown, bez pościgu |
| `cnr:car:service` | - | alive | rola; cywil tylko w czasie kursu; cooldown |
| `cnr:weapon:buy` | weaponKey | alive | baza albo miejsce "guns", poziom, kasa |
| `cnr:job:start` | kind | alive | rola, brak zadania, brak gwiazdek |
| `cnr:job:reach` | - | alive | odległość do celu i minimalny czas |
| `cnr:job:quit` | - | - | ma zadanie |
| `cnr:dev:self` | - | - | tylko przy `Config.dev`; jest ranny |

## 6. Zdarzenia serwer -> klient

| Zdarzenie | Argumenty | Znaczenie |
|---|---|---|
| `cnr:state` | role, money, xp, level, stars, loot | cały HUD; role = "" przed wyborem |
| `cnr:role` | role | zmień model i daj broń z `Config.roles` |
| `cnr:wanted` | target, name, stars, x, y, z | znacznik dla policji; stars = 0 usuwa |
| `cnr:alarm` | placeId, active | napad trwa albo się skończył |
| `cnr:rob` | placeId, msLeft | początek; msLeft = 0 to koniec lub przerwanie |
| `cnr:arrest` | otherId, msLeft | do obu stron; 0 = koniec lub przerwanie |
| `cnr:jailed` | x, y, z, heading, ms | przenieś i zablokuj ruch na ms |
| `cnr:med:call` | target, name, x, y, z, active | wezwanie: dodaj albo usuń |
| `cnr:med:revived` | - | wstań w miejscu |
| `cnr:med:hospital` | x, y, z, heading | odródź się w szpitalu |
| `cnr:car:spawn` | model | postaw auto przy graczu, poprzednie usuń |
| `cnr:weapon:give` | weaponId, ammo | daj broń |
| `cnr:job` | kind, x, y, z | cel zadania; kind = "" usuwa |
| `cnr:event` | kind, x, y, z, msLeft | zdarzenie; msLeft = 0 kończy |

## 7. Baza (SQLite, `cnr.db`)

```sql
CREATE TABLE IF NOT EXISTS accounts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE COLLATE NOCASE,
  rockstar_id TEXT NOT NULL,
  salt TEXT NOT NULL, hash TEXT NOT NULL,
  money INTEGER NOT NULL CHECK (money >= 0),
  xp INTEGER NOT NULL DEFAULT 0,
  stars INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL, seen_at INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS cars (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id INTEGER NOT NULL,
  car_key TEXT NOT NULL,
  UNIQUE (account_id, car_key)
);
```

Poziom wynika z XP. Gwiazdki zapisują się przy wyjściu, więc rozłączenie nie jest ucieczką. Łup przepada przy wyjściu.

## 8. Zaufanie i konto

- **Konto = nick + hasło** (`/register`, `/login`). RockstarID zapisujemy tylko informacyjnie, bo klient może podać cudzy. Nick zna sam serwer (`Player.GetName`), a bez hasła nikt nie wejdzie na cudze konto.
- W bazie jest sól i SHA-256 powtórzony `hashRounds` razy. 5 błędnych haseł blokuje adres IP, nie konto, więc nikt nie zablokuje cudzego konta.
- Hasło idzie przez sieć tak, jak wszystkie zdarzenia HappinessMP, a dokumentacja nie obiecuje szyfrowania. Gracz ma użyć hasła, którego nie używa nigdzie indziej.
- Skok szybszy niż `pos.maxSpeed` jest odrzucany, stara pozycja starzeje się i wszystko, co wymaga odległości, odmawia.
- Ograniczenie: oszust może "jechać" do limitu prędkości bez auta i może kłamać, że nie jest ranny. Nagrody mają dlatego minimalny czas i cooldown.

## 9. Do potwierdzenia w grze

| Pytanie | Co zależy od odpowiedzi |
|---|---|
| Czy `IsPlayerDead` zmienia się od razu po śmierci w multiplayerze? | wykrywanie rannych |
| Czy `ResurrectNetworkPlayer` działa w miejscu śmierci i czy inni to widzą? | rola medyka |
| Czy gra sama odradza gracza i po ilu sekundach? (w przykładzie robi to skrypt) | czas na dojazd medyka |
| Czy po podniesieniu zostaje broń? | trzeba ją oddać albo nie |
| Czy współrzędne z `Config.places` są trafne i czy da się wejść do środka? | napady; promień to na razie 10 m |
| Czy czat i napis na ekranie pokazują polskie znaki? | teksty |
| Co robi etykieta "STRING" i flaga 1 w `PrintStringWithLiteralStringNow`? | HUD |
| Czy 200 to pełne zdrowie? (przykład: /heal ustawia 200, /kill 99) | zdrowie po podniesieniu |
