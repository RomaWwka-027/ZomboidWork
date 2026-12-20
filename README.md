Radio Stash Intercept \[Project Zomboid Build 42 / MP]



A gameplay mod for Project Zomboid (Build 42) written in Lua that turns portable Walkie Talkies into a dynamic scavenging and exploration system for both Singleplayer and Multiplayer (Co-op \& Dedicated Servers).



Features \& Version History





Version 1.2 (Current)



• 4 Built-in Build 42 Town Maps: Custom cartography items (EchoCreekMap, IrvingtonMap, BrandenburgMap, EkronMap) registered via ItemType = base:map and MapUtils.initDefaultStyleV3, spawning naturally in world loot (gloveboxes, gas stations, post offices, bookstores) as well as via radio intercepts.

• 6 Distinct Stash Types \& Lore Notes:

&#x09;• Military Cache: Hardcore patrol sidearm, ammo, and field gear.

&#x09;• Survivor Stash: Carpentry tools, canned rations, and water.

&#x09;• Medical Drop: First aid kit, surgical needle, disinfectant, and antibiotics.

&#x09;• Mechanic Stash: Full gas can, jack, lug wrench, and tire pump.

&#x09;• Rare Industrial Group Depot (10% chance): Spawns 3 containers in industrial warehouses with a portable generator, multi-weapon arsenal, and a week's supply of food and water for a 5–10 person squad.

&#x09;• Encrypted Louisville Arsenal (5% chance, Military Walkie Talkies only): Endgame military drop near the Louisville perimeter with assault rifles, body armor, surgical supplies, and fuel.

• Independent Elite Cooldown: A separate configurable 10-day cooldown governs rare Group Depots and Louisville Arsenal broadcasts without blocking regular survivor transmissions.

• Full Build 42 JSON Localization: Complete IG\_UI.json, ItemName.json, and Sandbox.json translations across 8 languages (EN, RU, ES, PTBR, DE, FR, PL, CN).



Version 1.1



• Singleplayer \& Multiplayer Architecture: Clean client-server separation (sendClientCommand / OnClientCommand + ModData sync) ensuring shared world cooldowns, synchronized stash generation, and anti-dupe protection.

• Customizable Sandbox Options: Dedicated Sandbox tab allowing server admins and players to adjust cooldown days, hourly trigger chances, and Louisville signal toggles.



Version 1.0



• Core Radio Intercept \& Annotated Maps: Hourly Walkie Talkie signal checks awarding annotated maps with 3 red X stamps (1 real stash + 2 decoys) and dynamic indoor container spawning (LoadGridsquare).



Project Structure (Build 42)


RadioStash/

└── 42/

&#x20;   ├── mod.info

&#x20;   ├── poster.png

&#x20;   └── media/

&#x20;       ├── sandbox-options.txt                  # Custom Sandbox parameters (6 options)

&#x20;       ├── scripts/

&#x20;       │   └── RadioStash\_Items.txt             # Custom B42 map item definitions (base:map)

&#x20;       └── lua/

&#x20;           ├── client/

&#x20;           │   ├── RadioStash\_Client.lua        # Walkie Talkie \& military radio detection, UI feedback

&#x20;           │   └── ISUI/Maps/

&#x20;           │       └── RadioStash\_WorldMaps.lua # B42 V3 map bounds for Brandenburg, Echo Creek, Ekron, Irvington

&#x20;           ├── server/

&#x20;           │   ├── RadioStash\_Server.lua        # Server-side cooldowns, 6 stash loot tables \& anti-dupe spawner

&#x20;           │   └── Items/

&#x20;           │       └── RadioStash\_Distributions.lua # World loot table injection for new town maps

&#x20;           └── shared/

&#x20;               ├── StashDescriptions/

&#x20;               │   └── RadioStash\_Maps.lua      # Annotated map definitions \& 3-marker decoy logic

&#x20;               └── Translate/                   # JSON localization (IG\_UI, ItemName, Sandbox) for 8 languages





Custom Lua / Luau Scripting \& Modding Commissions



Available for custom Project Zomboid (B41/B42 SP \& MP) mods and Roblox (Luau) game systems.

• Discord: @wths228 | @whiskeeeyy



