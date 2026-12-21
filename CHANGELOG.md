## Unreleased

- **Audit fixes**: the position is left alone when the game gives a secret anchor point; the quest-track click is refused in combat or with the world map open; the compass is hidden again when the rotate setting changes; the bag re-lays its icons once after several moves in one frame; a diagnostic geometry read is protected.
- **Compass** (Options > Compass, off by default): a band across the top of the minimap shows N, E, S, W turning with your heading and your heading in degrees; with the region map on, quests and other addons' icons beyond the rectangle get an arrow on its edge pointing to them.

## Free Minimap 1.8.0

- **Minimap rotation**: when the region map turns the game's rotating minimap off, it is given back even after a /reload (it was kept only until the next reload).
- **Region map in combat**: turning it on or off during a fight is applied when the fight ends (the minimap's mouse and mask cannot change in combat).
- **Lighter**: the region map looks up your zone when you change zone instead of on every redraw.
- **Edit Mode button**: says to open Edit Mode from the game menu (calling it from the addon could break the game's own frames).
- **Safer load**: a missing game function or a zero scale can no longer stop the addon or misplace its icons.
- **Profiles under your full name**: names have a space on this server and the game gave the first name only, so two characters with the same first name (Decard Exe, Decard Cainn) shared their profile. Each character is now known by its full name and takes over the profile it had (its own copy when it was its old personal profile).
- **Windows in combat**: the options window closes when a fight starts and opens again when it ends (open in a fight, it could not be closed and Escape only emptied it).
- **Unlock all**: this addon's move mode now also opens and closes with Free Hub's "Unlock all frames" button (or /free unlock, /free lock); its own unlock stays as before.
- **Button bag: icons visible**: icons that their addon shows only while the mouse is over the minimap (LibDBIcon's "show on mouseover") faded out as soon as you left the minimap, so the bag looked empty; they stay visible in the bag.
- **Button bag** (Region map › Icons and quests): gather every addon icon in a panel opened by one bag button in a corner of the minimap, with how many it holds: LibDBIcon icons and hand-made minimap buttons alike. The Free suite's icons go in too: one Free Hub icon when Free Hub groups them, each one otherwise. On by default. Left click opens / closes it, right click opens the options. Choose the corner and the icons per row.

## Free Minimap 1.7.1

- **Options window**: built like the rest of the suite (LibFreeUI): status cards on top, a side list under them (size and display, position, buttons, region map, real minimap on top, icons and quests, general, profiles); one column, every control aligned.
- Profiles: a character whose realm the game never gives used its own old settings instead of its profile (the Free UI layout did not show); it now uses its profile.
- Profiles: a character whose realm the game never gives (seen on this server) keeps its own profile; the Free UI layout could land on a profile shared by such characters.
- The buttons round the minimap (tracking, calendar, day / night...) could not be clicked: they now sit above the region map, and the coordinates text no longer takes their clicks. `/fmm mouse` tells what takes the mouse under the cursor.
- **Addon icons** (LibDBIcon) go round the whole rectangle you see, region map included, instead of round the small minimap in its middle. Drag them as before.
- **Free UI layout**: the region map is switched on with it (the tall minimap column needs it).
- **Free UI layout**: the Free UI addon can place the minimap in the top-left corner at the right size (profile "Free UI", free position).
- **Quest areas on the region map show their objectives**: hover inside an area drawn beyond the real minimap to see the quest and the objectives that are there, as on the minimap.
- **Quest areas look like the real minimap's**: the tracked quest's area has the same pale outline and soft glow, the other areas the same faint line, so the outline runs on seamlessly past the edge of the real minimap.
