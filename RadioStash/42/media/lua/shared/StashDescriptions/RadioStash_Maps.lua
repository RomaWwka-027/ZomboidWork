require "StashDescriptions/StashUtil";

-- Вариант 1 для Малдро: 3 крестика на домах, реальный тайник с оружием только в первом
local stashMuldraugh1 = StashUtil.newStash("RadioStash_Muldraugh_1", "Map", "Base.MuldraughMap", "Stash_AnnotedMap");
stashMuldraugh1.daysToSpawn = "0";
stashMuldraugh1.buildingX = 10635;
stashMuldraugh1.buildingY = 9925;
stashMuldraugh1.zombies = 2;
stashMuldraugh1.barricades = 40;
stashMuldraugh1.spawnTable = "GunCache1";
-- Ставим 3 одинаковых крестика (X), чтобы игрок проверял точки сам
stashMuldraugh1:addStamp("X", nil, 10635, 9925, 1, 0, 0);
stashMuldraugh1:addStamp("X", nil, 10690, 9810, 1, 0, 0);
stashMuldraugh1:addStamp("X", nil, 10585, 10115, 1, 0, 0);
stashMuldraugh1:addStamp(nil, "Схрон в одном из этих трёх мест. Остальные пустышки.", 10645, 9955, 1, 0, 0);

-- Вариант 2 для Малдро: те же 3 крестика, но теперь тайник во втором доме
local stashMuldraugh2 = StashUtil.newStash("RadioStash_Muldraugh_2", "Map", "Base.MuldraughMap", "Stash_AnnotedMap");
stashMuldraugh2.daysToSpawn = "0";
stashMuldraugh2.buildingX = 10690;
stashMuldraugh2.buildingY = 9810;
stashMuldraugh2.zombies = 3;
stashMuldraugh2.barricades = 50;
stashMuldraugh2.spawnTable = "SurvivorCache1";
stashMuldraugh2:addStamp("X", nil, 10635, 9925, 1, 0, 0);
stashMuldraugh2:addStamp("X", nil, 10690, 9810, 1, 0, 0);
stashMuldraugh2:addStamp("X", nil, 10585, 10115, 1, 0, 0);
stashMuldraugh2:addStamp(nil, "Схрон в одном из этих трёх мест. Остальные пустышки.", 10645, 9955, 1, 0, 0);

-- Вариант 1 для Роузвуда: 3 крестика на жилом секторе, лут в одном из них
local stashRosewood1 = StashUtil.newStash("RadioStash_Rosewood_1", "Map", "Base.RosewoodMap", "Stash_AnnotedMap");
stashRosewood1.daysToSpawn = "0";
stashRosewood1.buildingX = 8135;
stashRosewood1.buildingY = 11580;
stashRosewood1.zombies = 2;
stashRosewood1.barricades = 40;
stashRosewood1.spawnTable = "GunCache2";
stashRosewood1:addStamp("X", nil, 8135, 11580, 1, 0, 0);
stashRosewood1:addStamp("X", nil, 8090, 11460, 1, 0, 0);
stashRosewood1:addStamp("X", nil, 8210, 11650, 1, 0, 0);
stashRosewood1:addStamp(nil, "Ушли на юг. Ящик с патронами в одном из отмеченных домов.", 8145, 11600, 1, 0, 0);

-- Вариант 1 для Риверсайда: 3 крестика в городе
local stashRiverside1 = StashUtil.newStash("RadioStash_Riverside_1", "Map", "Base.RiversideMap", "Stash_AnnotedMap");
stashRiverside1.daysToSpawn = "0";
stashRiverside1.buildingX = 6380;
stashRiverside1.buildingY = 5310;
stashRiverside1.zombies = 2;
stashRiverside1.barricades = 30;
stashRiverside1.spawnTable = "SurvivorCache1";
stashRiverside1:addStamp("X", nil, 6380, 5310, 1, 0, 0);
stashRiverside1:addStamp("X", nil, 6450, 5260, 1, 0, 0);
stashRiverside1:addStamp("X", nil, 6290, 5390, 1, 0, 0);
stashRiverside1:addStamp(nil, "Тайник спрятан в одном из трёх мест, проверяй аккуратно.", 6395, 5330, 1, 0, 0);
