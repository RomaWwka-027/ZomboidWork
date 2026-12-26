\# Radio Stash Intercept \[Build 42 / MP]



\*\*Radio Stash Intercept\*\* turns portable Walkie Talkies and vehicle radios into a real endgame survival tool in Project Zomboid (Build 42). Keep a turned-on radio in your inventory, belt, backpack, or vehicle to intercept survivor transmissions and receive Annotated Maps leading to hidden supply caches.



Created by \*\*Whiskey Bar Studio\*\*.



\---



\## Key Features

\- \*\*Full Multiplayer (Co-op \& Dedicated Server) Support:\*\* Server-side validation and anti-dupe protection.

\- \*\*Realistic Radio Interference:\*\* Severe weather and signal distance affect interception quality and static noise.

\- \*\*Native Build 42 StashSystem Integration:\*\* Loot spawns naturally inside containers across the entire marked building (including upper floors and basements).

\- \*\*7 Towns + Rare Depots:\*\* Muldraugh, Rosewood, Riverside, Brandenburg, Echo Creek, Ekron, Irvington, plus rare Industrial Group Depots and Louisville Military caches (with 3 randomized stash locations per town).

\- \*\*Atmospheric Radio Chatter:\*\* Varied survivor broadcasts across all 8 languages and a rare (1%) hidden radio frequency easter egg.

\- \*\*Customizable Sandbox Options:\*\* Cooldown days, hourly intercept chance, and Louisville toggle in 8 languages.

\- \*\*8 Supported Languages:\*\* English, Russian, Spanish, Portuguese (BR), German, French, Polish, Chinese.



\## Balance

\- \*\*First 30 days:\*\* 7-day cooldown after each intercept (25% hourly chance).

\- \*\*After 30 days:\*\* 4-day cooldown (30% hourly chance) as towns run dry and food spoils.

\- \*\*Elite Group Depots (10%) \& Louisville Military Arsenal (5%, Military Walkie only):\*\* Separate 10-day cooldown.



\---



\## Project Structure



```text

ZomboidWork/

└── RadioStash/

&#x20;   ├── preview.png

&#x20;   ├── workshop.txt

&#x20;   └── Contents/

&#x20;       └── mods/

&#x20;           └── RadioStash/

&#x20;               ├── 42/

&#x20;               │   ├── mod.info

&#x20;               │   ├── poster.png

&#x20;               │   └── media/

&#x20;               │       ├── sandbox-options.txt

&#x20;               │       ├── lua/

&#x20;               │       │   ├── client/

&#x20;               │       │   │   ├── RadioStash\_Client.lua

&#x20;               │       │   │   └── ISUI/

&#x20;               │       │   │       └── Maps/

&#x20;               │       │   │           └── RadioStash\_WorldMaps.lua

&#x20;               │       │   ├── server/

&#x20;               │       │   │   └── Items/

&#x20;               │       │   │       └── RadioStash\_Distributions.lua

&#x20;               │       │   └── shared/

&#x20;               │       │       ├── RadioStash\_Server.lua

&#x20;               │       │       ├── StashDescriptions/

&#x20;               │       │       │   └── RadioStash\_Maps.lua

&#x20;               │       │       └── Translate/

&#x20;               │       │           └── \[CN, DE, EN, ES, FR, PL, PTBR, RU]

&#x20;               │       ├── scripts/

&#x20;               │       │   └── RadioStash\_Items.txt

&#x20;               │       └── Translate/

&#x20;               │           └── \[CN, DE, EN, ES, FR, PL, PTBR, RU]

&#x20;               └── common/

```



\---



\## Changelog



\### v1.3 — Weather Interference, Native Building Stashes \& Atmospheric Chatter

\- Added realistic radio interference mechanics (weather and distance impact on signal quality).

\- Switched stash loot spawning to the native Build 42 `StashSystem` across containers in the entire marked building.

\- Added 3 randomized stash locations per town for varied exploration and maximum SP/MP stability.

\- Expanded survivor radio intercepts with varied lore messages across all 8 languages + added a rare (1%) hidden frequency easter egg.



\### v1.2 — New B42 Towns, Themed Stashes \& Military Frequencies

\- Added Brandenburg, Echo Creek, Ekron, and Irvington.

\- Added Industrial Group Depots and elite Louisville Military caches.

\- Added full localization across 8 languages.



\---



\## Links \& Contacts

\- Steam Workshop: https://steamcommunity.com/sharedfiles/filedetails/?id=3858154832

\- Workshop ID: `3858154832` | Mod ID: `RadioStash`

\- Discord: @wths228 | @whiskeeeyy





