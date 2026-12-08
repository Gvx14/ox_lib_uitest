fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'ox_lib_uitest'
description 'ox_lib function/UI test suite (open with /oxtest or F7)'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    'server/main.lua',
}

dependencies {
    'ox_lib',
}
