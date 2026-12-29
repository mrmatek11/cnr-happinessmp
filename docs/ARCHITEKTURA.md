# Jak przechodzi akcja gracza

```mermaid
flowchart LR
  UI[WebUI] -->|cnr:ui:page| Lua[Klient Lua]
  Keys[Komendy i klawisze] --> Lua
  Lua -->|Events.CallRemote| Core[Serwer i CnR.on]
  Core --> Logic[Reguły trybu]
  Logic --> DB[(SQLite)]
  Logic -->|cnr:state i cnr:ui| Lua
  Lua -->|WebUI.CallEvent| UI
  Logic -->|HTTP.RequestAsync| Auth[Argon2id na localhost]
```

Kolejność ładowania określa [meta.xml](../resources/cnr/meta.xml). [Kontrakt](CONTRACT.md) zawiera typy argumentów, role i właścicieli stanu. Klient wysyła zamiar. Serwer ustala cenę, sprawdza konto, rolę, limity oraz pozycję tam, gdzie jest wymagana.

## Sprzedaż auta

1. `ui/tabs.js` wyświetla potwierdzenie. `ui/app.js` przesyła klucz auta, tak samo jak `/sell` z `client/work.lua`.
2. `server/shop.lua` sprawdza salon lub bazę, własność i cenę. `server/data.lua` w jednej transakcji zmienia saldo i usuwa wiersz z `cars`. Po błędzie następuje wycofanie zmian.
3. Po zatwierdzeniu serwer aktualizuje saldo, wysyła `cnr:car:sold` i odświeża listę. Klient anuluje oczekujące ładowanie albo sprząta pojazd. Auto zajęte oddaje grze.

W garażu liczy się trwała własność z tabeli `cars`. Pojazd w świecie istnieje po stronie gry. Klient pilnuje uchwytu, modelu i pasażerów. Parkowanie nie zmienia salda ani własności. Zdarzenie o schowaniu nie jest dowodem dla nagród.

## Pieniądze i sesje

- Przy wpłacie łup znika z pamięci po udanym zapisie banku. HUD otrzymuje oba nowe pola razem.
- Wyścig zapisuje należność za wpisowe razem z obciążeniem. Cały podział puli zatwierdza w jednej transakcji. Po błędzie ponawia go co 5 s. Zmiana salda i usunięcie konkretnej należności również stanowią jedną transakcję. Przy przerwaniu serwera przed zapisem podziału w bazie pozostają wcześniej zatwierdzone wpisowe.
- `server/account.lua` wiąże odpowiedź usługi haseł z obiektem gracza. Przy zmianie sesji ignoruje spóźnioną odpowiedź. Tylko serwer łączy się z lokalnym procesem Argon2id. Więcej o [migracji](WDROZENIE.md).
