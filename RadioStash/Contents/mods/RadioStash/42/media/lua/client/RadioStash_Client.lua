require "StashDescriptions/RadioStash_Maps";
require "RadioStash_Server";

RadioStashClient = RadioStashClient or {};

local function getWalkieTier(item)
    if not item then return 0, false; end
    local fullType = item:getFullType() or "";
    local itemType = item:getType() or "";

    if string.find(fullType, "WalkieTalkie5") or string.find(itemType, "WalkieTalkie5") or string.find(fullType, "ManPackRadio") then
        return 3, true;
    elseif string.find(fullType, "WalkieTalkie3") or string.find(fullType, "WalkieTalkie4") then
        return 2, false;
    elseif string.find(fullType, "WalkieTalkie") or (item.getDeviceData ~= nil and item:getDeviceData() ~= nil) then
        return 1, false;
    end
    return 0, false;
end

local function scanContainerForRadio(cont, state)
    if not cont then return; end
    local items = cont:getItems();
    if not items then return; end

    for i = 0, items:size() - 1 do
        local it = items:get(i);
        if it then
            if it.getDeviceData ~= nil then
                local dev = it:getDeviceData();
                if dev and dev:getIsTurnedOn() and (dev:getPower() > 0 or dev:getIsBatteryPowered() == false) then
                    local tier, isMil = getWalkieTier(it);
                    if tier > state.bestTier then state.bestTier = tier; end
                    if isMil then state.hasMilitary = true; end
                end
            end
            if it.getInventory ~= nil and it:getInventory() ~= nil then
                scanContainerForRadio(it:getInventory(), state);
            end
        end
    end
end

local function getBestActiveRadio(player)
    local state = { bestTier = 0, hasMilitary = false };

    -- 1. Проверяем основной инвентарь и все надетые сумки/рюкзаки
    scanContainerForRadio(player:getInventory(), state);

    -- 2. Проверяем рацию в руках (если взята в основную или вторую руку)
    local primary = player:getPrimaryHandItem();
    local secondary = player:getSecondaryHandItem();
    for _, handItem in ipairs({ primary, secondary }) do
        if handItem and handItem.getDeviceData ~= nil then
            local dev = handItem:getDeviceData();
            if dev and dev:getIsTurnedOn() and (dev:getPower() > 0 or dev:getIsBatteryPowered() == false) then
                local tier, isMil = getWalkieTier(handItem);
                if tier > state.bestTier then state.bestTier = tier; end
                if isMil then state.hasMilitary = true; end
            end
        end
    end

    -- 3. Проверяем автомобильную рацию в машине
    local veh = player:getVehicle();
    if veh then
        local scriptName = string.lower(veh:getScriptName() or "");
        local isServiceVeh = string.find(scriptName, "police") or string.find(scriptName, "military")
                          or string.find(scriptName, "army") or string.find(scriptName, "fire")
                          or string.find(scriptName, "ranger") or string.find(scriptName, "swat");

        for i = 0, veh:getPartCount() - 1 do
            local part = veh:getPartByIndex(i);
            local dev = part and part:getDeviceData();
            if dev and dev:getIsTurnedOn() and (veh:getBatteryCharge() > 0.02) then
                local vehTier = isServiceVeh and 3 or 2;
                if vehTier > state.bestTier then state.bestTier = vehTier; end
                if isServiceVeh then state.hasMilitary = true; end
            end
        end
    end

    return state.bestTier, state.hasMilitary;
end
local EASTER_QUEUE = {};
local EASTER_NEXT_TIME = 0;

