ServerConfig = {}

-- YOUR INFO HERE: plate prefix for spawned vehicles
ServerConfig.PlatePrefix = 'RW'
-- YOUR INFO HERE: optional Discord webhook URL (leave blank to disable)
ServerConfig.Webhook = ''

-- Console version/update check against the latest public GitHub release
ServerConfig.VersionCheck = {
    enabled = true,
    repo = 'CastleGamingOfficial/ks_roadworks',
    intervalHours = 6, -- Re-check interval; only prints again when an update is available
}
