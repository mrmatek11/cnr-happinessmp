-- Wszystkie liczby trybu. Czas w ms, odległość w metrach, kasa w $.
-- Plik widzi też klient: nie wpisywać tu niczego tajnego.
Config = {
    version = "0.4.5",
    lang = "en",                    -- język przy pierwszym wejściu; gracz zmienia go przez /lang
    dev = true,                     -- komendy testowe (/kill /self /id /mark); na publicznym serwerze: false
    placeEdit = { loadTime = 10000, headingMax = 360 },
    defaultCooldown = 500,          -- między tymi samymi zgłoszeniami jednego gracza
    tick = 250,                     -- co ile serwer sprawdza napady, areszty i zadania

    pos = {
        interval = 1000,            -- co ile klient wysyła pozycję
        maxAge = 5000,              -- starsza pozycja jest nieważna
        maxSpeed = 100,             -- m/s, szybszy skok jest odrzucany
        slack = 15,                 -- zapas przy sprawdzaniu prędkości
        limit = 10000,              -- granica mapy (|x|, |y|, |z|)
    },

    -- Start gry i baza: parking na południu Algonquin (City Hall). Punkt to węzeł drogi z paths.ipl,
    -- a miejsca parkingowe to generatory aut z manhat01_stream5.wpl.
    modelTimeout = 5000,
    fallbackModel = "F_Y_MULTIPLAYER",
    spawn = { x = -275.5, y = -602.7, z = 5.2, heading = 122.8, model = "M_Y_MULTIPLAYER" },
    parking = {                     -- tu staje auto przywołane w bazie; pierwsze wolne
        { x = -282.05, y = -596.25, z = 5.22, heading = 30.0 },
        { x = -274.74, y = -592.40, z = 5.22, heading = 40.0 },
        { x = -289.12, y = -600.44, z = 5.22, heading = 215.0 },
        { x = -269.05, y = -606.15, z = 5.22, heading = 304.2 },
        { x = -275.85, y = -615.24, z = 5.22, heading = 305.0 },
        { x = -267.71, y = -588.33, z = 5.22, heading = 210.0 },
    },
    baseRadius = 40,                -- w tym promieniu wolno zmienić rolę i kupować

    account = {
        minPassword = 6, maxPassword = 32,
        hashRounds = 500,           -- starsze konta, nie zmieniaj przed migracją
        timeout = 15000,            -- limit odpowiedzi lokalnego procesu Argon2id
        tries = 5,                  -- błędne hasła z jednego IP...
        lockTime = 600000,          -- ...i blokada tego IP
        newPerIp = 3, newWindow = 3600000, -- najwyżej tyle nowych kont z jednego IP w tym czasie
        startMoney = 500,
        guestTime = 300000,         -- z hasłem serwera: tyle czasu na zalogowanie, potem wyrzucenie
    },

    -- Klawisze GUI; numery: https://happinessmp.net/docs/game/keys
    keys = { use = { id = 18, name = "E" }, menu = { id = 50, name = "M" }, tasks = { id = 65, name = "F7" } },
    -- Pad; numery przycisków w docs/NUMERY.md. Menu po przytrzymaniu, bo krótkie Select zmienia kamerę.
    pad = {
        use = { id = 4, name = "LB" }, menu = 13, menuName = "Select", hold = 500,
        delay = 400, step = 120,    -- przytrzymany krzyżak: pierwsza i kolejne powtórki (ms)
        keys = {                    -- przycisk -> klawisz, który dostaje strona
            [8] = "ArrowUp", [9] = "ArrowDown", [10] = "ArrowLeft", [11] = "ArrowRight",
            [16] = "Enter", [17] = "Backspace", [4] = "j", [6] = "l",
        },
    },
    preview = true,                 -- wspólna kamera auta i postaci
    camera = {
        kind = 14, distance = 2.6, offset = 0.14, -- część szerokości ekranu od środka
        step = 12, drag = 0.35, zoom = 3, minFov = 8, maxFov = 65,
        full = { z = -0.05, fov = 48.0 }, face = { z = 0.68, fov = 15.0 },
        torso = { z = 0.25, fov = 26.0 }, legs = { z = -0.4, fov = 24.0 },
        feet = { z = -0.82, fov = 15.0 },
        parts = { [0] = "face", "torso", "legs", "torso", "torso", "feet",
                  "torso", "face", "torso", "face", "face" },
    },

    -- poziomy
    levelXp = 50,                   -- poziom n wymaga levelXp * n * (n - 1) XP: 2 = 100, 5 = 1000, 10 = 4500, 25 = 30000
    maxLevel = 50,
    rankXp = 25,                    -- to samo dla poziomu służby (policjant, medyk, mechanik): 2 = 50, 5 = 500, 10 = 2250, 20 = 9500
    levelReward = 100,              -- awans płaci levelReward * nowy poziom
    levelBonus = 0.01,              -- każdy poziom powyżej 1 podnosi wypłaty i XP o tyle
    carSlots = { base = 1, every = 3 }, -- miejsca na auta: base + poziom // every

    roles = {                       -- weapons = broń za darmo; lepszą kupuje się z Config.weapons
        civ = { weapons = {} },
        cop = { weapons = { { id = 3, ammo = 1 }, { id = 7, ammo = 120 } } },
        med = { weapons = {} },
        mech = { weapons = {} },
    },
    -- Stroje: numer = pozycja na liście, nowe dopisywać na końcu. Pierwszy jest domyślny.
    -- Cywil kupuje je w sklepie z ubraniami, służby dostają swoje za darmo w bazie.
    look = { price = 50, maxLength = 96, lastPart = 10, lastDrawable = 15, lastTexture = 25 },
    skins = {
        civ = {
            { model = "M_Y_MULTIPLAYER",   level = 1,  price = 0 },
            { model = "F_Y_MULTIPLAYER",   level = 1,  price = 0 },
            { model = "M_Y_GENSTREET_11",  level = 1,  price = 100 },
            { model = "F_Y_STREET_02",     level = 1,  price = 100 },
            { model = "M_Y_SKATEBIKE_01",  level = 2,  price = 200 },
            { model = "F_Y_PCOOL_01",      level = 3,  price = 300 },
            { model = "M_Y_STREETPUNK_02", level = 4,  price = 400 },
            { model = "M_Y_THIEF",         level = 6,  price = 700 },
            { model = "F_Y_BUSINESS_01",   level = 8,  price = 1200 },
            { model = "M_Y_BUSINESS_01",   level = 8,  price = 1200 },
            { model = "M_Y_HARDMAN_01",    level = 11, price = 2000 },
            { model = "M_Y_DEALER",        level = 14, price = 3000 },
            { model = "F_Y_SOCIALITE",     level = 17, price = 5000 },
            { model = "M_Y_GMAF_HI_01",    level = 20, price = 8000 },
            { model = "M_M_GRU2_HI_01",    level = 24, price = 12000 },
            { model = "M_O_MPMOBBOSS",     level = 30, price = 25000 },
        },
        cop = {
            { model = "M_Y_COP",         level = 1,  price = 0 },
            { model = "M_M_FATCOP_01",   level = 2,  price = 0 },
            { model = "M_Y_COP_TRAFFIC", level = 4,  price = 0 },
            { model = "M_Y_STROOPER",    level = 8,  price = 0 },
            { model = "M_M_FBI",         level = 12, price = 0 },
            { model = "M_Y_SWAT",        level = 18, price = 0 },
        },
        med = {
            { model = "M_Y_PMEDIC",        level = 1,  price = 0 },
            { model = "F_Y_NURSE",         level = 2,  price = 0 },
            { model = "M_M_DOC_SCRUBS_01", level = 4,  price = 0 },
            { model = "F_Y_DOCTOR_01",     level = 7,  price = 0 },
            { model = "M_M_DOCTOR_01",     level = 10, price = 0 },
        },
        mech = {
            { model = "M_Y_MECHANIC_02", level = 1,  price = 0 },
            { model = "M_M_TRUCKER_01",  level = 2,  price = 0 },
            { model = "M_Y_CONSTRUCT_01", level = 4, price = 0 },
            { model = "M_Y_AIRWORKER",   level = 7,  price = 0 },
            { model = "M_M_FACTORY_01",  level = 10, price = 0 },
        },
    },
    weapons = {                     -- id z dokumentacji HappinessMP; kupno w bazie albo w miejscu typu "guns"
        bat     = { id = 1,  ammo = 1,   price = 100,   level = 1 },
        knife   = { id = 3,  ammo = 1,   price = 150,   level = 1 },
        pistol  = { id = 7,  ammo = 120, price = 600,   level = 2 },
        shotgun = { id = 11, ammo = 40,  price = 1500,  level = 4 },
        uzi     = { id = 12, ammo = 300, price = 2500,  level = 6 },
        deagle  = { id = 9,  ammo = 80,  price = 3000,  level = 8 },
        mp5     = { id = 13, ammo = 300, price = 4500,  level = 10 },
        molotov = { id = 5,  ammo = 5,   price = 5000,  level = 12 },
        ak47    = { id = 14, ammo = 240, price = 8000,  level = 14 },
        m4      = { id = 15, ammo = 240, price = 10000, level = 16 },
        sniper  = { id = 17, ammo = 30,  price = 15000, level = 20 },
    },
    goods = {                       -- drobne zakupy; places = typy miejsc, w których są w ofercie
        snack  = { places = { food = true, bar = true, club = true }, price = 30, level = 1, health = 60 },
        medkit = { places = { shop = true, hospital = true }, price = 120, level = 1, health = 200 },
        light  = { places = { guns = true, police = true }, price = 400,  level = 3, armour = 50 },
        heavy  = { places = { guns = true, police = true }, price = 1000, level = 7, armour = 100 },
        repair = { places = { garage = true }, price = 250, level = 1, repair = true },
    },

    wanted = {
        tag = { distance = 40, height = 1.5, offset = 0.045, scale = 0.35, alpha = 255, scan = 500 },
        -- jedna linia = jeden poziom gwiazdek; chat = kolor w czacie, colour = nick i znacznik (numery kolorów gry: /colour N)
        levels = {
            { chat = "FFFF66", colour = 10 },
            { chat = "FFCC33", colour = 11 },
            { chat = "FF9933", colour = 13 },
            { chat = "FF7733", colour = 13 }, -- ten sam kolor gry co przy 3 gwiazdkach
            { chat = "FF5533", colour = 4 },
            { chat = "CC3333", colour = 6 },
        },
        decayTime = 60000,          -- tyle bez przerwy bez przestępstwa i z dala od policji = jedna gwiazdka mniej
        decayDistance = 200,        -- i tak daleko od miejsca ostatniego przestępstwa
        broadcast = 2000,           -- co ile policja dostaje pozycje poszukiwanych
        silentKick = 60000,         -- poszukiwany, który tyle nie wysyła pozycji, wylatuje z serwera
        damageCooldown = 20000,     -- atak na gracza daje gwiazdkę najwyżej tak często
        hitMemory = 30000,          -- tak długo wolno oddać napastnikowi bez gwiazdek (obrona)
        killWindow = 15000,         -- śmierć w tym czasie po trafieniu = zabił ten, kto trafił
    },
    -- stars = {od, do}: przestępstwo podnosi co najmniej do "od", a powyżej "do" już nic nie dodaje.
    -- Napady mają swoje gwiazdki w robbery.kinds.
    crimes = {
        shooting  = { stars = { 1, 2 }, cooldown = 60000, report = true }, -- report: zgłasza klient, więc bez nagrody; przerwa wspólna dla tych trzech
        assault   = { stars = { 1, 2 }, cooldown = 60000, report = true }, -- pobicie przechodnia
        theft     = { stars = { 1, 2 }, cooldown = 60000, report = true }, -- kradzież auta
        attack    = { stars = { 2, 3 } },   -- atak na gracza
        attackCop = { stars = { 3, 6 } },
        murder    = { stars = { 3, 6 } },   -- zabicie gracza
        convoy    = { stars = { 3, 6 } },
        resist    = { stars = { 2, 2 } },   -- niezapłacony mandat
        smuggling = { stars = { 2, 3 } },   -- odebrany przemyt
        case      = { stars = { 2, 3 } },   -- zabrana walizka
        mugging   = { stars = { 1, 2 } },   -- okradziony przechodzień
    },
    hunt = { stars = 6, bounty = 100, xp = 30 }, -- od tylu gwiazdek każdy widzi i może upolować; nagroda za gwiazdkę
    bots = {
        native = true,              -- true: ściga prawdziwa policja z GTA IV, serwer mówi kiedy i ile gwiazdek; false: nasze boty według levels
        delay = 5000, retry = 30000, wave = 30000, maxPeds = 18, maxCars = 9,
        renew = 2000, expiry = 6000, loadTimeout = 5000,
        starsHud = { "HUD_WANTED_FRONT", "HUD_WANTED_BACK" },
        minSpawn = 80, maxSpawn = 150, remove = 200, exit = 20, spacing = 8,
        driving = 5,                -- m/s; szybszego celu w aucie nie gonią pieszo, a radiowozy stają przed nim
        -- mission 6 = pościg z taranowaniem, straight = z tylu metrów jadą prosto na cel; tabela: docs/HAPPINESSMP.md, wiersz o jeździe botów
        mission = 6, speed = 45.0, drivingMode = 2, stop = 8.0, straight = 40.0,
        leaveSpeed = 15.0, leaveMode = 1, -- odwołany patrol odjeżdża zgodnie z przepisami
        seekTime = -1, seekRadius = 1.5, seats = 2, charType = 1, attempts = 12,
        levels = {
            { peds = 1, cars = 0, health = 130 },
            { peds = 2, cars = 1, health = 140 },
            { peds = 2, cars = 1, health = 150, accuracy = 15 },
            { peds = 3, cars = 2, health = 160, accuracy = 20 },
            { peds = 4, cars = 2, health = 170, accuracy = 25, mp5 = 1 },
            { peds = 6, cars = 3, health = 180, accuracy = 30, mp5 = 2 },
        },
    },
    police = {
        othersPerCop = 2,           -- innych graczy na jednego policjanta; 1 wolno zawsze
        afk = 600000,               -- policjant, który tyle stoi, nie zajmuje miejsca w limicie
        -- dozwolona reakcja: poniżej arrestStars tylko mandat, od lethalStars także broń
        arrestStars = 2, lethalStars = 3,
        ticketTime = 15000, fine = 150, ticketXp = 20,
        gearCooldown = 60000,       -- co tyle wolno dobrać broń służbową
        arrestTime = 3000,
        arrestDistance = 3,
        footSpeed = 8,              -- m/s; szybszy cel w aucie nie daje się aresztować
        chaseDistance = 150,        -- poszukiwany bliżej = trwa pościg
        jailTime = 30000,
        bounty = 150, bountyXp = 40, -- areszt: za każdą gwiazdkę potwierdzoną przez serwer
        killBounty = 50, killXp = 10, -- zabicie płaci gorzej niż areszt
    },
    jail     = { x = -275.5, y = -602.7, z = 5.2, heading = 122.8 }, -- na razie = start; kandydat: -890.1, 118.7, 3.1
    hospital = { x = -275.5, y = -602.7, z = 5.2, heading = 122.8 }, -- na razie = start; kandydat: 1432.9, 690.2, 32.6

    clerk = {
        -- Wyłączone po crashu gry podczas napadu na bank 29.12.2026, kilka sekund po wyjęciu broni przez kasjera.
        -- Przyczyna niepotwierdzona. Przed włączeniem sprawdzić /testclerk na lokalnym serwerze.
        on = false,
        delay = 2500, crime = { stars = { 1, 6 } },
        kinds = {
            guns = { chance = 0.65, weapon = "pistol", health = 180, accuracy = 30 },
            bank = { chance = 0.50, weapon = "pistol", health = 180, accuracy = 25 },
            club = { chance = 0.35, weapon = "pistol", health = 160, accuracy = 20 },
            shop = { chance = 0.15, weapon = "pistol", health = 150, accuracy = 15 },
            bar  = { chance = 0.10, weapon = "pistol", health = 150, accuracy = 15 },
        },
    },

    smuggle = {                     -- przemyt na czas; radius i maxSpeed jak w job
        cooldown = 600000,          -- między początkami kursów
        pickup = 300000,            -- czas na odbiór towaru
        minDistance = 800,          -- od odbioru do dostawy
        time = 30000, speed = 12,   -- termin = time + droga w linii prostej przy tylu m/s
        base = 300, perKm = 400, fast = 800, -- łup do ręki; fast = najwyższa premia za szybkość
        xpBase = 20, xpPerKm = 25,
    },
    -- Okradanie przechodniów. Przechodniów widzi tylko klient, więc zysk ograniczają przerwa i nowe miejsce.
    mug = { hold = 2500, range = 8, cooldown = 45000, move = 60, min = 40, max = 120, xp = 5 },
    -- Skrytki dnia: codziennie count innych miejsc z Config.places, nagroda raz na konto i dzień.
    stash = { count = 8, radius = 6, show = 60, money = 150, xp = 15, allMoney = 1000, allXp = 150 },
    -- Wypłata za każde `minutes` minut aktywnej gry; stojący się nie liczy, służby dostają więcej.
    playPay = { minutes = 15, money = 300, xp = 40, service = 1.5 },

    -- Drift: punkty liczy klient (client/drift.lua), serwer tnie je do granicy z tych samych liczb i płaci (server/drift.lua).
    drift = {
        minAngle = 15, fullAngle = 50, maxAngle = 90, -- stopnie między autem a kierunkiem jazdy; powyżej 90 auto jedzie tyłem
        minSpeed = 8, fullSpeed = 25, -- m/s; poniżej minSpeed (obracanie się w miejscu) nie ma punktów
        rate = 100,                 -- punkty na sekundę przy pełnym kącie i prędkości, razy mnożnik
        step = 3000, maxMult = 5,   -- mnożnik rośnie o 1 co tyle ms samego poślizgu
        link = 1500,                -- tyle ms na połączenie następnego driftu
        crash = 10,                 -- większy nagły spadek zdrowia auta kasuje combo
        maxTime = 60000,            -- dłuższe combo kończy się samo
        minScore = 250,             -- słabsze combo się nie liczy
        minTime = 2500, minPath = 3, -- według serwera: czas combo i średnio tyle m/s drogi
        money = 0.05, maxMoney = 250, xp = 0.1, -- $ za punkt, limit na combo, XP za każdego $
        cooldown = 10000, hourMoney = 1500, -- przerwa między wypłatami i limit konta na godzinę
        goalScore = 1000,           -- od tylu punktów combo liczy się do wyzwania i osiągnięcia (liczba jest też w tekstach)
        top = 5,
        contest = { time = 240000, players = 2, money = 1200, xp = 120 }, -- konkurs reżysera: najlepsze combo
        -- Przyczepność aut z grupy drift. Skala SetCarTraction jest niesprawdzona (zakładamy 1 = zwykła, mniej = ślizga się):
        -- dostroić w grze komendą /traction N (Config.dev) i wpisać tutaj.
        traction = 0.7,
    },

    waves = {                       -- fale bandytów (server/waves.lua)
        radius = 80,                -- wyjście z koła kończy walkę
        prep = 5000, pause = 10000, -- przed pierwszą falą i między falami
        move = 15,                  -- tyle metrów pieszo w czasie fali, inaczej bez zapłaty
        cooldown = 600000,          -- po zapłaconej walce
        retry = 60000,              -- po walce bez zapłaty
        duration = 300000,          -- jak długo stoi miejsce ogłoszone przez reżysera
        maxPeds = 12,               -- żywych bandytów naraz na całym serwerze, osobno od Config.bots
        renew = 2000, expiry = 6000,
        minSpawn = 25, maxSpawn = 60, remove = 150, attempts = 12, charType = 1,
        -- time = tyle trwa fala; min = najwcześniej po wybiciu; pay do ręki. Modele z common/data/peds.ide.
        levels = {
            { model = "M_Y_GALB_LO_01", peds = 2, health = 120, accuracy = 5,  weapon = "bat",    time = 45000, min = 20000, pay = 40,  xp = 5 },
            { model = "M_Y_GJAM_LO_01", peds = 3, health = 130, accuracy = 8,  weapon = "pistol", time = 50000, min = 25000, pay = 60,  xp = 8 },
            { model = "M_Y_GTRI_LO_01", peds = 4, health = 140, accuracy = 12, weapon = "pistol", time = 55000, min = 30000, pay = 80,  xp = 10 },
            { model = "M_Y_GMAF_LO_01", peds = 5, health = 150, accuracy = 16, weapon = "uzi",    time = 60000, min = 35000, pay = 100, xp = 12 },
            { model = "M_Y_GMAF_HI_01", peds = 6, health = 170, accuracy = 20, weapon = "ak47",   time = 70000, min = 40000, pay = 140, xp = 15 },
        },
    },
    race = {                        -- wyścig uliczny (server/race.lua); minimalny czas z job.maxSpeed
        fee = 200, prize = 1000,    -- wpisowe graczy; nagroda serwera w wyścigu reżysera
        join = 45000, gather = 120000, countdown = 3000,
        startMax = 500,             -- start to najbliższe miejsce nie dalej od otwierającego
        checkpointsMin = 3, checkpointsMax = 5,
        legMin = 300, legMax = 1200, radius = 30,
        time = 60000, speed = 8,    -- limit = time + trasa w linii prostej przy tylu m/s
        shares = { { 100 }, { 70, 30 }, { 60, 30, 10 } }, -- procenty puli przy 2, 3, 4+ na starcie
        retry = 5000,               -- ponowienie zapisu podziału puli po błędzie bazy
        overtime = 90000,           -- tyle mają pozostali po pierwszym na mecie
        solo = 150, soloCooldown = 600000,
        cooldown = 300000,          -- między wyścigami otwartymi przez jednego gracza
    },
    doubleHit = { bonus = 0.25, cooldown = 900000 }, -- premia dla obu od łupu z ich napadu

    heist = {
        members = 2, cooldown = 600000, playerCooldown = 1800000,
        delivery = 180000, bonus = 750, -- czas na dojazd do doków i premia do ręki
    },
    robbery = {
        radius = 10,                -- znacznik napadu
        placeCooldown = 600000,     -- przerwa miejsca po całym napadzie; po krótszym odpowiednio mniej
        playerCooldown = 60000,     -- przerwa gracza po napadzie
        robbers = 4, partnerBonus = 0.25, -- razem: każdy ma swój łup, większy o tyle
        -- Seria: każdy napad doprowadzony do połowy podnosi łup i XP następnego o step, najwyżej max razy.
        -- Kończy ją wpłata w banku, śmierć, areszt albo brak napadu przez window.
        chain = { window = 600000, step = 0.15, max = 5 },
        -- Każdy typ z tej listy da się obrabować; nowy typ = nowa linia.
        -- Łup rośnie równo przez cały time, a min-max to łup za cały napad.
        kinds = {
            food    = { time = 30000, min = 200,  max = 400,  stars = { 2, 2 }, xp = 20 },
            shop    = { time = 30000, min = 300,  max = 500,  stars = { 2, 2 }, xp = 25 },
            clothes = { time = 30000, min = 400,  max = 700,  stars = { 2, 2 }, xp = 30 },
            bar     = { time = 30000, min = 300,  max = 600,  stars = { 2, 2 }, xp = 25 },
            club    = { time = 40000, min = 600,  max = 1000, stars = { 2, 3 }, xp = 40 },
            garage  = { time = 40000, min = 500,  max = 900,  stars = { 2, 3 }, xp = 35 },
            dealer  = { time = 45000, min = 900,  max = 1500, stars = { 2, 3 }, xp = 50 },
            guns    = { time = 45000, min = 1000, max = 1800, stars = { 3, 4 }, xp = 60 },
            bank    = { time = 60000, min = 4000, max = 7000, stars = { 4, 6 }, xp = 150, eventOnly = true },
        },
    },

    redzone = {                     -- walki cywilów, gdy nie ma policji (server/redzone.lua)
        places = { 28, 37, 41, 39 },  -- ID miejsc na środek strefy, z dala od startu
        radius = 200, move = 600000, broadcast = 5000,
        sprite = 77,                -- ikona z nazwą na środku stałej strefy
        -- stałe strefy, także przy policji; obiekty z plików mapy, up = wstanie na punktach dróg z mapy
        always = {
            { key = "casino", x = -1240.0, y = 1884.0, z = 6.4, radius = 110, up = { -- stare kasyno, Alderney
                { x = -1183.5, y = 1904.4, z = 6.5 }, { x = -1304.3, y = 1916.9, z = 6.4 }, { x = -1275.3, y = 1843.0, z = 6.5 } } },
            { key = "sprunk", x = -1572.0, y = 161.0, z = 13.0, radius = 100, up = { -- stara fabryka Sprunka, Alderney
                { x = -1488.5, y = 205.5, z = 10.8 }, { x = -1630.7, y = 181.2, z = 12.5 }, { x = -1585.6, y = 67.5, z = 10.3 } } },
            { key = "airport", x = 2151.0, y = 794.0, z = 5.8, radius = 150, up = { -- hangar na lotnisku Francis
                { x = 2240.1, y = 850.0, z = 5.8 }, { x = 2038.2, y = 878.7, z = 6.9 }, { x = 2199.4, y = 660.0, z = 6.1 } } },
            { key = "swings", x = 1215.0, y = -492.0, z = 14.0, radius = 80, up = { -- huśtawki, Firefly Projects
                { x = 1280.1, y = -456.9, z = 15.1 }, { x = 1183.2, y = -461.6, z = 14.0 }, { x = 1201.1, y = -553.5, z = 14.0 } } },
            { key = "funfair", x = 1015.0, y = -660.0, z = 14.2, radius = 100, up = { -- wesołe miasteczko, Firefly Island
                { x = 1087.8, y = -616.5, z = 13.5 }, { x = 954.4, y = -622.3, z = 14.3 }, { x = 1083.2, y = -642.9, z = 13.4 } } },
        },
        quiet = 120000, civs = 2,   -- tyle bez policji i tylu cywilów, żeby ruszyła
        closing = 60000,
        cash = 150, xp = 15,        -- za zabójstwo, do ręki; limit pary jak przy innych nagrodach
        streaks = { { 3, 1.5 }, { 5, 2 }, { 10, 3 } }, -- {seria, mnożnik kasy}
        leader = 3, bounty = 300,   -- od tej serii lider ma nagrodę za głowę
        respawn = 5000, edge = 150, -- wstanie w miejscu najwyżej tyle od brzegu koła
        protect = 5000,             -- ochrona po wstaniu
        gun = { weapon = "pistol", cooldown = 600000 },
    },

    -- Bankomaty z mapy gry: miejsca typu point i lista z bazy. Resztę zbiera klient administratora, gdy ten jeździ po mieście (client/atm.lua).
    atm = {
        models = { "CJ_NEW_ATM", "GB_cashmachine01", "GB_cashmachine02", "kmb_atm1", "kmb_atm2", "kmb_atm3" },
        sprite = 78, talk = 2.5, radius = 5, -- ikona; z tylu metrów działa klawisz; tyle przyjmuje serwer
        range = 25, exact = 0.7, step = 500, -- szukanie: zasięg i dokładność w metrach, co tyle ms
        max = 200,
    },
    -- Tor motocyklowy. NIESPRAWDZONE w grze: wysokości, przeszkody i czasy medali w sekundach.
    bike = {
        sprite = 65, talk = 3, limit = 80, model = "SANCHEZ",
        radius = 5, check = 14, -- bramka u klienta i na serwerze; serwer zna pozycję co sekundę, więc na zakręcie ścina drogę
        time = 240000, grace = 3000, cooldown = 600000, countdown = 3, tick = 200,
        ahead = 4, side = 3, offset = 1.2, barrierEvery = 4, width = 1.8, height = 1.2,
        cone = "BM_CONE_1", drum = "BM_drum_1", barrier = "CJ_BARRIER_8",
        medals = { "gold", "silver", "bronze" },
        rewards = {
            gold = { money = 600, xp = 60 }, silver = { money = 400, xp = 45 },
            bronze = { money = 250, xp = 30 }, late = { money = 100, xp = 15 },
        },
        tracks = {
            { gold = 48, silver = 60, bronze = 80, gates = { -- Nabrzeże Broker
                { x = 1300.7, y = -708.3, z = 8.1 },
                { x = 1271.5, y = -709.4, z = 8.2 },
                { x = 1243.1, y = -713.4, z = 9.1 },
                { x = 1213.4, y = -718.7, z = 8.2 },
                { x = 1183.1, y = -726.9, z = 6.9 },
                { x = 1155.3, y = -735.0, z = 8.3 },
                { x = 1124.1, y = -747.0, z = 7.7 },
                { x = 1095.3, y = -753.7, z = 7.5 },
                { x = 1067.2, y = -751.0, z = 6.9 },
                { x = 1034.7, y = -751.7, z = 5.3 },
                { x = 1005.3, y = -753.2, z = 6.4 },
                { x = 972.5, y = -752.7, z = 5.8 },
                { x = 938.2, y = -754.0, z = 8.7 },
                { x = 911.8, y = -743.6, z = 10.8 },
                { x = 902.0, y = -717.9, z = 12.4 },
                { x = 896.4, y = -687.0, z = 12.8 },
                { x = 884.6, y = -658.7, z = 11.4 },
                { x = 871.5, y = -632.8, z = 12.5 },
                { x = 864.3, y = -603.8, z = 11.1 },
            } },
            { gold = 38, silver = 50, bronze = 70, gates = { -- Westdyke
                { x = -894.4, y = 1714.3, z = 18.8 },
                { x = -913.4, y = 1686.1, z = 23.6 },
                { x = -932.2, y = 1674.9, z = 23.9 },
                { x = -938.0, y = 1704.0, z = 22.3 },
                { x = -932.9, y = 1736.4, z = 20.3 },
                { x = -924.4, y = 1764.9, z = 19.2 },
                { x = -916.4, y = 1792.3, z = 19.7 },
                { x = -918.3, y = 1822.7, z = 21.8 },
                { x = -936.8, y = 1850.6, z = 22.6 },
                { x = -960.1, y = 1865.8, z = 22.8 },
                { x = -981.4, y = 1840.0, z = 22.5 },
                { x = -976.7, y = 1806.5, z = 22.5 },
                { x = -960.1, y = 1790.1, z = 20.9 },
            } },
            -- Rajd: droga techniczna wokół pasów lotniska, własne auto i szersze bramki; pobocze zamiast slalomu.
            -- NIESPRAWDZONE w grze: dojazd do startu i czasy na medale
            { gold = 85, silver = 100, bronze = 130, name = "rally", model = "SULTANRS", radius = 7, side = 5.5, offset = 6, gates = {
                { x = 2232.3, y = 170.6, z = 6.0 },
                { x = 2179.6, y = 170.6, z = 6.0 },
                { x = 2154.3, y = 169.5, z = 6.0 },
                { x = 2127.5, y = 151.3, z = 6.0 },
                { x = 2122.9, y = 98.8, z = 6.0 },
                { x = 2134.2, y = 80.2, z = 6.0 },
                { x = 2186.0, y = 80.2, z = 6.0 },
                { x = 2227.7, y = 80.2, z = 6.0 },
                { x = 2267.7, y = 58.8, z = 6.0 },
                { x = 2296.4, y = 27.4, z = 6.0 },
                { x = 2300.7, y = 0.8, z = 6.0 },
                { x = 2279.7, y = -49.6, z = 6.0 },
                { x = 2273.3, y = -75.5, z = 6.0 },
                { x = 2292.1, y = -124.6, z = 6.0 },
                { x = 2304.9, y = -145.3, z = 6.0 },
                { x = 2329.3, y = -140.5, z = 6.0 },
                { x = 2363.9, y = -103.3, z = 6.0 },
                { x = 2395.8, y = -61.2, z = 6.0 },
                { x = 2426.3, y = -23.0, z = 6.0 },
                { x = 2462.0, y = 13.2, z = 6.0 },
                { x = 2505.1, y = 43.4, z = 6.0 },
                { x = 2536.7, y = 79.5, z = 6.0 },
                { x = 2565.8, y = 122.7, z = 6.0 },
                { x = 2597.0, y = 160.5, z = 6.0 },
                { x = 2628.5, y = 196.2, z = 6.1 },
                { x = 2663.6, y = 232.1, z = 6.1 },
                { x = 2697.2, y = 266.1, z = 6.1 },
                { x = 2729.7, y = 304.0, z = 6.1 },
                { x = 2759.2, y = 339.3, z = 6.1 },
                { x = 2786.9, y = 374.1, z = 5.8 },
                { x = 2825.6, y = 379.5, z = 5.8 },
                { x = 2836.1, y = 399.0, z = 5.8 },
                { x = 2840.3, y = 449.6, z = 6.0 },
                { x = 2836.7, y = 474.9, z = 6.0 },
                { x = 2815.0, y = 484.4, z = 6.0 },
                { x = 2785.1, y = 473.7, z = 6.0 },
                { x = 2745.1, y = 496.1, z = 6.0 },
                { x = 2707.0, y = 528.4, z = 6.0 },
                { x = 2670.9, y = 565.3, z = 6.0 },
                { x = 2636.2, y = 606.3, z = 6.0 },
                { x = 2611.1, y = 650.7, z = 6.0 },
                { x = 2571.5, y = 674.5, z = 6.0 },
                { x = 2532.0, y = 698.8, z = 6.0 },
                { x = 2493.2, y = 723.8, z = 6.0 },
                { x = 2455.2, y = 753.4, z = 6.0 },
                { x = 2419.2, y = 794.7, z = 6.0 },
            } },
        },
    },

    -- Skoki ze spadochronem (server/jump.lua, client/jump.lua). Punkty z paths.ipl gry, poza ruchem ulicznym; NIESPRAWDZONE w grze.
    jump = {
        height = 400, radius = 40, bull = 5, -- start tyle nad ziemią; cel i sam środek w metrach
        minTime = 15000, time = 240000,
        money = 500, xp = 60, cooldown = 600000, -- za sam środek; na brzegu koła połowa
        sprite = 106, talk = 3, model = "E2_Parachute", canopy = 5.0,
        open = 20, auto = 80,       -- od tylu metrów nad ziemią działa klawisz; w skoku tu otwiera się sam
        speed = 14, sink = 5, fast = { 20, 8 }, slow = { 7, 3.5 }, turn = 60, -- m/s; W i S; stopnie na sekundę
        spots = {                   -- z = pozycja postaci; to = środek celu
            { x = -349.0, y = -660.4, z = 5.0, to = { x = -488.4, y = -874.8, z = 5.0 } }, -- Castle Gardens, wyspa ze statuą
            { x = 865.5, y = -608.5, z = 12.5, to = { x = 1129.7, y = -745.1, z = 8.2 } }, -- Broker, nabrzeże na południu
            { x = -1240.6, y = -576.3, z = 3.0, to = { x = -1697.0, y = -279.4, z = 2.9 } }, -- Alderney, tereny przemysłowe
            { x = -931.6, y = 1669.6, z = 24.1, to = { x = -756.4, y = 1450.9, z = 2.4 } }, -- północne Alderney, brzeg
            { x = 2383.2, y = 270.2, z = 6.3, to = { x = 2393.9, y = 511.4, z = 6.3 } }, -- lotnisko
        },
    },
    medic = {
        reviveDistance = 3,
        health = 200,               -- zdrowie po podniesieniu (poniżej 100 gracz ginie)
        minDown = 5000,             -- szybsze podniesienie nie daje nagrody
        nearDistance = 200,         -- medyk w tym promieniu: ranny czeka na niego; inaczej od razu szpital
        respawnDelay = 3000,        -- "od razu": tyle leży, żeby serwer zdążył policzyć strzał zabójcy
        respawnAfter = 30000,       -- mimo medyka obok ranny może wtedy wybrać szpital
        hospitalFee = 100,
        dropTime = 300000, dropRadius = 4, dropWarn = 60000, -- gotówka z ręki leży tyle ms tam, gdzie ranny padł; podniesie ją tylko on
        reward = 200, xp = 40,
    },
    -- Mechanik. Stan auta zna tylko klient kierowcy; progi do sprawdzenia w grze.
    mech = {
        damaged = 700,              -- niższe zdrowie karoserii albo silnika (pełne = 1000) = auto do naprawy
        carDistance = 40,           -- dalej od swojego auta zgłoszenie znika
        repairDistance = 6,         -- mechanik od auta
        nearDistance = 50,          -- uszkodzone auto w tym promieniu mechanik naprawi także bez wezwania
        minBroken = 5000,           -- szybsza naprawa nie daje nagrody
        callCooldown = 30000,
        sprite = 75,
        reward = 150, xp = 30,
        wreck = { models = { "EMPEROR2", "ESPERANTO", "WILLARD" }, health = 300.0 }, -- auto przy zadaniu "wreck"
    },
    pairCooldown = 600000,          -- ta sama para graczy: nagroda za areszt, zabicie, podniesienie lub naprawę najwyżej tak często
    rewardCooldown = 30000,         -- a jeden gracz: nagroda tego samego rodzaju najwyżej tak często

    -- Prywatne auta cywila, kupowane w salonie. group = zakładka w salonie.
    carGroups = { "cars", "sport", "drift", "suv", "bikes" }, -- zakładki salonu i /cars GRUPA
    cars = {
        manana      = { group = "cars",  model = "MANANA",      price = 1800, level = 1 },
        blista      = { group = "cars",  model = "BLISTA",      price = 2500, level = 1 },
        caddy       = { group = "cars",  model = "CADDY",       price = 3000, level = 2 },
        peyote      = { group = "cars",  model = "PEYOTE",      price = 4500, level = 3 },
        voodoo      = { group = "cars",  model = "VOODOO",      price = 6000, level = 4 },
        ruiner      = { group = "cars",  model = "RUINER",      price = 7000, level = 4 },
        buccaneer   = { group = "cars",  model = "BUCCANEER",   price = 8000, level = 5 },
        vigero      = { group = "cars",  model = "VIGERO",      price = 9500, level = 5 },
        stallion    = { group = "cars",  model = "STALION",     price = 10500, level = 6 },
        sabre       = { group = "cars",  model = "SABRE",       price = 12000, level = 6 },
        dukes       = { group = "cars",  model = "DUKES",       price = 15000, level = 7 },
        slamvan     = { group = "cars",  model = "SLAMVAN",     price = 18000, level = 8 },
        sabregt     = { group = "cars",  model = "SABREGT",     price = 22000, level = 9 },
        tampa       = { group = "cars",  model = "TAMPA",       price = 26000, level = 10 },
        cognoscenti = { group = "cars",  model = "COGNOSCENTI", price = 100000, level = 20 },
        superd      = { group = "cars",  model = "SUPERD",      price = 180000, level = 27 },
        stretch     = { group = "cars",  model = "STRETCH",     price = 250000, level = 30 },
        futo        = { group = "sport", model = "FUTO",        price = 5000, level = 3 },
        sentinel    = { group = "sport", model = "SENTINEL",    price = 17000, level = 7 },
        sultan      = { group = "sport", model = "SULTAN",      price = 20000, level = 8 },
        schafter    = { group = "sport", model = "SCHAFTER3",   price = 30000, level = 10 },
        buffalo     = { group = "sport", model = "BUFFALO",     price = 38000, level = 11 },
        feltzer     = { group = "sport", model = "FELTZER",     price = 43000, level = 12 },
        sultanrs    = { group = "sport", model = "SULTANRS",    price = 50000, level = 14 },
        banshee     = { group = "sport", model = "BANSHEE",     price = 58000, level = 15 },
        supergt     = { group = "sport", model = "SUPERGT",     price = 65000, level = 16 },
        coquette    = { group = "sport", model = "COQUETTE",    price = 72000, level = 17 },
        comet       = { group = "sport", model = "COMET",       price = 80000, level = 18 },
        f620        = { group = "sport", model = "F620",        price = 110000, level = 21 },
        turismo     = { group = "sport", model = "TURISMO",     price = 125000, level = 22 },
        infernus    = { group = "sport", model = "INFERNUS",    price = 150000, level = 25 },
        bullet      = { group = "sport", model = "BULLET",      price = 200000, level = 28 },
        -- driftowozy: te same modele co wyżej, osobny klucz i zakup; mniejszą przyczepność ustawia im client/drift.lua
        drift_futo     = { group = "drift", model = "FUTO",     price = 8000, level = 4 },
        drift_sentinel = { group = "drift", model = "SENTINEL", price = 24000, level = 8 },
        drift_sabregt  = { group = "drift", model = "SABREGT",  price = 30000, level = 10 },
        drift_buffalo  = { group = "drift", model = "BUFFALO",  price = 50000, level = 13 },
        drift_banshee  = { group = "drift", model = "BANSHEE",  price = 74000, level = 17 },
        drift_comet    = { group = "drift", model = "COMET",    price = 100000, level = 20 },
        landstalker = { group = "suv",   model = "LANDSTALKER", price = 14000, level = 6 },
        rebla       = { group = "suv",   model = "REBLA",       price = 19000, level = 7 },
        cavalcade   = { group = "suv",   model = "CAVALCADE",   price = 27000, level = 9 },
        huntley     = { group = "suv",   model = "HUNTLEY",     price = 32000, level = 10 },
        patriot     = { group = "suv",   model = "PATRIOT",     price = 35000, level = 11 },
        serrano     = { group = "suv",   model = "SERRANO",     price = 46000, level = 13 },
        cavalcade2  = { group = "suv",   model = "CAVALCADE2",  price = 60000, level = 15 },
        faggio      = { group = "bikes", model = "FAGGIO",      price = 800, level = 1 },
        faggio2     = { group = "bikes", model = "FAGGIO2",     price = 1500, level = 1 },
        sanchez     = { group = "bikes", model = "SANCHEZ",     price = 4000, level = 2 },
        pcj         = { group = "bikes", model = "PCJ",         price = 7000, level = 4 },
        vader       = { group = "bikes", model = "VADER",       price = 10000, level = 5 },
        zombie      = { group = "bikes", model = "ZOMBIEB",     price = 13000, level = 6 },
        nrg         = { group = "bikes", model = "NRG900",      price = 16000, level = 7 },
        bobber      = { group = "bikes", model = "BOBBER",      price = 21000, level = 8 },
        bati        = { group = "bikes", model = "BATI2",       price = 28000, level = 9 },
        akuma       = { group = "bikes", model = "AKUMA",       price = 34000, level = 11 },
        hexer       = { group = "bikes", model = "HEXER",       price = 42000, level = 12 },
        double      = { group = "bikes", model = "DOUBLE",      price = 52000, level = 14 },
        hakuchou    = { group = "bikes", model = "HAKUCHOU",    price = 70000, level = 17 },
        hellfury    = { group = "bikes", model = "HELLFURY",    price = 90000, level = 19 },
    },
    carSell = 0.5,                  -- tyle ceny wraca przy sprzedaży
    -- numer koloru z gry -> RGB z https://happinessmp.net/docs/game/vehicle
    carColours = {
        { 0, "0A0A0A" }, { 133, "FFFFFF" }, { 25, "B6B6B6" }, { 3, "58595A" }, { 27, "E20606" }, { 35, "9E0000" },
        { 131, "FC2600" }, { 132, "FC6D00" }, { 89, "F5890F" }, { 127, "D78E10" }, { 91, "8E8C46" }, { 59, "47783C" },
        { 51, "2E5B20" }, { 53, "304F45" }, { 118, "0F6A89" }, { 128, "2A77A1" }, { 63, "4C75B7" }, { 74, "0E316D" },
        { 124, "86446E" }, { 101, "7C1B44" }, { 90, "917347" }, { 106, "624428" },
    },
    serviceCars = {                 -- darmowe auta służbowe; najwyższe dostępne na danym poziomie
        cop = { { model = "POLICE", level = 1 }, { model = "POLICE2", level = 5 }, { model = "POLPATRIOT", level = 10 }, { model = "FBI", level = 15 }, { model = "NOOSE", level = 20 } },
        med = { { model = "AMBULANCE", level = 1 } },
        mech = { { model = "BOBCAT", level = 1 } }, -- TOWTRUCK jest tylko w epizodzie 1, a serwer ma 2
        taxi = { { model = "TAXI", level = 1 } },   -- cywil w czasie zmiany na taksówce
    },
    carCooldown = 60000,
    garage = { places = { base = true, garage = true, dealer = true }, carDistance = 12, sprite = 79 },
    -- Lakiernia w miejscach typu garage. Płaci się za każdą zmienioną rzecz, prywatne auto zapamiętuje wygląd.
    workshop = {
        paint = 400,                -- kolor główny i drugi razem
        gloss = 150, livery = 500, extras = 200,
        -- "Lakieruj i zgub policję": tylko w aucie, do max gwiazdek i bez policjanta w promieniu police.chaseDistance
        stars = { max = 3, price = 500, cooldown = 600000 }, -- price za każdą gwiazdkę, oprócz lakieru
    },

    jobs = {                        -- zadania z NPC, działają na pustym serwerze
        patrol  = { role = "cop" }, -- zgłoszenie na mieście
        patient = { role = "med" }, -- pacjent w terenie
        wreck = { role = "mech", onFoot = true }, -- zepsute auto w terenie; liczy się dopiero po wyjściu ze swojego
    },
    -- zadania z etapami (server/service.lua), płatne jak job; counts = jako co liczą się w wyzwaniach i premiach
    service = {
        blood = { role = "med", counts = "patient", speed = 15, extra = 60000 }, -- czas dostawy = droga / speed + extra
        witness = { role = "cop", counts = "patrol", stops = 3 },
        -- Taksówka: kurs za kursem aż do /quit. Kolejne kursy bez przerwy płacą o streak więcej (najwyżej max razy),
        -- a dojazd szybszy niż droga / speed daje napiwek. stop = najwyższa prędkość (m/s) przy wsiadaniu.
        taxi = { role = "civ", counts = "taxi", base = 60, perKm = 280, xpBase = 8, xpPerKm = 22,
            streak = 0.1, max = 5, tip = 0.25, speed = 14, stop = 5 },
    },
    -- NIESPRAWDZONE w grze: pas, dojazdy, stan MULE i stawki.
    trucker = {
        sprite = 33, talk = 3, heading = 270, full = 1000,
        lane = { -294, -308, -322 }, y = -610, z = 5.1, halfLength = 6.5, halfWidth = 2.8,
        stops = { 18, 19, 20, 21, 23, 25, 28, 29, 37, 40, 45 },
        orders = 8, ttl = 180000, stagger = 15000, startRadius = 32, poll = 2000,
        distance = 1200, radius = 16, stop = 1, unload = 5000, speed = 32,
        base = 70, perKm = 350, chain = 4, limit = 3, back = 90,
        -- kontrola policji: metry, przerwa na kierowcę (ms), nagroda za kontrabandę; tip = szansa na donos przy załadunku
        inspect = { distance = 6, cooldown = 120000, reward = 300, xp = 40, tip = 0.3 },
        cargo = {                   -- model: tym i tylko tym autem wozi się ładunek
            { key = "produce", van = true, model = "BURRITO", level = 1, premium = 0, loss = 0.3 },
            { key = "tech", model = "MULE", level = 3, premium = 5, loss = 0.8 },
            { key = "express", van = true, model = "BURRITO", level = 4, premium = 8, loss = 0.4, speed = 10 },
            { key = "fuel", model = "MULE", level = 6, premium = 10, loss = 1.5 },
            { key = "contraband", van = true, model = "BURRITO", level = 2, premium = 60, loss = 0.3, illegal = true },
        },
    },

    job = {
        minDistance = 250, maxDistance = 1500, -- odległość celu od gracza
        radius = 25,
        maxSpeed = 45,              -- m/s; szybszy dojazd jest odrzucany
        timeout = 900000,
        base = 50, perKm = 220,     -- wypłata = base + perKm * km
        xpBase = 5, xpPerKm = 20,
        cooldown = 60000,           -- między początkami zadań
        resume = 300000,            -- tyle po rozłączeniu zadanie czeka na powrót gracza
    },

    -- Eksport: ukradnij z ulicy poszukiwane auto i dowieź do doków. Nie dawać tu aut z cars ani serviceCars.
    export = {
        models = { "FEROCI", "ORACLE", "PRES", "SCHAFTER", "ADMIRAL", "INTRUDER", "CHAVOS", "LOKUS", "PMP600", "WASHINGTON" },
        minDistance = 400,          -- bliżej doków kradzież się nie liczy
        reward = 1500, xp = 60,     -- gotówka do ręki
        cooldown = 300000,          -- przerwa gracza po dostawie
        rotate = 900000,            -- co ile zmienia się poszukiwane auto
        broadcast = 10000,
    },

    market = {
        stars = 3, price = 0.75,
        -- ID miejsc typu point i wskazówki (dzielnice) do nich.
        spots = {
            { id = 31, hint = "market_slopes" }, { id = 33, hint = "market_exchange" },
            { id = 28, hint = "market_bohan" }, { id = 39, hint = "market_leftwood" },
            { id = 27, hint = "market_lancaster" },
        },
    },

    event = {
        kinds = { "bank", "convoy", "hot", "case" },
        hotPlaces = { 11, 3, 9, 14 }, -- kluby na Algonquin, Broker, przy Middle Park, Bohan
        hotRadius = 300, hotBonus = 0.5,
        duration = 300000,
        holdTime = 20000,           -- tyle trzeba stać przy gotówce z konwoju
        radius = 10,
        convoyMin = 1500, convoyMax = 3000, convoyXp = 80,
        secureReward = 800, secureXp = 80, -- policjant zabezpiecza gotówkę
        case = {                    -- zaginiona walizka; zabiera się ją z event.radius metrów
            radii = { 600, 300, 150 }, -- kolejne koła, potem dokładny punkt; etapy trwają po równo
            shift = 0.8,            -- o ile (część promienia) środek koła bywa odsunięty od walizki
            cashMin = 1500, cashMax = 2500, xp = 60,
            secureReward = 600, secureXp = 60, -- policjant albo medyk oddaje walizkę
        },
    },

    director = {
        pause = 180000,             -- przerwa między zdarzeniami
        -- godzina zdarzeń: codziennie o tej godzinie (czas serwera) krótsza przerwa i nagrody razy hourBonus
        hour = 20, hourPause = 60000, hourBonus = 1.5,
        -- nagrody zdarzeń: +perPlayer za każdego aktywnego ponad freePlayers, najwyżej maxBonus
        freePlayers = 4, perPlayer = 0.03, maxBonus = 0.3,
    },
    hill = {                        -- król wzgórza: punkt za sekundę
        radius = 25, duration = 300000,
        minScore = 60,              -- poniżej bez nagrody
        cash = { 1500, 900, 500 }, xp = { 80, 50, 30 }, -- miejsca 1-3, gotówka do ręki
    },
    battle = {                      -- bitwa o sklep: liczy jak wzgórze, wygrywa jeden
        civs = 2, radius = 25, duration = 300000, minScore = 60,
        cash = { 1500 }, xp = { 80 },
        own = 600000,               -- tyle sklep należy do zwycięzcy
        cut = 0.1, cap = 1000,      -- udział z cudzego napadu i jego limit na jedno przejęcie
    },
    manhunt = {                     -- obława
        players = 3, accept = 20000, duration = 240000,
        update = 3000,              -- co ile pozycja uciekającego
        still = 45000,              -- tyle bez ruchu albo w bazie = przegrana
        lateHit = 3000,             -- tyle po śmierci czekamy na spóźnione trafienie
        cooldown = 1800000,         -- ten sam gracz znów może uciekać
        reward = 800, xp = 60,      -- za zatrzymanie, na konto
        prize = 2000, prizeXp = 100, -- za przetrwanie, do ręki
    },

    moneyLog = 5000,                -- od tej kwoty logujemy wpływ lub wydatek
    fileMissing = 2,                -- ENOENT z io.open
    minute = 60000,
    backupCheck = 60000,            -- co ile sprawdzać datę kopii
    radio = { tick = 1000, cooldown = 1000, backupCooldown = 30000, duration = 30000, sprite = 6, colour = 3 },

    party = {
        size = 4,
        inviteTime = 60000,         -- tyle ważne jest zaproszenie
        broadcast = 2000,           -- co ile członkowie dostają swoje pozycje
        shareDistance = 150, share = 0.25, -- członek w tym promieniu dostaje taką część XP kolegi
        chatLength = 120, chatBytes = 480, -- także radio (UTF-8)
    },

    -- Noc w klubie: codziennie, każdej nocy inny klub z places.
    club = {
        hour = 21, hours = 2,       -- czas serwera; musi skończyć się przed północą, bo limit jest na dobę
        radius = 25,                -- od lady, obejmuje parkiet
        every = 120000,             -- tyle zabawy na rundę; każda wymaga tańca albo zakupu i ruchu
        rounds = 10, xp = 15,       -- rund na noc i XP za rundę
        dance = 10000,              -- długość tańca
        dances = {                  -- zestaw i animacja z docs/ANIMACJE.md
            male = { { "amb@dance_maleidl_a", "loop_a" }, { "amb@dance_maleidl_b", "loop_b" } },
            female = { { "amb@dance_femidl_a", "loop_a" }, { "amb@dance_femidl_b", "loop_b" } },
        },
    },

    -- Kierowca na ucieczkę: premia od serwera, gdy pasażer z ekipy wpłaci łup.
    getaway = {
        distance = 60,              -- pozycje przychodzą co sekundę, więc w pędzie dzieli ich droga z tej sekundy
        minDistance = 800,          -- tyle metrów razem, gdy pasażer ma łup albo gwiazdki
        minLoot = 300,              -- tyle pasażer musi wpłacić
        window = 600000,            -- najpóźniej tyle po wspólnej jeździe
        money = 150, xp = 30,
    },

    gang = {
        cost = 5000,                -- założenie, z banku
        size = 12,                  -- członków
        nameMin = 3, nameMax = 20,  -- znaków
        inviteTime = 60000,
        top = 10,                   -- tyle gangów w rankingu
        -- poziom n wymaga levelXp * n * (n - 1) / 2; XP gangu to suma XP zdobytego przez członków w gangu
        levelXp = 1000, maxLevel = 10,
        levelBonus = 0.01,          -- tyle do nagród za każdy poziom ponad pierwszy
        colours = {                 -- blip = numer koloru gry (docs/NUMERY.md), hex = ten sam kolor w menu
            { key = "red", hex = "B41D00", blip = 29 }, { key = "orange", hex = "E66E00", blip = 26 },
            { key = "yellow", hex = "FFFF4B", blip = 46 }, { key = "green", hex = "09AF00", blip = 28 },
            { key = "teal", hex = "29978B", blip = 32 }, { key = "blue", hex = "3DA6EB", blip = 47 },
            { key = "purple", hex = "8000D2", blip = 27 }, { key = "pink", hex = "FF6FF6", blip = 53 },
        },
        turf = {
            places = { 1, 2, 19, 20, 21, 22, 36, 41, 42 }, -- ID miejsc na dworze; nazwy to teksty turf_ID
            radius = 40, freeColour = 1, -- kolor niczyjego terenu
            tick = 1000, time = 60000, -- tyle trzeba stać bez innego gangu
            hot = 10000,            -- tyle po walce teren jest jeszcze sporny, więc strzały nie dają gwiazdek
            payEvery = 600000, pay = 75, -- do banku gangu za każdy teren
        },
    },

    achievements = {
        kinds = { "rob", "arrest", "revive", "truck", "export", "escape", "patrol", "patient", "convoy",
            "taxi", "mug", "stash", "drift", "wreck", "repair" },
        groups = {
            { key = "jobs", kinds = { truck = true, taxi = true, patrol = true, patient = true, wreck = true } },
            { key = "aid", kinds = { patient = true, revive = true } },
            { key = "crime", kinds = { rob = true, escape = true, export = true } },
        },
        tiers = {
            { goal = 3, groupGoal = 10, money = 300, xp = 40 },
            { goal = 10, groupGoal = 50, money = 900, xp = 120 },
            { goal = 50, groupGoal = 100, money = 2500, xp = 350 },
        },
        weekly = { "arrest", "revive", "rob", "truck" }, limit = 5,
    },

    -- Wyzwania dnia: z każdej grupy jedno, codziennie następne. Każde da się zrobić samemu na pustym serwerze.
    daily = {
        groups = {
            { { key = "truck", goal = 3, money = 600, xp = 80 }, { key = "truck", goal = 5, money = 1100, xp = 130 },
              { key = "taxi", goal = 4, money = 800, xp = 100 }, { key = "drift", goal = 2, money = 600, xp = 80 } },
            { { key = "rob", goal = 2, money = 700, xp = 100 }, { key = "escape", goal = 1, money = 500, xp = 80 },
              { key = "export", goal = 1, money = 800, xp = 100 }, { key = "mug", goal = 5, money = 500, xp = 80 } },
            { { key = "patrol", goal = 3, money = 600, xp = 80 }, { key = "patient", goal = 3, money = 600, xp = 80 },
              { key = "wreck", goal = 3, money = 600, xp = 80 } },
        },
        allMoney = 1500, allXp = 150, -- za komplet
        -- pierwsze kroki: raz na konto, w kolejności pokazywanej w menu
        first = { { key = "car", goal = 1, money = 300, xp = 30 }, { key = "truck", goal = 1, money = 300, xp = 30 },
          { key = "rob", goal = 1, money = 400, xp = 40 } },
        firstMoney = 1000, firstXp = 100,
        streakBonus = 0.1, maxStreak = 7, -- każdy kolejny dzień z kompletem podnosi nagrodę za komplet
    },
    -- Bonus dnia tygodnia (1 = niedziela): mnoży kasę i XP za podane rzeczy.
    days = {
        { key = "all",     bonus = 1.25 }, -- bez kinds = wszystko
        { key = "truck", bonus = 1.5, kinds = { truck = true, taxi = true } },
        { key = "export",  bonus = 1.5, kinds = { export = true } },
        { key = "medic",   bonus = 1.5, kinds = { patient = true, revive = true, wreck = true, repair = true } },
        { key = "police",  bonus = 1.5, kinds = { patrol = true, arrest = true } },
        { key = "rob",     bonus = 1.5, kinds = { rob = true } },
        { key = "convoy",  bonus = 2,   kinds = { convoy = true } },
    },

    -- Ludzie za ladą i na mieście. Stoją tylko u klienta, serwer o nich nie wie.
    markers = {                     -- koła na ziemi przy miejscach; ikony na mapie są niezależne
        distance = 40, text = 30,   -- z tylu metrów widać koło i napis; warsztat jest 25 m od startu
        height = 1.4, scale = 0.35, hintScale = 0.28, line = 0.025, -- napis: metry nad miejscem, wielkość nazwy i podpowiedzi, odstęp
        colours = {                 -- typ miejsca -> kolor koła; bez wpisu nie ma koła
            base = { 255, 170, 0 }, garage = { 0, 190, 255 }, dealer = { 170, 90, 255 }, guns = { 230, 50, 50 },
            bank = { 40, 170, 70 }, clothes = { 255, 110, 190 }, hospital = { 120, 235, 215 }, police = { 60, 110, 255 },
            docks = { 255, 120, 60 }, yard = { 255, 170, 0 }, shop = { 240, 240, 240 }, food = { 240, 240, 240 }, bar = { 240, 240, 240 }, club = { 240, 240, 240 },
        },
    },
    npc = {
        distance = 60,              -- dalej znikają
        inside = 25,                -- za ladą dopiero z tylu metrów, gdy wnętrze jest już wczytane
        fall = 4,                   -- kto spadł o tyle, tego stawiamy od nowa
        push = 1.5, back = 5000,    -- przepchnięty o tyle metrów wraca na miejsce, najwyżej raz na back ms
        talk = 3,                   -- z tylu metrów działa klawisz
        -- co robią, gdy stoją: { zestaw, animacja } z docs/ANIMACJE.md albo "phone"; typ miejsca, a bez niego płeć
        idle = 9000,                -- przerwa między animacjami, do dwóch razy dłuższa
        idles = {
            chatA = { { "amb@nightclub_ext", "street_chat_a" } },
            chatB = { { "amb@nightclub_ext", "street_chat_b" } },
            male = { { "amb@standing_male", "crick_neck" }, { "amb@standing_male", "look_around" }, { "amb@standing_male", "look_at_watch" } },
            female = { { "amb@standing_female", "look_around" }, { "amb@standing_female", "look_at_nails" }, { "amb@standing_female", "look_at_watch" } },
            shop = { { "amb@standing_vendor", "idle_a" }, { "amb@standing_vendor", "idle_b" }, { "amb@standing_vendor", "idle_c" } },
            food = { { "amb@standing_vendor", "idle_a" }, { "amb@standing_vendor", "idle_b" }, { "amb@standing_vendor", "idle_c" } },
            bar = { { "amb@bar", "wipe_counter" }, { "amb@bar", "clean_glass" } },
            club = { { "amb@bouncer_idles_a", "crack_knuckles" }, { "amb@bouncer_idles_a", "lookaround_b" }, { "amb@bouncer_idles_a", "shake_legs" } },
            garage = { { "amb@service_idles_b", "scratch_head" }, { "amb@misc", "aches_back" }, { "amb@standing_male", "look_around" } },
            dealer = { "phone", { "amb@standing_male", "look_at_watch" }, { "amb@standing_male", "look_around" } },
            docks = { "phone", { "amb@standing_male", "look_around" } }, yard = { "phone" }, truck = { "phone" }, taxi = { "phone" },
        },
        models = {                  -- typ miejsca -> możliwe modele (wybór stały dla miejsca)
            food = { "M_M_SHORTORDER", "F_Y_WAITRESS_01" }, shop = { "M_Y_SHOPASST_01", "M_M_KOREACOOK_01" },
            clothes = { "F_Y_SHOP_03", "F_Y_SHOP_04" }, bar = { "M_Y_BARMAN_01" }, club = { "M_Y_BOUNCER_01", "M_Y_BOUNCER_02" },
            garage = { "M_Y_MECHANIC_02" }, dealer = { "M_Y_BUSINESS_02", "M_M_BUSINESS_03" }, guns = { "M_M_GUNNUT_01" },
            bank = { "F_Y_BANK_01" }, hospital = { "F_Y_NURSE" }, police = { "M_M_FATCOP_01" }, base = { "M_M_LAWYER_01" },
            docks = { "M_Y_DODGY_01" }, yard = { "M_M_TRUCKER_01" }, patient = { "M_M_GENBUM_01", "F_O_MAID_01" },
            patrol = { "M_Y_STREETPUNK_04" }, taxi = { "F_Y_BUSINESS_01", "M_Y_BUSINESS_02" }, witness = { "M_M_GENBUM_01", "F_O_MAID_01" },
            wreck = { "M_Y_BUSINESS_02", "F_Y_BUSINESS_01" },
        },
    },
}

