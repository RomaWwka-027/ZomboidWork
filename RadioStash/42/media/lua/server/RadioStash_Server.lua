-- Серверная логика Radio Stash Intercept v1.2 (SP + MP + 6 типов схронов + КД 10 дней на элитные)

-- Обычные города (для 4 базовых хардкорных схронов)
local standardLocations = {
    { stashName = "RadioStash_Muldraugh_1", mapItem = "Base.MuldraughMap", phraseKey = "IGUI_RadioStash_Muldraugh", fallbackText = "*Ksshh... freq 94.2... left a supply crate in one of three houses in Muldraugh...*", targetX = 10635, targetY = 9925, targetZ = 0 },
    { stashName = "RadioStash_Rosewood_1", mapItem = "Base.RosewoodMap", phraseKey = "IGUI_RadioStash_Rosewood", fallbackText = "*Bzzt... heading south from Rosewood, stash hidden in one of three marked houses...*", targetX = 8135, targetY = 11580, targetZ = 0 },
    { stashName = "RadioStash_Riverside_1", mapItem = "Base.RiversideMap", phraseKey = "IGUI_RadioStash_Riverside", fallbackText = "*Ksshh... stashed a crate in one of three buildings in Riverside...*", targetX = 6355, targetY = 5325, targetZ = 0 },
    { stashName = "RadioStash_EchoCreek_1", mapItem = "RadioStash.EchoCreekMap", phraseKey = "IGUI_RadioStash_EchoCreek", fallbackText = "*Ksshh... dropped supplies in one of three marked spots near Echo Creek...*", targetX = 3585, targetY = 10910, targetZ = 0 },
    { stashName = "RadioStash_Irvington_1", mapItem = "RadioStash.IrvingtonMap", phraseKey = "IGUI_RadioStash_Irvington", fallbackText = "*Bzzt... cached gear in one of three buildings in Irvington...*", targetX = 2410, targetY = 14120, targetZ = 0 },
    { stashName = "RadioStash_Brandenburg_1", mapItem = "RadioStash.BrandenburgMap", phraseKey = "IGUI_RadioStash_Brandenburg", fallbackText = "*Ksshh... left a stash in one of three buildings in Brandenburg...*", targetX = 2120, targetY = 6240, targetZ = 0 },
    { stashName = "RadioStash_Ekron_1", mapItem = "RadioStash.EkronMap", phraseKey = "IGUI_RadioStash_Ekron", fallbackText = "*Bzzt... stashed emergency gear in one of three buildings in Ekron...*", targetX = 620, targetY = 9860, targetZ = 0 }
}

-- Промзоны и крупные склады (для редкого Склада группы выживших 10%, КД 10 дней)
local industrialLocations = {
    { stashName = "RadioStash_Muldraugh_2", mapItem = "Base.MuldraughMap", phraseKey = "IGUI_RadioStash_GroupDepot", fallbackText = "*MAYDAY... our 8-man group abandoned the industrial warehouse in Muldraugh, left everything behind...*", targetX = 10690, targetY = 9830, targetZ = 0 },
    { stashName = "RadioStash_Irvington_1", mapItem = "RadioStash.IrvingtonMap", phraseKey = "IGUI_RadioStash_GroupDepot", fallbackText = "*MAYDAY... our group left our depot full of food, generator and guns in Irvington industrial zone...*", targetX = 2410, targetY = 14120, targetZ = 0 },
    { stashName = "RadioStash_Brandenburg_1", mapItem = "RadioStash.BrandenburgMap", phraseKey = "IGUI_RadioStash_GroupDepot", fallbackText = "*MAYDAY... squad wiped out near Brandenburg warehouses, full camp stockpile still inside...*", targetX = 2120, targetY = 6240, targetZ = 0 }
}

-- Луисвилль (только для военной рации, 5% шанс, КД 10 дней)
local louisvilleLocation = {
    stashName = "RadioStash_Louisville_1",
    mapItem = "Base.LouisvilleMap1",
    phraseKey = "IGUI_RadioStash_Louisville",
    fallbackText = "*[ENCRYPTED MILITARY CHANNEL]... Recon unit Bravo lost past Louisville checkpoint. Heavy arsenal cache at marked coordinates...*",
    targetX = 12540,
    targetY = 3260,
    targetZ = 0
}

local basicTypes = { "military", "survivor", "medical", "mechanic" }

local function getSandboxSettings()
    local opts = SandboxVars and SandboxVars.RadioStash or {}
    return {
        cdMonth1 = opts.CooldownDaysMonth1 or 7,
        chanceMonth1 = opts.TriggerChanceMonth1 or 25,
        cdAfter = opts.CooldownDaysAfterMonth1 or 4,
        chanceAfter = opts.TriggerChanceAfterMonth1 or 30,
        eliteCdDays = opts.EliteCooldownDays or 10,
        enableLouisville = (opts.EnableLouisvilleMilitary ~= false)
    }