local EASTER_LINES = {
    RU = {
        "*пшшш... Рома, ты тут?*",
        "*...Да, тут, чё такое?*",
        "*...Короче, идея появилась: а чё если потом свой мод на NPC запилить?*",
        "*...Ты ебанутый?*",
        "*...Да погоди ты, послушай. Сделать по-пиздатому, реально лучше чем Bandits и Project A-Life.*",
        "*...Чтобы они не тупили в стенах, не жрали весь ФПС и реально жили на карте, лутались, общались.*",
        "*...Ты представляешь вообще сколько там ебли с кодом будет?*",
        "*...Хмм... А вообще можно... Ладно, сначала этот доделаем... пшшш...*"
    },
    EN = {
        "*ksssh... Roma, you there?*",
        "*...Yeah, I am here, what is up?*",
        "*...Look, had an idea: what if we make our own NPC mod next?*",
        "*...Are you fucking insane?*",
        "*...Hold on, just hear me out. Make it badass as fuck, way better than Bandits and Project A-Life.*",
        "*...So they do not get stuck in walls, do not tank your FPS, and actually live on the map, loot, and talk.*",
        "*...Do you even realize how much of a fucking nightmare the code is gonna be?*",
        "*...Hmm... Actually yeah, we could... Alright, let us finish this one first... ksssh...*"
    },
    DE = {
        "*ksssh... Roma, bist du da?*",
        "*...Ja, bin hier, was ist los?*",
        "*...Hör mal, ich hatte ne Idee: was wenn wir als Nächstes unsere eigene NPC-Mod machen?*",
        "*...Bist du völlig bescheuert?*",
        "*...Warte doch mal, hör zu. Richtig geil gemacht, viel besser als Bandits und Project A-Life.*",
        "*...Damit sie nicht in Wänden hängenbleiben, keine FPS fressen und echt auf der Karte leben, looten und reden.*",
        "*...Hast du überhaupt eine Ahnung, was für ein verdammter Albtraum der Code wird?*",
        "*...Hmm... Eigentlich machbar... Na gut, machen wir erstmal diese hier fertig... ksssh...*"
    },
    ES = {
        "*ksssh... Roma, ¿estás ahí?*",
        "*...Sí, aquí estoy, ¿qué pasa?*",
        "*...Mira, tuve una idea: ¿y si después hacemos nuestro propio mod de NPCs?*",
        "*...¿Estás puto loco?*",
        "*...Espera, escúchame. Hacerlo de puta madre, mucho mejor que Bandits y Project A-Life.*",
        "*...Para que no se atasquen en las paredes, no se coman los FPS y de verdad vivan en el mapa, looteen y hablen.*",
        "*...¿Te imaginas siquiera el infierno de código que va a ser eso?*",
        "*...Hmm... Bueno, en realidad se puede... Vale, terminemos este primero... ksssh...*"
    },
    FR = {
        "*ksssh... Roma, t'es là ?*",
        "*...Ouais, je suis là, qu'est-ce qu'il y a ?*",
        "*...Écoute, j'ai eu une idée : et si on faisait notre propre mod de PNJ après ?*",
        "*...T'es complètement taré ?*",
        "*...Attends, écoute-moi. Un truc de malade, vraiment meilleur que Bandits et Project A-Life.*",
        "*...Pour qu'ils bloquent pas dans les murs, bouffent pas tous les FPS et vivent vraiment sur la carte à looter et parler.*",
        "*...Tu te rends compte un peu de la galère de code que ça va être ?*",
        "*...Hmm... En vrai ça se tente... Bon, finissons déjà celui-là... ksssh...*"
    },
    PTBR = {
        "*ksssh... Roma, tá aí?*",
        "*...Tô aqui sim, qual foi?*",
        "*...Seguinte, tive uma ideia: e se a gente fizer nosso próprio mod de NPC depois?*",
        "*...Você tá maluco, porra?*",
        "*...Calma, me escuta. Fazer um bagulho foda demais, bem melhor que Bandits e Project A-Life.*",
        "*...Pra eles não travarem nas paredes, não comerem todo o FPS e viverem de verdade no mapa, looteando e conversando.*",
        "*...Você tem noção da dor de cabeça que vai ser programar isso?*",
        "*...Hmm... Até que dá... Beleza, vamos terminar esse aqui primeiro... ksssh...*"
    },
    PL = {
        "*ksssh... Roma, jesteś tam?*",
        "*...Ta, jestem, o co chodzi?*",
        "*...Słuchaj, wpadłem na pomysł: a co jakbyśmy potem zrobili własnego moda na NPC?*",
        "*...Pojebało cię?*",
        "*...No poczekaj, posłuchaj. Zrobić to zajebiście, serio lepiej niż Bandits i Project A-Life.*",
        "*...Żeby nie blokowali się w ścianach, nie zjadali całych FPS-ów i naprawdę żyli na mapie, lootowali i gadali.*",
        "*...Ty w ogóle zdajesz sobie sprawę, ile tam będzie jebania z kodem?*",
        "*...Hmm... W sumie dałoby radę... Dobra, najpierw dokończmy tego... ksssh...*"
    },
    CN = {
        "*滋滋……罗玛，你在吗？*",
        "*……在呢，怎么了？*",
        "*……哎，我突然有个想法：要不咱们以后自己做一个NPC模组？*",
        "*……你他妈疯了吧？*",
        "*……先别急，听我说完。做个超牛逼的，比 Bandits 和 Project A-Life 还要好。*",
        "*……让他们别老卡在墙里，不吃帧数，真正在地图上生活、搜刮、聊天。*",
        "*……你根本想象不到那代码写起来有多折磨人吧？*",
        "*……嗯……其实也不是不行……行了，先把眼下这个做完吧……滋滋……*"
    }
};

function RadioStashClient_StartEasterEgg()
    if #EASTER_QUEUE > 0 then return; end
    local lang = Translator.getLanguage():name();
    local source = EASTER_LINES[lang] or EASTER_LINES.EN;
    EASTER_QUEUE = {};
    for i = 1, #source do
        table.insert(EASTER_QUEUE, source[i]);
    end
    EASTER_NEXT_TIME = 0;
end

local function onEasterTick()
    if #EASTER_QUEUE == 0 then return; end
    local now = os.time();
    if now >= EASTER_NEXT_TIME then
        local line = table.remove(EASTER_QUEUE, 1);
        local p = getPlayer();
        if p then
            p:Say(line);
        end
        EASTER_NEXT_TIME = now + 3;
    end
end

Events.OnTick.Add(onEasterTick);

function RadioStashClient.onServerCommand(module, command, args)
    if module ~= "RadioStash" or command ~= "Notify" or not args or not args.key then return; end
    local player = getPlayer();
    if not player then return; end
    if args.key == "UI_RadioStash_EasterEgg" then
        RadioStashClient_StartEasterEgg();
        return;
    end

    local text = "";
    if args.town then
        local townName = getText(args.town);
        text = getText(args.key, townName);
    else
        text = getText(args.key);
    end

    if text and text ~= "" then
        player:Say(text);
    end
end

local function onEveryHours()
    local player = getPlayer();
    if not player or player:isDead() then return; end

    local bestTier, hasMilitary = getBestActiveRadio(player);
   
    if bestTier <= 0 then return; end

    local payload = {
        radioTier = bestTier,
        hasMilitary = hasMilitary
    };

            if isClient() then
        sendClientCommand(player, "RadioStash", "CheckIntercept", payload);
    elseif RadioStashServer and RadioStashServer.handleInterceptRequest then
        RadioStashServer.handleInterceptRequest(player, payload);
    end
   
end

Events.EveryHours.Add(onEveryHours);
Events.OnServerCommand.Add(RadioStashClient.onServerCommand);
