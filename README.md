# KnightshiftPublicScripts

Public FiveM resources for **Qbox/QBX** servers, built by KnightshiftRP. This single README covers both resources.

| Resource | Version | Purpose |
|---|---|---|
| [`ks_roadworks`](#ks_roadworks) | 1.2.2 | Duty-based roadworks job with depots, contracts, a props menu, a vehicle speed lock, boss menu, locker room and job garage |
| [`ks_snowplow`](#ks_snowplow) | 1.2.2 | Snowplow routes, statewide patrol, business plow bookings, a vehicle speed lock, boss menu, locker room and job garage |

Each folder is a complete resource: copy it into your server's `resources` directory, then follow its section below. Each folder also has a `CHANGELOGS.md` for history.

## Set up for your server

Server-specific values are marked `YOUR INFO HERE`. Search for that text and replace it with your own details:

- `config/shared.lua`: `Config.ServerName`
- `config/shared.lua`: `Config.Management` boss menu, locker and garage coordinates for your depots
- `config/server.lua`: Discord webhook (`Webhook`, `WebhookName`) and plate prefix
- `locales/en.json` and `locales/fr.json`: labels containing `Your Info Here` (menu titles, blips, HUD)

Leave the webhook empty to disable Discord logs.

Standalone repositories for each script: [`ks_roadworks`](https://github.com/CastleGamingOfficial/ks_roadworks) and [`ks_snowplow`](https://github.com/CastleGamingOfficial/ks_snowplow).

## ks_roadworks

A duty-based roadworks job for Your Info Here on **Qbox/QBX** (v1.2.2). Players clock on at a depot, pick a work area and a roadworks vehicle, complete task markers around the area, return to the depot, and are paid per task plus a completion bonus.

See [CHANGELOGS.md](CHANGELOGS.md) for release history.

### Requirements

- FiveM server with [Qbox/QBX](https://github.com/Qbox-project) (`qbx_core`)
- [ox_lib](https://github.com/overextended/ox_lib)
- Optional: `qbx_vehiclekeys` (falls back to the legacy `vehiclekeys:client:SetOwner` event)

### Installation

1. Copy this folder into your server's `resources` directory as `ks_roadworks`.
2. Start it after its dependencies:

   ```cfg
   ensure ox_lib
   ensure qbx_core
   ensure ks_roadworks
   ```

3. Make sure the `roadworks` job exists in QBX.
4. Restart the server or run `ensure ks_roadworks`.

### Adding the job to QBX and qbx_cityhall

Jobs are defined in two places. Job names must be lower case.

**1. Define the job and ranks** in `qbx_core/shared/jobs.lua` (the file that holds the ranks):

```lua
['roadworks'] = {
    label = 'Roads Department',
    defaultDuty = true,
    offDutyPay = false,
    grades = {
        [0] = { name = 'Trainee', payment = 50 },
        [1] = { name = 'Operator', payment = 75 },
        [2] = { name = 'Foreman', payment = 100 },
        [3] = { name = 'Supervisor', payment = 125 },
        [4] = { name = 'Director', isboss = true, bankAuth = true, payment = 150 },
    },
},
```

Edit the labels, rank names and pay to suit your server. The resource only checks the job name (`Config.Job.name`) and duty status, so any ranks work. `requireDuty = true` needs the player on duty; `defaultDuty = true` puts new hires on duty.

**2. Let players take it at City Hall** by adding it to the `employment.jobs` list in `qbx_cityhall/config/shared.lua`:

```lua
employment = {
    enabled = true,
    jobs = {
        unemployed = 'Unemployed',
        roadworks = 'Roads Department',
    },
},
```

The key must match the job name in `jobs.lua`; the value is the label shown in the menu. Skip this step if you want the job whitelisted (set by staff or a boss menu only). Restart `qbx_core` and `qbx_cityhall` (or the server) afterwards.

### How it works

#### Player flow

1. Go to a depot point and press `E`.
2. Toggle duty on or off (a roadworks job is required).
3. Start an assignment by choosing a work area and a roadworks vehicle. The vehicle is spawned and keyed to you.
4. Drive to the area and complete every task marker (a progress animation plays at each).
5. Return to the starting depot to finish and collect the completion bonus.

#### What each part does

- **Client (`client/main.lua`)** creates depot blips and interaction points, shows ox_lib menus and text UI, tracks task markers, draws the HUD, and runs the task progress animation.
- **Server (`server/main.lua`)** is authoritative: it validates job and duty state, spawns and keys vehicles, tracks active shifts, checks your distance to each task and the depot, pays per-task and completion amounts, cleans up vehicles, and handles disconnects.
- **Config** holds everything tunable; **locales** hold the English strings.

#### Included contracts

| Contract | Area examples | Per task | Completion bonus |
|---|---|---:|---:|
| Pothole Repair | Downtown Los Santos, Sandy Shores | $150 | $300 |
| Road Marking | Mission Row, Grapeseed | $125 | $250 |
| Barrier Repair | Del Perro, Paleto Bay | $175 | $350 |

Vehicles include the GTA construction dump truck, bulldozer, tipper, cement mixer, and utility trucks.

### Roadworks props (`/roadworks`)

Opens a menu of cones, barriers, signs, lights and equipment. Pick a prop and place it with a ghost preview: aim, rotate with the left/right arrows, `ENTER` to place (repeatable), `BACKSPACE` to finish. The menu can also pick up the nearest prop or remove all of yours.

- Players without the roadworks job see "You Must Work for the Roads Department to use these items" and the menu does not open. Set `Config.Props.requireJob = false` to allow everyone.
- The server spawns the props, so everyone sees them, and validates model, distance, per-player limit and rate.
- Owners can pick up their props; on-duty workers (`jobCanRemoveAny`) and the ACE `ks_roadworks.props.admin` can pick up anyone's.
- Props are removed on owner disconnect, after `lifetimeMinutes`, and when the resource stops.
- Prop models missing from your game build are hidden. Verify model names in-game.

### Version check

On start the console prints the version and whether a newer public release exists. It re-checks every `intervalHours` and reports again only when an update is available. Run `ks_roadworks_version` to check on demand. Configure with `ServerConfig.VersionCheck` (`enabled = false` disables it).

### Speed lock

Vehicles whose spawn name is listed in `Config.Vehicles` (plus `Config.SpeedLimit.extraModels`) are physically limited while a player drives them: **45 mph on highways, freeways and interstates, 25 mph on every other road**. The cap is applied with `SetVehicleMaxSpeed` and `SetEntityMaxSpeed`, and the forward speed is clamped every frame while above it, so players cannot exceed it (downhill and boosts included). It is removed when they leave the vehicle. Other vehicles are never limited.

Highways are detected by street name: a street whose name contains any entry of `highwayPatterns` ('fwy', 'freeway', 'hwy', 'highway', 'route', 'interstate') is a highway. Add exact names to `highwayStreets` or `cityStreets` to override. Configure `unit` (`'mph'` by default, or `'kmh'`), `highway`, `city`, `enabled` and `extraModels` under `Config.SpeedLimit` in `config/shared.lua`; set `enabled = false` to turn it off. Moving from a highway onto a city street brings the vehicle down to the lower cap.

### Management: boss menu, locker room and garage

Each job has three extra locations, set in `Config.Management` in `config/shared.lua`. Stand where you want one in-game, copy your coordinates and paste them into its `coords` (and `garage.spawn` for the vehicle spawn point). Restart the resource afterwards.

| Location | Who can use it | What it does |
|---|---|---|
| Boss menu (`bossMenu`) | Bosses of `Config.Management.job` (the job's boss grade, `isboss` in `qbx_core` jobs) | **Hire** a nearby player (starts at `hire.grade`, within `hire.maxDistance` of the boss) or **fire** an employee. Bosses cannot fire themselves or anyone of equal or higher grade. |
| Locker room (`locker`) | Members of the job | Opens an `ox_inventory` stash: one per player (`personal = true`) or one shared stash. Set `slots` and `weight`. |
| Job garage (`garage`) | Members of the job (on duty if the job requires duty) | Take out any vehicle in `Config.Vehicles`, or store the one you took out (it must be within `returnDistance` of the garage). One garage vehicle per player; it is removed if they disconnect. |

Set `enabled = false` on `Config.Management` or on any single location to turn it off, and remove a `blip` line to hide its map blip. The garage is separate from the depot shift flow, and the speed lock applies to its vehicles. Requirements: `ox_inventory` for the locker room, and a `qbx_core` that provides `AddPlayerToJob`, `RemovePlayerFromJob`, `SetPlayerPrimaryJob` and `GetGroupMembers`.

Give your boss grade `isboss = true` in `qbx_core/shared/jobs.lua` (see the job setup section above).

### Customizing depots, vehicles, contracts and areas

Everything below lives in `config/shared.lua`. Edit the file, save, then run `ensure ks_roadworks` (or restart the server). Each entry is a plain Lua table: copy an existing block to add one, delete a block to remove one. Every `id` must be unique.

#### Depot locations (`Config.Depots`)

```lua
{
    id = 'ls_roadworks',                              -- unique id
    label = 'LS Roadworks Depot',                     -- name shown on the map and menu
    pedCoords = vector4(153.00, -3211.68, 5.91, 274.5), -- where the depot ped/interaction stands (x, y, z, heading)
    vehicleSpawn = vector4(141.12, -3204.31, 5.85, 267.5), -- where the work vehicle appears
    pedModel = 's_m_y_construct_01',                  -- any ped model
},
```

To move a depot, stand where you want it in-game, copy your coordinates (for example with `/coords` or `/vector4` from your dev tools), and paste them into `pedCoords` and `vehicleSpawn`. Keep the spawn point clear of walls and other objects, a few metres from the ped. Players must return to the depot they started from to finish a shift.

#### Usable vehicles (`Config.Vehicles`)

```lua
{ model = 'dump', label = 'HVY Dump Truck', description = 'Vanilla GTA construction dump truck' },
```

`model` is the spawn name of any vehicle on your server (vanilla or addon). `label` and `description` appear in the vehicle menu. Add, remove or swap entries freely; the model must be streamed on your server.

#### Contracts and pay (`Config.Contracts`)

Each contract has an `id`, `label`, `description`, `perTask` (paid for each completed task) and `completionBonus` (paid on returning to the depot). Change the numbers to balance pay for your economy.

#### Work areas and tasks (`Config.Areas`)

Each area links to a contract with `contractId` and lists its `tasks`:

```lua
{ label = 'Patch pothole', coords = vector4(211.20, -865.20, 30.40, 0.0), duration = 9000 },
```

`coords` is where the marker appears, and `duration` is the task time in milliseconds. Add more tasks to lengthen a job, or add a new area block for a new part of the map. Set its `contractId` to an existing contract `id`.

#### Other options

- `Config.Job`: job name, and whether the job and duty are required.
- `Config.Limits`: how close players must be to tasks and depots, and the maximum shift length.
- `Config.Blips`, `Config.HUD`, `Config.Controls`: map icons, the on-screen HUD and the interact key.
- `Config.Props`: the `/roadworks` props menu command, limits, and which props are offered.

### Configuration

All options are plain Lua tables you can edit without touching the scripts. Restart the resource (`ensure ks_roadworks`) after changes.

#### `config/shared.lua`

| Option | What it controls |
|---|---|
| `Config.ServerName` | Server name used in branding. |
| `Config.Job` | `name` (job required), `requireJob`, `requireDuty`. |
| `Config.Depots` | Depot id, label, ped model/coords, and vehicle spawn point. Add or remove entries freely. |
| `Config.Vehicles` | Spawnable vehicles (`model`, `label`, `description`). Use any model on your server. |
| `Config.Contracts` | Contract id, label, description, `perTask` pay and `completionBonus`. |
| `Config.Areas` | Work areas and their task locations, linked to contracts. |
| `Config.HUD` | `enabled` toggles the on-screen HUD. |
| `Config.Blips` | Sprite, color, and scale for depot, task, and return blips. |
| `Config.Management` | Boss menu, locker room and garage: `job`, `hire`, and the `bossMenu`/`locker`/`garage` locations. |
| `Config.SpeedLimit` | Speed lock: `enabled`, `unit` (`mph`/`kmh`), `highway`/`city` speeds, `highwayPatterns`, `highwayStreets`, `cityStreets`, `extraModels`. |
| `Config.Controls` | `interact` key. |
| `Config.Limits` | `taskDistance`, `depotDistance` (validation distances) and `maxShiftSeconds`. |
| `Config.Props` | `/roadworks` props menu: command, `requireJob`, limits, distances, lifetime, categories and models. |

#### `config/server.lua`

| Option | What it controls |
|---|---|
| `ServerConfig.PlatePrefix` | Plate prefix for spawned vehicles. |
| `ServerConfig.Webhook` | Discord webhook URL; leave empty to disable logs. |
| `ServerConfig.VersionCheck` | Console version/update check (`enabled`, `intervalHours`). |

#### Locales

`locales/en.json` and `locales/fr.json` hold the translatable UI strings. Set the language with `setr ox:locale fr` in `server.cfg` (falls back to English). Copy `en.json` to add another language. Note: some server-side error messages are currently written in English in the code.

### Layout

```text
ks_roadworks/
├── client/        speedlimit.lua, management.lua, main.lua, props.lua
├── config/        shared.lua, server.lua
├── locales/       en.json, fr.json
├── server/        main.lua, props.lua, management.lua, version.lua
├── shared/        speedlimit.lua
├── tests/         props_server.lua, version_check.lua, speed_limit.lua, management_server.lua
└── fxmanifest.lua
```

Tests run from the repository root, e.g. `lua5.4 ks_roadworks/tests/props_server.lua`. They are mocked and do not cover in-game behavior.

---

## ks_snowplow

A snowplow operations resource for Your Info Here on **Qbox/QBX** (v1.2.2): assigned road routes, ATV sidewalk routes, statewide road patrol, and business plow bookings.

See [CHANGELOGS.md](CHANGELOGS.md) for release history.

### Requirements

- FiveM server with [Qbox/QBX](https://github.com/Qbox-project) (`qbx_core`)
- [ox_lib](https://github.com/overextended/ox_lib)
- Snowplow vehicle models (the vehicle extras rely on the naming of the configured custom vehicles; update `Config.Vehicles` and the extra indexes if yours differ)
- Optional: `ox_target` (default target mode; text UI is the fallback), `qbx_vehiclekeys`, Renewed-Weathersync (snow weather payout multiplier)

### Installation

1. Copy this folder into your server's `resources` directory as `ks_snowplow`.
2. Start it after its dependencies:

   ```cfg
   ensure ox_lib
   ensure qbx_core
   ensure ks_snowplow
   ```

3. Add the `snowplow` job (or use `tow` / `trucker`) in QBX, unless `Config.Job.requireJob` is disabled.

### Adding the jobs to QBX and qbx_cityhall

Snowplow works with the `snowplow`, `tow` and `trucker` jobs (`Config.Job.allowedJobs`). Jobs are defined in two places, and names must be lower case.

**1. Define the job and ranks** in `qbx_core/shared/jobs.lua` (the file that holds the ranks). `tow` and `trucker` already exist in default QBX, so only add `snowplow` unless you want to change them:

```lua
['snowplow'] = {
    label = 'Snowplow Operations',
    defaultDuty = true,
    offDutyPay = false,
    grades = {
        [0] = { name = 'Trainee', payment = 50 },
        [1] = { name = 'Operator', payment = 75 },
        [2] = { name = 'Senior Operator', payment = 100 },
        [3] = { name = 'Supervisor', payment = 125 },
        [4] = { name = 'Manager', isboss = true, bankAuth = true, payment = 150 },
    },
},
```

Edit the labels, rank names and pay to suit your server. The resource only checks the job name and duty status, so any ranks work. `requireDuty = true` needs the player on duty; `defaultDuty = true` puts new hires on duty.

**2. Let players take it at City Hall** by adding it to the `employment.jobs` list in `qbx_cityhall/config/shared.lua` (`tow` and `trucker` are normally listed already):

```lua
employment = {
    enabled = true,
    jobs = {
        unemployed = 'Unemployed',
        snowplow = 'Snowplow Operator',
        tow = 'Tow Truck',
        trucker = 'Trucker',
    },
},
```

The key must match the job name in `jobs.lua`; the value is the label shown in the menu. Remove an entry if you want that job whitelisted (set by staff or a boss menu only). To limit snowplow to specific jobs, edit `Config.Job.allowedJobs`. Restart `qbx_core` and `qbx_cityhall` (or the server) afterwards.

### How it works

#### Player flow

1. Go on duty with an allowed job and visit a snowplow depot.
2. Open the depot menu and select a snowplow unit (a deposit is taken and refunded on return).
3. Choose an assignment: a regional route, statewide road patrol, or a sidewalk route (ATV only).
4. Raise, lower, or angle the plow with the controls and drive within the plowing speed limits.
5. Meet the route or patrol requirement and return to a depot to finish.

#### Assignment modes

| Mode | Behavior |
|---|---|
| Assigned route | Sequence of road checkpoints, snapped to nearby road nodes. Each cleared section pays a random amount in its configured range. |
| Sidewalk route | Snowplow ATV clears sidewalk checkpoints at a lower speed, then returns to a depot. Pays the configured section and completion amounts. |
| Statewide road patrol | Clear unique road grid cells across San Andreas. Each cell has a cooldown before it can pay again. |

The server validates everything: job and duty, vehicle ownership, distance to each checkpoint, driver seat and speed (sidewalks), and prevents repeat payment for the same section or recently cleared patrol cells.

#### Minimap route highlights (experimental)

Assigned road and sidewalk routes highlight the nearest road segment for each uncleared sector on the minimap and map. If no road segment is available yet (not streamed in, or too long), a circle around the checkpoint is shown instead and upgraded to the road segment once it loads. Sectors can be cleared in any order; each highlight and checkpoint blip disappears once the server accepts it. No GPS waypoint is set, and nothing is drawn on the in-world road.

Limitations: the game may not load distant road nodes until you are closer, and a nearby segment does not represent the entire route. Sidewalk coordinates (Legion Square) are approximate and may need adjusting. Patrol and bookings have no overlay.

Set `Config.RouteSettings.highlight = false` to show only checkpoint blips; `highlightColor` and `highlightWidth` tune the look.

#### Sidewalk plowing

The Snowplow ATV is reserved for sidewalk routes (not road routes, patrol, or bookings). Drive through each checkpoint in any order at the configured sidewalk speed, then return to a depot. Configure it under `Config.Sidewalk`. Clearing records progress and plays the spray effect; it does not remove GTA's snow or create snowbanks.

#### Business plow bookings

- `/plowrequest`: choose a lot size, set a payment, and optionally book a specific on-duty operator. Payment is taken from the bank up front and held in escrow.
- `/plowjobs` (or **Booked Plow Jobs** in the depot menu): operators accept a job and drive an eligible road snowplow over the lot until coverage is met, then receive the escrowed payment.
- Requests can be cancelled for a full refund until an operator accepts. Unaccepted requests expire after `Config.Booking.expireMinutes` and are refunded (pending refunds for offline players are held in memory only).

#### Controls

| Action | Default key |
|---|---|
| Raise plow | `NUMPAD8` |
| Lower plow | `NUMPAD2` |
| Angle plow left | `NUMPAD4` |
| Angle plow right | `NUMPAD6` |

### Version check

The console prints the version and whether a newer public release exists on start, re-checks every `intervalHours`, and `ks_snowplow_version` checks on demand. Configure with `svConfig.VersionCheck`.

### Speed lock

Vehicles whose spawn name is listed in `Config.Vehicles` (plus `Config.SpeedLimit.extraModels`) are physically limited while a player drives them: **45 mph on highways, freeways and interstates, 25 mph on every other road**. The cap is applied with `SetVehicleMaxSpeed` and `SetEntityMaxSpeed`, and the forward speed is clamped every frame while above it, so players cannot exceed it (downhill and boosts included). It is removed when they leave the vehicle. Other vehicles are never limited.

Highways are detected by street name: a street whose name contains any entry of `highwayPatterns` ('fwy', 'freeway', 'hwy', 'highway', 'route', 'interstate') is a highway. Add exact names to `highwayStreets` or `cityStreets` to override. Configure `unit` (`'mph'` by default, or `'kmh'`), `highway`, `city`, `enabled` and `extraModels` under `Config.SpeedLimit` in `config/shared.lua`; set `enabled = false` to turn it off. Moving from a highway onto a city street brings the vehicle down to the lower cap.

### Management: boss menu, locker room and garage

Each job has three extra locations, set in `Config.Management` in `config/shared.lua`. Stand where you want one in-game, copy your coordinates and paste them into its `coords` (and `garage.spawn` for the vehicle spawn point). Restart the resource afterwards.

| Location | Who can use it | What it does |
|---|---|---|
| Boss menu (`bossMenu`) | Bosses of `Config.Management.job` (the job's boss grade, `isboss` in `qbx_core` jobs) | **Hire** a nearby player (starts at `hire.grade`, within `hire.maxDistance` of the boss) or **fire** an employee. Bosses cannot fire themselves or anyone of equal or higher grade. |
| Locker room (`locker`) | Members of the job | Opens an `ox_inventory` stash: one per player (`personal = true`) or one shared stash. Set `slots` and `weight`. |
| Job garage (`garage`) | Members of the job (on duty if the job requires duty) | Take out any vehicle in `Config.Vehicles`, or store the one you took out (it must be within `returnDistance` of the garage). One garage vehicle per player; it is removed if they disconnect. |

Set `enabled = false` on `Config.Management` or on any single location to turn it off, and remove a `blip` line to hide its map blip. The garage is separate from the depot shift flow, and the speed lock applies to its vehicles. Requirements: `ox_inventory` for the locker room, and a `qbx_core` that provides `AddPlayerToJob`, `RemovePlayerFromJob`, `SetPlayerPrimaryJob` and `GetGroupMembers`.

Give your boss grade `isboss = true` in `qbx_core/shared/jobs.lua` (see the job setup section above).

### Customizing depots, vehicles, routes and bookings

Everything below lives in `config/shared.lua` (payouts are in `config/server.lua`). Edit the file, save, then run `ensure ks_snowplow` (or restart the server). Each entry is a plain Lua table: copy an existing block to add one, delete a block to remove one. Every `id` must be unique.

#### Depot locations (`Config.Stations`)

```lua
{
    id = 'ls_legion',                                  -- unique id
    label = 'LS Snowplow Depot (Downtown)',            -- name shown on the map and menu
    pedCoords = vector4(109.40, -1088.81, 29.30, 349.0), -- where the depot ped/target stands (x, y, z, heading)
    vehicleSpawn = vector4(116.60, -1080.12, 29.19, 338.1), -- where the plow appears
    pedModel = 's_m_y_construct_01',                   -- any ped model
},
```

To move a depot, stand where you want it in-game, copy your coordinates (for example with `/coords` or `/vector4` from your dev tools), and paste them into `pedCoords` and `vehicleSpawn`. Keep the spawn point clear of walls and other objects. Add a block for a new depot. Operators can finish at any depot.

#### Usable vehicles (`Config.Vehicles`)

```lua
{ model = 'cxt1', label = 'HVY CXT Snowplow', description = 'Medium Commercial Utility Plow', plowExtra = 1, angleExtras = { left = 2, right = 3 } },
```

- `model` is the spawn name of any plow vehicle streamed on your server.
- `label` and `description` appear in the vehicle menu.
- `plowExtra` is the vehicle extra number that shows the plow blade, and `angleExtras` are the extras for the left and right angled blade. They depend on your vehicle pack. Leave them out if your model has a fixed plow.
- If you swap in your own plow models, check their extras with a vehicle tool and set these numbers to match.
- The sidewalk vehicle (`Config.Sidewalk`) must also be listed here.

#### Road routes (`Config.Routes`)

```lua
{
    id = 'city_ls',
    label = 'Downtown Los Santos & Vinewood',
    description = 'Clear major avenues...',
    maxSpeed = 55,           -- speed limit for this route (unit set by Config.Speed.useKmh)
    points = { vector3(220.64, -1010.81, 29.22), vector3(307.47, -1033.60, 29.03) },
},
```

`points` are the checkpoints, driven in order. They snap to the nearest road, so they only need to be roughly on the road. Add, remove or reorder points to change a route, or add a block for a new route.

#### Sidewalk route (`Config.Sidewalk`)

Set the ATV `vehicleModel`, the `clearRadius` and the `minSpeed`/`maxSpeed` limits. Each entry in `routes` has its own `points` (checkpoints, driven in any order); copy a block to add a sidewalk route. The included Legion Square coordinates are approximate, so check them in-game and adjust.

#### Patrol, bookings and speed

- `Config.RoadPatrol`: `cellSize`, `cooldownMinutes` before a cell pays again, `sectionsPerPaycheck`, and `maxShiftSeconds`.
- `Config.Speed`: units (`useKmh`) and the `min`/`max` plowing speeds.
- `Config.Booking`: command names, price limits, request expiry, active requests per player, and the `lotSizes` list (radius and required coverage). Add a size by copying a `lotSizes` block.
- `Config.Job.allowedJobs`: which jobs can plow. Add or remove job names here.
- `Config.Controls`: plow keys. `Config.Blips` and `Config.HUD`: map icons and the on-screen HUD.

#### Payouts (`config/server.lua`)

`RouteSectionPay`, `RouteBonusPay`, `PatrolIntervalPay` and `PatrolBonusPay` are `{ min, max }` ranges. `Account` is the account paid, `Bail` is the refundable deposit (0 disables it), and `BookingAccount` is the account used for booking payments.

### Configuration

All options are plain Lua tables you can edit without touching the scripts. Restart the resource (`ensure ks_snowplow`) after changes.

#### `config/shared.lua`

| Option | What it controls |
|---|---|
| `Config.ServerName` | Server name used in branding. |
| `Config.Job` | `requireJob`, `allowedJobs` (add any job name), `requireDuty`, `alwaysShowBlip`. |
| `Config.Target` | `'ox_target'`, `'qb-target'`, or `'textui'`. |
| `Config.Speed` | `useKmh` (false = mph), plowing `min` and `max` speed. |
| `Config.WeatherBonus` | `enabled` and pay `multiplier` during snow (Renewed-Weathersync). |
| `Config.RoadPatrol` | `enabled`, `cellSize`, `cooldownMinutes`, `sectionsPerPaycheck`, `minSectionsToFinish`, `maxShiftSeconds`. |
| `Config.RouteSettings` | `clearRadius`, and the minimap overlay: `highlight` (on/off), `highlightColor`, `highlightWidth`. |
| `Config.Sidewalk` | `enabled`, ATV `vehicleModel`, `clearRadius`, `minSpeed`/`maxSpeed`, and sidewalk `routes` (checkpoints). |
| `Config.Particles` | Spray effect `enabled`, `asset`, `effect`, `scale`. |
| `Config.HUD` | `enabled` toggles the on-screen HUD. |
| `Config.Blips` | Sprite, color, and scale for depot, checkpoint, return, and vehicle blips. |
| `Config.Vehicles` | Plow models, labels, and `plowExtra` / `angleExtras` indexes for your vehicle pack. |
| `Config.Management` | Boss menu, locker room and garage: `job`, `hire`, and the `bossMenu`/`locker`/`garage` locations. |
| `Config.SpeedLimit` | Speed lock: `enabled`, `unit` (`mph`/`kmh`), `highway`/`city` speeds, `highwayPatterns`, `highwayStreets`, `cityStreets`, `extraModels`. |
| `Config.Controls` | `raise`, `lower`, `left`, `right` keys. |
| `Config.Stations` | Depots: coordinates, labels, and vehicle spawn points. |
| `Config.Routes` | Road routes: id, label, description, `maxSpeed`, and `points`. Add your own routes. |
| `Config.Booking` | `enabled`, `requestCommand`, `jobsCommand`, `expireMinutes`, `maxActivePerPlayer`, `price` range, `cellSize`, `minSpeed`, `lotSizes` (radius and required coverage). |

#### `config/server.lua`

| Option | What it controls |
|---|---|
| `svConfig.Webhook` / `WebhookName` / `WebhookColor` | Discord shift logs; leave `Webhook` empty to disable. |
| `svConfig.Account` | Payout account: `'cash'`, `'bank'`, or `'crypto'`. |
| `svConfig.Bail` | Refundable vehicle deposit (`0` disables). |
| `svConfig.PlatePrefix` | 4-character plate prefix. |
| `svConfig.RouteSectionPay` / `RouteBonusPay` | Pay ranges per route section and completion bonus. |
| `svConfig.PatrolIntervalPay` / `PatrolBonusPay` | Pay ranges for patrol paychecks and the completion bonus. |
| `svConfig.BookingAccount` | Account bookings are paid from (held in escrow). |
| `svConfig.VersionCheck` | Console version/update check (`enabled`, `intervalHours`). |

#### Locales

`locales/en.json` and `locales/fr.json` hold all UI text. Set the language with `setr ox:locale fr` in `server.cfg` (falls back to English). Copy `en.json` to add another language.

### Tests

Mocked Lua tests are in `tests/`. From the directory containing the `ks_snowplow` folder, run for example `lua5.4 ks_snowplow/tests/sidewalk_server.lua`.

### Layout

```text
ks_snowplow/
├── client/        speedlimit.lua, management.lua, main.lua, route_map.lua, booking.lua
├── config/        shared.lua, server.lua
├── locales/       en.json, fr.json
├── server/        main.lua, booking.lua, management.lua, version.lua
├── shared/        speedlimit.lua
├── tests/         route_map_client.lua, sidewalk_server.lua
└── fxmanifest.lua
```
