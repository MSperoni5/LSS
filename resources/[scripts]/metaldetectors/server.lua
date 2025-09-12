TunnelV2 = module("lib/TunnelV2")
METALDETECTORS_SV = {}
TunnelV2.bindInterface("METALDETECTORS_SV", METALDETECTORS_SV)
METALDETECTORS_CL = TunnelV2.getInterface("METALDETECTORS_CL")

local function CreateClass()
    local self = {}

    self.soundAlarm = function(coords)
        local players = GetPlayers()
        for i = 1, #players do
            local playerPed = GetPlayerPed(players[i])
            if playerPed ~= 0 then
                local playerCoords = GetEntityCoords(playerPed)
                if #(coords - playerCoords) <= 10.0 then
                    METALDETECTORS_CL._soundAlarm(tonumber(players[i]), { coords })
                end
            end
        end
    end

    self.onPedEnterMetalDetector = function(coords)
        local src = source
        local items = exports.ox_inventory:Items()
        local playerItems = exports.ox_inventory:GetInventoryItems(src)
        for i = 1, #playerItems do
            if playerItems[i]?.name and items[playerItems[i].name].metalDetector then
                self.soundAlarm(coords)
                break
            end
        end
    end

    return self
end

METALDETECTORS = CreateClass()

METALDETECTORS_SV.onPedEnterMetalDetector = METALDETECTORS.onPedEnterMetalDetector