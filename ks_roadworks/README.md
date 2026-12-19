# ks_roadworks

A duty-based roadworks job for Your Info Here on **Qbox/QBX** (v1.1.0). Players clock on at a depot, pick a work area and a roadworks vehicle, complete task markers around the area, return to the depot, and are paid per task plus a completion bonus.

See [CHANGELOGS.md](CHANGELOGS.md) for release history.

## Requirements

- FiveM server with [Qbox/QBX](https://github.com/Qbox-project) (`qbx_core`)
- [ox_lib](https://github.com/overextended/ox_lib)
- Optional: `qbx_vehiclekeys` (falls back to the legacy `vehiclekeys:client:SetOwner` event)

## Installation

1. Copy this folder into your server's `resources` directory as `ks_roadworks`.
2. Start it after its dependencies:

   ```cfg
   ensure ox_lib
   ensure qbx_core
   ensure ks_roadworks
   ```

3. Make sure the `roadworks` job exists in QBX.
4. Restart the server or run `ensure ks_roadworks`.

## Adding the job to QBX and qbx_cityhall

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

## How it works

### Player flow

1. Go to a depot point and press `E`.
2. Toggle duty on or off (a roadworks job is required).
3. Start an assignment by choosing a work area and a roadworks vehicle. The vehicle is spawned and keyed to you.
4. Drive to the area and complete every task marker (a progress animation plays at each).
5. Return to the starting depot to finish and collect the completion bonus.

### What each part does

- **Client (`client/main.lua`)** creates depot blips and interaction points, shows ox_lib menus and text UI, tracks task markers, draws the HUD, and runs the task progress animation.
- **Server (`server/main.lua`)** is authoritative: it validates job and duty state, spawns and keys vehicles, tracks active shifts, checks your distance to each task and the depot, pays per-task and completion amounts, cleans up vehicles, and handles disconnects.
- **Config** holds everything tunable; **locales** hold the English strings.

### Included contracts

| Contract | Area examples | Per task | Completion bonus |
|---|---|---:|---:|
| Pothole Repair | Downtown Los Santos, Sandy Shores | $1,100 | $2,200 |
| Road Marking | Mission Row, Grapeseed | $950 | $1,900 |
| Barrier Repair | Del Perro, Paleto Bay | $1,250 | $2,500 |

Vehicles include the GTA construction dump truck, bulldozer, tipper, cement mixer, and utility trucks.

## Roadworks props (`/roadworks`)

Opens a menu of cones, barriers, signs, lights and equipment. Pick a prop and place it with a ghost preview: aim, rotate with the left/right arrows, `ENTER` to place (repeatable), `BACKSPACE` to finish. The menu can also pick up the nearest prop or remove all of yours.

- Players without the roadworks job see "You Must Work for the Roads Department to use these items" and the menu does not open. Set `Config.Props.requireJob = false` to allow everyone.
- The server spawns the props, so everyone sees them, and validates model, distance, per-player limit and rate.
- Owners can pick up their props; on-duty workers (`jobCanRemoveAny`) and the ACE `ks_roadworks.props.admin` can pick up anyone's.
- Props are removed on owner disconnect, after `lifetimeMinutes`, and when the resource stops.
- Prop models missing from your game build are hidden. Verify model names in-game.

## Version check

On start the console prints the version and whether a newer public release exists. It re-checks every `intervalHours` and reports again only when an update is available. Run `ks_roadworks_version` to check on demand. Configure with `ServerConfig.VersionCheck` (`enabled = false` disables it).

## Speed lock

Vehicles whose spawn name is listed in `Config.Vehicles` (plus `Config.SpeedLimit.extraModels`) are physically limited while a player drives them: **75 km/h on highways, freeways and interstates, 35 km/h on every other road**. The cap is applied with `SetVehicleMaxSpeed`, so players cannot exceed it, and it is removed when they leave the vehicle. Other vehicles are never limited.

Highways are detected by street name: a street whose name contains any entry of `highwayPatterns` ('fwy', 'freeway', 'hwy', 'highway', 'route', 'interstate') is a highway. Add exact names to `highwayStreets` or `cityStreets` to override. Configure `highway`, `city`, `enabled` and `extraModels` under `Config.SpeedLimit` in `config/shared.lua`; set `enabled = false` to turn it off. Moving from a highway onto a city street brings the vehicle down to the lower cap.

## Customizing depots, vehicles, contracts and areas

Everything below lives in `config/shared.lua`. Edit the file, save, then run `ensure ks_roadworks` (or restart the server). Each entry is a plain Lua table: copy an existing block to add one, delete a block to remove one. Every `id` must be unique.

### Depot locations (`Config.Depots`)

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

### Usable vehicles (`Config.Vehicles`)

```lua
{ model = 'dump', label = 'HVY Dump Truck', description = 'Vanilla GTA construction dump truck' },
```

`model` is the spawn name of any vehicle on your server (vanilla or addon). `label` and `description` appear in the vehicle menu. Add, remove or swap entries freely; the model must be streamed on your server.

### Contracts and pay (`Config.Contracts`)

Each contract has an `id`, `label`, `description`, `perTask` (paid for each completed task) and `completionBonus` (paid on returning to the depot). Change the numbers to balance pay for your economy.

### Work areas and tasks (`Config.Areas`)

Each area links to a contract with `contractId` and lists its `tasks`:

```lua
{ label = 'Patch pothole', coords = vector4(211.20, -865.20, 30.40, 0.0), duration = 9000 },
```

`coords` is where the marker appears, and `duration` is the task time in milliseconds. Add more tasks to lengthen a job, or add a new area block for a new part of the map. Set its `contractId` to an existing contract `id`.

### Other options

- `Config.Job`: job name, and whether the job and duty are required.
- `Config.Limits`: how close players must be to tasks and depots, and the maximum shift length.
- `Config.Blips`, `Config.HUD`, `Config.Controls`: map icons, the on-screen HUD and the interact key.
- `Config.Props`: the `/roadworks` props menu command, limits, and which props are offered.

## Configuration

All options are plain Lua tables you can edit without touching the scripts. Restart the resource (`ensure ks_roadworks`) after changes.

### `config/shared.lua`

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
| `Config.SpeedLimit` | Speed lock: `enabled`, `highway`/`city` km/h, `highwayPatterns`, `highwayStreets`, `cityStreets`, `extraModels`. |
| `Config.Controls` | `interact` key. |
| `Config.Limits` | `taskDistance`, `depotDistance` (validation distances) and `maxShiftSeconds`. |
| `Config.Props` | `/roadworks` props menu: command, `requireJob`, limits, distances, lifetime, categories and models. |

### `config/server.lua`

| Option | What it controls |
|---|---|
| `ServerConfig.PlatePrefix` | Plate prefix for spawned vehicles. |
| `ServerConfig.Webhook` | Discord webhook URL; leave empty to disable logs. |
| `ServerConfig.VersionCheck` | Console version/update check (`enabled`, `intervalHours`). |

### Locales

`locales/en.json` and `locales/fr.json` hold the translatable UI strings. Set the language with `setr ox:locale fr` in `server.cfg` (falls back to English). Copy `en.json` to add another language. Note: some server-side error messages are currently written in English in the code.

## Layout

```text
ks_roadworks/
├── client/        main.lua, props.lua
├── config/        shared.lua, server.lua
├── locales/       en.json, fr.json
├── server/        main.lua, props.lua, version.lua
├── tests/         props_server.lua, version_check.lua
└── fxmanifest.lua
```

Tests run from the repository root, e.g. `lua5.4 ks_roadworks/tests/props_server.lua`.
