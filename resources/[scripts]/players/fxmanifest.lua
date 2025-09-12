fx_version "cerulean"
game "gta5"
lua54 "yes"

shared_scripts {
    "@ox_lib/init.lua",
	"@cfg/init.lua",
	"@tunneling/lib/utils.lua",
}

server_scripts {
	"@oxmysql/lib/MySQL.lua",
	"server.lua",
}

client_scripts {
	"client.lua",
}