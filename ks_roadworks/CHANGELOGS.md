# Changelog - ks_roadworks

## v1.2.2
- Speed lock now uses mph: `Config.SpeedLimit.unit = 'mph'` (default) with 45 mph on highways and 25 mph on other roads. Set `unit = 'kmh'` to use km/h.

## v1.2.1
- Rebalanced contract pay to be more realistic: `perTask` and `completionBonus` are roughly 7x lower (e.g. Pothole Repair $150 per task, $300 bonus).
- Fixed the speed lock not holding: it now also sets `SetEntityMaxSpeed` and clamps the forward speed every frame while above the cap (downhill and boosts no longer exceed it).

## v1.2.0
- Added a management boss menu: bosses of the job can hire nearby players and fire employees (online or offline, below their own grade).
- Added a locker room (personal or shared `ox_inventory` stash) and a job garage (take out or store the job's `Config.Vehicles` models).
- All three locations are set with coordinates in `Config.Management`; English and French strings included.

## v1.1.0
- Added a speed lock for the roadworks vehicles (the spawn names in `Config.Vehicles`): capped at 75 km/h on highways/freeways and 35 km/h on city streets.
- Added `Config.SpeedLimit` (limits, highway street patterns, exact street lists, extra models) and `client/speedlimit.lua`.

## v1.0.0
- Added the `/roadworks` props menu: cones, barriers, signs, lights and equipment placed with a ghost preview, server-spawned and validated (limits, distance, rate), with pick-up and removal rules.
- The props menu requires the roadworks job; other players see "You Must Work for the Roads Department to use these items" and the menu does not open (`Config.Props.requireJob`).
- Added a console version and update check against the latest public GitHub release, with the `ks_roadworks_version` command.
- Added `Config.Props`, `ServerConfig.VersionCheck`, and English/French strings for the props menu.

## v0.3.1
- Added a French locale (`locales/fr.json`). Only the three UI strings that use the locale system are translated; server-side error messages are still English.

## v0.3
- No functional changes to roadworks. Release aligned with the snowplow minimap highlight update.
- First public release of this standalone repository.

## v0.2
- Moved roadworks depot start locations so they no longer overlap the snowplow depots.
- Updated the Sandy Shores location and added a Grapeseed depot/area.

## v0.1
- Initial release: duty-based roadworks job with depots, vehicles, contracts (Pothole Repair, Road Marking, Barrier Repair), task markers, HUD, and bank payments with completion bonuses.
