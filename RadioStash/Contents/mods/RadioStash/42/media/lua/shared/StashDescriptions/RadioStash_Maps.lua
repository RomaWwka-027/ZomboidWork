require "StashDescriptions/StashUtil";

RadioStash = RadioStash or {};

-- Координаты центров городов (используются для расчёта дальности радиосвязи)
RadioStash.TownCenters = {
    Muldraugh   = { x = 10630, y = 9850 },
    Rosewood    = { x = 8080,  y = 11520 },
    Riverside   = { x = 6400,  y = 5320 },
    EchoCreek   = { x = 3590,  y = 10900 },
    Irvington   = { x = 2380,  y = 14350 },
    Brandenburg = { x = 2050,  y = 5880 },
    Ekron       = { x = 440,   y = 9750 },
    Louisville  = { x = 12650, y = 1650 },
};

-- Несколько альтернативных точек для каждого города (чтобы метки не повторялись)
RadioStash.TownPool = {
    Muldraugh = {
        { id = "RadioStash_Muldraugh_1", item = "Base.MuldraughMap", textKey = "IGUI_RadioStash_Muldraugh",
          markers = { { x = 10635, y = 9825 }, { x = 10720, y = 10110 }, { x = 10590, y = 9640 }, { x = 10810, y = 9950 } } },
        { id = "RadioStash_Muldraugh_2", item = "Base.MuldraughMap", textKey = "IGUI_RadioStash_Muldraugh",
          markers = { { x = 10860, y = 10040 }, { x = 10615, y = 10320 }, { x = 10910, y = 9750 }, { x = 10680, y = 9480 } } },
    },
    Rosewood = {
        { id = "RadioStash_Rosewood_1", item = "Base.RosewoodMap", textKey = "IGUI_RadioStash_Rosewood",
          markers = { { x = 8095, y = 11540 }, { x = 8175, y = 11380 }, { x = 8040, y = 11690 }, { x = 8240, y = 11590 } } },
        { id = "RadioStash_Rosewood_2", item = "Base.RosewoodMap", textKey = "IGUI_RadioStash_Rosewood",
          markers = { { x = 8130, y = 11740 }, { x = 8260, y = 11460 }, { x = 8020, y = 11420 }, { x = 8190, y = 11810 } } },
    },
    Riverside = {
        { id = "RadioStash_Riverside_1", item = "Base.RiversideMap", textKey = "IGUI_RadioStash_Riverside",
          markers = { { x = 6420, y = 5340 }, { x = 6280, y = 5270 }, { x = 6560, y = 5410 }, { x = 6190, y = 5390 } } },
        { id = "RadioStash_Riverside_2", item = "Base.RiversideMap", textKey = "IGUI_RadioStash_Riverside",
          markers = { { x = 6350, y = 5480 }, { x = 6510, y = 5240 }, { x = 6140, y = 5310 }, { x = 6620, y = 5330 } } },
    },
        EchoCreek = {
        { id = "RadioStash_EchoCreek_1", item = "RadioStash.EchoCreekMap", textKey = "IGUI_RadioStash_EchoCreek",
          markers = { { x = 3590, y = 10910 }, { x = 3525, y = 10895 }, { x = 3695, y = 10945 }, { x = 3560, y = 11015 } } },
        { id = "RadioStash_EchoCreek_2", item = "RadioStash.EchoCreekMap", textKey = "IGUI_RadioStash_EchoCreek",
          markers = { { x = 3485, y = 10910 }, { x = 3655, y = 10975 }, { x = 3545, y = 10965 }, { x = 3735, y = 10960 } } },
    },
    Irvington = {
        { id = "RadioStash_Irvington_1", item = "RadioStash.IrvingtonMap", textKey = "IGUI_RadioStash_Irvington",
          markers = { { x = 2380, y = 14350 }, { x = 2510, y = 14260 }, { x = 2240, y = 14440 }, { x = 2610, y = 14410 } } },
        { id = "RadioStash_Irvington_2", item = "RadioStash.IrvingtonMap", textKey = "IGUI_RadioStash_Irvington",
          markers = { { x = 2460, y = 14480 }, { x = 2290, y = 14240 }, { x = 2580, y = 14310 }, { x = 2190, y = 14370 } } },
    },
    Brandenburg = {
        { id = "RadioStash_Brandenburg_1", item = "RadioStash.BrandenburgMap", textKey = "IGUI_RadioStash_Brandenburg",
          markers = { { x = 2050, y = 5880 }, { x = 2180, y = 5790 }, { x = 1920, y = 5970 }, { x = 2260, y = 5930 } } },
        { id = "RadioStash_Brandenburg_2", item = "RadioStash.BrandenburgMap", textKey = "IGUI_RadioStash_Brandenburg",
          markers = { { x = 1980, y = 5760 }, { x = 2140, y = 6010 }, { x = 1860, y = 5860 }, { x = 2290, y = 5830 } } },
    },
    Ekron = {
        { id = "RadioStash_Ekron_1", item = "RadioStash.EkronMap", textKey = "IGUI_RadioStash_Ekron",
          markers = { { x = 440, y = 9750 }, { x = 560, y = 9680 }, { x = 330, y = 9830 }, { x = 620, y = 9790 } } },
        { id = "RadioStash_Ekron_2", item = "RadioStash.EkronMap", textKey = "IGUI_RadioStash_Ekron",
          markers = { { x = 490, y = 9860 }, { x = 370, y = 9660 }, { x = 610, y = 9710 }, { x = 290, y = 9760 } } },
    },
};

