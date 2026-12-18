local allowedStashes = {
    {
        stashName = "RadioStash_Muldraugh_1",
        mapItem = "Base.MuldraughMap",
        phrase = "*Шшш... частота 94.2... в Малдро оставили схрон в одном из трёх мест...*"
    },
    {
        stashName = "RadioStash_Muldraugh_2",
        mapItem = "Base.MuldraughMap",
        phrase = "*Шшш... частота 94.2... в Малдро оставили схрон в одном из трёх мест...*"
    },
    {
        stashName = "RadioStash_Rosewood_1",
        mapItem = "Base.RosewoodMap",
        phrase = "*Пшш... уходим из Роузвуда, патроны в одном из трёх отмеченных домов...*"
    },
    {
        stashName = "RadioStash_Riverside_1",
        mapItem = "Base.RiversideMap",
        phrase = "*Шшш... в Риверсайде запрятали ящик в одном из трёх мест...*"
    }
}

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

local function onEveryHourStashCheck()
    local player = getSpecificPlayer(0)
    if not player or player:isDead() then return end

    local inventory = player:getInventory()
    if not inventory then return end

    if hasTurnedOnWalkieTalkie(inventory) then
        if ZombRand(100) < 25 then
            local entry = allowedStashes[ZombRand(#allowedStashes) + 1]

            -- Выводим текст над головой и дублируем в информационное окно/чат
            player:Say(entry.phrase)
            HaloTextHelper.addTextWithArrow(player, entry.phrase, true, HaloTextHelper.getColorGreen())

            -- Создаём карту и применяем к ней наши 3 крестика и спавн тайника
            local map = instanceItem(entry.mapItem)
            if map then
                local stash = StashSystem.getStash(entry.stashName)
                if stash then
                    StashSystem.doStashItem(stash, map)
                end
                inventory:AddItem(map)
            end
        end
    end
end

Events.EveryHours.Add(onEveryHourStashCheck)
