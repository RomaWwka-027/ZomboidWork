require "StashDescriptions/RadioStash_Maps";

RadioStashServer = RadioStashServer or {};

local STASH_TYPES = { "military", "survivor", "medical", "mechanic" };

local TOWN_NAME_KEYS = {
    Muldraugh   = "IGUI_RadioStash_TownName_Muldraugh",
    Rosewood    = "IGUI_RadioStash_TownName_Rosewood",
    Riverside   = "IGUI_RadioStash_TownName_Riverside",
    EchoCreek   = "IGUI_RadioStash_TownName_EchoCreek",
    Irvington   = "IGUI_RadioStash_TownName_Irvington",
    Brandenburg = "IGUI_RadioStash_TownName_Brandenburg",
    Ekron       = "IGUI_RadioStash_TownName_Ekron",
    Louisville  = "IGUI_RadioStash_TownName_Louisville",
};

local function getOpt(name, fallback)
    if SandboxVars and SandboxVars.RadioStash and SandboxVars.RadioStash[name] ~= nil then
        return SandboxVars.RadioStash[name];
    end
    return fallback;
end

local function getWorldData()
    local md = ModData.getOrCreate("RadioStash_WorldData");
    md.lastStandardHours = md.lastStandardHours or -99999;
    md.lastEliteHours    = md.lastEliteHours    or -99999;
    md.activeStashes     = md.activeStashes     or {};
    return md;
end

local function getMaxRadioRange(radioTier, playerZ, realistic)
    if not realistic then return 999999; end
    local baseRange = 4500;
    if radioTier == 2 then
        baseRange = 8500;
    elseif radioTier >= 3 then
        baseRange = 25000;
    end
    if (playerZ or 0) >= 1 then
        baseRange = baseRange * 1.5;
    end
    return baseRange;
end

local function isTownInRange(townKey, px, py, maxRange)
    local center = RadioStash.TownCenters and RadioStash.TownCenters[townKey];
    if not center then return true; end
    local dx = px - center.x;
    local dy = py - center.y;
    return (dx * dx + dy * dy) <= (maxRange * maxRange);
end

local function getMarkerCountByElectrical(player, realistic)
    if not realistic then return 3; end
    local lvl = player:getPerkLevel(Perks.Electrical) or 0;
    if lvl <= 0 then return 4; end
    if lvl <= 2 then return 3; end
    return 2;
end

local function checkWeatherInterference(realistic)
    if not realistic then return false; end
    local cm = getClimateManager and getClimateManager() or nil;
    if not cm then return false; end
    local rain = cm:getRainIntensity() or 0;
    local wind = cm:getWindIntensity() or 0;
    if rain > 0.55 or wind > 0.65 then
        return ZombRand(100) < 35;
    end
    return false;
end

local function sendNotify(player, msgKey, townKey) if msgKey == "UI_RadioStash_EasterEgg" then if isServer() then sendServerCommand(player, "RadioStash", "Notify", { key = msgKey }); elseif RadioStashClient_StartEasterEgg then RadioStashClient_StartEasterEgg(); end return; end
    if isServer() then
        sendServerCommand(player, "RadioStash", "Notify", { key = msgKey, town = townKey });
    else
        local text = townKey and getText(msgKey, getText(townKey)) or getText(msgKey);
        if text and text ~= "" then
            player:Say(text);
        end
    end
end

local function giveAnnotatedMap(player, def, stashType, markerCount)
    local inv = player:getInventory();
    local mapItem = inv:AddItem(def.item);
    if not mapItem then return; end

    local stashName = def.id .. "_c" .. tostring(markerCount);
    local stash = StashSystem and StashSystem.getStash(stashName) or nil;
    if stash and StashSystem.doStashItem then
        StashSystem.doStashItem(stash, mapItem);
    end

    local realIndex = ZombRand(1, markerCount + 1);
    local realCoords = def.markers[realIndex] or def.markers[1];

    sendAddItemToContainer(inv, mapItem);

    if realCoords then
        local wd = getWorldData();
        local key = tostring(math.floor(realCoords.x / 10)) .. "_" .. tostring(math.floor(realCoords.y / 10));
        
    end