-- Элитные склады в промзонах (10% шанс)
RadioStash.GroupDepotDefs = {
    { id = "RadioStash_Depot_Muldraugh", item = "Base.MuldraughMap", town = "Muldraugh",
      markers = { { x = 10745, y = 9310 }, { x = 10615, y = 10490 }, { x = 10840, y = 9780 }, { x = 10660, y = 9190 } } },
    { id = "RadioStash_Depot_Riverside", item = "Base.RiversideMap", town = "Riverside",
      markers = { { x = 6150, y = 5430 }, { x = 6480, y = 5510 }, { x = 6220, y = 5290 }, { x = 6560, y = 5380 } } },
    { id = "RadioStash_Depot_Brandenburg", item = "RadioStash.BrandenburgMap", town = "Brandenburg",
      markers = { { x = 1850, y = 6120 }, { x = 2210, y = 5740 }, { x = 2080, y = 5990 }, { x = 1790, y = 5980 } } },
    { id = "RadioStash_Depot_Irvington", item = "RadioStash.IrvingtonMap", town = "Irvington",
      markers = { { x = 2640, y = 14190 }, { x = 2190, y = 14480 }, { x = 2470, y = 14310 }, { x = 2710, y = 14350 } } },
};

-- Зашифрованные арсеналы Луисвилля (5% шанс на военной рации)
RadioStash.LouisvilleDefs = {
    { id = "RadioStash_Louisville_4", item = "Base.LouisvilleMap4", town = "Louisville",
      markers = { { x = 12540, y = 2120 }, { x = 12780, y = 1980 }, { x = 12410, y = 2340 }, { x = 12890, y = 2210 } } },
    { id = "RadioStash_Louisville_2", item = "Base.LouisvilleMap2", town = "Louisville",
      markers = { { x = 12690, y = 1540 }, { x = 12920, y = 1710 }, { x = 12480, y = 1660 }, { x = 13010, y = 1490 } } },
};

-- Регистрация базовых описаний карт для движка StashSystem (на 2, 3 и 4 крестика)
local function registerAllStashMaps()
    local allLists = { RadioStash.GroupDepotDefs, RadioStash.LouisvilleDefs };
    for _, pool in pairs(RadioStash.TownPool) do
        table.insert(allLists, pool);
    end

    for _, list in ipairs(allLists) do
        for _, def in ipairs(list) do
            for count = 2, 4 do local m = def.markers[count - 1]; if m then local mapName = def.id .. "_c" .. tostring(count); local stashMap = StashUtil.newStash(mapName, "Map", def.item, "Stash_AnnotatedMap"); stashMap.buildingX = m.x; stashMap.buildingY = m.y; stashMap.spawnTable = (list == RadioStash.LouisvilleDefs or list == RadioStash.GroupDepotDefs) and "GunCache1" or "SurvivorCache1"; stashMap.spawnOnlyOnZed = true; stashMap:addStamp("X", nil, m.x, m.y, 1, 0, 0); end end end end end

registerAllStashMaps();
