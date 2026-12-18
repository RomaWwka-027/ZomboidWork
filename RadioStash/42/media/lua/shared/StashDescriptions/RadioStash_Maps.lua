require "StashDescriptions/StashUtil";

local noteText = getTextOrNull("IGUI_RadioStash_MapNote") or "Схрон в одном из этих трёх мест. Остальные пустышки.";

-- Малдро: все 3 крестика рядом в центральной части города
local stashMuldraugh1 = StashUtil.newStash("RadioStash_Muldraugh_1", "Map", "Base.MuldraughMap", "Stash_AnnotedMap");
stashMuldraugh1.daysToSpawn = "0";
stashMuldraugh1.buildingX = 10635;
stashMuldraugh1.buildingY = 9925;
stashMuldraugh1:addStamp("X", nil, 10635, 9925, 1, 0, 0);
stashMuldraugh1:addStamp("X", nil, 10690, 9830, 1, 0, 0);
stashMuldraugh1:addStamp("X", nil, 10610, 9995, 1, 0, 0);
stashMuldraugh1:addStamp(nil, noteText, 10645, 9955, 1, 0, 0);

local stashMuldraugh2 = StashUtil.newStash("RadioStash_Muldraugh_2", "Map", "Base.MuldraughMap", "Stash_AnnotedMap");
stashMuldraugh2.daysToSpawn = "0";
stashMuldraugh2.buildingX = 10690;
stashMuldraugh2.buildingY = 9830;
stashMuldraugh2:addStamp("X", nil, 10635, 9925, 1, 0, 0);
stashMuldraugh2:addStamp("X", nil, 10690, 9830, 1, 0, 0);
stashMuldraugh2:addStamp("X", nil, 10610, 9995, 1, 0, 0);
stashMuldraugh2:addStamp(nil, noteText, 10645, 9955, 1, 0, 0);

-- Роузвуд: 3 крестика рядом
local stashRosewood1 = StashUtil.newStash("RadioStash_Rosewood_1", "Map", "Base.RosewoodMap", "Stash_AnnotedMap");
stashRosewood1.daysToSpawn = "0";
stashRosewood1.buildingX = 8135;
stashRosewood1.buildingY = 11580;
stashRosewood1:addStamp("X", nil, 8135, 11580, 1, 0, 0);
stashRosewood1:addStamp("X", nil, 8095, 11500, 1, 0, 0);
stashRosewood1:addStamp("X", nil, 8185, 11630, 1, 0, 0);
stashRosewood1:addStamp(nil, noteText, 8145, 11600, 1, 0, 0);

-- Риверсайд: 3 крестика рядом
local stashRiverside1 = StashUtil.newStash("RadioStash_Riverside_1", "Map", "Base.RiversideMap", "Stash_AnnotedMap");
stashRiverside1.daysToSpawn = "0";
stashRiverside1.buildingX = 6380;
stashRiverside1.buildingY = 5310;
stashRiverside1:addStamp("X", nil, 6380, 5310, 1, 0, 0);
stashRiverside1:addStamp("X", nil, 6440, 5270, 1, 0, 0);
stashRiverside1:addStamp("X", nil, 6320, 5365, 1, 0, 0);
stashRiverside1:addStamp(nil, noteText, 6395, 5330, 1, 0, 0);