-- Miejsca na mapie. ID = numer na liście: nowe dopisywać na końcu, starych nie przestawiać.
-- Źródło: pliki mapy gry (wejścia do prawdziwych lokali, punkty ze skryptów ulicznych). Z inside: sprzedawca w
-- środku za ladą (z = podłoga + 1, dane wnętrz mlo), bez inside: 2 m przed drzwiami.
-- Drzwi mogą być zamknięte w multi, NIESPRAWDZONE w grze. Poprawki: /place, nowe miejsca: /mark TYP.
-- atBase: punkt należy do bazy, więc nie ma tam napadów, zdarzeń, celów zadań ani skrytek.
-- W miejscu stoi człowiek z Config.npc.models; heading (opcjonalny) = w którą stronę patrzy.
Config.places = {
    { kind = "clothes",  x = 10.8, y = -670.5, z = 14.9, heading = 0, inside = true }, -- Perseus, w głębi sklepu, twarzą do drzwi; do poprawienia w grze przez /place
    { kind = "clothes",  x = 22.3, y = 811.5, z = 14.8 }, -- Perseus
    { kind = "clothes",  x = 888.6, y = -447.9, z = 15.9, heading = 0, inside = true }, -- rosyjski sklep z ubraniami, za CJ_SKANK_COUNTER / CJ_till_2
    { kind = "food",     x = -170.8, y = 287.4, z = 14.8, heading = 90, inside = true }, -- Burger Shot, punkt foodServer
    { kind = "food",     x = 1637.9, y = 226.0, z = 25.2, heading = 270, inside = true }, -- Burger Shot, punkt foodServer
    { kind = "food",     x = 1111.0, y = 1584.5, z = 16.9, heading = 46, inside = true }, -- Burger Shot, punkt foodServer
    { kind = "food",     x = -1006.3, y = 1628.3, z = 24.3, heading = 180, inside = true }, -- Burger Shot, punkt foodServer
    { kind = "bar",      x = 935.8, y = -490.1, z = 15.5, heading = 180, inside = true }, -- bar Vlada, za vladbarbit2 (BM_pos)
    { kind = "bar",      x = 15.7, y = 981.7, z = 15.6, heading = 270, inside = true }, -- Superstar Cafe, za rscafe_bar
    { kind = "bar",      x = 1202.6, y = -673.3, z = 16.4, heading = 90, inside = true }, -- kręgielnia, punkt bowling_lane w recepcji
    { kind = "club",     x = -434.5, y = 354.9, z = 11.8, heading = 180, inside = true }, -- Hercules, za E2_HercBar (BM_pos)
    { kind = "club",     x = -483.3, y = 159.3, z = 7.5, heading = 180, inside = true }, -- Maisonette 9, za E2_cashtill
    { kind = "club",     x = -388.2, y = 439.6, z = 6.2, heading = 180, inside = true }, -- Bahama Mamas, tylny bar, za E2_cashtill
    { kind = "club",     x = 1189.8, y = 1703.3, z = 17.7, heading = 135, inside = true }, -- Triangle Club, w środku clambarmain
    { kind = "club",     x = 947.6, y = -270.4, z = 18.2, heading = 270, inside = true }, -- Perestroika, za Lev3_cab_Bar01
    { kind = "shop",     x = 1083.3, y = 648.5, z = 38.7, heading = 180, inside = true }, -- pralnia, za CJ_SHOP_Till_1
    { kind = "shop",     x = -333.2, y = 1388.3, z = 12.9, heading = 0, inside = true }, -- kafejka internetowa, za CJ_SHOP_Till_1
    { kind = "dealer",   x = 51.0, y = 808.0, z = 15.5 }, -- salon
    { kind = "dealer",   x = -1081.0, y = 1468.0, z = 24.0 }, -- salon
    { kind = "dealer",   x = -1487.0, y = 1131.0, z = 23.0 }, -- salon
    { kind = "garage",   x = 1055.5, y = -285.5, z = 21.3 }, -- lakiernia
    { kind = "bank",     x = -8.4, y = -464.7, z = 15.4, heading = 124, inside = true }, -- bank ze skarbcem, kasa w środku (lev4_bank3_tills); wejście: -29.9, -468.4, 15.4
    { kind = "hospital", x = 1249.4, y = 173.1, z = 33.0 }, -- Schottler
    { kind = "hospital", x = -1372.7, y = 1262.5, z = 23.0 }, -- szpital w Alderney
    { kind = "police",   x = -411.7, y = 1125.7, z = 13.4 }, -- parking komisariatu
    { kind = "point",    x = -220.3, y = 217.9, z = 14.7 }, -- bankomat
    { kind = "point",    x = 50.0, y = 1110.1, z = 14.7 }, -- bankomat
    { kind = "point",    x = 573.8, y = 1399.5, z = 11.0 }, -- bankomat
    { kind = "point",    x = 1197.9, y = 635.8, z = 38.7 }, -- bankomat
    { kind = "point",    x = 1318.6, y = -26.5, z = 27.2 }, -- bankomat
    { kind = "point",    x = 1158.4, y = -232.7, z = 22.0 }, -- bankomat
    { kind = "point",    x = 937.2, y = -554.9, z = 13.1 }, -- bankomat
    { kind = "point",    x = 213.8, y = -519.9, z = 9.1 }, -- bankomat
    { kind = "point",    x = -250.1, y = 1372.9, z = 25.0 }, -- bankomat
    { kind = "point",    x = -393.5, y = 1202.8, z = 14.8 }, -- bankomat
    { kind = "docks",    x = 729.6, y = 52.6, z = 6.9 }, -- drzwi w dokach Broker
    { kind = "point",    x = 1633.3, y = 437.3, z = 29.2 }, -- bankomat
    { kind = "point",    x = 1789.7, y = 843.1, z = 16.6 }, -- bankomat
    { kind = "point",    x = -1151.0, y = 1281.2, z = 23.6 }, -- bankomat
    { kind = "point",    x = -1242.9, y = 1124.7, z = 19.6 }, -- bankomat
    { kind = "guns",     x = 1055.4, y = 86.1, z = 34.2 }, -- sklep z bronią, Broker
    { kind = "guns",     x = 71.0, y = -343.1, z = 11.2 }, -- sklep z bronią, Chinatown
    { kind = "base",     x = -278.9, y = -604.8, z = 5.2 }, -- 4 m przed startem
    { kind = "garage",   x = -269.0, y = -627.0, z = 5.2, atBase = true }, -- warsztat przy bazie, wyspa między jezdniami pętli przed ratuszem
    { kind = "yard",     x = -2010.5, y = -444.0, z = 4.5 }, -- plac ciężarówek w Acter, Alderney
}

