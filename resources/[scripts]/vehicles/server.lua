TunnelV2 = module("lib/TunnelV2")
VEHICLES_SV = {}
TunnelV2.bindInterface("VEHICLES_SV", VEHICLES_SV)
VEHICLES_CL = TunnelV2.getInterface("VEHICLES_CL")

local function CreateClass()
    local self = {}

    self.saveTimer = 10000
    self.vehicles = {}

    self.setVehicleProperties = function(properties)
        if self.vehicles[properties.plate] then
            -- print("Setting vehicle properties", properties.plate)
            self.vehicles[properties.plate].properties = properties
        end
    end

    self.getVehicles = function()
        return self.vehicles
    end

    self.setVehicleMeters = function(plate, meters)
        if self.vehicles[plate] then
            self.vehicles[plate].meters = meters
        end
    end

    self.getMyVehicles = function()
        local src = source
        local identifier = GetPlayerIdentifierByType(src, "steam")
        local vehicles = {}
        for plate, data in pairs(self.vehicles) do
            if data.owner == identifier then
                vehicles[plate] = data
            end
        end
        return vehicles
    end

    self.getJobsVehicles = function()
        local src = source
        local identifier = GetPlayerIdentifierByType(src, "steam")
        local vehicles = {}
        for plate, data in pairs(self.vehicles) do
            if exports.jobs:doesJobExist(data.owner) and exports.jobs:hasJob(src, data.owner) then
                vehicles[plate] = data
            end
        end
        return vehicles
    end

    self.resetVehicleCommand = function(source, args, rawCommand)
        local plate = args[1]
        if not plate or not self.vehicles[plate] then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Nessun veicolo trovato con questa targa",
                type = "error"
            })
        end
        if self.vehicles[plate].entity and DoesEntityExist(self.vehicles[plate].entity) then
            DeleteEntity(self.vehicles[plate].entity)
        end
        local playerPed = GetPlayerPed(source)
        self.vehicles[plate].coords = vector4(GetEntityCoords(playerPed), GetEntityHeading(playerPed))
        self.vehicles[plate].rotation = GetEntityRotation(playerPed, 2)
    end

    self.generatePlate = function()
        local plate = ""
        for i = 1, 2 do
            plate = plate .. math.random(0, 9)
        end
        for i = 1, 3 do
            plate = plate .. string.char(math.random(65, 90))
        end
        for i = 1, 3 do
            plate = plate .. math.random(0, 9)
        end
        return plate
    end

    self.giveVehicleKey = function(target, model, plate, makeName, displayName)
        if exports.ox_inventory:CanCarryItem(target, "vehiclekey", 1) then
            local label = "Chiave " .. plate
            local description = "Appartenente al veicolo "
            if makeName ~= "NULL" then
                description = description .. makeName .. " "
            end
            description = description .. displayName
            exports.ox_inventory:AddItem(target, "vehiclekey", 1, { 
                label = label,
                description = description,
                plate = plate,
                model = model,
            })
            return true
        end
        return false
    end

    self.giveVehicleCommand = function(source, args, rawCommand)
        if not exports.ox_inventory:CanCarryItem(source, "vehiclekey", 1) then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Non hai abbastanza spazio nell'inventario",
                type = "error"
            })
        end
        local target = (string.lower(args[1]) == "me" and source ~= 0) and source or tonumber(args[1])
        local identifier
        if target then
            identifier = GetPlayerIdentifierByType(target, "steam")
        elseif not target and exports.jobs:doesJobExist(args[1]) then
            identifier = args[1]
        end
        if not identifier then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Giocatore o lavoro non trovato",
                type = "error"
            })
        end 
        local model = args[2]
        if not model then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Modello veicolo non specificato",
                type = "error"
            })
        end
        local properties, makeName, displayName = VEHICLES_CL.getVehicleDefaultProperties(source, { model })
        if not properties then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Modello veicolo non valido",
                type = "error"
            })
        end
        local plate = nil
        while not plate do
            local generatedPlate = self.generatePlate()
            if not self.vehicles[generatedPlate] then
                plate = generatedPlate
            end
        end
        properties.plate = plate
        local playerPed = GetPlayerPed(source)
        self.vehicles[plate] = {
            owner = identifier,
            coords = vector4(GetEntityCoords(playerPed), GetEntityHeading(playerPed)),
            rotation = GetEntityRotation(playerPed, 2),
            properties = properties,
            meters = 0
        }
        if GetResourceState("meters") == "started" then
            exports.meters:initializeVehicle(plate, self.vehicles[plate].meters)
        end
        exports.oxmysql:insert("INSERT INTO vehicles (plate, owner, coords, rotation, properties, meters) VALUES (?, ?, ?, ?, ?, ?)", {
            plate,
            self.vehicles[plate].owner,
            json.encode(self.vehicles[plate].coords),
            json.encode(self.vehicles[plate].rotation),
            json.encode(self.vehicles[plate].properties),
            self.vehicles[plate].meters
        })
        TriggerClientEvent("ox_lib:notify", source, {
            title = "Veicolo consegnato",
            type = "success"
        })
        if not self.giveVehicleKey(source, self.vehicles[plate].properties.model, plate, makeName, displayName) then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Non hai abbastanza spazio nell'inventario",
                type = "error"
            })
        end
    end

    self.giveVehicleKeyCommand = function(source, args, rawCommand)
        local target = (string.lower(args[1]) == "me" and source ~= 0) and source or tonumber(args[1])
        local plate = args[2]
        if not target then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Giocatore non trovato",
                type = "error"
            })
        end
        if not plate then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Targa veicolo non specificata",
                type = "error"
            })
        end
        plate = string.upper(plate)
        if not self.vehicles[plate] then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Veicolo non trovato",
                type = "error"
            })
        end
        local properties, makeName, displayName = VEHICLES_CL.getVehicleDefaultProperties(source, { self.vehicles[plate].properties.model })
        if not properties then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Modello veicolo non valido",
                type = "error"
            })
        end
        if not self.giveVehicleKey(target, self.vehicles[plate].properties.model, plate, makeName, displayName) then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Non ha abbastanza spazio nell'inventario",
                type = "error"
            })
        end
    end

    self.gotoVehicleCommand = function(source, args, rawCommand)
        local plate = args[1]
        if not plate or not self.vehicles[plate] then
            return TriggerClientEvent("ox_lib:notify", source, {
                title = "Nessun veicolo trovato con questa targa",
                type = "error"
            })
        end
        local playerPed = GetPlayerPed(source)
        SetEntityCoords(playerPed, self.vehicles[plate].coords.x, self.vehicles[plate].coords.y, self.vehicles[plate].coords.z)
        SetEntityHeading(playerPed, self.vehicles[plate].coords.w)
    end

    self.spawnLoop = function()
        CreateThread(function()
            while true do
                local plates = {}
                local nearests = {}
                local players = GetPlayers()
                for i = 1, #players do
                    local playerPed = GetPlayerPed(players[i])
                    if playerPed ~= 0 then
                        local coords = GetEntityCoords(playerPed)
                        for plate, data in pairs(self.vehicles) do
                            if #(coords - vector3(data.coords.x, data.coords.y, data.coords.z)) <= 256.0 then
                                if not lib.table.contains(plates, plate) then
                                    table.insert(plates, plate)
                                    nearests[plate] = players[i]
                                end
                            end
                        end
                    end
                end
                for plate, data in pairs(self.vehicles) do
                    if data.entity and DoesEntityExist(data.entity) then -- Se è nel limbo non viene presa in considerazione
                        self.vehicles[plate].coords = vector4(GetEntityCoords(data.entity), GetEntityHeading(data.entity))
                        self.vehicles[plate].rotation = GetEntityRotation(data.entity, 2)
                        if GetGameTimer() - data.lastSave > self.saveTimer then
                            local target = tonumber(nearests[plate])
                            if target then
                                VEHICLES_CL._saveVehiclePropertiesFromNetworkId(target, { NetworkGetNetworkIdFromEntity(data.entity) })
                                self.vehicles[plate].lastSaveVehicleProperties = GetGameTimer()
                            end
                        end
                    end
                    if lib.table.contains(plates, plate) then
                        if not data.entity then
                            -- CreateThread(function()
                                -- print("Spawning vehicle", plate)
                                self.vehicles[plate].entity = true -- Limbo
                                local entity = CreateVehicle(data.properties.model, data.coords.x, data.coords.y, data.coords.z, data.coords.w, true, false)
                                local timeout = 0
                                while not DoesEntityExist(entity) and timeout < 10000 do
                                    Wait(100)
                                    timeout = timeout + 100
                                end
                                if DoesEntityExist(entity) then
                                    -- print("Vehicle spawned", plate)
                                    lib.setVehicleProperties(entity, data.properties)
                                    SetEntityCoords(entity, data.coords.x, data.coords.y, data.coords.z)
                                    SetEntityRotation(entity, data.rotation.x, data.rotation.y, data.rotation.z, 2)
                                    self.vehicles[plate].entity = entity
                                    self.vehicles[plate].lastCoords = data.coords
                                    self.vehicles[plate].lastSave = GetGameTimer()
                                    self.vehicles[plate].lastSaveVehicleProperties = GetGameTimer()
                                else
                                    -- Qua entra in un limbo dove non viene più presa in considerazione
                                    -- print("Vehicle failed to spawn", plate)
                                end
                            -- end)
                        else
                            if DoesEntityExist(data.entity) then
                                local coords = vector3(data.coords.x, data.coords.y, data.coords.z)
                                local lastCoords = vector3(data.lastCoords.x, data.lastCoords.y, data.lastCoords.z)
                                if GetGameTimer() - data.lastSave > self.saveTimer and #(coords - lastCoords) > 0 then
                                    -- print("Saving vehicle", plate)
                                    MySQL.prepare("UPDATE vehicles SET coords = ?, rotation = ?, properties = ?, meters = ? WHERE plate = ?", {
                                        json.encode(data.coords), 
                                        json.encode(data.rotation), 
                                        json.encode(data.properties), 
                                        data.meters,
                                        plate
                                    })
                                    self.vehicles[plate].lastCoords = data.coords
                                    self.vehicles[plate].lastSave = GetGameTimer()
                                end
                            elseif data.entity ~= true then -- Se è nel limbo non viene presa in considerazione
                                self.vehicles[plate].entity = nil
                            end
                        end
                    else
                        if data.entity and data.entity ~= true then -- Se è nel limbo non viene presa in considerazione
                            -- print("Despawning and saving vehicle", plate)
                            MySQL.prepare("UPDATE vehicles SET coords = ?, rotation = ?, properties = ?, meters = ? WHERE plate = ?", {
                                json.encode(data.coords), 
                                json.encode(data.rotation), 
                                json.encode(data.properties), 
                                data.meters,
                                plate
                            })
                            if DoesEntityExist(data.entity) then
                                DeleteEntity(data.entity)
                            end
                            self.vehicles[plate].entity = nil
                        end
                    end
                end
                Wait(1000)
            end
        end)
    end

    CreateThread(function()
        while not exports.oxmysql:isReady() do 
            Wait(0) 
        end
        local vehicles = exports.oxmysql:fetchSync("SELECT * FROM vehicles") or {}
        for i = 1, #vehicles do
            self.vehicles[vehicles[i].plate] = {
                owner = vehicles[i].owner,
                coords = json.decode(vehicles[i].coords),
                rotation = json.decode(vehicles[i].rotation),
                properties = json.decode(vehicles[i].properties),
                meters = vehicles[i].meters
            }
            if GetResourceState("meters") == "started" then
                exports.meters:initializeVehicle(vehicles[i].plate, vehicles[i].meters)
            end
        end
        local existingVehicles = GetAllVehicles()
        for i = 1, #existingVehicles do
            local plate = GetVehicleNumberPlateText(existingVehicles[i])
            if self.vehicles[plate] then
                -- print("Loading vehicle already existing", plate)
                self.vehicles[plate].coords = vector4(GetEntityCoords(existingVehicles[i]), GetEntityHeading(existingVehicles[i]))
                self.vehicles[plate].rotation = GetEntityRotation(existingVehicles[i], 2)
                self.vehicles[plate].entity = existingVehicles[i]
                self.vehicles[plate].lastCoords = vector4(GetEntityCoords(existingVehicles[i]), GetEntityHeading(existingVehicles[i]))
                self.vehicles[plate].lastSave = GetGameTimer()
            end
        end
        self.spawnLoop()
    end)

    return self
end

VEHICLES = CreateClass()
VEHICLES_SV.setVehicleProperties = VEHICLES.setVehicleProperties
VEHICLES_SV.getMyVehicles = VEHICLES.getMyVehicles
VEHICLES_SV.getJobsVehicles = VEHICLES.getJobsVehicles

RegisterCommand("resetvehicle", VEHICLES.resetVehicleCommand, true)
RegisterCommand("givevehicle", VEHICLES.giveVehicleCommand, true)
RegisterCommand("gotovehicle", VEHICLES.gotoVehicleCommand, true)
RegisterCommand("givevehiclekey", VEHICLES.giveVehicleKeyCommand, true)

exports("hasKey", VEHICLES.hasKey)
exports("addKey", VEHICLES.addKey)
exports("removeKey", VEHICLES.removeKey)
exports("setVehicleMeters", VEHICLES.setVehicleMeters)
exports("getVehicles", VEHICLES.getVehicles)