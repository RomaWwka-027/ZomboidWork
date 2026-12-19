-- Серверная логика Radio Stash Intercept (одиночка + кооператив + выделенный сервер MP)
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
        targetX = 6355,
        targetY = 5325,
        targetZ = 0
    }
}

local function getSandboxSettings()
    local opts = SandboxVars and SandboxVars.RadioStash or {}
    return {
        cdMonth1 = opts.CooldownDaysMonth1 or 7,
        chanceMonth1 = opts.TriggerChanceMonth1 or 25,
        cdAfter = opts.CooldownDaysAfterMonth1 or 4,
        chanceAfter = opts.TriggerChanceAfterMonth1 or 30
    }
end

local function findIndoorSquareNear(x, y, z)
    local cell = getCell()
    if not cell then return nil end

    for radius = 0, 45 do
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
    if isServer() then
        chest:transmitCompleteItemToClients()
    end

    sq:AddWorldInventoryItem("Base.PistolCase1", 0.5, 0.5, 0)
    return true
end

local function handleInterceptRequest(player)
    if not player or player:isDead() then return end

    local gameTime = getGameTime()
    local worldHours = gameTime and gameTime:getWorldAgeHours() or 0
    local cfg = getSandboxSettings()

    local isAfterFirstMonth = worldHours >= (30 * 24)
    local cooldownHours = (isAfterFirstMonth and cfg.cdAfter or cfg.cdMonth1) * 24
    local triggerChance = isAfterFirstMonth and cfg.chanceAfter or cfg.chanceMonth1

    local modData = ModData.getOrCreate("RadioStashServerData")
    local lastTriggerHours = modData.lastTriggerHours or -9999

    if (worldHours - lastTriggerHours) < cooldownHours then
        return
    end

    if ZombRand(100) < triggerChance then
        modData.lastTriggerHours = worldHours

        local entry = allowedStashes[ZombRand(#allowedStashes) + 1]
        modData.activeStashes = modData.activeStashes or {}
        table.insert(modData.activeStashes, {
            x = entry.targetX,
            y = entry.targetY,
            z = entry.targetZ,
            spawned = false
        })

        if isServer() then
            ModData.transmit("RadioStashServerData")
            sendServerCommand(player, "RadioStash", "GrantStash", {
                stashName = entry.stashName,
                mapItem = entry.mapItem,
                phraseKey = entry.phraseKey,
                fallbackText = entry.fallbackText
            })
        else
            if RadioStashClient and RadioStashClient.onGrantStash then
                RadioStashClient.onGrantStash({
                    stashName = entry.stashName,
                    mapItem = entry.mapItem,
                    phraseKey = entry.phraseKey,
                    fallbackText = entry.fallbackText
                })
            end
        end
    end
end

local function onClientCommand(module, command, player, args)
    if module == "RadioStash" and command == "CheckIntercept" then
        handleInterceptRequest(player)
    end
end

local function onServerLoadGridsquare(sq)
    if isClient() and not isServer() then return end

    local modData = ModData.get("RadioStashServerData")
    if not modData or not modData.activeStashes then return end

    local sx, sy, sz = sq:getX(), sq:getY(), sq:getZ()

    for _, stashData in ipairs(modData.activeStashes) do
        if not stashData.spawned and stashData.z == sz then
            if math.abs(sx - stashData.x) <= 5 and math.abs(sy - stashData.y) <= 5 then
                if spawnSingleChestStash(stashData) and isServer() then
                    ModData.transmit("RadioStashServerData")
                end
            end
        end
    end
end

RadioStashServer = RadioStashServer or {}
RadioStashServer.handleInterceptRequest = handleInterceptRequest

Events.OnClientCommand.Add(onClientCommand)
Events.LoadGridsquare.Add(onServerLoadGridsquare)
