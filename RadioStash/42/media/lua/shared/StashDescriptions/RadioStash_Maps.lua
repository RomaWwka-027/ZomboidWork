require "StashDescriptions/StashUtil"

-- 1. Малдро (вариант 1)
local stashMuldraugh1 = StashUtil.newStash("RadioStash_Muldraugh_1", "Map", "Base.MuldraughMap", "Stash_AnnotedMap")
stashMuldraugh1.spawnOnlyOnZed = true
stashMuldraugh1:addStamp("X", nil, 10635, 9925, 0, 0, 0)
stashMuldraugh1:addStamp("X", nil, 10615, 10045, 0, 0, 0)
stashMuldraugh1:addStamp("X", nil, 10740, 9875, 0, 0, 0)

-- 2. Малдро (вариант 2 / промзона)
local stashMuldraugh2 = StashUtil.newStash("RadioStash_Muldraugh_2", "Map", "Base.MuldraughMap", "Stash_AnnotedMap")
stashMuldraugh2.spawnOnlyOnZed = true
stashMuldraugh2:addStamp("X", nil, 10690, 9830, 0, 0, 0)
stashMuldraugh2:addStamp("X", nil, 10590, 9760, 0, 0, 0)
stashMuldraugh2:addStamp("X", nil, 10640, 10260, 0, 0, 0)

-- 3. Роузвуд
local stashRosewood1 = StashUtil.newStash("RadioStash_Rosewood_1", "Map", "Base.RosewoodMap", "Stash_AnnotedMap")
stashRosewood1.spawnOnlyOnZed = true
stashRosewood1:addStamp("X", nil, 8135, 11580, 0, 0, 0)
stashRosewood1:addStamp("X", nil, 8080, 11460, 0, 0, 0)
stashRosewood1:addStamp("X", nil, 8190, 11675, 0, 0, 0)

-- 4. Риверсайд
local stashRiverside1 = StashUtil.newStash("RadioStash_Riverside_1", "Map", "Base.RiversideMap", "Stash_AnnotedMap")
stashRiverside1.spawnOnlyOnZed = true
stashRiverside1:addStamp("X", nil, 6355, 5325, 0, 0, 0)
stashRiverside1:addStamp("X", nil, 6245, 5260, 0, 0, 0)
stashRiverside1:addStamp("X", nil, 6460, 5410, 0, 0, 0)

-- 5. Эхо-Крик (Echo Creek)
local stashEchoCreek1 = StashUtil.newStash("RadioStash_EchoCreek_1", "Map", "RadioStash.EchoCreekMap", "Stash_AnnotedMap")
stashEchoCreek1.spawnOnlyOnZed = true
stashEchoCreek1:addStamp("X", nil, 3585, 10910, 0, 0, 0)
stashEchoCreek1:addStamp("X", nil, 3510, 10840, 0, 0, 0)
stashEchoCreek1:addStamp("X", nil, 3690, 11020, 0, 0, 0)

-- 6. Ирвингтон (Irvington)
local stashIrvington1 = StashUtil.newStash("RadioStash_Irvington_1", "Map", "RadioStash.IrvingtonMap", "Stash_AnnotedMap")
stashIrvington1.spawnOnlyOnZed = true
stashIrvington1:addStamp("X", nil, 2410, 14120, 0, 0, 0)
stashIrvington1:addStamp("X", nil, 2260, 13950, 0, 0, 0)
stashIrvington1:addStamp("X", nil, 2650, 14280, 0, 0, 0)

-- 7. Бранденбург (Brandenburg)
local stashBrandenburg1 = StashUtil.newStash("RadioStash_Brandenburg_1", "Map", "RadioStash.BrandenburgMap", "Stash_AnnotedMap")
stashBrandenburg1.spawnOnlyOnZed = true
stashBrandenburg1:addStamp("X", nil, 2120, 6240, 0, 0, 0)
stashBrandenburg1:addStamp("X", nil, 1980, 6080, 0, 0, 0)
stashBrandenburg1:addStamp("X", nil, 2340, 6390, 0, 0, 0)

-- 8. Экрон (Ekron)
local stashEkron1 = StashUtil.newStash("RadioStash_Ekron_1", "Map", "RadioStash.EkronMap", "Stash_AnnotedMap")
stashEkron1.spawnOnlyOnZed = true
stashEkron1:addStamp("X", nil, 620, 9860, 0, 0, 0)
stashEkron1:addStamp("X", nil, 480, 9740, 0, 0, 0)
stashEkron1:addStamp("X", nil, 780, 9980, 0, 0, 0)

-- 9. Окраина Луисвилля (только для военной рации, 5% шанс)
local stashLouisville1 = StashUtil.newStash("RadioStash_Louisville_1", "Map", "Base.LouisvilleMap1", "Stash_AnnotedMap")
stashLouisville1.spawnOnlyOnZed = true
stashLouisville1:addStamp("X", nil, 12540, 3260, 0, 0, 0)
stashLouisville1:addStamp("X", nil, 12380, 3140, 0, 0, 0)
stashLouisville1:addStamp("X", nil, 12710, 3390, 0, 0, 0)