-- Obiekty z gry przy bazie. Każdy klient stawia je u siebie, serwer o nich nie wie. Modele i zasady: docs/SCENERIA.md
Config.scenery = {
    on = false,      -- wyłączone od 0.3.6: układ wchodził w ściany, nowy powstanie z pomiaru scan
    scan = { x1 = -360, x2 = -230, y1 = -670, y2 = -565, z = 5.1, near = 25, wait = 5000 }, -- mapa terenu do logu
    -- NIESPRAWDZONE w grze: układ, postacie, światła, kolizje i blokada aut
    limit = 83, crewLimit = 10, -- obiekty z autami i osobno ludzie
    hysteresis = 20, clear = 3, -- zapas przy usuwaniu i odstęp od gracza
    floor = 0.3, height = 2, radius = 0.45, lift = 1, poll = 500,
    bay = { x = 2, y = 6 }, -- półwymiary stanowiska; floor: pochyły grunt też liczy się jako przeszkoda
    lock = 2,
    -- Plac ciężarówek w Acter, działa także przy on = false. Miejsce policzone z plików mapy (WPL i IDE):
    -- pusty prostokąt area bez budynków, lane to przejazd. Drobnych przedmiotów mapy te pliki nie wymieniają.
    yard = {
        area = { x1 = -2043, x2 = -1984, y1 = -466, y2 = -435 },
        lane = { { -1999.1, -435 }, { -1998.9, -440.9 }, { -1999.6, -451.3 }, { -2020.3, -451.4 }, { -2032.1, -449.3 }, { -2042.4, -443.3 }, { -2050.1, -434.2 } },
        objects = {
            -- Naczepy na skos przy południowym ogrodzeniu, jak na placu gry w Acter
            { model = "EC_trailer_side_LSD", x = -2039.3, y = -459.2, z = 3.5, heading = 240 },
            { model = "EC_trailer_Pipe", x = -2032.6, y = -459.1, z = 3.5, heading = 238 },
            { model = "EC_trailer_side2", x = -2018.2, y = -459.2, z = 3.5, heading = 242 },
            -- Kontenery, bariera i opony
            { model = "BM_cont_blue_Low", x = -2003.5, y = -463.9, z = 3.5, heading = 90 },
            { model = "BM_cont_Red_low", x = -2003.2, y = -460.9, z = 3.5, heading = 87 },
            { model = "BM_cont_yellow_low", x = -1995.3, y = -462.3, z = 3.5, heading = 108 },
            { model = "BM_bigskip_Y", x = -1987.5, y = -462, z = 3.5, heading = 357 },
            { model = "CJ_BARRIER_7b", x = -2007.6, y = -457.4, z = 3.5, heading = 0 },
            { model = "EC_hbr_trucktyre", x = -1999, y = -457.2, z = 3.5, heading = 0 },
            { model = "EC_hbr_trucktyre", x = -1997.1, y = -457.9, z = 3.5, heading = 40 },
            { model = "BM_CONE_1", x = -2009.3, y = -457.3, z = 3.5, heading = 0 },
            { model = "BM_CONE_1", x = -2010.4, y = -458.6, z = 3.5, heading = 0 },
            { model = "BM_CONE_1", x = -2041.5, y = -457, z = 3.5, heading = 0 },
            -- Cysterna i drewno przy wschodnim brzegu
            { model = "EC_trailer_Ptank1", x = -1986.6, y = -441, z = 3.5, heading = 182 },
            { model = "CJ_IND_WOODPILE_5", x = -1991.4, y = -444.2, z = 3.5, heading = 0 },
            -- Biuro, automaty i toaleta
            { model = "CJ_PORTA_CABIN_1", x = -2016, y = -438.4, z = 3.5, heading = 0 },
            { model = "CJ_PORTA_CABIN_1", x = -2020.9, y = -438.2, z = 3.5, heading = 0 },
            { model = "BM_vend_soda1", x = -2012.7, y = -437.4, z = 3.5, heading = 0 },
            { model = "BM_vend_snak", x = -2011.6, y = -437.4, z = 3.5, heading = 0 },
            { model = "EC_hbr_bench_1", x = -2009.4, y = -437.3, z = 3.5, heading = 0 },
            { model = "CJ_BIN_1", x = -2007.3, y = -437.2, z = 3.5, heading = 0 },
            { model = "GB_portaloo01", x = -2005.2, y = -436.9, z = 3.5, heading = 3 },
            -- Skrzynie do załadunku i koksownik
            { model = "BM_IND_CRATE_03", x = -2034.6, y = -436.9, z = 3.5, heading = 0 },
            { model = "BM_IND_CRATE_02", x = -2033.2, y = -436.8, z = 3.5, heading = 4 },
            { model = "BM_IND_CRATE_02", x = -2034.3, y = -438.5, z = 3.5, heading = 350 },
            { model = "BM_IND_CRATE_01", x = -2031, y = -437.2, z = 3.5, heading = 8 },
            { model = "BM_cratepallate", x = -2028.6, y = -436.9, z = 3.5, heading = 0 },
            { model = "BM_cratepallate", x = -2027.2, y = -437.2, z = 3.5, heading = 8 },
            { model = "CJ_Pallet_trolly_2", x = -2025.9, y = -438.6, z = 3.5, heading = 20 },
            { model = "BM_drum_1", x = -2024.3, y = -436.1, z = 3.5, heading = 0 },
            { model = "BM_drum_10", x = -2024.3, y = -436.8, z = 3.5, heading = 0 },
            { model = "BM_drum_10", x = -2024.95, y = -436.4, z = 3.5, heading = 0 },
            { model = "CJ_BRIAZER", x = -2033.2, y = -441.2, z = 3.5, heading = 0 },
            -- Maszty oświetlenia w narożnikach
            { model = "CJ_IND_LIGHT_1", x = -2038.2, y = -436.6, z = 3.5, heading = 45 },
            { model = "CJ_IND_LIGHT_1", x = -1992.8, y = -437, z = 3.5, heading = 330 },
            { model = "CJ_IND_LIGHT_2", x = -1990.8, y = -465, z = 3.5, heading = 180 },
        },
        cars = {
            { model = "PHANTOM", x = -2022, y = -461.2, z = 3.5, heading = 60, colour = 27, colour2 = 111 },
            { model = "FORKLIFT", x = -2027, y = -441.8, z = 3.5, heading = 90, colour = 88, colour2 = 1, bay = { x = 1.6, y = 3.5 } },
        },
        people = {
            { model = "M_M_TRUCKER_01", x = -2012.2, y = -439.2, z = 4.5, heading = 0, idle = "truck" },
            { model = "M_Y_CONSTRUCT_01", x = -2034.4, y = -441, z = 4.5, heading = 270, idle = "male" },
            { model = "M_Y_CONSTRUCT_02", x = -2032, y = -441.1, z = 4.5, heading = 90, idle = "garage" },
        },
        lights = {
            { x = -2036, y = -439, z = 9, rgb = { 255, 236, 200 }, range = 18 },
            { x = -1996, y = -439, z = 9, rgb = { 255, 236, 200 }, range = 18 },
            { x = -1991, y = -462, z = 9, rgb = { 255, 236, 200 }, range = 18 },
            { x = -2016, y = -442, z = 7, rgb = { 255, 202, 143 }, range = 10 },
            { x = -2033.2, y = -441.2, z = 5, rgb = { 255, 120, 40 }, range = 5 },
        },
    },
    distance = 90,   -- z tylu metrów się pojawiają
    drop = 1.5,      -- gdy grunt różni się od z o więcej metrów, obiektu nie ma
    objects = {      -- z = grunt, nie wysokość postaci; gotową linię drukuje /obj MODEL (Config.dev)
        { model = "cj_SECURITY_hut_1", x = -268.8, y = -619.2, z = 4.1, heading = 0 }, -- budka warsztatu, na wyspie na północ od mechanika
        { model = "BM_generator_2", x = -266.1, y = -619.2, z = 4.1, heading = 90 }, -- agregat przy budce
        { model = "BM_drum_1", x = -270.3, y = -617.4, z = 4.1, heading = 0 }, -- beczka
        { model = "BM_drum_10", x = -269.6, y = -616.9, z = 4.1, heading = 0 }, -- beczka
        { model = "EC_hbr_trucktyre", x = -266.2, y = -617.3, z = 4.1, heading = 0 }, -- opona
        { model = "CJ_Pallet_trolly_2", x = -269.6, y = -613.2, z = 4.1, heading = 0 }, -- wózek
        { model = "CJ_IND_LIGHT_4", x = -267.9, y = -613.2, z = 4.1, heading = 0 }, -- lampa robocza
        { model = "BM_CONE_1", x = -271.3, y = -618.7, z = 4.1, heading = 0 }, -- cztery pachołki wyznaczają stanowisko
        { model = "BM_CONE_1", x = -271.6, y = -621.6, z = 4.1, heading = 0 },
        { model = "BM_CONE_1", x = -264.9, y = -618.0, z = 4.1, heading = 0 },
        { model = "BM_CONE_1", x = -265.1, y = -621.8, z = 4.1, heading = 0 },
        { model = "cj_parking_sign_1", x = -280.6, y = -588.9, z = 4.1, heading = 30 }, -- znak przy miejscach na auta
        { model = "NY_MAN_FD_LAMP1", x = -292.0, y = -606, z = 4.1, heading = 0 }, -- latarnia za miejscami na auta
        -- Informacja i poczekalnia za zachodnim końcem parkingu
        { model = "cj_SECURITY_hut_1", x = -296, y = -601, z = 4.1, heading = 120 },
        { model = "EC_hbr_bench_1", x = -293, y = -596, z = 4.1, heading = 30 },
        { model = "CJ_BIN_1", x = -291.2, y = -595, z = 4.1, heading = 0 },
        { model = "BM_vend_soda1", x = -296, y = -597.7, z = 4.1, heading = 120 },
        { model = "BM_vend_snak", x = -296.6, y = -596.6, z = 4.1, heading = 120 },
        { model = "NY_MAN_FD_LAMP1", x = -298, y = -603, z = 4.1, heading = 0 },
        -- Skraj parkingu
        { model = "EC_hbr_bench_1", x = -285, y = -590, z = 4.1, heading = 30 },
        { model = "CJ_BIN_1", x = -283.3, y = -589, z = 4.1, heading = 0 },
        { model = "NY_MAN_FD_LAMP1", x = -273, y = -585, z = 4.1, heading = 0 },
        { model = "CJ_BARRIER_8", x = -271, y = -583.2, z = 4.1, heading = 30 },
        { model = "CJ_BARRIER_8", x = -269, y = -582.1, z = 4.1, heading = 30 },
        -- Warsztat
        { model = "EC_hbr_trucktyre", x = -266.2, y = -615.8, z = 4.1, heading = 0 },
        { model = "CJ_IND_CRATE_2", x = -269.4, y = -615.3, z = 4.1, heading = 0 },
        -- Brama przy wschodnim wjeździe
        { model = "NY_MAN_FD_LAMP1", x = -254.732, y = -599.196, z = 4.1, heading = 30 },
        { model = "CJ_BARRIER_8", x = -253.606, y = -598.546, z = 4.1, heading = 30 },
        { model = "BM_CONE_1", x = -251.268, y = -597.196, z = 4.1, heading = 30 },
        { model = "NY_MAN_FD_LAMP1", x = -260.732, y = -588.804, z = 4.1, heading = 30 },
        { model = "CJ_BARRIER_8", x = -259.606, y = -588.154, z = 4.1, heading = 30 },
        { model = "BM_CONE_1", x = -257.268, y = -586.804, z = 4.1, heading = 30 },
        -- Kioski i zieleń
        { model = "GB_hotdogstand01", x = -301, y = -599, z = 4.1, heading = 90 },
        { model = "BM_newskiosk", x = -302, y = -593, z = 4.1, heading = 30 },
        { model = "GB_plantpotext01", x = -299, y = -595, z = 4.1, heading = 0 },
        { model = "GB_plantpotext01", x = -305, y = -594, z = 4.1, heading = 0 },
        { model = "GB_plantpotext03", x = -299, y = -600, z = 4.1, heading = 0 },
        { model = "GB_plantpotext01", x = -294, y = -594, z = 4.1, heading = 0 },
        { model = "EC_hbr_bench_1", x = -300, y = -589, z = 4.1, heading = 30 },
        { model = "EC_hbr_bench_1", x = -295, y = -590, z = 4.1, heading = 210 },
        { model = "CJ_BIN_1", x = -298, y = -588, z = 4.1, heading = 0 },
        { model = "CJ_BIN_1", x = -301, y = -602, z = 4.1, heading = 0 },
        { model = "NY_MAN_FD_LAMP1", x = -304, y = -598, z = 4.1, heading = 0 },
        -- Wjazd dla ciężarówek
        { model = "cj_parking_sign_1", x = -296, y = -605, z = 4.1, heading = 90 },
        { model = "cj_parking_sign_1", x = -296, y = -615, z = 4.1, heading = 90 },
        { model = "CJ_BARRIER_8", x = -295, y = -605, z = 4.1, heading = 0 },
        { model = "CJ_BARRIER_8", x = -295, y = -615, z = 4.1, heading = 0 },
        { model = "BM_CONE_1", x = -293, y = -606, z = 4.1, heading = 0 },
        { model = "BM_CONE_1", x = -293, y = -614, z = 4.1, heading = 0 },
        { model = "CJ_IND_LIGHT_4", x = -298, y = -615, z = 4.1, heading = 20 },
        { model = "CJ_IND_LIGHT_4", x = -322, y = -615, z = 4.1, heading = 330 },
        -- Załadunek
        { model = "BM_cont_blue", x = -338, y = -624, z = 4.1, heading = 0 },
        { model = "BM_cont_Red", x = -334.6, y = -624, z = 4.1, heading = 0 },
        { model = "BM_cratepallate", x = -331.5, y = -619, z = 4.1, heading = 0 },
        { model = "BM_cratepallate", x = -330, y = -619, z = 4.1, heading = 0 },
        { model = "BM_cratepallate", x = -331.5, y = -617.5, z = 4.1, heading = 0 },
        { model = "CJ_Pallet_trolly_2", x = -339, y = -616, z = 4.1, heading = 330 },
        { model = "CJ_IND_LIGHT_4", x = -341, y = -620, z = 4.1, heading = 310 },
        { model = "NY_MAN_FD_LAMP1", x = -344, y = -595, z = 4.1, heading = 0 },
        { model = "BM_drum_1", x = -332, y = -623, z = 4.1, heading = 0 },
        { model = "BM_drum_10", x = -331.2, y = -623, z = 4.1, heading = 0 },
        { model = "BM_drum_10", x = -332, y = -622.2, z = 4.1, heading = 0 },
        { model = "BM_drum_1", x = -331.2, y = -622.2, z = 4.1, heading = 0 },
        { model = "CJ_IND_CRATE_2", x = -337, y = -616, z = 4.1, heading = 0 },
        { model = "CJ_IND_CRATE_2", x = -337, y = -618, z = 4.1, heading = 0 },
        { model = "CJ_IND_CRATE_2", x = -335, y = -616, z = 4.1, heading = 0 },
        { model = "CJ_IND_CRATE_2", x = -335, y = -618, z = 4.1, heading = 0 },
        { model = "CJ_IND_CRATE_2", x = -333, y = -616, z = 4.1, heading = 0 },
        { model = "CJ_IND_CRATE_2", x = -333, y = -618, z = 4.1, heading = 0 },
        { model = "CJ_BARRIER_8", x = -302, y = -629, z = 4.1, heading = 0 },
        { model = "BM_CONE_1", x = -303, y = -613.8, z = 4.1, heading = 0 },
        { model = "CJ_BARRIER_8", x = -308, y = -629, z = 4.1, heading = 0 },
        { model = "BM_CONE_1", x = -309, y = -613.8, z = 4.1, heading = 0 },
        { model = "CJ_BARRIER_8", x = -314, y = -629, z = 4.1, heading = 0 },
        { model = "BM_CONE_1", x = -315, y = -613.8, z = 4.1, heading = 0 },
        { model = "CJ_BARRIER_8", x = -320, y = -629, z = 4.1, heading = 0 },
        { model = "BM_CONE_1", x = -321, y = -613.8, z = 4.1, heading = 0 },
        { model = "BM_CONE_1", x = -297, y = -613.8, z = 4.1, heading = 0 },
    },
    cars = {
        { model = "PHANTOM", x = -301, y = -621.5, z = 4.1, heading = 5, colour = 27, colour2 = 111 },
        { model = "MULE", x = -307, y = -621.5, z = 4.1, heading = 180, colour = 111, colour2 = 1 },
        { model = "BIFF", x = -313, y = -621.5, z = 4.1, heading = 355, colour = 89, colour2 = 0 },
        { model = "FLATBED", x = -319, y = -621.5, z = 4.1, heading = 0, colour = 64, colour2 = 111 },
        { model = "FORKLIFT", x = -325.5, y = -619, z = 4.1, heading = 90, colour = 88, colour2 = 1, bay = { x = 1.6, y = 3.5 } },
    },
    people = {
        { model = "M_M_BUSINESS_03", x = -299, y = -605, z = 5.1, heading = 180, idle = "truck" },
        { model = "M_Y_CONSTRUCT_01", x = -335, y = -614, z = 5.1, heading = 230, idle = "garage" },
        { model = "M_Y_CONSTRUCT_02", x = -330, y = -616, z = 5.1, heading = 120, idle = "male" },
        { model = "M_M_TRUCKER_01", x = -310, y = -615, z = 5.1, heading = 40, idle = "truck" },
        { model = "M_Y_MECHANIC_02", x = -265.5, y = -613, z = 5.1, heading = 110, idle = "garage" },
        { model = "F_Y_BUSINESS_01", x = -294.7, y = -597, z = 5.1, heading = 118, idle = "female" },
        { model = "M_Y_BUSINESS_01", x = -303, y = -604, z = 5.1, heading = 270, idle = "chatA" },
        { model = "M_M_SELLER_01", x = -301, y = -604, z = 5.1, heading = 90, idle = "chatB" },
        { model = "M_Y_VENDOR", x = -302.4, y = -599, z = 5.1, heading = 270, idle = "food" },
    },
    night = { start = 20, finish = 6, distance = 60, limit = 6, intensity = 1.8 },
    lights = {
        { x = -298, y = -603, z = 7, rgb = { 255, 202, 143 }, range = 10 },
        { x = -304, y = -598, z = 7, rgb = { 255, 202, 143 }, range = 9 },
        { x = -267.9, y = -613.2, z = 7, rgb = { 210, 235, 255 }, range = 12 },
        { x = -298, y = -615, z = 7, rgb = { 255, 161, 52 }, range = 12 },
        { x = -322, y = -615, z = 7, rgb = { 255, 161, 52 }, range = 15 },
        { x = -341, y = -620, z = 7, rgb = { 255, 161, 52 }, range = 13 },
    },
}

Config.bike.spots = {}
for i, track in ipairs(Config.bike.tracks) do
    Config.bike.spots[i] = track.gates[1]
    track.gates[1].name = track.name -- własna nazwa na mapie
end

Config.trucker.spots = { Config.scenery.people[1] }