end

local function findIndoorSquaresNear(x, y, z, count)
    local cell = getCell()
    local found = {}
    if not cell then return found end

    for radius = 0, 45 do
        for dx = -radius, radius do
            for dy = -radius, radius do
                local sq = cell:getGridSquare(x + dx, y + dy, z)
                if sq and sq:getRoom() ~= nil and sq:isFree(false) then
                    local already = false
                    for _, existing in ipairs(found) do
                        if existing == sq then already = true break end
                    end
                    if not already then
                        table.insert(found, sq)
                        if #found >= count then return found end
                    end
                end
            end
        end
    end

    if #found == 0 then
        local fallbackSq = cell:getGridSquare(x, y, z)
        if fallbackSq then table.insert(found, fallbackSq) end
    end
    return found
end

local function addNote(container, title, text)
    local note = instanceItem("Base.SheetPaper2")
    if note then
        note:setName(title)
        if note.addPage then
            note:addPage(1, text)
        end
        container:AddItem(note)
    end
end

local function createChestOnSquare(sq, sprite, containerType)
    local chest = IsoThumpable.new(getCell(), sq, sprite, false, {})
    chest:setIsContainer(true)
    local container = chest:getContainer()
    container:setType(containerType)
    container:setExplored(true)
    sq:AddSpecialObject(chest)
    if isServer() then
        chest:transmitCompleteItemToClients()
    end
    return container
end

local function fillStashByType(squares, stashType)
    local sq1 = squares[1]
    if not sq1 then return end

    if stashType == "military" then
        local c = createChestOnSquare(sq1, "location_military_generic_01_0", "militarycrate")
        c:AddItem("Base.Pistol")
        c:AddItem("Base.9mmClip")
        c:AddItem("Base.Bullets9mmBox")
        c:AddItem("Base.Bullets9mmBox")
        c:AddItem("Base.HuntingKnife")
        c:AddItem("Base.Bag_DuffelBag")
        c:AddItem("Base.Torch")
        c:AddItem("Base.Battery")
        c:AddItem("Base.CannedBeans")
        c:AddItem("Base.WaterBottleFull")
        addNote(c, "Patrol Drop Note", "Left spare sidearm and 9mm ammo here before falling back.")

    elseif stashType == "survivor" then
        local c = createChestOnSquare(sq1, "carpentry_01_16", "crate")
        c:AddItem("Base.Hammer")
        c:AddItem("Base.Saw")
        c:AddItem("Base.NailsBox")
        c:AddItem("Base.DuctTape")
        c:AddItem("Base.CannedBeans")
        c:AddItem("Base.CannedCorn")
        c:AddItem("Base.TinnedSoup")
        c:AddItem("Base.WaterBottleFull")
        c:AddItem("Base.WaterBottleFull")
        c:AddItem("Base.Matches")
        addNote(c, "Survivor Note", "Had to move north. Take the tools and canned food if you find this.")

    elseif stashType == "medical" then
        local c = createChestOnSquare(sq1, "location_military_generic_01_0", "crate")
        c:AddItem("Base.FirstAidKit")
        c:AddItem("Base.Bandage")
        c:AddItem("Base.Bandage")
        c:AddItem("Base.Disinfectant")
        c:AddItem("Base.SutureNeedle")
        c:AddItem("Base.Pills")
        c:AddItem("Base.Antibiotics")
        addNote(c, "Medic Log", "Emergency medical drop cached here. Keep the wound clean.")

    elseif stashType == "mechanic" then
        local c = createChestOnSquare(sq1, "carpentry_01_16", "crate")
        c:AddItem("Base.PetrolCan")
        c:AddItem("Base.Jack")
        c:AddItem("Base.LugWrench")
        c:AddItem("Base.Wrench")
        c:AddItem("Base.DuctTape")
        c:AddItem("Base.TirePump")
        addNote(c, "Garage Note", "Full gas can and tire tools hidden inside. Good luck on the road.")

    elseif stashType == "group_depot" then
        local c1 = createChestOnSquare(sq1, "location_military_generic_01_0", "militarycrate")
        c1:AddItem("Base.Shotgun")
        c1:AddItem("Base.VarmintRifle")
        c1:AddItem("Base.ShotgunShellsBox")
        c1:AddItem("Base.ShotgunShellsBox")
        c1:AddItem("Base.223Box")
        c1:AddItem("Base.223Box")
        c1:AddItem("Base.Pistol")
        c1:AddItem("Base.Pistol2")
        c1:AddItem("Base.9mmClip")
        c1:AddItem("Base.9mmClip")
        c1:AddItem("Base.45Clip")
        c1:AddItem("Base.Bullets9mmBox")
        c1:AddItem("Base.Bullets9mmBox")
        c1:AddItem("Base.Bullets45Box")
        c1:AddItem("Base.Bullets45Box")
        c1:AddItem("Base.Axe")
        c1:AddItem("Base.Axe")
        c1:AddItem("Base.Crowbar")
        c1:AddItem("Base.HuntingKnife")
        c1:AddItem("Base.Bag_ALICEpack")
        c1:AddItem("Base.Bag_SurvivorBag")
        c1:AddItem("Base.Torch")
        c1:AddItem("Base.Torch")
        c1:AddItem("Base.Battery")
        c1:AddItem("Base.Battery")
        c1:AddItem("Base.Battery")

        local sq2 = squares[2] or sq1
        local c2 = createChestOnSquare(sq2, "carpentry_01_16", "crate")
        for _ = 1, 4 do
            c2:AddItem("Base.CannedBeans")
            c2:AddItem("Base.CannedCorn")
            c2:AddItem("Base.CannedSardines")
            c2:AddItem("Base.TinnedSoup")
            c2:AddItem("Base.CannedPeas")
            c2:AddItem("Base.CannedTomato2")
        end
        for _ = 1, 3 do
            c2:AddItem("Base.Pasta")
            c2:AddItem("Base.Rice")
        end
        for _ = 1, 10 do
            c2:AddItem("Base.WaterBottleFull")
        end

        local sq3 = squares[3] or sq1
        local c3 = createChestOnSquare(sq3, "carpentry_01_16", "crate")
        c3:AddItem("Base.PetrolCan")
        c3:AddItem("Base.PetrolCan")
        c3:AddItem("Base.PropaneTank")
        c3:AddItem("Base.BlowTorch")
        c3:AddItem("Base.Hammer")
        c3:AddItem("Base.Saw")
        c3:AddItem("Base.NailsBox")
        c3:AddItem("Base.NailsBox")
        c3:AddItem("Base.NailsBox")
        c3:AddItem("Base.DuctTape")
        c3:AddItem("Base.DuctTape")
        c3:AddItem("Base.FirstAidKit")
