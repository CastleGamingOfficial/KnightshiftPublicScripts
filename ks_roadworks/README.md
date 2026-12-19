# ks_roadworks

A duty-based roadworks job for Your Info Here on **Qbox/QBX**. Players clock on at a depot, pick a work area and a roadworks vehicle, complete task markers around the area, return to the depot, and are paid per task plus a completion bonus.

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
| `Config.Controls` | `interact` key. |
| `Config.Limits` | `taskDistance`, `depotDistance` (validation distances) and `maxShiftSeconds`. |

### `config/server.lua`

| Option | What it controls |
|---|---|
| `ServerConfig.PlatePrefix` | Plate prefix for spawned vehicles. |
| `ServerConfig.Webhook` | Discord webhook URL; leave empty to disable logs. |

### Locales

`locales/en.json` and `locales/fr.json` hold the translatable UI strings. Set the language with `setr ox:locale fr` in `server.cfg` (falls back to English). Copy `en.json` to add another language. Note: some server-side error messages are currently written in English in the code.

## File layout

```text
ks_roadworks/
├── client/main.lua
├── config/
│   ├── server.lua
│   └── shared.lua
├── locales/
│   ├── en.json
│   └── fr.json
├── server/main.lua
└── fxmanifest.lua
```
