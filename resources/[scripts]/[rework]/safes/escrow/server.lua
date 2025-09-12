-- Variabili
local safes = {}

-- Funzioni
local function deleteSafe(index)
    local safe = safes[index]
    if safe then
        local door = NetworkGetEntityFromNetworkId(safe.door)
        local body = NetworkGetEntityFromNetworkId(safe.body)
        local desk = NetworkGetEntityFromNetworkId(safe.desk)
        DeleteEntity(door)
        DeleteEntity(body)
        DeleteEntity(desk)
        safes[index] = nil
        TriggerClientEvent("safes:updateSingle", -1, index, safes[index])
        debug("Safe deleted", index)
    end
end

local function deleteAllSafes()
    for index, _ in pairs(safes) do
        deleteSafe(index)
    end
end

local function isSafeBuiltCorrectly(index)
    local safe = safes[index]
    if safe then
        local door = NetworkGetEntityFromNetworkId(safe.door)
        local body = NetworkGetEntityFromNetworkId(safe.body)
        local desk = NetworkGetEntityFromNetworkId(safe.desk)
        if DoesEntityExist(door) and DoesEntityExist(body) and DoesEntityExist(desk) then
            return true
        else
            deleteSafe(index)
        end
    end
    return false
end

-- Eventi
RegisterNetEvent("safes:updateSingle", function(index, value)
    local src = source
    safes[index] = value
    debug("Safe updated", src, index, json.encode(value, { indent = true }))
    TriggerClientEvent("safes:updateSingle", -1, index, value)
end)

RegisterNetEvent("safes:requestAll", function()
    local src = source
    debug("All safes requested", src)
    TriggerClientEvent("safes:updateAll", src, safes)
end)

AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end
    debug("Resource stopped")
    deleteAllSafes()
end)

AddEventHandler("playerDropped", function(reason, resourceName, clientDropReason)
    local src = source
    for index, safe in pairs(safes) do
        if safe.opened == src then
            debug("Player dropped with safe opened", src, index)
            deleteSafe(index)
        end
    end
end)

-- Main
CreateThread(function()
    for i = 1, #Config.Locations do
        local required = Config.Locations[i].required or {}
        local optional = Config.Locations[i].optional or {}
        if not required.uniqueId then
            error("Missing uniqueId for safe (index '" ..  i .. "')")
        end
        if not required.label then
            error("Missing label for safe (index '" ..  i .. "')")
        end
        if not required.coords then
            error("Missing coords for safe (index '" ..  i .. "')")
        end
        registerInventory(required.uniqueId, required.label, optional.slots or Config.Default.slots, optional.maxWeight or Config.Default.maxWeight)
        debug("Inventory registered", required.uniqueId)
    end
    while true do
        local safesToSpawn = {}
        local players = GetPlayers()
        for i = 1, #players do
            local playerPed = GetPlayerPed(players[i])
            if playerPed ~= 0 then
                local coords = GetEntityCoords(playerPed)
                for j = 1, #Config.Locations do
                    if #(coords - vector3(Config.Locations[j].required.coords.x, Config.Locations[j].required.coords.y, Config.Locations[j].required.coords.z)) <= 50.0 then
                        if not safesToSpawn[j] then
                            safesToSpawn[j] = players[i]
                        end
                    end
                end
            end
        end
        for i = 1, #Config.Locations do
            if safesToSpawn[i] then
                if not isSafeBuiltCorrectly(i) then
                    TriggerClientEvent("safes:createSafe", safesToSpawn[i], i)
                    debug("Safe built correctly", i)
                end
            else
                deleteSafe(i)
            end
        end
        Wait(1000)
    end
end)