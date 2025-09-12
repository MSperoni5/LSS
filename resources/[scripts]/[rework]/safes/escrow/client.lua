-- Costanti
local models = {
    door = `ch_prop_ch_arcade_safe_door`,
    body = `ch_prop_ch_arcade_safe_body`,
    desk = `v_ind_cftable`,
}
local anim = {
    dict = "anim_heist@arcade_property@arcade_safe_open@male@",
    ped = {
        open = "safe_open",
        close = "safe_close",
    },
    door = {
        open = "safe_open_safedoor",
        close = "safe_close_safedoor",
    }
}

-- Variabili
local opened = false
local safes = {}

-- Funzioni
local function requestModel(hash)
    local attempts = 0
    RequestModel(hash)
    while not HasModelLoaded(hash) do
        attempts = attempts + 1
        if attempts >= 100 then
            error("Failed to load model (hash '" .. hash .. "')")
        end
        Wait(0)
    end
end

local function requestAnimDict(dict)
    local attempts = 0
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        attempts = attempts + 1
        if attempts >= 100 then
            error("Failed to load anim dict (dict '" .. dict .. "')")
        end
        Wait(0)
    end
end

local function showHelpNotification(msg, thisFrame, beep, duration)
    AddTextEntry("helpNotification", msg)
    if thisFrame then
        DisplayHelpTextThisFrame("helpNotification", false)
    else
        BeginTextCommandDisplayHelp("helpNotification")
        EndTextCommandDisplayHelp(0, false, beep == nil or beep, duration or -1)
    end
end

local function disableControls()
    if opened then return end
    CreateThread(function()
        opened = true
        disableControlsNotLooped()
        while opened do
            disableControlsLooped()
            Wait(0)
        end
        enableControlsNotLooped()
    end)
end

-- Eventi
RegisterNetEvent("safes:createSafe", function(index)
    requestModel(models.door)
    requestModel(models.body)
    requestModel(models.desk)
    local coords = Config.Locations[index].required.coords
    local door = CreateObjectNoOffset(models.door, coords.x, coords.y, coords.z - 0.25, true, false, false)
    local body = CreateObjectNoOffset(models.body, coords.x, coords.y, coords.z - 0.25, true, false, false)
    local desk = CreateObjectNoOffset(models.desk, coords.x, coords.y, coords.z, true, false, false)
    while not DoesEntityExist(door) and not DoesEntityExist(body) and not DoesEntityExist(desk) do
        Wait(0)
    end
    local currentSafe = { door, body, desk }
    for i = 1, #currentSafe do
        SetEntityHeading(currentSafe[i], coords.w)
        FreezeEntityPosition(currentSafe[i], true)
    end
    AttachEntityToEntity(desk, body, 0, -0.22, 0.28, -1.02, 0.0, 0.0, 0.0, false, false, true, false, 1, true)
    SetModelAsNoLongerNeeded(models.door)
    SetModelAsNoLongerNeeded(models.body)
    SetModelAsNoLongerNeeded(models.desk)
    TriggerServerEvent("safes:updateSingle", index, {
        door = NetworkGetNetworkIdFromEntity(door),
        body = NetworkGetNetworkIdFromEntity(body),
        desk = NetworkGetNetworkIdFromEntity(desk),
        opened = false,
    })
    debug("Safe created", index)
end)

RegisterNetEvent("safes:updateSingle", function(index, data)
    safes[index] = data
    debug("Safe updated", index, json.encode(data, { indent = true }))
end)

RegisterNetEvent("safes:updateAll", function(data)
    safes = data
    debug("All safes updated", json.encode(data, { indent = true }))
end)

