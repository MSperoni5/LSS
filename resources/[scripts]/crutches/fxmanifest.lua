fx_version "cerulean"
game "gta5"
lua54 "yes"

shared_scripts {
    "@ox_lib/init.lua",
	"@cfg/init.lua",
	"@tunneling/lib/utils.lua",
}

client_scripts {
	"client.lua",
}

data_file "DLC_ITYP_REQUEST" "stream/mads.ytyp"