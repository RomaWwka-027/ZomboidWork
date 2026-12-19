-- Клиентская часть Radio Stash Intercept (одиночка + мультиплеер)
RadioStashClient = RadioStashClient or {}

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

    if hasTurnedOnWalkieTalkie(inventory) then
        if isClient() then
            sendClientCommand(player, "RadioStash", "CheckIntercept", {})
        elseif RadioStashServer and RadioStashServer.handleInterceptRequest then
            RadioStashServer.handleInterceptRequest(player)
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
