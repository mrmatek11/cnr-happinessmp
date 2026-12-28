Config = {
    lang = "pl",                -- język klienta: "pl" albo "en" (wybór gracza w etapie 3)
    defaultCooldown = 500,      -- ms, domyślny cooldown zdarzenia
    pos = {
        maxSpeed = 100,         -- m/s, szybszy skok jest odrzucany
        maxAge = 5000,          -- ms, po tym czasie pozycja jest nieważna
        slack = 15,             -- m, zapas przy sprawdzaniu prędkości
        limit = 10000,          -- m, granica mapy (|x|, |y|, |z|)
        interval = 1000,        -- ms, co ile klient wysyła pozycję
    },
    spawn = {                   -- miejsce startu i baza; współrzędne z przykładu HappinessMP
        x = -222.98, y = 430.16, z = 14.82, heading = 122.23,
        model = "M_Y_MULTIPLAYER",
    },
    police = {
        arrestTime = 3000,      -- ms, czas aresztowania
        arrestDistance = 3,     -- m, zasięg aresztowania
        chaseDistance = 150,    -- m, zasięg pościgu
        othersPerCop = 2,       -- liczba innych graczy na jednego policjanta
    },
    robbery = {
        time = 30000,           -- ms, czas napadu
        radius = 5,             -- m, promień napadu
        storeCooldown = 600000, -- ms, przerwa sklepu po napadzie
        stores = {},            -- lista {x=,y=,z=} w metrach, mierzone w grze komendą /pos
    },
    medic = {
        reviveDistance = 3,     -- m, zasięg podnoszenia
        respawnAfter = 30000,   -- ms, po tym czasie można się odrodzić
        health = 200,           -- zdrowie po podniesieniu (poniżej 100 gracz ginie)
    },
    event = {
        interval = 600000,      -- ms, co ile zdarzenie
    },
    wanted = {
        max = 6,                -- gwiazdki, maksimum
    },
}
