Radio Stash Intercept \[Project Zomboid Build 42 / MP]



A gameplay mod for Project Zomboid (Build 42) written in Lua that turns portable Walkie Talkies into a dynamic scavenging and exploration system for both Singleplayer and Multiplayer (Co-op \& Dedicated Servers).



Features



• Singleplayer \& Multiplayer Architecture (v1.1): Clean client-server separation (sendClientCommand / OnClientCommand + ModData sync) ensuring shared world cooldowns, synchronized stash generation, and anti-dupe protection when multiple players approach a cache simultaneously.

• Customizable Sandbox Options (v1.1): Built-in Sandbox settings tab allowing server admins and players to configure trigger chances and cooldown durations for both early-game (first 30 days) and late-game (30+ days) phases.

• Hourly Radio Intercepts: Carrying a turned-on portable Walkie Talkie grants an hourly chance to intercept survivor broadcasts hinting at hidden supply caches in residential towns (Muldraugh, Rosewood, Riverside — excluding Louisville, military bases, and deep forests).

• Annotated Maps with Decoys: Each intercepted transmission awards an annotated map marked with 3 red X stamps — only one building holds the actual military supply crate, while the other two act as decoys.

• Dynamic Physical Stash Spawning: Uses LoadGridsquare and indoor room detection to spawn a military supply crate (IsoThumpable) and a weapon case inside a real building near the target marker, stocked with firearms, ammo, medical supplies, tools, and food.

• 8 Supported Languages: Full UI and Sandbox localization in English (EN), Russian (RU), Spanish (ES), Portuguese (PTBR), German (DE), French (FR), Polish (PL), and Simplified Chinese (CN).



Project Structure (Build 42)



RadioStash/

└── 42/

&#x20;   ├── mod.info

&#x20;   ├── poster.png

&#x20;   └── media/

&#x20;       ├── sandbox-options.txt                  # Custom Sandbox parameters (cooldowns \& chances)

&#x20;       └── lua/

&#x20;           ├── client/

&#x20;           │   └── RadioStash\_Client.lua        # Walkie Talkie checks, UI feedback \& server command requests

&#x20;           ├── server/

&#x20;           │   └── RadioStash\_Server.lua        # Server-side cooldowns, ModData sync \& anti-dupe chest spawner

&#x20;           └── shared/

&#x20;               ├── StashDescriptions/

&#x20;               │   └── RadioStash\_Maps.lua      # Annotated map definitions \& 3-marker decoy logic

&#x20;               └── Translate/                   # Localization files (IG\_UI\_\*.txt \& Sandbox.json for 8 languages)

Используйте код с осторожностью.



Custom Lua Scripting \& Modding Commissions



Available for custom Project Zomboid (B41/B42 SP \& MP) mods, Roblox (Luau) game systems and later FiveM (Lua) scripts.