-- Main
CreateThread(function()
    TriggerServerEvent("safes:requestAll")
    debug("All safes requested")
    while true do
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local found = Config.Debug and true or false
        for index, safe in pairs(safes) do
            if not safe.opened and not IsPedDeadOrDying(playerPed, true) and not IsPedInAnyVehicle(playerPed, true) then
                local door = NetworkGetEntityFromNetworkId(safe.door)
                local body = NetworkGetEntityFromNetworkId(safe.body)
                local desk = NetworkGetEntityFromNetworkId(safe.desk)
                if DoesEntityExist(door) and DoesEntityExist(body) and DoesEntityExist(desk) then
                    local interact = {
                        coords = GetOffsetFromEntityInWorldCoords(body, -0.25, -0.5, 0.0),
                        radius = 1.25
                    }
                    if Config.Debug then
                        DrawMarker(28, interact.coords.x, interact.coords.y, interact.coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, interact.radius, interact.radius, interact.radius, 255, 255, 255, 100, false, false, 2, false, false, false, false)
                    end
                    if #(playerCoords - interact.coords) <= interact.radius and (Config.Locations[index].canInteract and Config.Locations[index].canInteract() or true) then
                        showHelpNotification(Config.Text)
                        if IsControlJustReleased(0, Config.Key) then
                            requestAnimDict(anim.dict)

                            local scene = {
                                coords = GetOffsetFromEntityInWorldCoords(body, 6.153578, 1.205259, -2.368813),
                                rotation = GetEntityRotation(door) + vec3(0.0, 0.0, 90.0),
                            }
                            local open = NetworkCreateSynchronisedScene(scene.coords.x, scene.coords.y, scene.coords.z, scene.rotation.x, scene.rotation.y, scene.rotation.z, 2, true, false, 1.0, 0.0, 1.0)
                            NetworkAddPedToSynchronisedScene(playerPed, open, anim.dict, anim.ped.open, 8.0, -8.0, 1, 0, 1000.0, 0)
                            NetworkAddEntityToSynchronisedScene(door, open, anim.dict, anim.door.open, 8.0, -8.0, 1)
                            local close = NetworkCreateSynchronisedScene(scene.coords.x, scene.coords.y, scene.coords.z, scene.rotation.x, scene.rotation.y, scene.rotation.z, 2, false, false, 1.0, 0.0, 1.0)
                            NetworkAddPedToSynchronisedScene(playerPed, close, anim.dict, anim.ped.close, 8.0, -8.0, 1, 0, 1000.0, 0)
                            NetworkAddEntityToSynchronisedScene(door, close, anim.dict, anim.door.close, 8.0, -8.0, 1)
                            
                            TriggerServerEvent("safes:updateSingle", index, {
                                door = safe.door,
                                body = safe.body,
                                desk = safe.desk,
                                opened = GetPlayerServerId(PlayerId()),
                            })

                            disableControls()

                            local goToCoords = GetOffsetFromEntityInWorldCoords(body, -0.332069, -0.826402, 0.233696)
                            if #(playerCoords - goToCoords) > 0.01 then
                                TaskGoStraightToCoord(playerPed, goToCoords.x, goToCoords.y, goToCoords.z, 1.0, -1, GetEntityHeading(body), 0.0)
                                while GetScriptTaskStatus(playerPed, "SCRIPT_TASK_GO_STRAIGHT_TO_COORD") ~= 7 do
                                    Wait(0)
                                end
                            end

                            NetworkStartSynchronisedScene(open)
                            while not IsEntityPlayingAnim(door, anim.dict, anim.door.open, 3) do
                                Wait(0)
                            end
                            while GetSynchronizedScenePhase(NetworkGetLocalSceneFromNetworkId(open)) < 1.0 do
                                Wait(0)
                            end

                            openInventory(Config.Locations[index].required.uniqueId)
                            while hasInventoryOpen(Config.Locations[index].required.uniqueId) do
                                Wait(0)
                            end

                            NetworkStartSynchronisedScene(close)
                            while not IsEntityPlayingAnim(door, anim.dict, anim.door.close, 3) do
                                Wait(0)
                            end
                            while IsEntityPlayingAnim(door, anim.dict, anim.door.close, 3) do
                                Wait(0)
                            end
                            RemoveAnimDict(anim.dict)

                            opened = false

                            TriggerServerEvent("safes:updateSingle", index, {
                                door = safe.door,
                                body = safe.body,
                                desk = safe.desk,
                                opened = false,
                            })
                        end
                        found = true
                    end
                end
            end
        end
        Wait(found and 0 or 1000)
    end
end)