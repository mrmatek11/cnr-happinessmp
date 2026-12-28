# Kontrakt CnR Liberty City

Jedno źródło prawdy o nazwach. Najpierw zmiana tutaj, potem w kodzie.
Znak **[?]** = założenie o API HappinessMP, którego jeszcze nie potwierdziliśmy (lista na końcu).

## 1. Zasady

1. Serwer decyduje o kasie, XP, rolach, gwiazdkach, aresztach i nagrodach. Klient zgłasza i wyświetla.
2. Każde zdarzenie klient -> serwer idzie przez `CnR.on` (server/core.lua). Zakaz gołego `Events.Subscribe(..., true)` na serwerze.
3. Zdarzenia wbudowane (`playerDisconnect`, `playerDamage`, `resourceStart`...) subskrybujemy **bez** `true`, żeby klient nie mógł ich udać.
4. Klient nigdy nie wysyła kwot, XP, nagród ani liczby gwiazdek. Wysyła tylko zamiar i ID.
5. SQL tylko z `?`. Zapytania są tylko w server/data.lua.
6. Czas: `System.GetTime()` w ms. Każda pętla ma `Thread.Pause`.
7. Kasa i XP zmieniają się tylko przez `CnR.addMoney` i `CnR.addXp`.
8. Liczby są tylko w shared/config.lua, teksty dla gracza tylko w shared/locale.lua (pl i en).
9. Lua 5.5: zmienna pętli `for` jest tylko do odczytu, a `global` jest słowem kluczowym.
10. Argumenty zdarzeń to tylko liczby, tekst i bool. Bez tabel.

## 2. Pliki i właściciele

| Plik | Zawartość | Właściciel | Etap |
|---|---|---|---|
| shared/config.lua | liczby | wspólny | 1 |
| shared/locale.lua | teksty pl/en, `CnR.t(lang, key, ...)` | wspólny | 1 |
| server/core.lua | `CnR.on`, walidacja, cooldown, pozycje, lista graczy | wspólny | 1 |
| client/main.lua | start, wysyłanie pozycji, komunikaty, HUD | wspólny | 1 |
| server/probe.lua, client/probe.lua | próba ryzyka, usuwane w etapie 5 | wspólny | 2 |
| server/data.lua, client/data.lua | baza, konto, role, kasa, XP, zapis | 1. Dane | 3 |
| server/police.lua, client/police.lua | gwiazdki, napady, areszt | 2. Policja | 4 |
| server/medic.lua, client/medic.lua | śmierć, wezwania, podnoszenie | 3. Medyk | 5 |
| server/work.lua, client/work.lua | prywatne auta, kurier, zdarzenia, zadania | 4. Auta i prace | 5-6 |

Kolejność w meta.xml: shared, core, data, police, medic, work. Wszystko wisi na jednej tabeli globalnej `CnR` (liczby: `Config`).

## 3. Stan gracza (tylko serwer): `CnR.players[serverID]`

| Pole | Typ | Znaczenie |
|---|---|---|
| id | int | serverID |
| name | string | nick |
| lang | "pl"/"en" | język |
| rockstarId | string | zgłoszony przez klienta, niepewny |
| account | int/nil | id w bazie, nil = niezalogowany |
| role | "civ"/"cop"/"med"/nil | rola |
| money, xp, level | int | postęp; level wynika z xp |
| stars | 0-6 | poziom poszukiwania |
| lastCrimeAt | ms | do wygasania gwiazdek |
| loot | int | łup niezabezpieczony, przepada przy areszcie |
| pos | {x,y,z,at}/nil | ostatnia przyjęta pozycja i jej czas |
| onFoot | bool | zgłoszone przez klienta |
| dead, deadAt | bool, ms | stan rannego |
| job | table/nil | bieżące zadanie: kind, step, x, y, z, startedAt |
| car | int/nil | id aktywnego prywatnego auta |
| cooldowns | table | nazwa zdarzenia -> czas |

"W pościgu" = `stars > 0`, a dla policjanta: poszukiwany bliżej niż `Config.police.chaseDistance`.

