function GetPlayer(src)
    return {
		source = src,
		identifier = GetPlayerIdentifierByType(src, "steam")
	}
end

function GetCharacterId(player)
	return player.identifier
end

function IsPlayerInGroup(player, groups)
	local type = type(filter)

    if type == 'string' then
		if exports.jobs:hasJob(player.source, filter) then
			return filter, exports.jobs:getGrade(player.source, filter)
		end
    else
        local tabletype = table.type(filter)

        if tabletype == 'hash' then
			for job, grade in pairs(filter) do
				if exports.jobs:hasJob(player.source, job) and exports.jobs:hasAtLeastGrade(player.source, job, grade) then
					return job, exports.jobs:getGrade(player.source, job)
				end
			end
        elseif tabletype == 'array' then
            for i = 1, #filter do
				if exports.jobs:hasJob(player.source, filter[i]) then
					return filter[i], exports.jobs:getGrade(player.source, filter[i])
				end
            end
		else
			for job, grade in pairs(groups) do
				if exports.jobs:hasJob(player.source, job) and exports.jobs:hasAtLeastGrade(player.source, job, grade) then
					return job, exports.jobs:getGrade(player.source, job)
				end
			end
        end
    end
end
