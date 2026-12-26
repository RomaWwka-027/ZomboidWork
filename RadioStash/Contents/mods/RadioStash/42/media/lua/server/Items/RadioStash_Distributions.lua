require "Items/ProceduralDistributions"
require "Items/SuburbsDistributions"

local newMaps = {
    "RadioStash.EchoCreekMap",
    "RadioStash.IrvingtonMap",
    "RadioStash.BrandenburgMap",
    "RadioStash.EkronMap"
}

local function addMapsToProcedural(listName, weight)
    local dist = ProceduralDistributions.list[listName]
    if dist and dist.items then
        for _, mapType in ipairs(newMaps) do
            table.insert(dist.items, mapType)
            table.insert(dist.items, weight)
        end
    end
end

local function registerNewMapsLoot()
    addMapsToProcedural("MagazineRackMaps", 2)
    addMapsToProcedural("GasStorageMechanics", 1.5)
    addMapsToProcedural("StoreShelfMechanics", 1.5)
    addMapsToProcedural("PostOfficeBoxes", 1.5)
    addMapsToProcedural("BookstoreMisc", 1)
    addMapsToProcedural("CrateMaps", 2)

    if SuburbsDistributions and SuburbsDistributions["all"] and SuburbsDistributions["all"]["GloveBox"] then
        local gloveItems = SuburbsDistributions["all"]["GloveBox"].items
        if gloveItems then
            for _, mapType in ipairs(newMaps) do
                table.insert(gloveItems, mapType)
                table.insert(gloveItems, 1.5)
            end
        end
    end
end

Events.OnPreDistributionMerge.Add(registerNewMapsLoot)