end

    

function RadioStashServer.handleInterceptRequest(player, args)
    if not player then return; end
    local worldHours = getGameTime():getWorldAgeHours();
    local worldDays  = worldHours / 24.0;
    local wd         = getWorldData();

    local realistic   = getOpt("RealisticRadio", true);
    local radioTier   = (args and args.radioTier) or 1;
    local hasMilitary = (radioTier >= 3) or (args and args.hasMilitary == true);
    local px          = player:getX();
    local py          = player:getY();
    local pz          = player:getZ();
    local maxRange    = getMaxRadioRange(radioTier, pz, realistic);

    local availableTowns = {};
    for townKey, pool in pairs(RadioStash.TownPool) do
        if isTownInRange(townKey, px, py, maxRange) then
            table.insert(availableTowns, { key = townKey, pool = pool });
        end
    end

    if #availableTowns == 0 then
        if ZombRand(100) < 20 then
            sendNotify(player, "IGUI_RadioStash_Interference", nil);
        end
        return;
    end

    if checkWeatherInterference(realistic) then
        sendNotify(player, "IGUI_RadioStash_Interference", nil);
        return;
    end

    local markerCount = getMarkerCountByElectrical(player, realistic);

    local eliteCooldownHours = getOpt("EliteCooldownDays", 10) * 24;
    if (worldHours - wd.lastEliteHours) >= eliteCooldownHours then
        local allowLV = getOpt("EnableLouisvilleMilitary", true);
        if allowLV and hasMilitary and isTownInRange("Louisville", px, py, maxRange) and ZombRand(100) < 5 then
            local def = RadioStash.LouisvilleDefs[ZombRand(1, #RadioStash.LouisvilleDefs + 1)];
            giveAnnotatedMap(player, def, "louisville", markerCount);
            wd.lastEliteHours = worldHours;
            sendNotify(player, "IGUI_RadioStash_Louisville", nil);
            return;
        end

        local validDepots = {};
        for _, d in ipairs(RadioStash.GroupDepotDefs) do
            if isTownInRange(d.town, px, py, maxRange) then
                table.insert(validDepots, d);
            end
        end
        if #validDepots > 0 and ZombRand(100) < 10 then
            local def = validDepots[ZombRand(1, #validDepots + 1)];
            giveAnnotatedMap(player, def, "group_depot", markerCount);
            wd.lastEliteHours = worldHours;
            sendNotify(player, "IGUI_RadioStash_GroupDepot", nil);
            return;
        end
    end

    local isLate = worldDays >= 30;
    local cdDays = isLate and getOpt("CooldownDaysAfterMonth1", 4) or getOpt("CooldownDaysMonth1", 7);
    local chance = isLate and getOpt("TriggerChanceAfterMonth1", 30) or getOpt("TriggerChanceMonth1", 25);

    if (worldHours - wd.lastStandardHours) < (cdDays * 24) then
        return;
    end
    if ZombRand(100) == 0 then
        sendNotify(player, "UI_RadioStash_EasterEgg", nil);
        return;
    end

    if ZombRand(100) >= chance then
        return;
    end

    local chosenTown = availableTowns[ZombRand(1, #availableTowns + 1)];
    local def        = chosenTown.pool[ZombRand(1, #chosenTown.pool + 1)];
    local stashType  = STASH_TYPES[ZombRand(1, #STASH_TYPES + 1)];

    giveAnnotatedMap(player, def, stashType, markerCount);
    wd.lastStandardHours = worldHours;

    local townNameKey = TOWN_NAME_KEYS[chosenTown.key];
    sendNotify(player, "IGUI_RadioStash_Type_" .. stashType, townNameKey);
end

local function onClientCommand(module, command, player, args) if module == "RadioStash" and command == "CheckIntercept" then RadioStashServer.handleInterceptRequest(player, args); end end Events.OnClientCommand.Add(onClientCommand);
