-- Wszystkie liczby trybu. Czas w ms, odległość w metrach, kasa w $.
-- Plik widzi też klient: nie wpisywać tu niczego tajnego.
Config = {
    version = "0.7.25",
    lang = "en",                    -- język przy pierwszym wejściu; gracz zmienia go przez /lang
    dev = true,                     -- komendy testowe (/kill /self /id /mark); na publicznym serwerze: false
    playerMap = true,               -- każdy gracz na radarze i dużej mapie; NIESPRAWDZONE w grze
    playerColours = { civ = 0, cop = 3, med = 4, mech = 5 }, -- numery kolorów gry (/colour N); poszukiwany ma kolor gwiazdek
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
    parking = {                     -- tu staje auto przywołane w bazie; pierwsze wolne. Środki miejsc z linii na asfalcie
        { x = -282.44, y = -595.62, z = 5.22, heading = 210.0 },
        { x = -275.19, y = -591.43, z = 5.22, heading = 210.0 },
        { x = -289.85, y = -599.89, z = 5.22, heading = 210.0 },
        { x = -269.89, y = -606.88, z = 5.22, heading = 120.0 },
        { x = -275.17, y = -614.77, z = 5.22, heading = 120.0 },
        { x = -267.94, y = -587.24, z = 5.22, heading = 210.0 },
    },
    baseRadius = 40,                -- w tym promieniu wolno zmienić rolę i kupować

    login = {
        refresh = 15000, cooldown = 12000,
        -- ujęcie z respa: łuk przed postacią (stopnie), side odsuwa ją w prawo od formularza
        camera = { near = 5.5, far = 7.5, arc = 35, low = 0.2, high = 1.4, side = 1.1, period = 48000, fov = 42.0 },
    },
    account = {
        keyDays = 30, keyLimit = 3,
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
    keys = { use = { id = 18, name = "E" }, menu = { id = 50, name = "M" }, tasks = { id = 65, name = "F7" },
        board = { id = 44, name = "Z" }, chat = { id = 20, name = "T" }, command = { id = 53, name = "/" },
        signalLeft = { id = 203, name = "LEFT" }, signalRight = { id = 205, name = "RIGHT" }, hazards = { id = 208, name = "DOWN" },
        hands = { id = 45, name = "X" },  -- pieszo; za kierownicą X to nitro
        -- NIESPRAWDZONE w grze: numery klawiszy i skróty J (apteczka), K (kamizelka)
        medkit = { id = 36, name = "J" }, vest = { id = 37, name = "K" },
        wheel = { id = 15, name = "TAB" } }, -- board i wheel: trzymany pokazuje tabelę graczy albo koło broni,
    -- Klawisze do wyboru w Ustawieniach; reszta jest zajęta przez grę albo tryb.
    bindable = { B = 48, I = 23, J = 36, K = 37, L = 38, O = 24, U = 22, Y = 21 },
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

    roles = {                       -- weapons = broń za darmo; mocniejszą policja dostaje w police.arms, a cywil kupuje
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
    ammo = { price = 0.10, packs = 2, report = 2000, save = 30000 }, -- czasy w ms
    weapons = {                     -- id z dokumentacji HappinessMP; kupno w bazie albo w miejscu typu "guns"
        bat     = { melee = true, id = 1,  ammo = 1,   price = 100,   level = 1 },
        knife   = { melee = true, id = 3,  ammo = 1,   price = 150,   level = 1 },
        pistol  = { id = 7,  ammo = 120, price = 600,   level = 2 },
        shotgun = { id = 11, ammo = 40,  price = 1500,  level = 4 },
        sawnoff = { id = 26, ammo = 30,  price = 2000,  level = 5, addon = "tlad_weapons" },
        uzi     = { id = 12, ammo = 300, price = 2500,  level = 6 },
        cz75    = { id = 27, ammo = 120, price = 2700,  level = 7, addon = "tlad_weapons" },
        deagle  = { id = 9,  ammo = 80,  price = 3000,  level = 8 },
        mp5     = { id = 13, ammo = 300, price = 4500,  level = 10 },
        molotov = { id = 5,  ammo = 5,   price = 5000,  level = 12 },
        pipebomb = { id = 28, ammo = 5,  price = 5500,  level = 13, addon = "tlad_weapons" },
        ak47    = { id = 14, ammo = 240, price = 8000,  level = 14 },
        sweeper = { id = 22, ammo = 40,  price = 9000,  level = 15, addon = "tlad_weapons" },
        m4      = { id = 15, ammo = 240, price = 10000, level = 16 },
        sniper  = { id = 17, ammo = 30,  price = 15000, level = 20 },
    },
    vestLimit = 3,                  -- tyle kamizelek razem w ekwipunku
    kitLimit = 2,                   -- tyle zestawów naprawczych razem w ekwipunku
    medkitLimit = 3,                -- tyle apteczek razem w ekwipunku
    medkitCooldown = 30000,         -- przerwa między użyciami apteczki w ms
    goods = {                       -- drobne zakupy; places = typy miejsc, w których są w ofercie
        snack  = { places = { food = true, bar = true, club = true }, price = 30, level = 1, health = 60 },
        -- apteczka: kupno w sklepie i szpitalu, limit Config.medkitLimit; użycie z M > Ekwipunek albo klawiszem (server/shop.lua)
        medkit = { places = { shop = true, hospital = true }, price = 120, level = 1, health = 200, medkit = true },
        light  = { places = { guns = true, police = true }, price = 400,  level = 3, armour = 50 },
        heavy  = { places = { guns = true, police = true }, price = 1000, level = 7, armour = 100 },
        repair = { places = { garage = true }, price = 250, level = 1, repair = true },
        -- zestaw naprawczy: kupno w warsztacie, limit Config.kitLimit; użycie z M > Ekwipunek (server/shop.lua)
        repairkit = { places = { garage = true }, price = 300, level = 1, kit = true },
    },

    wanted = {
        tag = { distance = 40, height = 1.5, offset = 0.045, scale = 0.35, alpha = 255, scan = 500 },
        -- jedna linia = jeden poziom gwiazdek; chat = kolor w czacie, colour = nick i znacznik (numery kolorów gry: /colour N)
        levels = {
            { chat = "FFFF66", colour = 26 },
            { chat = "FFCC33", colour = 23 },
            { chat = "FF9933", colour = 6 },
            { chat = "FF7733", colour = 6 }, -- ten sam kolor gry co przy 3 gwiazdkach
            { chat = "CC3333", colour = 9 },
            { chat = "CC3333", colour = 9 },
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
        shootout  = { stars = { 2, 3 } },   -- policjant dojechał na strzelaninę
    },
    hunt = { stars = 5, bounty = 100, xp = 30 }, -- od tylu gwiazdek każdy widzi i może upolować; nagroda za gwiazdkę
    bots = {
        native = true,              -- true: ściga prawdziwa policja z GTA IV, serwer mówi kiedy i ile gwiazdek; false: nasze boty według levels
        delay = 5000, retry = 30000, wave = 30000, maxPeds = 18, maxCars = 9,
        renew = 2000, expiry = 6000, loadTimeout = 5000,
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
        -- broń służbowa oprócz roles.cop.weapons: klucz z weapons i poziom służby. Kupiona zostaje u cywila.
        arms = { { key = "shotgun", rank = 3 }, { key = "mp5", rank = 7 }, { key = "m4", rank = 12 }, { key = "sniper", rank = 18 } },
        vests = { { armour = 50, rank = 1 }, { armour = 100, rank = 5 } }, -- kamizelka z rolą i z bronią służbową, rosnąco
        arrestTime = 2000,
        arrestDistance = 5, ticketDistance = 3,
        footSpeed = 8,              -- m/s; szybszy cel w aucie nie daje się aresztować
        chaseDistance = 150,        -- poszukiwany bliżej = trwa pościg
        arrestMoney = 1.5, repeatFactors = { 1, 0.5, 0.25, 0.25 },
        deathRadius = 100, deathFactor = 0.5,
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
        invite = 60,                -- cywile w tej odległości widzą, że mogą dołączyć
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
            { key = "castle", x = 20.0, y = -880.0, z = 4.2, radius = 80, up = { -- Castle Gardens, południowy cypel; NIESPRAWDZONE w grze
                { x = 92.5, y = -845.0, z = 4.0 }, { x = -5.6, y = -804.1, z = 4.2 }, { x = -53.6, y = -912.1, z = 4.0 } } },
            { key = "fish", x = 345.0, y = -700.0, z = 4.2, radius = 80, up = { -- Fishmarket South, wschodni brzeg
                { x = 345.9, y = -597.7, z = 3.7 }, { x = 273.4, y = -658.2, z = 4.0 }, { x = 259.6, y = -700.5, z = 4.2 } } },
            { key = "meat", x = -633.0, y = 4.0, z = 4.5, radius = 90, up = { -- The Meat Quarter, zachodni brzeg
                { x = -564.2, y = 27.0, z = 3.7 }, { x = -602.0, y = -103.6, z = 5.4 }, { x = -554.0, y = -41.0, z = 3.7 } } },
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

    -- Strefa bezpieczna na spawnie (server/safezone.lua, client/safezone.lua). Trafienia anuluje serwer, nieśmiertelność daje klient.
    -- podpowiedzi na czacie: pierwsza po wejściu, potem co every ms; role = tylko dla tej roli
    tips = { first = 120000, every = 360000, list = {
        { key = "wheel" }, { key = "signals" }, { key = "hands" }, { key = "board" }, { key = "cash" }, { key = "stuck" },
        { key = "crew" }, { key = "gang" }, { key = "events" }, { key = "nitro" }, { key = "role", role = "civ" },
        { key = "clerk", role = "civ" }, { key = "mug", role = "civ" }, { key = "respray", role = "civ" },
        { key = "truck", role = "civ" }, { key = "stash", role = "civ" }, { key = "gear", role = "cop" }, { key = "cop", role = "cop" },
    } },
    safezone = { x = -281.5, y = -600.5, z = 5.2, radius = 60, armed = 10000 },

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
        hospitalRate = 0.02, hospitalCap = 2000,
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
    pairCooldown = 600000,          -- ta sama para graczy: okno aresztów, nagroda za zabicie, podniesienie lub naprawę najwyżej tak często
    rewardCooldown = 30000,         -- a jeden gracz: nagroda tego samego rodzaju najwyżej tak często

    -- Prywatne auta cywila, kupowane w salonie. group = zakładka w salonie.
    starterCars = { "chavos", "blista", "faggio" },
    carGroups = { "cars", "sport", "drift", "suv", "bikes", "trucks" }, -- zakładki salonu i /cars GRUPA
    cars = {
        burrito = { group = "trucks", model = "BURRITO", price = 6000, level = 1, recovery = 600 },
        mule    = { group = "trucks", model = "MULE", price = 12000, level = 3, recovery = 1200 },
        flatbed = { group = "trucks", model = "FLATBED", price = 24000, level = 5, recovery = 2400 },
        packer  = { group = "trucks", model = "PACKER", price = 36000, level = 7, recovery = 3600 },
        admiral     = { group = "cars", model = "ADMIRAL", price = 8200, level = 5 },
        chavos      = { group = "cars", model = "CHAVOS", price = 2300, level = 1 },
        df8         = { group = "cars", model = "DF8", price = 18500, level = 8 },
        dilettante  = { group = "cars", model = "DILETTANTE", price = 11500, level = 6 },
        emperor     = { group = "cars", model = "EMPEROR", price = 3100, level = 2 },
        esperanto   = { group = "cars", model = "ESPERANTO", price = 2800, level = 2 },
        feroci      = { group = "cars", model = "FEROCI", price = 15500, level = 7 },
        hakumai     = { group = "cars", model = "HAKUMAI", price = 9800, level = 5 },
        ingot       = { group = "cars", model = "INGOT", price = 3900, level = 2 },
        intruder    = { group = "cars", model = "INTRUDER", price = 17500, level = 8 },
        lokus       = { group = "cars", model = "LOKUS", price = 16300, level = 7 },
        marbella    = { group = "cars", model = "MARBELLA", price = 1600, level = 1 },
        merit       = { group = "cars", model = "MERIT", price = 12500, level = 6 },
        oracle      = { group = "cars", model = "ORACLE", price = 36000, level = 12 },
        perennial   = { group = "cars", model = "PERENNIAL", price = 6200, level = 4 },
        pinnacle    = { group = "cars", model = "PINNACLE", price = 21500, level = 9 },
        pmp600      = { group = "cars", model = "PMP600", price = 32500, level = 11 },
        premier     = { group = "cars", model = "PREMIER", price = 8700, level = 5 },
        pres        = { group = "cars", model = "PRES", price = 41000, level = 13 },
        primo       = { group = "cars", model = "PRIMO", price = 4600, level = 3 },
        schafter1   = { group = "cars", model = "SCHAFTER", price = 46500, level = 14 },
        solair      = { group = "cars", model = "SOLAIR", price = 5400, level = 3 },
        stratum     = { group = "cars", model = "STRATUM", price = 13200, level = 6 },
        uranus      = { group = "cars", model = "URANUS", price = 7500, level = 4 },
        vincent     = { group = "cars", model = "VINCENT", price = 14200, level = 7 },
        virgo       = { group = "cars", model = "VIRGO", price = 6800, level = 4 },
        washington  = { group = "cars", model = "WASHINGTON", price = 24500, level = 10 },
        willard     = { group = "cars", model = "WILLARD", price = 3400, level = 2 },
        faction     = { group = "cars", model = "FACTION", price = 10800, level = 6 },
        fortune     = { group = "cars", model = "FORTUNE", price = 9000, level = 5 },
        schafter2   = { group = "cars", model = "SCHAFTER2", price = 54000, level = 15, episode = "TBoGT" },
        superd2     = { group = "cars", model = "SUPERD2", price = 210000, level = 29, episode = "TBoGT" },
        habanero    = { group = "suv", model = "HABANERO", price = 14500, level = 6 },
        minivan     = { group = "suv", model = "MINIVAN", price = 8500, level = 5 },
        moonbeam    = { group = "suv", model = "MOONBEAM", price = 5200, level = 3 },
        rancher     = { group = "suv", model = "RANCHER", price = 16500, level = 7 },
        bobcat      = { group = "suv", model = "BOBCAT", price = 9800, level = 5 },
        fxt         = { group = "suv", model = "FXT", price = 29000, level = 10 },
        e109        = { group = "suv", model = "E109", price = 33000, level = 11 },
        manana      = { group = "cars",  model = "MANANA",      price = 1800, level = 1 },
        blista      = { group = "cars",  model = "BLISTA",      price = 2500, level = 1 },
        caddy       = { group = "cars",  model = "CADDY",       price = 3000, level = 2, episode = "TBoGT" },
        peyote      = { group = "cars",  model = "PEYOTE",      price = 4500, level = 3 },
        voodoo      = { group = "cars",  model = "VOODOO",      price = 6000, level = 4 },
        ruiner      = { group = "cars",  model = "RUINER",      price = 7000, level = 4 },
        buccaneer   = { group = "cars",  model = "BUCCANEER",   price = 8000, level = 5 },
        vigero      = { group = "cars",  model = "VIGERO",      price = 9500, level = 5 },
        stallion    = { group = "cars",  model = "STALION",     price = 10500, level = 6 },
        sabre       = { group = "cars",  model = "SABRE",       price = 12000, level = 6 },
        dukes       = { group = "cars",  model = "DUKES",       price = 15000, level = 7 },
        slamvan     = { group = "cars",  model = "SLAMVAN",     price = 18000, level = 8, episode = "TLAD" },
        sabregt     = { group = "cars",  model = "SABREGT",     price = 22000, level = 9 },
        tampa       = { group = "cars",  model = "TAMPA",       price = 26000, level = 10, episode = "TLAD" },
        cognoscenti = { group = "cars",  model = "COGNOSCENTI", price = 100000, level = 20 },
        superd      = { group = "cars",  model = "SUPERD",      price = 180000, level = 27, episode = "TBoGT" },
        stretch     = { group = "cars",  model = "STRETCH",     price = 250000, level = 30 },
        futo        = { group = "sport", model = "FUTO",        price = 5000, level = 3 },
        sentinel    = { group = "sport", model = "SENTINEL",    price = 17000, level = 7 },
        sultan      = { group = "sport", model = "SULTAN",      price = 20000, level = 8 },
        schafter    = { group = "sport", model = "SCHAFTER3",   price = 30000, level = 10, episode = "TBoGT" },
        buffalo     = { group = "sport", model = "BUFFALO",     price = 38000, level = 11, episode = "TBoGT" },
        feltzer     = { group = "sport", model = "FELTZER",     price = 43000, level = 12 },
        sultanrs    = { group = "sport", model = "SULTANRS",    price = 50000, level = 14 },
        banshee     = { group = "sport", model = "BANSHEE",     price = 58000, level = 15 },
        supergt     = { group = "sport", model = "SUPERGT",     price = 65000, level = 16 },
        coquette    = { group = "sport", model = "COQUETTE",    price = 72000, level = 17 },
        comet       = { group = "sport", model = "COMET",       price = 80000, level = 18 },
        f620        = { group = "sport", model = "F620",        price = 110000, level = 21, episode = "TBoGT" },
        turismo     = { group = "sport", model = "TURISMO",     price = 125000, level = 22 },
        infernus    = { group = "sport", model = "INFERNUS",    price = 150000, level = 25 },
        bullet      = { group = "sport", model = "BULLET",      price = 200000, level = 28, episode = "TBoGT" },
        -- driftowozy: te same modele co wyżej, osobny klucz i zakup; mniejszą przyczepność ustawia im client/drift.lua
        drift_futo     = { group = "drift", model = "FUTO",     price = 8000, level = 4 },
        drift_sentinel = { group = "drift", model = "SENTINEL", price = 24000, level = 8 },
        drift_sabregt  = { group = "drift", model = "SABREGT",  price = 30000, level = 10 },
        drift_buffalo  = { group = "drift", model = "BUFFALO",  price = 50000, level = 13, episode = "TBoGT" },
        drift_banshee  = { group = "drift", model = "BANSHEE",  price = 74000, level = 17 },
        drift_comet    = { group = "drift", model = "COMET",    price = 100000, level = 20 },
        landstalker = { group = "suv",   model = "LANDSTALKER", price = 14000, level = 6 },
        rebla       = { group = "suv",   model = "REBLA",       price = 19000, level = 7 },
        cavalcade   = { group = "suv",   model = "CAVALCADE",   price = 27000, level = 9 },
        huntley     = { group = "suv",   model = "HUNTLEY",     price = 32000, level = 10 },
        patriot     = { group = "suv",   model = "PATRIOT",     price = 35000, level = 11 },
        serrano     = { group = "suv",   model = "SERRANO",     price = 46000, level = 13, episode = "TBoGT" },
        cavalcade2  = { group = "suv",   model = "CAVALCADE2",  price = 60000, level = 15, episode = "TBoGT" },
        -- auta z addonu cnr_auta (tools/addon_auta.py); bez niego na serwerze te modele się nie pojawią
        issi        = { group = "cars",  model = "ISSI",        price = 3500, level = 2 },
        phoenix     = { group = "cars",  model = "PHOENIX",     price = 20000, level = 8 },
        gauntlet    = { group = "cars",  model = "GAUNTLET",    price = 24000, level = 9 },
        yosemite2   = { group = "suv",   model = "YOSEMITE2",   price = 22000, level = 8 },
        sultan2     = { group = "sport", model = "SULTAN2",     price = 18000, level = 7 },
        elegy2      = { group = "sport", model = "ELEGY2",      price = 40000, level = 12 },
        comet2      = { group = "sport", model = "COMET2",      price = 60000, level = 15 },
        torero      = { group = "sport", model = "TORERO",      price = 95000, level = 19 },
        turismo2    = { group = "sport", model = "TURISMO2",    price = 115000, level = 21 },
        cheetah1    = { group = "sport", model = "CHEETAH1",    price = 135000, level = 23 },
        panto       = { group = "cars",  model = "PANTO",        price = 2100, level = 1 },
        asea        = { group = "cars",  model = "ASEA",         price = 3200, level = 2 },
        tornado     = { group = "cars",  model = "TORNADO",      price = 5200, level = 3 },
        picador     = { group = "cars",  model = "PICADOR",      price = 11500, level = 6 },
        boor        = { group = "suv",   model = "BOOR",         price = 12500, level = 5 },
        rocoto      = { group = "suv",   model = "ROCOTO",       price = 39000, level = 12 },
        baller      = { group = "suv",   model = "BALLER",       price = 52000, level = 14 },
        kanjo       = { group = "sport", model = "KANJO",        price = 13500, level = 6 },
        kuruma      = { group = "sport", model = "KURUMA",       price = 27500, level = 10 },
        elegy       = { group = "sport", model = "ELEGY",        price = 54000, level = 14 },
        remus       = { group = "drift", model = "REMUS",        price = 27000, level = 9 },
        z190        = { group = "drift", model = "Z190",         price = 37000, level = 11 },
        rt3000      = { group = "drift", model = "RT3000",       price = 62000, level = 15 },
        felon       = { group = "cars",  model = "FELON",        price = 85000, level = 19 },
        vacca       = { group = "sport", model = "VACCA",        price = 165000, level = 26 },
        adder       = { group = "sport", model = "ADDER",        price = 230000, level = 30 },
        asterope    = { group = "cars", model = "ASTEROPE", price = 9000, level = 5, addon = "cnr_auta2" },
        glendale    = { group = "cars", model = "GLENDALE", price = 14000, level = 7, addon = "cnr_auta2" },
        schwarzer   = { group = "cars", model = "SCHWARZER", price = 48000, level = 14, addon = "cnr_auta2" },
        ninef       = { group = "sport", model = "NINEF", price = 280000, level = 28, addon = "cnr_auta2" },
        carbonizzare= { group = "sport", model = "CARBONIZZARE", price = 420000, level = 29, addon = "cnr_auta2" },
        jb700       = { group = "sport", model = "JB700", price = 600000, level = 30, addon = "cnr_auta2" },
        typhoon     = { group = "sport", model = "TYPHOON", price = 1000000, level = 30, addon = "cnr_auta2" },
        -- motocykle
        faggio      = { group = "bikes", model = "FAGGIO",      price = 800, level = 1 },
        faggio2     = { group = "bikes", model = "FAGGIO2",     price = 1500, level = 1, episode = "TBoGT" },
        sanchez     = { group = "bikes", model = "SANCHEZ",     price = 4000, level = 2 },
        pcj         = { group = "bikes", model = "PCJ",         price = 7000, level = 4 },
        vader       = { group = "bikes", model = "VADER",       price = 10000, level = 5, episode = "TBoGT" },
        zombie      = { group = "bikes", model = "ZOMBIEB",     price = 13000, level = 6 },
        nrg         = { group = "bikes", model = "NRG900",      price = 16000, level = 7 },
        bobber      = { group = "bikes", model = "BOBBER",      price = 21000, level = 8 },
        bati        = { group = "bikes", model = "BATI2",       price = 28000, level = 9, episode = "TLAD" },
        akuma       = { group = "bikes", model = "AKUMA",       price = 34000, level = 11, episode = "TBoGT" },
        hexer       = { group = "bikes", model = "HEXER",       price = 42000, level = 12, episode = "TLAD" },
        double      = { group = "bikes", model = "DOUBLE",      price = 52000, level = 14, episode = "TLAD" },
        hakuchou    = { group = "bikes", model = "HAKUCHOU",    price = 70000, level = 17, episode = "TLAD" },
        hellfury    = { group = "bikes", model = "HELLFURY",    price = 90000, level = 19 },
        -- z addonu tlad_vehicles; bez wpisu w settings.xml serwer ich nie sprzeda
        rhapsody    = { group = "cars",  model = "RHAPSODY",    price = 4200,  level = 3, addon = "tlad_vehicles", episode = "TLAD" },
        regina      = { group = "cars",  model = "REGINA",      price = 7000,  level = 4, addon = "tlad_vehicles", episode = "TLAD" },
        gburrito    = { group = "cars",  model = "GBURRITO",    price = 7500,  level = 4, addon = "tlad_vehicles", episode = "TLAD" },
        pbus        = { group = "cars",  model = "PBUS",        price = 16000, level = 7, addon = "tlad_vehicles", episode = "TLAD" },
        wayfarer    = { group = "bikes", model = "WAYFARER",    price = 24000, level = 9, addon = "tlad_vehicles", episode = "TLAD" },
        angel       = { group = "bikes", model = "ANGEL",       price = 30000, level = 10, addon = "tlad_vehicles", episode = "TLAD" },
        bati1       = { group = "bikes", model = "BATI",        price = 32000, level = 10, addon = "tlad_vehicles", episode = "TLAD" },
        daemon      = { group = "bikes", model = "DAEMON",      price = 36000, level = 11, addon = "tlad_vehicles", episode = "TLAD" },
        innovation  = { group = "bikes", model = "INNOVATION",  price = 40000, level = 12, addon = "tlad_vehicles", episode = "TLAD" },
        diabolus    = { group = "bikes", model = "DIABOLUS",    price = 44000, level = 13, addon = "tlad_vehicles", episode = "TLAD" },
        lycan       = { group = "bikes", model = "LYCAN",       price = 46000, level = 13, addon = "tlad_vehicles", episode = "TLAD" },
        nightblade  = { group = "bikes", model = "NIGHTBLADE",  price = 50000, level = 14, addon = "tlad_vehicles", episode = "TLAD" },
        wolfsbane   = { group = "bikes", model = "WOLFSBANE",   price = 56000, level = 15, addon = "tlad_vehicles", episode = "TLAD" },
        double2     = { group = "bikes", model = "DOUBLE2",     price = 58000, level = 15, addon = "tlad_vehicles", episode = "TLAD" },
        revenant    = { group = "bikes", model = "REVENANT",    price = 64000, level = 16, addon = "tlad_vehicles", episode = "TLAD" },
        hakuchou2   = { group = "bikes", model = "HAKUCHOU2",   price = 76000, level = 18, addon = "tlad_vehicles", episode = "TLAD" },
    },
    -- Zaproszenie na Discorda: /discord i koło obok startu, 5 m od dyspozytora i od wjazdu aut.
    discord = { link = "discord.gg/H5VD23DQWa", kind = "discord", x = -281.5, y = -600.5, z = 5.2, colour = { 88, 101, 242 }, command = 8 }, -- command: z tylu metrów widać /rob na HUD-zie
    -- Własny czat. true wymaga <chat>false</chat> w settings.xml, false: <chat>true</chat>.
    chat = {
        own = true, cooldown = 500,
        colours = { civ = "E8EAEE", cop = "6FB2FF", med = "7FD99B", mech = "F2A03D", admin = "FFCA80" }, -- nick, jak kropki ról w menu
    },
    errors = { max = 20, length = 240, pause = 1000 }, -- zgłoszenia błędów skryptu od jednego gracza; pauza przed wznowieniem pętli
    carSell = 0.5,                  -- tyle ceny wraca przy sprzedaży
    -- numer koloru z gry -> RGB z https://happinessmp.net/docs/game/vehicle
    carColours = {
        { 0, "0A0A0A" }, { 133, "FFFFFF" }, { 25, "B6B6B6" }, { 3, "58595A" }, { 27, "E20606" }, { 35, "9E0000" },
        { 131, "FC2600" }, { 132, "FC6D00" }, { 89, "F5890F" }, { 127, "D78E10" }, { 91, "8E8C46" }, { 59, "47783C" },
        { 51, "2E5B20" }, { 53, "304F45" }, { 118, "0F6A89" }, { 128, "2A77A1" }, { 63, "4C75B7" }, { 74, "0E316D" },
        { 124, "86446E" }, { 101, "7C1B44" }, { 90, "917347" }, { 106, "624428" },
    },
    serviceCars = {                 -- darmowe auta służbowe do wyboru; bez wyboru najwyższe na danym poziomie
        -- POLICE3, POLICE4, POLICEB i POLICEW są z TBoGT. NIESPRAWDZONE w grze.
        cop = { { model = "POLICE", level = 1 }, { model = "POLICE3", level = 1 }, { model = "POLICEB", level = 3 }, { model = "POLICE2", level = 5 },
            { model = "POLICEW", level = 6 }, { model = "POLICE4", level = 8 }, { model = "POLPATRIOT", level = 10 }, { model = "FBI", level = 15 }, { model = "NOOSE", level = 20 } },
        med = { { model = "AMBULANCE", level = 1 } },
        mech = { { model = "BOBCAT", level = 1 }, { model = "TOWTRUCK", level = 3, addon = "tlad_vehicles" } },
        taxi = { { model = "TAXI", level = 1 } },   -- cywil w czasie zmiany na taksówce
    },
    -- Miejsca patrol w Config.places z generatorów WPL, auta przydziela koniec pliku. NIESPRAWDZONE w grze.
    patrol = { respawn = 120000, retry = 5000, distance = 55, sync = 125, take = 3, height = 6, tick = 500 },
    carCall = { wait = 15000, wreck = 45000, combat = 10000, nodes = 12, radius = 40, height = 4, clearance = 5, retryDelay = 5000, retries = 3, giveUp = 10000 },
    carCooldown = 60000,
    -- Stan prywatnych aut (zwykłych i ciężarówek). Pełne zdrowie = 1000, jak Config.trucker.full.
    -- -1 w bazie to auto sprzed zapisu stanu i znaczy pełne; uszkodzenie silnika idzie za tym samym stanem (min).
    carHealth = {
        full = 1000,
        wreckBelow = 100,        -- poniżej 10% (także wrak 0) zwykłe auto jest zniszczone i ma ubezpieczalnię
        insuranceRate = 0.10,    -- część ceny auta
        insuranceMin = 200,
        insuranceMax = 2000,
        limp = 300,              -- zniszczone zwykłe auto bez naprawy przyjeżdża ledwo jeżdżące; NIESPRAWDZONE w grze
        kitHealth = 600,         -- zestaw naprawczy podnosi stan do 60% (600 z 1000), nigdy nie obniża
        kitTime = 8000,          -- naprawa zestawem w ms
        kitDistance = 6,         -- gracz najwyżej tyle metrów od własnego przywołanego auta
    },
    garage = { places = { base = true, garage = true, dealer = true }, carDistance = 12, sprite = 79, carLabel = 80 },
    -- Lakiernia w miejscach typu garage. Płaci się za każdą zmienioną rzecz, prywatne auto zapamiętuje wygląd.
    workshop = {
        paint = 400,                -- kolor główny i drugi razem
        gloss = 150, livery = 500, extras = 200,
        -- "Lakieruj i zgub policję": tylko w aucie, do max gwiazdek i bez policjanta w promieniu police.chaseDistance
        stars = { max = 3, price = 500, cooldown = 600000 }, -- price za każdą gwiazdkę, oprócz lakieru
    },
    -- Nitro kupowane w warsztacie (server/nitro.lua, client/nitro.lua). NIESPRAWDZONE w grze: siła i prędkość.
    nitro = {
        price = 1500, shots = 5, burst = 1000, cooldown = 8000, -- ms
        force = 4.0,                -- około połowy siły wzoru, jedna liczba
        maxSpeed = 38,              -- m/s, powyżej nie przyspiesza
        key = { id = 45, name = "X" },
    },

    jobs = {                        -- zadania z NPC, działają na pustym serwerze
        patrol = { role = "cop", offer = 120000, limit = 300000, minTime = 20000, travel = 0.8,
            radius = 6, cuffDistance = 3, cuffTime = 3000, engage = 15, accuracy = 8, health = 130, force = 0.5 },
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
    company = {
        cost = 10000, level = 5, share = 10, min = 5, max = 25, transferMax = 1000000000,
        argBytes = 80, history = 8, top = 10, colours = { 63, 27, 59, 132, 101, 118 },
        levels = {
            { xp = 0, bonus = 0, size = 4 },
            { xp = 500, bonus = 5, size = 6, paint = true },
            { xp = 1500, bonus = 10, size = 8, paint = true },
            { xp = 3000, bonus = 15, size = 10, paint = true },
        },
        cargo = {
            { tier = 3, key = "steel", model = "FLATBED", level = 1, premium = 30, loss = 0.6 },
            { tier = 4, key = "machines", model = "PACKER", level = 1, premium = 45, loss = 0.8 },
        },
    },

    trucker = {
        sprite = 58, talk = 3, heading = 270, full = 1000, rental = 30,
        lane = { { -291, -609 }, { -288.5, -617 }, { -285, -625 } }, z = 3.9, halfLength = 6.5, halfWidth = 2.8,
        yard = { lane = { { -2008, -451.4 }, { -2024, -451.4, 90 } }, z = 3.5 }, -- podjazd placu w Acter, przodem do wyjazdu
        bay = 2.5,                  -- promień koła na stanowisku odbioru
        margin = 0.5, lease = 12000, retry = 1000, wait = 30000, replace = 10000,
        firstWait = 120000,         -- zamiast wait przy pierwszym kursie: nowy dopiero się rozgląda; tyle samo trwa propozycja
        arrive = 12,                -- z tylu metrów od środka stanowiska wyjeżdża auto; musi być poza halfLength
        abandon = 120000, roll = 110, overturned = 8000, enter = 4, -- czasy w ms, wejście w metrach
        stops = { 18, 19, 20, 21, 23, 25, 28, 29, 37, 40, 45, 46, 47, 48 },
        orders = 8, ttl = 180000, stagger = 15000, startRadius = 32, poll = 2000,
        distance = 1200, radius = 16, stop = 1, unload = 5000, speed = 32,
        base = 200, perKm = 600, back = 90,
        chain = 4, streak = 5, -- procent premii za każdy kolejny kurs w serii, liczony najwyżej streak razy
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
        models = { "PONY", "SPEEDO", "YANKEE", "STEED", "BENSON", "BOXVILLE" },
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
            { key = "red", hex = "B41D00", blip = 9 }, { key = "orange", hex = "E66E00", blip = 6 },
            { key = "yellow", hex = "FFFF4B", blip = 26 }, { key = "green", hex = "09AF00", blip = 8 },
            { key = "teal", hex = "29978B", blip = 12 }, { key = "blue", hex = "3DA6EB", blip = 27 },
            { key = "purple", hex = "8000D2", blip = 7 }, { key = "pink", hex = "FF6FF6", blip = 33 },
        },
        turf = {
            places = { 1, 2, 19, 20, 21, 22, 36, 41, 42 }, -- ID miejsc na dworze; nazwy to teksty turf_ID
            radius = 40, freeColour = 13, -- kolor niczyjego terenu: jasny błękit (docs/NUMERY.md)
            mapRadius = 70,             -- pole na mapie ma co najmniej tyle metrów; przejmowanie nadal liczy radius; NIESPRAWDZONE w grze
            sprite = 94,                -- ikona terenu z nazwą dla członków gangu: Base (z podstawowej gry; Gang War 114 jest tylko w TLAD); NIESPRAWDZONE w grze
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
            docks = { 255, 120, 60 }, shop = { 240, 240, 240 }, food = { 240, 240, 240 }, bar = { 240, 240, 240 }, club = { 240, 240, 240 },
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
    { kind = "clothes",  x = 10.8, y = -670.5, z = 14.9, heading = 0, inside = true, room = "C_RETAIL_14x10_Room01" }, -- Perseus, w głębi sklepu, twarzą do drzwi; do poprawienia w grze przez /place
    { kind = "clothes",  x = 22.3, y = 811.5, z = 14.8 }, -- Perseus
    { kind = "clothes",  x = 888.6, y = -447.9, z = 15.9, heading = 0, inside = true, room = "C_RUS_18x12_Room02" }, -- rosyjski sklep z ubraniami, za CJ_SKANK_COUNTER / CJ_till_2
    { kind = "food",     x = -170.8, y = 287.4, z = 14.8, heading = 90, inside = true, room = "GtaMloRoom05" }, -- Burger Shot, punkt foodServer
    { kind = "food",     x = 1637.9, y = 226.0, z = 25.2, heading = 270, inside = true, room = "GtaMloRoom05" }, -- Burger Shot, punkt foodServer
    { kind = "food",     x = 1111.0, y = 1584.5, z = 16.9, heading = 46, inside = true, room = "GtaMloRoom05" }, -- Burger Shot, punkt foodServer
    { kind = "food",     x = -1006.3, y = 1628.3, z = 24.3, heading = 180, inside = true, room = "GtaMloRoom05" }, -- Burger Shot, punkt foodServer
    { kind = "bar",      x = 935.8, y = -490.1, z = 15.5, heading = 180, inside = true, room = "vladsbaroom" }, -- bar Vlada, za vladbarbit2 (BM_pos)
    { kind = "bar",      x = 15.7, y = 981.7, z = 15.6, heading = 270, inside = true, room = "GtaMloRoom01" }, -- Superstar Cafe, za rscafe_bar
    { kind = "bar",      x = 1202.6, y = -673.3, z = 16.4, heading = 90, inside = true, room = "E2_Bowl_room" }, -- kręgielnia, punkt bowling_lane w recepcji
    { kind = "club",     x = -434.5, y = 354.9, z = 11.8, heading = 180, inside = true, room = "Room_Bar" }, -- Hercules, za E2_HercBar (BM_pos)
    { kind = "club",     x = -483.3, y = 159.3, z = 7.5, heading = 180, inside = true, room = "E2_Maisonbar" }, -- Maisonette 9, za E2_cashtill
    { kind = "club",     x = -388.2, y = 439.6, z = 6.2, heading = 180, inside = true, room = "gaydanceflr" }, -- Bahama Mamas, tylny bar, za E2_cashtill
    { kind = "club",     x = 1189.8, y = 1703.3, z = 17.7, heading = 135, inside = true, room = "clammainroom" }, -- Triangle Club, w środku clambarmain
    { kind = "club",     x = 947.6, y = -270.4, z = 18.2, heading = 270, inside = true, room = "Caberet_room" }, -- Perestroika, za Lev3_cab_Bar01
    { kind = "shop",     x = 1083.3, y = 648.5, z = 38.7, heading = 180, inside = true, room = "LAUNDRY_17x6_Room01" }, -- pralnia, za CJ_SHOP_Till_1
    { kind = "shop",     x = -333.2, y = 1388.3, z = 12.9, heading = 0, inside = true, room = "Gta_MloRoom02" }, -- kafejka internetowa, za CJ_SHOP_Till_1
    { kind = "dealer",   x = 51.0, y = 808.0, z = 15.5 }, -- salon
    { kind = "dealer",   x = -1081.0, y = 1468.0, z = 24.0 }, -- salon
    { kind = "dealer",   x = -1487.0, y = 1131.0, z = 23.0 }, -- salon
    { kind = "garage",   x = 1055.5, y = -285.5, z = 21.3 }, -- lakiernia
    { kind = "bank",     x = -8.4, y = -464.7, z = 15.4, heading = 124, inside = true, room = "Bank3_Hall" }, -- bank ze skarbcem, kasa w środku (lev4_bank3_tills); wejście: -29.9, -468.4, 15.4
    { kind = "hospital", x = 1249.4, y = 173.1, z = 33.0 }, -- Schottler
    { kind = "hospital", x = -1372.7, y = 1262.5, z = 23.0 }, -- szpital w Alderney
    { kind = "police",   x = -417.0, y = 1102.0, z = 11.7, patrol = { -- Varsity Heights, wjazd na parking policji
        { x = -437.352, y = 1111.23, z = 13.629, heading = 89.66 },
        { x = -436.035, y = 1123.26, z = 14.398, heading = 89.66 },
    } },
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
    { kind = "base",     x = -278.9, y = -604.8, z = 5.2, -- środek strefy i cel dostaw bez zmian
      npc = { kind = "base", x = -271.3, y = -611.2, z = 5.0, heading = 30 } }, -- wysepka przy latarni
    { kind = "garage",   x = -263.0, y = -627.0, z = 5.2, atBase = true, -- warsztat przy bazie, przed stanowiskiem z autem
      npc = { kind = "garage", x = -257.5, y = -629.5, z = 4.9, heading = 90 } }, -- mechanik przy stanowisku, z dala od jezdni
    { kind = "yard",     x = -2010.5, y = -444.0, z = 4.5 }, -- plac ciężarówek w Acter, Alderney
    { kind = "yard",     x = -595, y = 267, z = 4.7, heading = 180 }, -- zachodnie nabrzeże Algonquin
    { kind = "yard",     x = 2318, y = 83, z = 5.9, heading = 270 }, -- magazyn na południu lotniska Francis
    { kind = "yard",     x = -925, y = 302, z = 4.5, heading = 90 }, -- nabrzeże Alderney
    -- Komisariaty: miejsca przed budynkami, wysokość z modeli ulic. noRace: trasy wyścigów i ich rekordy zostają te same.
    { kind = "police",   x = 93.5, y = 1212, z = 14.7, noRace = true, patrol = { -- East Holland
        { x = 100.872, y = 1224.45, z = 14.928, heading = 268.74 },
        { x = 96.614, y = 1237.36, z = 15.243, heading = 122.63 },
    } },
    { kind = "police",   x = 48.5, y = 680, z = 14.7, noRace = true, patrol = { -- Star Junction
        { x = 95.088, y = 683.088, z = 13.803, heading = 0 },
        { x = 102.927, y = 683.088, z = 13.803, heading = 0 },
    } },
    { kind = "police",   x = 212.1, y = -208, z = 10.7, noRace = true, patrol = { -- Lower Easton
        { x = 161.479, y = -209.615, z = 14.07, heading = 295 },
        { x = 157.562, y = -204.129, z = 14.07, heading = 115 },
    } },
    { kind = "police",   x = 992, y = 1876, z = 23.9, noRace = true, patrol = { -- Northern Gardens, Bohan
        { x = 982.155, y = 1893.37, z = 24.334, heading = 0 },
        { x = 990.425, y = 1893.58, z = 24.392, heading = 6.6 },
    } },
    { kind = "police",   x = -407, y = 281, z = 13.1, noRace = true, patrol = { -- Westminster
        { x = -402.602, y = 275.617, z = 15.839, heading = 65 },
        { x = -412.365, y = 274.696, z = 15.041, heading = 120 },
    } },
    { kind = "police",   x = 435, y = 1595, z = 16.3, noRace = true, patrol = { -- Fortside, Bohan
        { x = 440.237, y = 1593.6, z = 17.447, heading = 186 },
        { x = 445.363, y = 1593.56, z = 17.641, heading = 186 },
    } },
    { kind = "police",   x = 899, y = -355, z = 17.7, noRace = true }, -- Hove Beach, Broker
    { kind = "police",   x = 1235, y = 576, z = 38.5, noRace = true, patrol = { -- East Island City, Dukes
        { x = 1233.63, y = 579.069, z = 39.314, heading = 279 },
        { x = 1233.74, y = 584.977, z = 39.339, heading = 234 },
    } },
    { kind = "police",   x = -928, y = 1293, z = 24.6, noRace = true, patrol = { -- Leftwood, Alderney
        { x = -922.281, y = 1303.14, z = 24.504, heading = 67.5 },
        { x = -921.002, y = 1313.45, z = 24.504, heading = 245.84 },
    } },
    { kind = "police",   x = -1224, y = -234, z = 3.0, noRace = true, patrol = { -- Acter Industrial Park, Alderney
        { x = -1267.3, y = -238.479, z = 2.911, heading = 46.29 },
        { x = -1254.7, y = -267.338, z = 2.911, heading = 242.45 },
    } },
    { kind = "police",   x = 2170, y = 449, z = 6.1, noRace = true, patrol = { -- lotnisko Francis, Dukes
        { x = 2200.01, y = 417.53, z = 6.482, heading = 90 },
        { x = 2200.01, y = 411.032, z = 6.482, heading = 270 },
    } },
    { kind = "police",   x = -379, y = -265, z = 10.9, noRace = true, patrol = { -- Suffolk
        { x = -401.704, y = -266.277, z = 12.784, heading = 89.92 },
        { x = -401.704, y = -272.856, z = 12.784, heading = 89.92 },
    } },
    { kind = "police",   x = -1717, y = 277.2, z = 22.2, noRace = true }, -- Acter, Alderney
    { kind = "police",   x = 1231.6, y = -89, z = 28.0, noRace = true }, -- South Slopes, Broker
}

-- Budki szlabanów (model 21350196). police = true: ramiona tylko dla policjanta albo radiowozu; own = true: budkę stawia klient.
-- NIESPRAWDZONE w grze.
Config.barriers = {
    places = {
        { x = -935.02, y = 1329.56, z = 23.86, police = true }, -- Leftwood
        { x = 72.41, y = 1235.27, z = 15.46, police = true }, -- East Holland
        { x = 90.99, y = 1252.64, z = 15.46, police = true }, -- East Holland
        { x = 759.43, y = -362.77, z = 6.77 }, -- dla każdego auta
        { x = 2238.01, y = 181.36, z = 5.62 }, -- dla każdego auta
        { x = -1318.46, y = 533.19, z = 12.12 }, -- dla każdego auta
        { x = 266.91, y = -219.51, z = 6.35 }, -- dla każdego auta
        { x = -250.7, y = -590.7, z = 4.55, heading = 101.6, own = true }, -- wjazd na spawn, budkę stawiamy sami
    },
}

-- Obiekty z gry przy bazie. Każdy klient stawia je u siebie, serwer o nich nie wie. Modele i zasady: docs/SCENERIA.md
-- Zlot w Alderney. NIESPRAWDZONE w grze.
Config.meet = {
    x = -1103, y = 651, z = 8.7, radius = 27, talk = 6, sprite = 79,
    duration = 240000, tick = 1000, cooldown = 900000, money = 250, minimum = 3, capacity = 12,
}

Config.scenery = {
    on = true,       -- wystrój bazy, salonu i zlotu; plac ciężarówek stoi także przy false
    scan = { x1 = -360, x2 = -230, y1 = -670, y2 = -565, z = 5.1, near = 25, wait = 5000 }, -- mapa terenu do logu
    -- NIESPRAWDZONE w grze: układ, postacie, światła, kolizje i blokada aut
    limit = 100, crewLimit = 10, -- obiekty z autami i osobno ludzie
    hysteresis = 20, clear = 3, -- zapas przy usuwaniu i odstęp od gracza
    floor = 0.3, height = 2, radius = 0.45, lift = 1, poll = 500,
    bay = { x = 2, y = 6 }, -- półwymiary stanowiska; floor: pochyły grunt też liczy się jako przeszkoda
    lock = 2, moved = 1.5, probe = 3,
    -- ET_carpark01. Dwa rzędy graczy, bez aut pokazowych. Wjazd od północnego zachodu.
    meet = {
        cars = {},
        objects = {
            { model = "NY_MAN_FD_LAMP1", x = -1109, y = 663, z = 7.8, heading = 0 },
            { model = "NY_MAN_FD_LAMP1", x = -1096, y = 663, z = 7.5, heading = 0 },
            { model = "NY_MAN_FD_LAMP1", x = -1112, y = 633, z = 7.88, heading = 0 },
            { model = "NY_MAN_FD_LAMP1", x = -1096, y = 633, z = 7.5, heading = 0 },
            { model = "EC_hbr_bench_1", x = -1108, y = 632, z = 7.77, heading = 180 },
            { model = "EC_hbr_bench_1", x = -1110, y = 635, z = 7.82, heading = 90 },
            { model = "CJ_BARRIER_8", x = -1112, y = 663, z = 7.88, heading = 0 },
            { model = "CJ_BARRIER_8", x = -1095, y = 663, z = 7.5, heading = 0 },
            { model = "GB_plantpotext01", x = -1110.5, y = 632, z = 7.84, heading = 0 },
        },
        people = {
            { model = "M_M_LAWYER_01", x = -1106.8, y = 635, z = 8.74, heading = 340, idle = "male" },
        },
        lights = {
            { x = -1109, y = 663, z = 12, rgb = { 192, 220, 255 }, range = 21 },
            { x = -1096, y = 663, z = 12, rgb = { 192, 220, 255 }, range = 21 },
            { x = -1112, y = 633, z = 12, rgb = { 255, 206, 145 }, range = 21 },
            { x = -1096, y = 633, z = 12, rgb = { 255, 206, 145 }, range = 21 },
        },
    },
    -- Salon nr 18 (manhat08). Przy każdej witrynie jedno auto podstawowe i jedno z dodatku.
    dealer = {
        cars = {
            { model = "COMET", x = 49.5, y = 797, z = 13.66, heading = 0, colour = 27, colour2 = 27, bay = { x = 1.25, y = 2.6 } },
            { model = "ISSI", x = 49.5, y = 790.4, z = 13.66, heading = 0, colour = 111, colour2 = 111, bay = { x = 1.25, y = 2.6 } },
            { model = "TURISMO", x = 70.75, y = 811.6, z = 13.66, heading = 90, colour = 88, colour2 = 88, bay = { x = 1.25, y = 2.6 } },
            { model = "COMET2", x = 77.4, y = 811.6, z = 13.66, heading = 90, colour = 54, colour2 = 54, bay = { x = 1.25, y = 2.6 } },
        },
        objects = {
            { model = "EC_hbr_bench_1", x = 58, y = 810.7, z = 13.66, heading = 0 },
            { model = "GB_plantpotext01", x = 49.5, y = 786.9, z = 13.66, heading = 90 },
            { model = "GB_plantpotext01", x = 49.5, y = 793.7, z = 13.66, heading = 90 },
            { model = "GB_plantpotext01", x = 49.5, y = 800.4, z = 13.66, heading = 90 },
            { model = "GB_plantpotext01", x = 58.9, y = 814.4, z = 13.66, heading = 0 },
            { model = "GB_plantpotext01", x = 74, y = 811.6, z = 13.66, heading = 0 },
            { model = "GB_plantpotext01", x = 80.9, y = 811.6, z = 13.66, heading = 0 },
        },
        people = {
            { model = "M_Y_BUSINESS_01", x = 55.8, y = 811.3, z = 14.66, heading = 0, idle = "chatA" },
            { model = "F_Y_BUSINESS_01", x = 55.8, y = 812.7, z = 14.66, heading = 180, idle = "chatB" },
        },
        lights = {
            { x = 46.8, y = 797, z = 16.5, rgb = { 255, 242, 216 }, range = 9 },
            { x = 70, y = 814.6, z = 16.5, rgb = { 255, 242, 216 }, range = 9 },
        },
    },
    freight = { -- NIESPRAWDZONE w grze. Zaplecze poza pasami wyjazdu.
        objects = {
            { model = "BM_cont_blue_Low", x = -603, y = 270, z = 3.7, heading = 90 },
            { model = "cj_SECURITY_hut_1", x = -595, y = 270, z = 3.7, heading = 0 },
            { model = "BM_cont_Red_low", x = 2315, y = 76, z = 4.9, heading = 0 },
            { model = "cj_SECURITY_hut_1", x = 2315, y = 83, z = 4.9, heading = 270 },
            { model = "BM_cont_blue_Low", x = -922, y = 296, z = 3.5, heading = 0 },
            { model = "cj_SECURITY_hut_1", x = -922, y = 302, z = 3.5, heading = 90 },
        },
    },
    -- Plac ciężarówek w Acter, działa także przy on = false. Miejsce policzone z plików mapy (WPL i IDE):
    -- pusty prostokąt area bez budynków, lane to przejazd. Drobnych przedmiotów mapy te pliki nie wymieniają.
    yard = {
        area = { x1 = -2043, x2 = -1984, y1 = -466, y2 = -435 },
        lane = { { -1999.1, -435 }, { -1998.9, -440.9 }, { -1999.6, -451.3 }, { -2020.3, -451.4 }, { -2032.1, -449.3 }, { -2042.4, -443.3 }, { -2050.1, -434.2 } },
        objects = {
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
        },
        cars = {
            { model = "FORKLIFT", x = -2027, y = -441.8, z = 3.5, heading = 90, colour = 88, colour2 = 1, bay = { x = 1.6, y = 3.5 } },
        },
        people = {
            { model = "M_Y_CONSTRUCT_01", x = -2034.4, y = -441, z = 4.5, heading = 270, idle = "male" },
            { model = "M_Y_CONSTRUCT_02", x = -2032, y = -441.1, z = 4.5, heading = 90, idle = "garage" },
        },
        lights = {
            { x = -2036, y = -439, z = 9, rgb = { 255, 236, 200 }, range = 18 },
            { x = -1996, y = -439, z = 9, rgb = { 255, 236, 200 }, range = 18 },
            { x = -2016, y = -442, z = 7, rgb = { 255, 202, 143 }, range = 10 },
            { x = -2033.2, y = -441.2, z = 5, rgb = { 255, 120, 40 }, range = 5 },
        },
    },
    distance = 90,   -- z tylu metrów się pojawiają
    drop = 1.5,      -- gdy grunt różni się od z o więcej metrów, obiektu nie ma
    objects = {      -- z = grunt, nie wysokość postaci; gotową linię drukuje /obj MODEL (Config.dev)
        -- Załadunek za dyspozytorem, podejście od wschodu
        { model = "BM_cont_blue", x = -309, y = -618.7, z = 4, heading = 0 },
        { model = "BM_cont_Red", x = -305.6, y = -618.7, z = 4, heading = 0 },
        { model = "CJ_IND_CRATE_2", x = -308.8, y = -613.8, z = 4, heading = 0 },
        { model = "BM_IND_CRATE_01", x = -308.4, y = -611.8, z = 4, heading = 0 },
        { model = "BM_cratepallate", x = -306.8, y = -613.9, z = 4, heading = 0 },
        { model = "BM_cratepallate", x = -305.3, y = -613.9, z = 4, heading = 0 },
        { model = "CJ_IND_LIGHT_2", x = -306, y = -611.9, z = 4, heading = 0 },
        { model = "CJ_IND_LIGHT_4", x = -298.2, y = -622, z = 4, heading = 0 },
        -- Warsztat na dwóch miejscach postojowych przy wschodnim krawężniku: sprzęt i obok auto z otwartą maską
        { model = "BM_generator_2", x = -252.6, y = -623.7, z = 3.9, heading = 90 },
        { model = "BM_drum_1", x = -252, y = -626, z = 3.9, heading = 0 },
        { model = "BM_drum_10", x = -252, y = -626.7, z = 3.9, heading = 0 },
        { model = "EC_hbr_trucktyre", x = -254.1, y = -624.85, z = 3.9, heading = 0 },
        { model = "CJ_Pallet_trolly_2", x = -254.2, y = -626.5, z = 3.9, heading = 0 },
        { model = "CJ_IND_LIGHT_4", x = -255.3, y = -623.5, z = 3.9, heading = 0 },
        { model = "BM_CONE_1", x = -255.7, y = -624.8, z = 3.9, heading = 0 },
        { model = "BM_CONE_1", x = -256.2, y = -631, z = 3.9, heading = 0 },
        -- Rozbudowa warsztatu: części i opony na chodniku za stanowiskiem, lampa i pachołki na linii miejsc
        -- NIESPRAWDZONE w grze: koordynaty z istniejących punktów wyspy
        { model = "CJ_IND_CRATE_2", x = -248.3, y = -624.0, z = 4, heading = 0 },
        { model = "BM_cratepallate", x = -248.8, y = -625.7, z = 4, heading = 0 },
        { model = "BM_drum_1", x = -247.0, y = -625.7, z = 4, heading = 0 },
        { model = "BM_drum_10", x = -246.9, y = -623.5, z = 4, heading = 0 },
        { model = "EC_hbr_trucktyre", x = -246.75, y = -624.6, z = 4, heading = 0 },
        { model = "BM_drum_10", x = -249.0, y = -628.6, z = 4, heading = 0 },
        { model = "BM_drum_1", x = -249.0, y = -629.7, z = 4, heading = 0 },
        { model = "EC_hbr_trucktyre", x = -247.9, y = -629.1, z = 4, heading = 0 },
        { model = "BM_IND_CRATE_03", x = -246.55, y = -628.4, z = 4, heading = 0 },
        { model = "BM_CONE_1", x = -246.9, y = -629.8, z = 4, heading = 0 },
        { model = "CJ_IND_LIGHT_1", x = -254.0, y = -631.2, z = 3.9, heading = 0 },
        { model = "BM_CONE_1", x = -252.0, y = -631.2, z = 3.9, heading = 0 },
        { model = "EC_hbr_trucktyre", x = -257.5, y = -631.2, z = 3.9, heading = 0 },
        { model = "BM_drum_1", x = -255.7, y = -622.3, z = 3.9, heading = 0 },
        { model = "BM_drum_10", x = -249.2, y = -626.8, z = 4, heading = 0 },
        -- Dwa stoliki przy stoiskach
        { model = "BM_newskiosk", x = -314.8, y = -601.7, z = 4, heading = 0 },
        { model = "GB_hotdogstand01", x = -309.5, y = -600, z = 4, heading = 90 },
        { model = "GB_CAFEtable1", x = -318, y = -597, z = 4, heading = 0 },
        { model = "GB_CAFEchair1", x = -318, y = -597.9, z = 4, heading = 0 },
        { model = "GB_CAFEchair1", x = -318, y = -596.1, z = 4, heading = 180 },
        { model = "GB_CAFEtable1", x = -314.5, y = -598, z = 4, heading = 0 },
        { model = "GB_CAFEchair1", x = -314.5, y = -598.9, z = 4, heading = 0 },
        { model = "GB_CAFEchair1", x = -314.5, y = -597.1, z = 4, heading = 180 },
        { model = "EC_hbr_bench_2", x = -311, y = -595.5, z = 4, heading = 90 },
        { model = "CJ_BIN_1", x = -310.2, y = -602.4, z = 4, heading = 0 },
    },
    cars = {
        -- Równo w liniach miejsc postojowych, między nimi wolne dla graczy
        { model = "BLISTA", x = -293.46, y = -601.97, z = 3.9, heading = 30, colour = 111, colour2 = 111, bay = { x = 1.2, y = 2.5 } },
        { model = "SULTAN", x = -286.14, y = -597.76, z = 3.9, heading = 210, colour = 27, colour2 = 27, bay = { x = 1.2, y = 2.5 } },
        { model = "FUTO", x = -271.55, y = -589.32, z = 3.9, heading = 30, colour = 35, colour2 = 35, bay = { x = 1.2, y = 2.5 } },
        { model = "FUTO", x = -253.9, y = -608.12, z = 3.9, heading = 270, colour = 88, colour2 = 88, bay = { x = 1.2, y = 2.5 } },
        { model = "INGOT", x = -253.9, y = -612.29, z = 3.9, heading = 270, colour = 35, colour2 = 35, bay = { x = 1.2, y = 2.5 } },
        { model = "SENTINEL", x = -253.5, y = -620.62, z = 3.9, heading = 90, colour = 1, colour2 = 1, bay = { x = 1.2, y = 2.5 } },
        { model = "SULTAN", x = -254.05, y = -629.16, z = 3.9, heading = 90, colour = 9, colour2 = 9, bay = { x = 1.2, y = 2.5 }, bonnet = 4 },
        { model = "FORKLIFT", x = -301.5, y = -619.5, z = 4, heading = 0, colour = 88, colour2 = 88, bay = { x = 1.6, y = 3.5 } },
    },
    people = {
        { model = "M_M_BUSINESS_03", x = -302.6, y = -613.5, z = 5, heading = 270, idle = "truck" },
        { model = "M_Y_MECHANIC_02", x = -255.7, y = -626.9, z = 4.9, heading = 90, idle = "garage" },
        { model = "M_Y_VENDOR", x = -310.9, y = -600, z = 5, heading = 270, idle = "food" },
        { model = "F_Y_BUSINESS_01", x = -312.6, y = -599.6, z = 5, heading = 250, idle = "female" },
        { model = "M_Y_BUSINESS_01", x = -317, y = -595, z = 5, heading = 270, idle = "chatA" },
        { model = "M_M_SELLER_01", x = -315.9, y = -595.4, z = 5, heading = 90, idle = "chatB" },
    },
    night = { start = 20, finish = 6, distance = 60, limit = 6, intensity = 1.8 },
    lights = {
        { x = -310, y = -600, z = 7, rgb = { 255, 202, 143 }, range = 12 },
        { x = -253, y = -614.4, z = 7, rgb = { 255, 202, 143 }, range = 11 },
        { x = -298.2, y = -622, z = 7, rgb = { 255, 202, 143 }, range = 11 },
        { x = -316.2, y = -596, z = 6, rgb = { 255, 190, 120 }, range = 9 },
        { x = -306, y = -611.9, z = 6, rgb = { 210, 235, 255 }, range = 8 },
        { x = -254.5, y = -626, z = 7, rgb = { 210, 235, 255 }, range = 12 },
    },
}

Config.bike.spots = {}
for i, track in ipairs(Config.bike.tracks) do
    Config.bike.spots[i] = track.gates[1]
    track.gates[1].name = track.name -- własna nazwa na mapie
end

-- Numer dyspozytorni jest wspólny dla trasy, ikony i wydania auta.
local truck = Config.trucker
truck.yard.place = 45
truck.sites = {
    { lane = truck.lane, z = truck.z },
    truck.yard,
    { place = 46, lane = { { -589, 250 }, { -589, 258 } }, z = 3.7 },
    { place = 47, lane = { { 2337, 76 }, { 2337, 84 } }, z = 4.9 },
    { place = 48, lane = { { -946, 296, 90 }, { -946, 303, 90 } }, z = 3.5 },
}
truck.spots = {}
for id, site in ipairs(truck.sites) do
    truck.spots[id] = Config.places[site.place] or Config.scenery.people[1]
end

-- Radiowozy pod komisariatami: na pierwszym miejscu auto od 1. poziomu służby,
-- na drugim lepsze, na każdym kolejnym komisariacie inne.
do
    local cop, n = Config.serviceCars.cop, 0
    for _, place in ipairs(Config.places) do
        if place.patrol then
            place.patrol[1].car = cop[1 + n % 2]
            place.patrol[2].car = cop[3 + n % (#cop - 2)]
            n = n + 1
        end
    end
end
