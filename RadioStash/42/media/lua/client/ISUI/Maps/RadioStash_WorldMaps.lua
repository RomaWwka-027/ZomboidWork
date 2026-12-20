require "ISUI/Maps/ISMapDefinitions"

local function configureTownMap(mapUI, x1, y1, x2, y2)
    local mapAPI = mapUI.javaObject:getAPIv1()
    MapUtils.initDirectoryMapData(mapUI, LootMaps.DEFAULT_MAP_DIRECTORY)
    MapUtils.initDefaultStyleV3(mapUI)
    if replaceWaterStyle then
        replaceWaterStyle(mapUI)
    end
    mapAPI:setBoundsInSquares(x1, y1, x2, y2)
    MapUtils.overlayPaper(mapUI)
end

-- Эхо-Крик (Echo Creek)
LootMaps.Init.EchoCreekMap = function(mapUI)
    configureTownMap(mapUI, 3300, 10600, 4100, 11400)
end

-- Ирвингтон (Irvington)
LootMaps.Init.IrvingtonMap = function(mapUI)
    configureTownMap(mapUI, 1700, 13400, 3200, 14800)
end

-- Бранденбург (Brandenburg)
LootMaps.Init.BrandenburgMap = function(mapUI)
    configureTownMap(mapUI, 1500, 5600, 2900, 6900)
end

-- Экрон (Ekron)
LootMaps.Init.EkronMap = function(mapUI)
    configureTownMap(mapUI, 200, 9500, 1050, 10250)
end
