-- Таблица тайников: 3 крестика на карте, но реальные координаты (targetX, targetY) только у одного из них
local allowedStashes = {
    {
        stashName = "RadioStash_Muldraugh_1",
        mapItem = "Base.MuldraughMap",
        phrase = "*Шшш... частота 94.2... в Малдро оставили схрон в одном из трёх мест...*",
        targetX = 10635,
        targetY = 9925,
        targetZ = 0
    },
    {
        stashName = "RadioStash_Muldraugh_2",
        mapItem = "Base.MuldraughMap",
        phrase = "*Шшш... частота 94.2... в Малдро оставили схрон в одном из трёх мест...*",
        targetX = 10690,
        targetY = 9810,
        targetZ = 0
    },
    {
        stashName = "RadioStash_Rosewood_1",
        mapItem = "Base.RosewoodMap",
        phrase = "*Пшш... уходим из Роузвуда, ящик с патронами в одном из трёх отмеченных домов...*",
        targetX = 8135,
        targetY = 11580,
        targetZ = 0
    },
    {
        stashName = "RadioStash_Riverside_1",
        mapItem = "Base.RiversideMap",
        phrase = "*Шшш... в Риверсайде запрятали ящик в одном из трёх мест...*",
        targetX = 6380,
        targetY = 5310,
        targetZ = 0
    }
}

-- Проверка включённой портативной рации у игрока
local function hasTurnedOnWalkieTalkie(inventory)
    local allItems = ArrayList.new()
    inventory:getAllEvalRecurse(function(item)
        return instanceof(item, "Radio")
    end, allItems)

    for i = 0, allItems:size() - 1 do
        local radio = allItems:get(i)
        local deviceData = radio:getDeviceData()
        if deviceData and deviceData:getIsPortable() and deviceData:getIsTurnedOn() then
            return true
        end
    end
    return false
end

-- Поиск свободной клетки рядом с точкой, чтобы ящик не заспавнился внутри стены
local function findFreeSquareNear(x, y, z)
    local cell = getCell()
    if not cell then return nil end

    for dx = -2, 2 do
        for dy = -2, 2 do
            local sq = cell:getGridSquare(x + dx, y + dy, z)
            if sq and sq:isFree(false) then
                return sq
            end
        end
    end
    return cell:getGridSquare(x, y, z)
end

-- Спавн физического ящика и чемодана с лутом, когда игрок подходит к месту тайника
local function spawnPhysicalStash(stashData)
    local sq = findFreeSquareNear(stashData.x, stashData.y, stashData.z)
    if not sq then return false end

    -- 1. Создаём деревянный ящик-контейнер на земле
    local crate = IsoThumpable.new(getCell(), sq, "carpentry_01_16", false, {})
    crate:setIsContainer(true)
    crate:getContainer():setType("crate")
    sq:AddSpecialObject(crate)
    crate:transmitCompleteItemToServer()

    -- 2. Наполняем ящик оружием, патронами, медициной и припасами
    local container = crate:getContainer()
    container:AddItem("Base.Pistol")
    container:AddItem("Base.9mmClip")
    container:AddItem("Base.Bullets9mmBox")
    container:AddItem("Base.Bullets9mmBox")
    container:AddItem("Base.Shotgun")
    container:AddItem("Base.ShotgunShellsBox")
    container:AddItem("Base.CannedBeans")
    container:AddItem("Base.CannedCorn")
    container:AddItem("Base.WaterBottleFull")
    container:AddItem("Base.Bandage")
    container:AddItem("Base.Disinfectant")

    -- 3. Рядом с ящиком кладем закрытый оружейный кейс / чемодан выжившего
    sq:AddWorldInventoryItem("Base.PistolCase1", 0.4, 0.4, 0)
    sq:AddWorldInventoryItem("Base.Suitcase", 0.6, 0.6, 0)

    return true
end

-- Каждый игровой час проверяем рацию и выдаём новую наводку
local function onEveryHourStashCheck()
    local player = getSpecificPlayer(0)
    if not player or player:isDead() then return end

    local inventory = player:getInventory()
    if not inventory then return end

    if hasTurnedOnWalkieTalkie(inventory) then
        if ZombRand(100) < 25 then
            local entry = allowedStashes[ZombRand(#allowedStashes) + 1]

            -- Выводим текст перехвата на русском
            player:Say(entry.phrase)
            HaloTextHelper.addTextWithArrow(player, entry.phrase, true, HaloTextHelper.getColorGreen())

            -- Создаём карту с 3 крестиками
            local map = instanceItem(entry.mapItem)
            if map then
                local stash = StashSystem.getStash(entry.stashName)
                if stash then
                    StashSystem.doStashItem(stash, map)
                end
                inventory:AddItem(map)
            end

            -- Сохраняем координаты настоящего тайника в память мира (ModData)
            local modData = ModData.getOrCreate("RadioStashModData")
            modData.activeStashes = modData.activeStashes or {}
            table.insert(modData.activeStashes, {
                x = entry.targetX,
                y = entry.targetY,
                z = entry.targetZ,
                spawned = false
            })
        end
    end
end

-- Когда игра прогружает клетки вокруг игрока — проверяем, нет ли там нашего тайника
local function onLoadGridsquareCheck(sq)
    local modData = ModData.get("RadioStashModData")
    if not modData or not modData.activeStashes then return end

    local sx, sy, sz = sq:getX(), sq:getY(), sq:getZ()

    for _, stashData in ipairs(modData.activeStashes) do
        if not stashData.spawned and stashData.z == sz then
            if math.abs(sx - stashData.x) <= 2 and math.abs(sy - stashData.y) <= 2 then
                if spawnPhysicalStash(stashData) then
                    stashData.spawned = true
                end
            end
        end
    end
end

Events.EveryHours.Add(onEveryHourStashCheck)
Events.LoadGridsquare.Add(onLoadGridsquareCheck)
