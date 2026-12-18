local allowedStashes = {
    {
        stashName = "RadioStash_Muldraugh_1",
        mapItem = "Base.MuldraughMap",
        phraseKey = "IGUI_RadioStash_Muldraugh",
        fallbackText = "*Ksshh... freq 94.2... left a supply crate in one of three houses in Muldraugh...*",
        targetX = 10635,
        targetY = 9925,
        targetZ = 0
    },
    {
        stashName = "RadioStash_Muldraugh_2",
        mapItem = "Base.MuldraughMap",
        phraseKey = "IGUI_RadioStash_Muldraugh",
        fallbackText = "*Ksshh... freq 94.2... left a supply crate in one of three houses in Muldraugh...*",
        targetX = 10690,
        targetY = 9830,
        targetZ = 0
    },
    {
        stashName = "RadioStash_Rosewood_1",
        mapItem = "Base.RosewoodMap",
        phraseKey = "IGUI_RadioStash_Rosewood",
        fallbackText = "*Bzzt... heading south from Rosewood, ammo stash hidden in one of three marked houses...*",
        targetX = 8135,
        targetY = 11580,
        targetZ = 0
    },
    {
        stashName = "RadioStash_Riverside_1",
        mapItem = "Base.RiversideMap",
        phraseKey = "IGUI_RadioStash_Riverside",
        fallbackText = "*Ksshh... stashed a military crate in one of three buildings in Riverside...*",
        targetX = 6380,
        targetY = 5310,
        targetZ = 0
    }
}

local function hasTurnedOnWalkieTalkie(inventory)
    local allItems = ArrayList.new()
    inventory:getAllEvalRecurse(function(item)
        return instanceof(item, "Radio")
    end, allItems)

    for i = 0, allItems:size() - 1 do
        local radio = allItems:get(i)
        local fullType = tostring(radio:getFullType())
        if not string.find(fullType, "Tv") then
            local deviceData = radio:getDeviceData()
            if deviceData and deviceData:getIsTurnedOn() then
                return true
            end
        end
    end
    return false
end

local function findIndoorSquareNear(x, y, z)
    local cell = getCell()
    if not cell then return nil end

    for radius = 0, 20 do
        for dx = -radius, radius do
            for dy = -radius, radius do
                local sq = cell:getGridSquare(x + dx, y + dy, z)
                if sq and sq:getRoom() ~= nil and sq:isFree(false) then
                    return sq
                end
            end
        end
    end
    return cell:getGridSquare(x, y, z)
end

local function fillRichStashLoot(container)
    container:AddItem("Base.Pistol")
    container:AddItem("Base.9mmClip")
    container:AddItem("Base.9mmClip")
    container:AddItem("Base.Bullets9mmBox")
    container:AddItem("Base.Bullets9mmBox")
    container:AddItem("Base.Bullets9mmBox")
    container:AddItem("Base.Shotgun")
    container:AddItem("Base.ShotgunShellsBox")
    container:AddItem("Base.ShotgunShellsBox")
    container:AddItem("Base.HuntingKnife")

    container:AddItem("Base.Bag_ALICEpack")
    container:AddItem("Base.HandAxe")
    container:AddItem("Base.Torch")
    container:AddItem("Base.Battery")
    container:AddItem("Base.Battery")

    container:AddItem("Base.FirstAidKit")
    container:AddItem("Base.Bandage")
    container:AddItem("Base.Bandage")
    container:AddItem("Base.Disinfectant")
    container:AddItem("Base.Pills")

    container:AddItem("Base.CannedBeans")
    container:AddItem("Base.CannedCorn")
    container:AddItem("Base.CannedSardines")
    container:AddItem("Base.TinnedSoup")
    container:AddItem("Base.WaterBottleFull")
    container:AddItem("Base.WaterBottleFull")
end

local function spawnSingleChestStash(stashData)
    if stashData.spawned then return false end

    local sq = findIndoorSquareNear(stashData.x, stashData.y, stashData.z)
    if not sq then return false end

    stashData.spawned = true

    local chest = IsoThumpable.new(getCell(), sq, "location_military_generic_01_0", false, {})
    chest:setIsContainer(true)
    local container = chest:getContainer()
    container:setType("militarycrate")
    container:setExplored(true)

    fillRichStashLoot(container)

    sq:AddSpecialObject(chest)
    chest:transmitCompleteItemToServer()

    sq:AddWorldInventoryItem("Base.PistolCase1", 0.5, 0.5, 0)

    return true
end

local function onEveryHourStashCheck()
    local player = getSpecificPlayer(0)
    if not player or player:isDead() then return end

    local inventory = player:getInventory()
    if not inventory then return end

    local gameTime = getGameTime()
    local worldHours = gameTime and gameTime:getWorldAgeHours() or 0

    local isAfterFirstMonth = worldHours >= (30 * 24)
    local cooldownHours = isAfterFirstMonth and (4 * 24) or (7 * 24)
    local triggerChance = isAfterFirstMonth and 30 or 25

    local modData = ModData.getOrCreate("RadioStashModData")
    local lastTriggerHours = modData.lastTriggerHours or -9999

    if (worldHours - lastTriggerHours) < cooldownHours then
        return
    end

    if hasTurnedOnWalkieTalkie(inventory) then
        if ZombRand(100) < triggerChance then
            modData.lastTriggerHours = worldHours

            local entry = allowedStashes[ZombRand(#allowedStashes) + 1]
            local text = getTextOrNull(entry.phraseKey) or entry.fallbackText

            player:Say(text)
            if HaloTextHelper and HaloTextHelper.addTextWithArrow then
                HaloTextHelper.addTextWithArrow(player, text, true, HaloTextHelper.getColorGreen())
            end

            local map = instanceItem(entry.mapItem)
            if map then
                local stash = StashSystem.getStash(entry.stashName)
                if stash then
                    StashSystem.doStashItem(stash, map)
                end
                inventory:AddItem(map)
            end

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

local function onLoadGridsquareCheck(sq)
    local modData = ModData.get("RadioStashModData")
    if not modData or not modData.activeStashes then return end

    local sx, sy, sz = sq:getX(), sq:getY(), sq:getZ()

    for _, stashData in ipairs(modData.activeStashes) do
        if not stashData.spawned and stashData.z == sz then
            if math.abs(sx - stashData.x) <= 5 and math.abs(sy - stashData.y) <= 5 then
                spawnSingleChestStash(stashData)
            end
        end
    end
end

Events.EveryHours.Add(onEveryHourStashCheck)
Events.LoadGridsquare.Add(onLoadGridsquareCheck)
