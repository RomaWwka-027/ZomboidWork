-- Клиентская часть Radio Stash Intercept v1.2 (определяет обычную и военную рации)
RadioStashClient = RadioStashClient or {}

local function getActiveRadioInfo(inventory)
    local allItems = ArrayList.new()
    inventory:getAllEvalRecurse(function(item)
        return instanceof(item, "Radio")
    end, allItems)

    local hasAnyWalkie = false
    local hasMilitaryWalkie = false

    for i = 0, allItems:size() - 1 do
        local radio = allItems:get(i)
        local fullType = tostring(radio:getFullType())
        if not string.find(fullType, "Tv") then
            local deviceData = radio:getDeviceData()
            if deviceData and deviceData:getIsTurnedOn() then
                hasAnyWalkie = true
                if string.find(fullType, "WalkieTalkie5") or string.find(fullType, "ManPack") then
                    hasMilitaryWalkie = true
                end
            end
        end
    end
    return hasAnyWalkie, hasMilitaryWalkie
end

function RadioStashClient.onGrantStash(data)
    local player = getSpecificPlayer(0)
    if not player or player:isDead() then return end

    local inventory = player:getInventory()
    if not inventory then return end

    local text = getTextOrNull(data.phraseKey) or data.fallbackText
    player:Say(text)

    if HaloTextHelper and HaloTextHelper.addTextWithArrow then
        HaloTextHelper.addTextWithArrow(player, text, true, HaloTextHelper.getColorGreen())
    end

    local map = instanceItem(data.mapItem)
    if map then
        local stash = StashSystem.getStash(data.stashName)
        if stash then
            StashSystem.doStashItem(stash, map)
        end
        inventory:AddItem(map)
    end
end

local function onEveryHourClientCheck()
    local player = getSpecificPlayer(0)
    if not player or player:isDead() then return end

    local inventory = player:getInventory()
    if not inventory then return end

    local hasAny, hasMilitary = getActiveRadioInfo(inventory)
    if hasAny then
        if isClient() then
            sendClientCommand(player, "RadioStash", "CheckIntercept", { isMilitary = hasMilitary })
        elseif RadioStashServer and RadioStashServer.handleInterceptRequest then
            RadioStashServer.handleInterceptRequest(player, hasMilitary)
        end
    end
end

local function onServerCommand(module, command, args)
    if module == "RadioStash" and command == "GrantStash" and args then
        RadioStashClient.onGrantStash(args)
    end
end

Events.EveryHours.Add(onEveryHourClientCheck)
Events.OnServerCommand.Add(onServerCommand)