c3:AddItem("Base.FirstAidKit")
for _ = 1, 6 do c3:AddItem("Base.Bandage") end
c3:AddItem("Base.Disinfectant")
c3:AddItem("Base.Antibiotics")
c3:AddItem("Base.Antibiotics")
c3:AddItem("Base.Pills")
c3:AddItem("Base.Pills")
c3:AddItem("Base.SutureNeedle")
addNote(c3, "Squad Leader Log", "8 of us held this warehouse for two weeks. Horde broke the east gate. Take the generator and supplies.")
sq3:AddWorldInventoryItem("Base.Generator", 0.5, 0.5, 0)
elseif stashType == "louisville_army" then
local c1 = createChestOnSquare(sq1, "location_military_generic_01_0", "militarycrate")
c1:AddItem("Base.AssaultRifle")
c1:AddItem("Base.AssaultRifle2")
c1:AddItem("Base.Shotgun")
for _ = 1, 4 do c1:AddItem("Base.556Clip") end
for _ = 1, 3 do c1:AddItem("Base.308Clip") end
for _ = 1, 5 do c1:AddItem("Base.556Box") end
for _ = 1, 4 do c1:AddItem("Base.308Box") end
for _ = 1, 3 do c1:AddItem("Base.ShotgunShellsBox") end
c1:AddItem("Base.x2Scope")
c1:AddItem("Base.RedDot")
c1:AddItem("Base.Machete")
c1:AddItem("Base.HuntingKnife")
local sq2 = squares[2] or sq1
local c2 = createChestOnSquare(sq2, "location_military_generic_01_0", "militarycrate")
c2:AddItem("Base.Vest_BulletArmy")
c2:AddItem("Base.Vest_BulletArmy")
c2:AddItem("Base.Hat_Army")
c2:AddItem("Base.Hat_Army")
c2:AddItem("Base.Bag_ALICEpack_Army")
c2:AddItem("Base.FirstAidKit")
c2:AddItem("Base.FirstAidKit")
for _ = 1, 6 do c2:AddItem("Base.Bandage") end
c2:AddItem("Base.Antibiotics")
c2:AddItem("Base.Antibiotics")
c2:AddItem("Base.Pills")
c2:AddItem("Base.Pills")
c2:AddItem("Base.Disinfectant")
c2:AddItem("Base.SutureNeedle")
for _ = 1, 8 do c2:AddItem("Base.CannedBeans") end
for _ = 1, 6 do c2:AddItem("Base.WaterBottleFull") end
c2:AddItem("Base.PetrolCan")
c2:AddItem("Base.PetrolCan")
addNote(c2, "ENCRYPTED ARMY DIRECTIVE", "Checkpoint overrun. Bravo squad cached heavy ordnance and fuel inside Louisville perimeter.")
end
end
local function spawnStashContainers(stashData)
if stashData.spawned then return false end
local neededSquares = 1
if stashData.stashType == "group_depot" then neededSquares = 3
elseif stashData.stashType == "louisville_army" then neededSquares = 2 end
local squares = findIndoorSquaresNear(stashData.x, stashData.y, stashData.z, neededSquares)
if #squares == 0 then return false end
stashData.spawned = true
fillStashByType(squares, stashData.stashType)
return true
end
local function grantToPlayer(player, entry, customPhraseKey, customFallback)
local payload = {
stashName = entry.stashName,
mapItem = entry.mapItem,
phraseKey = customPhraseKey or entry.phraseKey,
fallbackText = customFallback or entry.fallbackText
}
if isServer() then
ModData.transmit("RadioStashServerData")
sendServerCommand(player, "RadioStash", "GrantStash", payload)
elseif RadioStashClient and RadioStashClient.onGrantStash then
RadioStashClient.onGrantStash(payload)
end
end
local function handleInterceptRequest(player, isMilitaryRadio)
if not player or player:isDead() then return end
local gameTime = getGameTime()
local worldHours = gameTime and gameTime:getWorldAgeHours() or 0
local cfg = getSandboxSettings()
local modData = ModData.getOrCreate("RadioStashServerData")
modData.activeStashes = modData.activeStashes or {}
local lastEliteHours = modData.lastEliteTriggerHours or -9999
local eliteCooldownHours = cfg.eliteCdDays * 24
if (worldHours - lastEliteHours) >= eliteCooldownHours then
if isMilitaryRadio and cfg.enableLouisville and ZombRand(100) < 5 then
modData.lastEliteTriggerHours = worldHours
table.insert(modData.activeStashes, {
x = louisvilleLocation.targetX,
y = louisvilleLocation.targetY,
z = louisvilleLocation.targetZ,
stashType = "louisville_army",
spawned = false
})
grantToPlayer(player, louisvilleLocation)
return
end
if ZombRand(100) < 10 then
modData.lastEliteTriggerHours = worldHours
local entry = industrialLocations[ZombRand(#industrialLocations) + 1]
table.insert(modData.activeStashes, {
x = entry.targetX,
y = entry.targetY,
z = entry.targetZ,
stashType = "group_depot",
spawned = false
})
grantToPlayer(player, entry)
return
end
end
local isAfterFirstMonth = worldHours >= (30 * 24)
local cooldownHours = (isAfterFirstMonth and cfg.cdAfter or cfg.cdMonth1) * 24
local triggerChance = isAfterFirstMonth and cfg.chanceAfter or cfg.chanceMonth1
local lastTriggerHours = modData.lastTriggerHours or -9999
if (worldHours - lastTriggerHours) < cooldownHours then
return
end
if ZombRand(100) < triggerChance then
modData.lastTriggerHours = worldHours
local entry = standardLocations[ZombRand(#standardLocations) + 1]
local chosenType = basicTypes[ZombRand(#basicTypes) + 1]
table.insert(modData.activeStashes, {
x = entry.targetX,
y = entry.targetY,
z = entry.targetZ,
stashType = chosenType,
spawned = false
})
local typePhraseKey = "IGUI_RadioStash_Type_" .. chosenType
grantToPlayer(player, entry, typePhraseKey, entry.fallbackText)
end
end
local function onClientCommand(module, command, player, args)
if module == "RadioStash" and command == "CheckIntercept" then
local isMilitary = args and args.isMilitary or false
handleInterceptRequest(player, isMilitary)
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
if spawnStashContainers(stashData) and isServer() then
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

local function onEveryTenMinutesCheckSpawn()
    if isClient() and not isServer() then return end

    local modData = ModData.get("RadioStashServerData")
    if not modData or not modData.activeStashes then return end

    local cell = getCell()
    if not cell then return end

    for _, stashData in ipairs(modData.activeStashes) do
        if not stashData.spawned then
            local sq = cell:getGridSquare(stashData.x, stashData.y, stashData.z)
            if sq then
                if spawnStashContainers(stashData) and isServer() then
                    ModData.transmit("RadioStashServerData")
                end
            end
        end
    end
end

Events.EveryTenMinutes.Add(onEveryTenMinutesCheckSpawn)
