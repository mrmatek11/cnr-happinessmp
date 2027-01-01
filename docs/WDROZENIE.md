# Serwer testowy, publikacja i odzyskiwanie danych

## Jeden komputer

Skorzystaj z [instalacji na Windows](../README.md#instalacja-windows). Przykładowy plik nasłuchuje tylko na `127.0.0.1`. Zostaw `listed=false`, `developer=true`, `Config.dev=true` i `gameevents=true`. Dla lokalnej próby bez pliku `cnr-auth.key` działają stare hasła testowe. Użyj osobnej bazy i fikcyjnych danych. F1 → `newinstance` uruchamia drugiego klienta. Limit to trzy nowe konta z adresu IP na godzinę.

## Konta i Argon2id

HappinessMP 2.6.1 udostępnia serwerowi Lua [asynchroniczne HTTP](https://happinessmp.net/docs/scripting/functions/http). Obliczenia Argon2id wykonuje lokalny proces Pythona korzystający z argon2-cffi. Skopiuj katalog `tools` obok `settings.xml`. W PowerShell przejdź do katalogu serwera i wykonaj poniższe polecenia. Wystarczy Python 3.12.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r tools/requirements-auth.txt
.\.venv\Scripts\python.exe tools/cnr_auth.py
```

Na Linuksie utwórz środowisko przez `python3 -m venv .venv` i użyj `.venv/bin/python` zamiast ścieżki Windows. Przy następnych startach uruchamiaj tylko ostatnie polecenie. Proces tworzy `cnr-auth.key` w katalogu roboczym i nasłuchuje wyłącznie na `127.0.0.1:19471`. Nie wystawiaj tego portu w sieci. Ogranicz odczyt pliku do użytkownika serwera. Poczekaj na komunikat gotowości i pozostaw proces uruchomiony. W drugim oknie uruchom serwer z tego samego katalogu.

Na Windows zamiast tych poleceń uruchom `tools\start.cmd`. Sam przygotuje środowisko, włączy proces kont, poczeka na gotowość i uruchomi serwer w tym samym oknie. Proces kont kończy się razem z serwerem. **Gdy powstanie `cnr-auth.key`, konta wymagają tego procesu także przy `Config.dev=true`, więc od tej pory zawsze włączaj serwer przez `start.cmd`.**

- Po zmianie klucza zrestartuj oba procesy. Zasób odczytuje klucz przy starcie. Klucz służy wyłącznie do uwierzytelnienia lokalnych żądań. Nie kopiuj go do `resources`, logów ani repo.
- Przy `Config.dev=false` lub po wykryciu pliku klucza usługa jest wymagana. Jeśli nie działa, sprawdź oba okna, katalog roboczy i port. Konto Argon2id wymaga usługi także po powrocie do trybu testowego.
- Serwer przekazuje do usługi skrót SHA-256 z solą, przy weryfikacji również zapis Argon2id. Chroń oba jak dane kont. Argon2id używa własnej losowej soli, 64 MiB i trzech przebiegów. Nie zmieniaj `hashRounds` dla starej bazy. Po poprawnym logowaniu konto starego typu przechodzi automatycznie na Argon2id. Stary kod nie odczyta nowych skrótów.
- Przed migracją wykonaj kopię na zatrzymanym serwerze. Na kopii sprawdź logowanie starego konta, ponowne wejście, zmianę hasła, reset przez admina i logowanie nowym hasłem. Sprawdź też odmowę logowania po zatrzymaniu usługi. Przy wielu graczach obserwuj czas odpowiedzi. Obliczenia idą kolejno, limit oczekiwania wynosi 15 s.

## Przed udostępnieniem

1. Ustaw `Config.dev=false` w `resources/cnr/shared/config.lua`, `developer=false` w XML i własny losowy `secret`. Zostaw `gameevents=true`, `episode=2` oraz wyłącznie zasób `cnr`. Sprawdź obsługę kont lokalnie.
2. Zarejestruj konto administratora przed dopisaniem nicku do `admins.txt`. Ustal sposób zgłaszania awarii, odwołania od bana i czas przechowywania danych. Poinformuj graczy o ograniczeniu 18+, danych z opisu serwera i użyciu IP w pamięci na potrzeby ochrony kont oraz limitowania nagród.
3. Dopiero teraz ustaw adres interfejsu serwera lub `::`. Otwórz 9999 TCP i UDP oraz 9998 UDP. Dla zaproszonych graczy możesz pozostać przy `listed=false`. Ukrycie na liście wciąż pozwala na bezpośrednie połączenie. Dla serwera publicznego wprowadź klucz [portalu](https://happinessmp.net/docs/server/portal) i ustaw `listed=true`.
4. Po zmianie XML całkowicie zatrzymaj i uruchom serwer. Przetestuj połączenie na drugim łączu. Sprawdź brak komend deweloperskich i monitoruj `stats` podczas logowań.

## Aktualizacja i przywracanie

Od 0.7.26 przy starcie powstaje tabela `pending_pay`. Po pierwszej nieudanej wypłacie serwer od razu zapisuje należność w tej tabeli. Ponawia wypłatę co pięć sekund, przy wyjściu gracza i przy zatrzymaniu zasobu. Jeśli zawiedzie również ten zapis, zaległość jest tylko w pamięci. Po komunikacie „Wypłata tylko w pamięci” przywróć zapis przed restartem i sprawdź saldo. Kolejka nie odtwarza łupu, gwiazdek ani amunicji po błędzie zapisu.

1. Zatrzymaj serwer i zarchiwizuj dotychczasowe `resources/cnr`, `cnr.db`, ewentualne pliki pomocnicze SQLite, `settings.xml`, `admins.txt` i konfigurację procesu kont. Trzymaj kopie poza katalogiem zasobów. Zachowaj też poprzednią wersję narzędzi.
2. Do aktualizacji zastąp cały katalog zasobu. Porównaj własny config i przenieś ustawienia, zwłaszcza `dev`. Do odtworzenia wybierz kopię dzienną `cnr-RRRR-MM-DD.db`. Gdy starszy plik ma błędny nagłówek, szukaj też kopii z końcówką `-1.db`, `-2.db` itd. W SQLite wykonaj na niej `PRAGMA integrity_check` i oczekuj `ok`.
3. Pracuj w osobnym katalogu. Skopiuj sprawdzoną kopię jako `cnr.db` bez starych plików WAL, SHM i journal. Zacznij od lokalnego adresu. Sprawdź konto, bank, auta, bany i zgodność każdego administratora z właścicielem odtworzonego konta.
4. Przy wycofaniu migracji przywróć zgodną parę kodu i bazy. Uzgodnij z graczami możliwą utratę postępu od momentu kopii. Codzienne kopie obejmują stan SQLite. Łup, gwiazdki i nagroda za głowę osób online są w pamięci aż do wyjścia albo zatrzymania zasobu. Kopie nie kasują się same.
