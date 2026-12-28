-- Wszystkie liczby trybu. Czas w ms, odległość w metrach, kasa w $.
-- Plik widzi też klient: nie wpisywać tu niczego tajnego.
Config = {
    lang = "pl",                    -- język przy pierwszym wejściu; gracz zmienia go przez /lang
    dev = true,                     -- komendy testowe (/kill /self /id /mark); na publicznym serwerze: false
    defaultCooldown = 500,          -- między tymi samymi zgłoszeniami jednego gracza
    tick = 250,                     -- co ile serwer sprawdza napady, areszty i zadania

    pos = {
        interval = 1000,            -- co ile klient wysyła pozycję
        maxAge = 5000,              -- starsza pozycja jest nieważna
        maxSpeed = 100,             -- m/s, szybszy skok jest odrzucany
        slack = 15,                 -- zapas przy sprawdzaniu prędkości
        limit = 10000,              -- granica mapy (|x|, |y|, |z|)
    },

    -- Start gry i baza. Współrzędne z oficjalnego przykładu HappinessMP.
    spawn = { x = -222.98, y = 430.16, z = 14.82, heading = 122.23, model = "M_Y_MULTIPLAYER" },
    baseRadius = 40,                -- w tym promieniu wolno zmienić rolę i kupować

    account = {
        minPassword = 6, maxPassword = 32,
        hashRounds = 500,           -- powtórzenia SHA-256
        tries = 5,                  -- błędne hasła z jednego IP...
        lockTime = 600000,          -- ...i blokada tego IP
        newPerIp = 3, newWindow = 3600000, -- najwyżej tyle nowych kont z jednego IP w tym czasie
        startMoney = 500,
    },
    levelXp = 250,                  -- poziom n wymaga levelXp * n * (n - 1) XP
    maxLevel = 50,

    roles = {
        civ = { model = "M_Y_MULTIPLAYER", weapons = {} },
        cop = { model = "M_Y_COP", weapons = { { id = 3, ammo = 1 }, { id = 7, ammo = 120 } } },
        med = { model = "M_Y_PMEDIC", weapons = {} },
    },
    weapons = {                     -- id z dokumentacji HappinessMP; kupno w bazie albo w miejscu typu "guns"
        bat     = { id = 1,  ammo = 1,   price = 100,   level = 1 },
        knife   = { id = 3,  ammo = 1,   price = 150,   level = 1 },
        pistol  = { id = 7,  ammo = 120, price = 600,   level = 2 },
        shotgun = { id = 11, ammo = 40,  price = 1500,  level = 4 },
        uzi     = { id = 12, ammo = 300, price = 2500,  level = 6 },
        deagle  = { id = 9,  ammo = 80,  price = 3000,  level = 8 },
        mp5     = { id = 13, ammo = 300, price = 4500,  level = 10 },
        ak47    = { id = 14, ammo = 240, price = 8000,  level = 14 },
        m4      = { id = 15, ammo = 240, price = 10000, level = 16 },
    },

    wanted = {
        -- jedna linia = jeden poziom gwiazdek; chat = kolor w czacie, colour = nick i znacznik (numery kolorów gry: /colour N)
        levels = {
            { chat = "FFFF66", colour = 10 },
            { chat = "FFCC33", colour = 11 },
            { chat = "FF9933", colour = 13 },
            { chat = "FF5533", colour = 4 },
            { chat = "CC3333", colour = 6 },
        },
        decayTime = 60000,          -- tyle bez przestępstwa i z dala od policji = jedna gwiazdka mniej
        decayDistance = 200,        -- i tak daleko od miejsca ostatniego przestępstwa
        broadcast = 2000,           -- co ile policja dostaje pozycje poszukiwanych
        silentKick = 60000,         -- poszukiwany, który tyle nie wysyła pozycji, wylatuje z serwera
        damageCooldown = 10000,     -- atak na gracza daje gwiazdkę najwyżej tak często
        hitMemory = 30000,          -- tak długo wolno oddać napastnikowi bez gwiazdek (obrona)
        killWindow = 15000,         -- śmierć w tym czasie po trafieniu = zabił ten, kto trafił
    },
    -- stars = {od, do}: przestępstwo podnosi co najmniej do "od", a powyżej "do" już nic nie dodaje.
    -- Napady mają swoje gwiazdki w robbery.kinds.
    crimes = {
        shooting  = { stars = { 1, 2 }, cooldown = 20000, report = true }, -- report: zgłasza klient, więc bez nagrody
        assault   = { stars = { 1, 2 }, cooldown = 20000, report = true }, -- pobicie przechodnia
        theft     = { stars = { 1, 3 }, cooldown = 20000, report = true }, -- kradzież auta
        attack    = { stars = { 2, 4 } },   -- atak na gracza
        attackCop = { stars = { 3, 5 } },
        murder    = { stars = { 3, 5 } },   -- zabicie gracza
        convoy    = { stars = { 3, 5 } },
        resist    = { stars = { 2, 2 } },   -- niezapłacony mandat
    },
    hunt = { stars = 5, bounty = 100, xp = 30 }, -- od tylu gwiazdek każdy widzi i może upolować; nagroda za gwiazdkę
    police = {
        othersPerCop = 2,           -- innych graczy na jednego policjanta; 1 wolno zawsze
        afk = 600000,               -- policjant, który tyle stoi, nie zajmuje miejsca w limicie
        -- dozwolona reakcja: poniżej arrestStars tylko mandat, od lethalStars także broń
        arrestStars = 2, lethalStars = 3,
        ticketTime = 15000, fine = 150, ticketXp = 20,
        arrestTime = 3000,
        arrestDistance = 3,
        footSpeed = 8,              -- m/s; szybszy cel w aucie nie daje się aresztować
        chaseDistance = 150,        -- poszukiwany bliżej = trwa pościg
        jailTime = 30000,
        bounty = 150, bountyXp = 40, -- areszt: za każdą gwiazdkę potwierdzoną przez serwer
        killBounty = 50, killXp = 10, -- zabicie płaci gorzej niż areszt
    },
    jail     = { x = -222.98, y = 430.16, z = 14.82, heading = 122.23 }, -- na razie = start; kandydat: -890.1, 118.7, 3.1
    hospital = { x = -222.98, y = 430.16, z = 14.82, heading = 122.23 }, -- na razie = start; kandydat: 1432.9, 690.2, 32.6

    robbery = {
        radius = 10,                -- znacznik napadu
        placeCooldown = 600000,     -- przerwa miejsca po całym napadzie; po krótszym odpowiednio mniej
        playerCooldown = 60000,     -- przerwa gracza po napadzie
        robbers = 2, partnerBonus = 0.25, -- wspólnik: każdy z dwóch ma swój łup, większy o tyle
        -- Każdy typ z tej listy da się obrabować; nowy typ = nowa linia.
        -- Łup rośnie równo przez cały time, a min-max to łup za cały napad.
        kinds = {
            food    = { time = 30000, min = 200,  max = 400,  stars = { 2, 3 }, xp = 20 },
            shop    = { time = 30000, min = 300,  max = 500,  stars = { 2, 3 }, xp = 25 },
            clothes = { time = 30000, min = 400,  max = 700,  stars = { 2, 3 }, xp = 30 },
            bar     = { time = 30000, min = 300,  max = 600,  stars = { 2, 3 }, xp = 25 },
            club    = { time = 40000, min = 600,  max = 1000, stars = { 3, 4 }, xp = 40 },
            garage  = { time = 40000, min = 500,  max = 900,  stars = { 2, 4 }, xp = 35 },
            dealer  = { time = 45000, min = 900,  max = 1500, stars = { 3, 4 }, xp = 50 },
            guns    = { time = 45000, min = 1000, max = 1800, stars = { 4, 5 }, xp = 60 },
            bank    = { time = 60000, min = 4000, max = 7000, stars = { 5, 5 }, xp = 150, eventOnly = true },
        },
    },

    medic = {
        reviveDistance = 3,
        health = 200,               -- zdrowie po podniesieniu (poniżej 100 gracz ginie)
        minDown = 5000,             -- szybsze podniesienie nie daje nagrody
        respawnAfter = 30000,       -- potem ranny może wybrać szpital
        hospitalFee = 100,
        reward = 200, xp = 40,
    },
    pairCooldown = 600000,          -- ta sama para graczy: nagroda za areszt, zabicie lub podniesienie najwyżej tak często
    rewardCooldown = 30000,         -- a jeden gracz: nagroda tego samego rodzaju najwyżej tak często

    cars = {                        -- prywatne auta cywila
        faggio   = { model = "FAGGIO",   price = 800,    level = 1 },
        blista   = { model = "BLISTA",   price = 2500,   level = 1 },
        futo     = { model = "FUTO",     price = 5000,   level = 3 },
        pcj      = { model = "PCJ",      price = 7000,   level = 4 },
        sabre    = { model = "SABRE",    price = 12000,  level = 6 },
        sultan   = { model = "SULTAN",   price = 20000,  level = 8 },
        patriot  = { model = "PATRIOT",  price = 35000,  level = 11 },
        sultanrs = { model = "SULTANRS", price = 50000,  level = 14 },
        comet    = { model = "COMET",    price = 80000,  level = 18 },
        infernus = { model = "INFERNUS", price = 150000, level = 25 },
    },
    serviceCars = {                 -- darmowe auta służbowe; najwyższe dostępne na danym poziomie
        cop = { { model = "POLICE", level = 1 }, { model = "POLICE2", level = 5 }, { model = "POLPATRIOT", level = 10 }, { model = "FBI", level = 15 } },
        med = { { model = "AMBULANCE", level = 1 } },
        civ = { { model = "BURRITO", level = 1 } }, -- tylko w czasie kursu kuriera
    },
    carCooldown = 60000,

    jobs = {                        -- zadania z NPC, działają na pustym serwerze
        courier = { role = "civ" }, -- dowieź paczkę
        patrol  = { role = "cop" }, -- zgłoszenie na mieście
        patient = { role = "med" }, -- pacjent w terenie
    },
    job = {
        minDistance = 250, maxDistance = 1500, -- odległość celu od gracza
        radius = 25,
        maxSpeed = 45,              -- m/s; szybszy dojazd jest odrzucany
        timeout = 900000,
        base = 50, perKm = 220,     -- wypłata = base + perKm * km
        xpBase = 5, xpPerKm = 20,
        cooldown = 60000,           -- między początkami zadań
    },

    -- Eksport: ukradnij z ulicy poszukiwane auto i dowieź do doków. Nie dawać tu aut z cars ani serviceCars.
    export = {
        models = { "SENTINEL", "FEROCI", "ORACLE", "BANSHEE", "COQUETTE", "PRES", "SCHAFTER", "HUNTLEY", "DUKES", "ADMIRAL" },
        docks = { x = 732.3, y = 1581.3, z = 2.7 }, -- NIESPRAWDZONE w grze; nowe miejsce: /mark
        minDistance = 400,          -- bliżej doków kradzież się nie liczy
        reward = 1500, xp = 60,     -- gotówka do ręki
        cooldown = 300000,          -- przerwa gracza po dostawie
        rotate = 900000,            -- co ile zmienia się poszukiwane auto
        broadcast = 10000,
    },

    event = {
        interval = 600000,          -- co ile zdarzenie na serwerze
        duration = 300000,
        holdTime = 20000,           -- tyle trzeba stać przy gotówce z konwoju
        radius = 10,
        convoyMin = 1500, convoyMax = 3000, convoyXp = 80,
        secureReward = 800, secureXp = 80, -- policjant zabezpiecza gotówkę
    },
}

