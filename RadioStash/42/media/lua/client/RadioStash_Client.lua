-- Список безопасных городов (без Луисвилля, военных баз и глухих лесов)
local allowedStashes = {
    {
        cityName = "Малдро",
        mapItem = "Base.MuldraughMap",
        phrase = "*Шшш... частота 94.2... оставили ящик в гараже за старой заправкой в Малдро...*"
    },
    {
        cityName = "Риверсайд",
        mapItem = "Base.RiversideMap",
        phrase = "*Пшш... кто слышит... припасы спрятаны в подвале жилого дома на окраине Риверсайда...*"
    },
    {
        cityName = "Роузвуд",
        mapItem = "Base.RosewoodMap",
        phrase = "*Шшш... уходим из Роузвуда, лишние патроны и консервы заперли в кладовке за магазином...*"
    },
    {
        cityName = "Вест-Пойнт",
        mapItem = "Base.WestpointMap",
        phrase = "*...помехи... тайник с оружием в жилом секторе Вест-Пойнта, подальше от моста...*"
    },
    {
        cityName = "Марч-Ридж",
        mapItem = "Base.MarchRidgeMap",
        phrase = "*Шшш... в Марч-Ридже в одном из таунхаусов осталась сумка с медикаментами и стволом...*"
    }
}

-- Проверка: есть ли у игрока (в карманах, на поясе или в рюкзаке) ВКЛЮЧЁННАЯ рация
local function hasTurnedOnWalkieTalkie(inventory)
    local allItems = ArrayList.new()
    inventory:getAllEvalRecurse(function(item)
        return instanceof(item, "Radio")
    end, allItems)

    for i = 0, allItems:size() - 1 do
        local radio = allItems:get(i)
        local deviceData = radio:getDeviceData()
        -- Проверяем, что это портативная рация (не стационарный телевизор) и она включена
        if deviceData and deviceData:getIsPortable() and deviceData:getIsTurnedOn() then
            return true
        end
    end
    return false
end

-- Основная функция перехвата сигнала каждый игровой час
local function onEveryHourStashCheck()
    local player = getSpecificPlayer(0)
    if not player or player:isDead() then return end

    local inventory = player:getInventory()
    if not inventory then return end

    -- Проверяем включённую рацию и кидаем шанс 25%
    if hasTurnedOnWalkieTalkie(inventory) then
        if ZombRand(100) < 25 then
            local stash = allowedStashes[ZombRand(#allowedStashes) + 1]

            -- Выводим атмосферный текст радиоперехвата над головой
            player:Say(stash.phrase)

            -- Безопасно создаём и выдаём карту (без красных ошибок, если ID изменился)
            local map = instanceItem(stash.mapItem)
            if map then
                inventory:AddItem(map)
            end
        end
    end
end

Events.EveryHours.Add(onEveryHourStashCheck)
