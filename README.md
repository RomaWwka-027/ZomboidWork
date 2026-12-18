Radio Stash Intercept \[Project Zomboid Build 42]



A gameplay mod for Project Zomboid (Build 42) written in Lua that turns portable Walkie Talkies into a dynamic endgame scavenging and exploration tool.



Features



• Hourly Radio Intercepts: Carrying a turned-on portable Walkie Talkie gives an hourly chance to intercept survivor broadcasts hinting at hidden supply caches in residential towns (Muldraugh, Rosewood, Riverside — excluding Louisville, military bases, and deep forests).

• Annotated Maps with Decoys: Each intercepted transmission grants an annotated map marked with 3 red X stamps — only one location holds the actual military supply crate, while the other two act as decoys.

• Dynamic Physical Stash Spawning: Uses LoadGridsquare and ModData persistence to spawn a single military supply crate (IsoThumpable) and a weapon case inside a real indoor room near the target marker, stocked with firearms, ammo, medical supplies, tools, and food.

• Balanced Time-Based Progression:

&#x09;• Days 1–30: 7-day cooldown after each intercept (25% hourly trigger chance).

&#x09;• Day 31+: Cooldown reduces to 4 days and trigger chance increases to 30% as towns run dry and food spoils.

• 8 Supported Languages: English (EN), Russian (RU), Spanish (ES), Portuguese (PTBR), German (DE), French (FR), Polish (PL), and Simplified Chinese (CN).



Project Structure (Build 42)



RadioStash/

└── 42/

&#x20;   ├── mod.info

&#x20;   ├── poster.png

&#x20;   └── media/

&#x20;       └── lua/

&#x20;           ├── client/

&#x20;           │   └── RadioStash\_Client.lua        # Radio detection, cooldown progression \& indoor stash spawner

&#x20;           └── shared/

&#x20;               ├── StashDescriptions/

&#x20;               │   └── RadioStash\_Maps.lua      # Annotated map definitions \& 3-marker decoy logic

&#x20;               └── Translate/                   # Localization files (EN, RU, ES, PTBR, DE, FR, PL, CN)



Custom Lua Scripting \& Modding Commissions



Available for custom Project Zomboid (B42) mods, Roblox (Luau) game systems and later FiveM (Lua) scripts.