## 4. API wewnętrzne serwera

| Funkcja | Plik | Opis |
|---|---|---|
| `CnR.on(name, checks, opts, fn)` | core | `fn(player, ...)`; opts: `cooldown` (ms), `role`, `alive`, `guest` (wolno bez konta) |
| `CnR.int(min,max)`, `CnR.num(min,max)`, `CnR.str(maxLen)`, `CnR.oneOf{...}` | core | sprawdzanie jednego argumentu |
| `CnR.near(a, b, dist)` | core | a = gracz, b = gracz albo {x,y,z}; false przy starej pozycji |
| `CnR.allowTeleport(player)` | core | wołać przed każdym przeniesieniem gracza przez serwer |
| `CnR.send(player, name, ...)` | core | zdarzenie do jednego gracza |
| `CnR.say(player, key, ...)` | core | przetłumaczony komunikat na czacie |
| `CnR.onLeave(fn)` | core | `fn(player)` przed usunięciem gracza |
| `CnR.addMoney(player, delta)` -> bool | data | false, jeśli zabrakłoby kasy |
| `CnR.addXp(player, amount)` | data | liczy poziom |
| `CnR.levelFor(xp)` | data | poziom z XP |
| `CnR.canBeCop(copsNow, total)` | data | limit policji |
| `CnR.addStars(player, n)`, `CnR.clearStars(player)` | police | jedyna droga zmiany gwiazdek |
| `CnR.setDead(player, bool)` | medic | jedyna droga zmiany stanu rannego |

## 5. Zdarzenia klient -> serwer

| Zdarzenie | Argumenty | Kto | Serwer sprawdza |
|---|---|---|---|
| `cnr:join` | rockstarId:string, lang:string | gość | jedno wejście na połączenie |
| `cnr:pos` | x, y, z:num, onFoot:bool | gość | zakres mapy i prędkość |
| `cnr:auth` | pin:string | gość | limit prób, blokada czasowa |
| `cnr:role:pick` | role | konto | baza, brak pościgu, limit policji |
| `cnr:rob:start` | storeId:int | cywil | odległość, cooldown sklepu i gracza; koniec liczy serwer |
| `cnr:crime:report` | kind | cywil | lista rodzajów; może tylko dodać gwiazdki |
| `cnr:arrest:start` | target:int | policjant | cel poszukiwany, pieszo, blisko przez całe 3 s |
| `cnr:med:down` | - | gość (próba), konto | nie jest już ranny |
| `cnr:med:up` | - | gość (próba), konto | klient potwierdza, że wstał |
| `cnr:med:revive` | target:int | gość (próba), medyk | cel ranny, blisko, nie on sam |
| `cnr:med:respawn` | - | konto | ranny od co najmniej `Config.medic.respawnAfter` |
| `cnr:car:buy` | carKey:string | cywil | cennik serwera, kasa, poziom |
| `cnr:car:call` | carId:int | cywil | właściciel w bazie, jedno aktywne, cooldown |
| `cnr:probe:self` | - | gość (tylko próba) | jest ranny; usuwane razem z probe.lua |
| `cnr:job:start` | kind | konto | rola pasuje do zadania, brak innego zadania |
| `cnr:job:reach` | - | konto | odległość do celu i minimalny czas przejazdu |
| `cnr:event:act` | - | konto | zdarzenie trwa, odległość, rola |

## 6. Zdarzenia serwer -> klient

| Zdarzenie | Argumenty | Znaczenie |
|---|---|---|
| `cnr:state` | role, money, xp, level, stars, loot | odśwież HUD (zawsze całość) |
| `cnr:wanted` | target, stars, x, y, z | znacznik dla policji; stars = 0 usuwa |
| `cnr:alarm` | storeId, x, y, z | napad trwa |
| `cnr:rob` | storeId, secondsLeft | postęp; 0 = koniec |
| `cnr:arrest` | byId, msLeft | postęp aresztowania |
| `cnr:jailed` | x, y, z | przenieś po areszcie |
| `cnr:med:call` | target, x, y, z, active | wezwanie: dodaj albo usuń |
| `cnr:med:revived` | - | wstań w miejscu |
| `cnr:med:hospital` | x, y, z | odródź się w szpitalu |
| `cnr:car:spawn` | carId, model, x, y, z | postaw prywatne auto |
| `cnr:job` | kind, x, y, z | cel zadania; kind = "" usuwa |
| `cnr:event` | kind, x, y, z, secondsLeft | zdarzenie; secondsLeft = 0 kończy |

