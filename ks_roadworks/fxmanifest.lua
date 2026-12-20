fx_version 'cerulean'
game 'gta5'

name 'ks_roadworks'
author 'KnightshiftRP'
description 'Standalone Roadworks Job'
version '1.2.2'

ox_lib 'locale'

shared_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua',
    'config/shared.lua',
    'shared/speedlimit.lua',
}

client_scripts {
    'client/speedlimit.lua',
    'client/management.lua',
    '@qbx_core/modules/playerdata.lua',
    'client/main.lua',
    'client/props.lua',
}

server_scripts {
    'config/server.lua',
    'server/main.lua',
    'server/props.lua',
    'server/management.lua',
    'server/version.lua',
}

files {
    'locales/*.json',
}

dependencies {
    'qbx_core',
    'ox_lib',
}

lua54 'yes'
use_experimental_fxv2_oal 'yes'
