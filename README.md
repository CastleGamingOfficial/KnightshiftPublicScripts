# KnightshiftPublicScripts

Public FiveM resources for **Qbox/QBX** servers, built by KnightshiftRP.

| Resource | Purpose |
|---|---|
| [`ks_roadworks`](ks_roadworks/README.md) | Duty-based roadworks job with depots, contracts and task markers |
| [`ks_snowplow`](ks_snowplow/README.md) | Snowplow routes, statewide patrol and business plow bookings |

Each folder is a complete resource: copy it into your server's `resources` directory. See its README for requirements, setup and every config option, and its `CHANGELOGS.md` for history.

## Jobs

Each resource README has an "Adding the job" section with the `qbx_core` ranks and `qbx_cityhall` employment entries to copy.

## Set up for your server

Server-specific values are marked `YOUR INFO HERE`. Search for that text and replace it with your own details:

- `config/shared.lua`: `Config.ServerName`
- `config/server.lua`: Discord webhook (`Webhook`, `WebhookName`) and plate prefix
- `locales/en.json` and `locales/fr.json`: labels containing `Your Info Here` (menu titles, blips, HUD)

Leave the webhook empty to disable Discord logs.

Standalone repositories for each script: [`ks_roadworks`](https://github.com/CastleGamingOfficial/ks_roadworks) and [`ks_snowplow`](https://github.com/CastleGamingOfficial/ks_snowplow).