-- Miejsca na mapie. ID = numer na liście: nowe dopisywać na końcu, starych nie przestawiać.
-- Źródło: publiczna lista gist.github.com/Origintk/07e4ed40de71a5069563f5edc4f8aff6.
-- NIESPRAWDZONE w grze. Nowe miejsca zbiera komenda /mark TYP.
Config.places = {
    { kind = "clothes",  x = -34.5,   y = 1853.8, z = 25.4 },
    { kind = "clothes",  x = 248.6,   y = -163.0, z = 14.8 },
    { kind = "clothes",  x = 1135.5,  y = 51.0,   z = 15.8 },
    { kind = "food",     x = 3.6,     y = 531.2,  z = 14.7 },
    { kind = "food",     x = 1133.5,  y = 9.6,    z = 15.4 },
    { kind = "food",     x = 1716.7,  y = 548.2,  z = 25.0 },
    { kind = "food",     x = -1005.2, y = 1565.0, z = 19.8 },
    { kind = "bar",      x = -204.7,  y = 951.0,  z = 9.8 },
    { kind = "bar",      x = 1164.0,  y = 3.2,    z = 15.3 },
    { kind = "bar",      x = 1411.3,  y = 1235.4, z = 36.0 },
    { kind = "club",     x = -228.3,  y = 647.0,  z = 9.9 },
    { kind = "club",     x = -160.3,  y = 885.0,  z = 14.0 },
    { kind = "club",     x = -204.7,  y = 851.4,  z = 11.1 },
    { kind = "club",     x = 1379.8,  y = 2160.0, z = 16.7 },
    { kind = "club",     x = -1352.8, y = 519.9,  z = 10.1 },
    { kind = "shop",     x = 75.2,    y = 869.9,  z = 14.8 },
    { kind = "shop",     x = 1017.2,  y = -50.2,  z = 9.4 },
    { kind = "dealer",   x = 286.0,   y = 1307.9, z = 14.6 },
    { kind = "dealer",   x = -827.9,  y = 1951.2, z = 24.5 },
    { kind = "dealer",   x = -1243.6, y = 1617.8, z = 23.1 },
    { kind = "garage",   x = 941.6,   y = 1989.2, z = 14.7 },
    { kind = "bank",     x = 207.4,   y = 27.6,   z = 14.8 },
    -- cele zadań, nie do obrabowania
    { kind = "hospital", x = 1432.9,  y = 690.2,  z = 32.6 },
    { kind = "hospital", x = -1076.6, y = 1774.3, z = 22.4 },
    { kind = "police",   x = 329.5,   y = 1717.7, z = 15.9 },
    { kind = "point",    x = 151.1,   y = 1316.0, z = 18.6 },
    { kind = "point",    x = 1194.4,  y = 199.8,  z = 19.5 },
    { kind = "point",    x = 301.8,   y = 42.9,   z = 14.8 },
    { kind = "point",    x = 22.9,    y = 393.3,  z = 14.5 },
    { kind = "point",    x = 254.2,   y = 1619.0, z = 10.6 },
    { kind = "point",    x = -340.5,  y = 970.5,  z = 4.9 },
    { kind = "point",    x = -224.2,  y = 731.9,  z = 9.8 },
    { kind = "point",    x = 929.1,   y = 1952.2, z = 14.8 },
    { kind = "point",    x = 1248.9,  y = 168.2,  z = 20.4 },
    { kind = "point",    x = 1271.9,  y = 1194.4, z = 27.1 },
    { kind = "point",    x = 732.3,   y = 1581.3, z = 2.7 },
    { kind = "point",    x = 2535.8,  y = 968.0,  z = 6.1 },
    { kind = "point",    x = -1490.8, y = 836.9,  z = 25.4 },
    { kind = "point",    x = -804.4,  y = 1905.5, z = 24.3 },
    { kind = "point",    x = -702.3,  y = 1444.6, z = 22.7 },
}
