fx_version 'cerulean'
game 'gta5'

author 'Skopljak Development'
description 'Advanced Pawn Shop Script'
version '1.0.0'

dependencies {
    'ox_lib'
}

shared_scripts {
    '@ox_lib/init.lua', -- <-- OVO SMJESTI NA SAM POČETAK BLOKA
    'config.lua',
    'shared/functions.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

lua54 'yes'