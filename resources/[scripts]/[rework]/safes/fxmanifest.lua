fx_version "cerulean"
game "gta5"
use_experimental_fxv2_oal "yes"
lua54 "yes"

dependencies {
    "/server:7290",
    "/onesync"
}

shared_scripts {
    "config.lua",
    "escrow/shared.lua"
}

server_scripts {
    "open/server.lua",
    "escrow/server.lua"
}

client_scripts {
    "open/client.lua",
    "escrow/client.lua"
}

escrow_ignore {
    "config.lua",
    "open/*.lua"
}