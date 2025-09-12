local Inventory = require 'modules.inventory.server'

AddEventHandler('playerDropped', server.playerDropped)

AddEventHandler('jobsUpdate', function(source, jobs)
	local inventory = Inventory(source)
	if not inventory then return end
	inventory.player.groups = jobs
end)

SetTimeout(500, function()
	local players = exports.players:getPlayingPlayers()
	for i = 1, #players do
		server.setPlayerInventory(players[i])
	end
end)

function server.setPlayerData(player)
    player.groups = exports.jobs:getJobs(player.source)
    return player
end

function server.hasLicense(inv, name)
	return true
end

function server.buyLicense(inv, license)
	return false, 'already_have'
end

function server.isPlayerBoss(playerId, group, grade)
	return exports.jobs:hasPermission(playerId, group, group .. '.boss')
end