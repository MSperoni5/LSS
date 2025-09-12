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

ui_page "web/index.html"

files {
    "web/index.html",
    "web/style.css",
	"web/script.js",
}