# Changelog - ks_roadworks

## v1.1.1
- Speed lock now uses mph: `Config.SpeedLimit.unit = 'mph'` (default) with 45 mph on highways and 25 mph on other roads. Set `unit = 'kmh'` to use km/h.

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