## 7. Baza (SQLite, `cnr.db`)

```sql
CREATE TABLE IF NOT EXISTS accounts (
  id INTEGER PRIMARY KEY,
  rockstar_id TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  pin_salt TEXT, pin_hash TEXT,
  money INTEGER NOT NULL DEFAULT 0 CHECK (money >= 0),
  xp INTEGER NOT NULL DEFAULT 0 CHECK (xp >= 0),
  created_at INTEGER NOT NULL, seen_at INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS cars (
  id INTEGER PRIMARY KEY,
  account_id INTEGER NOT NULL REFERENCES accounts(id),
  car_key TEXT NOT NULL,
  bought_at INTEGER NOT NULL,
  UNIQUE (account_id, car_key)
);
```

Poziomu, gwiazdek i łupu nie zapisujemy: poziom wynika z XP, a wyjście z gwiazdkami oznacza utratę łupu.

## 8. Zaufanie i konto

- RockstarID i pozycja pochodzą od klienta, więc da się je podrobić.
- **Propozycja:** RockstarID wskazuje konto, a PIN (co najmniej 6 znaków, ustawiany przy pierwszym wejściu) je chroni. W bazie sól i skrót, 5 prób, potem blokada. Bez PIN-u konto przejmie każdy, kto zna cudzy RockstarID.
- Skok szybszy niż `Config.pos.maxSpeed` jest odrzucany i zostaje stara pozycja. Po `Config.pos.maxAge` jest nieważna, więc wszystko, co wymaga odległości, odmawia.
- Ograniczenie: oszust może "jechać" do limitu prędkości bez auta. Nagrody mają dlatego minimalny czas i cooldown.

## 9. Do potwierdzenia

Dokumentacja i oficjalny przykład (serwer 2.6.1) potwierdzają:

- `Player.GetName(serverID)`, `Events.GetSource()`, `Console.Log` i wszystkie użyte natywy. Test `tests/run.py` porównuje każdą nazwę z oficjalnymi definicjami.
- Gracza stawia i odradza **skrypt**, nie serwer. Przykładowy `lua-gamemode` robi to 2 s po śmierci, dlatego nie może działać razem z `cnr`.
- Liczba całkowita w zdarzeniu dochodzi jako integer, nawet jeśli była 3.0. Współrzędne z serwera klient zamienia na float (`x + 0.0`).
- Tabele przechodzą przez zdarzenia, ale zasada 10 zostaje: płaskie argumenty łatwiej sprawdzić.

Dokumentacja tego nie mówi, rozstrzygnie dopiero test w grze:

| Pytanie | Co zależy od odpowiedzi |
|---|---|
| Czy `IsPlayerDead` zmienia się od razu po śmierci w multiplayerze? | całe wykrywanie rannych |
| Czy `ResurrectNetworkPlayer` działa w miejscu śmierci i czy inni to widzą? | rola medyka |
| Czy bez naszego skryptu gra sama odradza gracza i po ilu sekundach? | czas na dojazd medyka |
| Czy czat i napis na ekranie pokazują polskie znaki? | teksty w locale.lua |
| Co robi etykieta "STRING" i flaga 1 w `PrintStringWithLiteralStringNow`? | HUD tekstowy |
| Czy dodatkowy klient (`newinstance`) ma ten sam RockstarID? | testowanie kont w etapie 3 |
| Czy 200 to pełne zdrowie? (przykład: /heal ustawia 200, /kill 99) | zdrowie po podniesieniu |
