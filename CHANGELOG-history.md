# Free Minimap — changelog

Newest first. Each release's notes come from `CHANGELOG.md` at the time it was published.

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

## Free Minimap 1.7.0

- **Other addons' icons on the region map**: Questie, RestedXP, TomTom, gatherers… (every addon using HereBeDragons) now show their minimap icons beyond the real minimap, at their true place, with their tooltip and click. Icons that point the way float on the edge of the region map. Option “Icons of other addons” in the Region map tab.
- RestedXP's next steps (shown only on the world map by RestedXP) appear on the region map too.
- **Your quests on the region map**: every quest of your log with a point nearby, in the world map's look, with its objectives in the tooltip (click to track it), and the outline of each quest in progress's area (as on the minimap). Option “Quests of the log”.
- Icons on the real minimap (Questie, RestedXP…) no longer stay misplaced after the minimap is resized, until the next zoom.
- **Free positioning** without the Edit Mode: choose “Placed by” Free Minimap or Edit Mode, set X / Y, or unlock and drag the map.
- The position is kept safe in combat (unlock is refused, the map locks itself and the position is applied after combat).
- From 1.6.0: every element around the map (zone, coordinates, clock, tracking, calendar, day/night, mail, difficulty, addon compartment, zoom) can be placed, scaled and shown always, on hover or never.
- From 1.6.0: no more “blocked action” errors on the minimap in combat.
- On a fresh install the shipped size (374 × 175) is now used instead of 192 × 192.
- Built for WoW Forever only: the unused Classic code and old settings were removed.

## Free Minimap 1.7.0

- **Free positioning** without the Edit Mode: choose “Placed by” Free Minimap or Edit Mode, set X / Y, or unlock and drag the map.
- The position is kept safe in combat (unlock is refused, the map locks itself and the position is applied after combat).
- From 1.6.0: every element around the map (zone, coordinates, clock, tracking, calendar, day/night, mail, difficulty, addon compartment, zoom) can be placed, scaled and shown always, on hover or never.
- From 1.6.0: no more “blocked action” errors on the minimap in combat.

Older versions: see the file list on CurseForge.
