TunnelV2 = module("lib/TunnelV2")
VEHICLES_CL = {}
TunnelV2.bindInterface("VEHICLES_CL", VEHICLES_CL)
VEHICLES_SV = TunnelV2.getInterface("VEHICLES_SV")

local function CreateClass()
    local self = {}

    self.radio = {
        disabled = GetResourceKvpString("radioDisabled") == "true",
        musicOnly = GetResourceKvpString("radioMusicOnly") == "true",
        stations = {}
    }

    local stations = GetNumUnlockedRadioStations()
    for i = 0, stations do
        self.radio.stations[i] = GetRadioStationName(i)
    end

    self.saveVehicleProperties = function(vehicle)
        VEHICLES_SV._setVehicleProperties(lib.getVehicleProperties(vehicle))
    end

    self.getVehicleDefaultProperties = function(model)
        if IsModelInCdimage(model) and IsModelAVehicle(model) then
            if type(model) == "string" then
                model = GetHashKey(model)
            end
            lib.requestModel(model)
            local vehicle = CreateVehicle(model, 0.0, 0.0, 0.0, 0.0, false, false)
            SetModelAsNoLongerNeeded(model)
            local properties = lib.getVehicleProperties(vehicle)
            DeleteEntity(vehicle)
            return properties, GetLabelText(GetMakeNameFromVehicleModel(properties.model)), GetLabelText(GetDisplayNameFromVehicleModel(properties.model))
        end
        return false
    end

    self.vehiclesCommand = function(jobsVehicles)
        local vehicles = jobsVehicles and VEHICLES_SV.getJobsVehicles() or VEHICLES_SV.getMyVehicles()
        if not vehicles then
            return TriggerEvent("ox_lib:notify", {
                title = "Nessun veicolo trovato",
                type = "error"
            })
        end
        local options = {}
        local temp = {}
        for plate, data in pairs(vehicles) do
            local distance = lib.getFormattedDistanceLabel(GetEntityCoords(cache.ped), vector3(data.coords.x, data.coords.y, data.coords.z))
            table.insert(temp, { plate = plate, data = data, distance = distance })
        end
        for i = 1, #temp do
            local plate = temp[i].plate
            local data = temp[i].data
            local distance = temp[i].distance
            local streetName, crossingRoad = GetStreetNameAtCoord(data.coords.x, data.coords.y, data.coords.z)
            streetName = GetStreetNameFromHashKey(streetName)
            crossingRoad = GetStreetNameFromHashKey(crossingRoad)
            if crossingRoad ~= "" then
                streetName = streetName .. ", " .. crossingRoad
            end
            local title = GetLabelText(GetMakeNameFromVehicleModel(data.properties.model))
            if title == "NULL" then
                title = ""
            end
            title = title .. " " .. GetLabelText(GetDisplayNameFromVehicleModel(data.properties.model)) .. " (" .. distance .. ")"
            local description = plate .. "\n" .. streetName
            if jobsVehicles then
                description = exports.jobs:getJobLabel(data.owner) .. "\n\n" .. description
            end
            table.insert(options, {
                title = title,
                description = description,
                onSelect = function()
                    SetNewWaypoint(data.coords.x, data.coords.y)
                    TriggerEvent("ox_lib:notify", {
                        title = "Posizione impostata",
                        type = "success"
                    })
                end
            })
        end
        table.sort(options, function(a, b)
            -- togli spazi iniziali e confronta in minuscolo
            local titleA = a.title:gsub("^%s+", ""):lower()
            local titleB = b.title:gsub("^%s+", ""):lower()
            return titleA < titleB
        end)
        lib.registerContext({
            id = "vehiclesCommand",
            title = "Elenco Veicoli " .. (jobsVehicles and "Lavorativi" or "Posseduti"),
            options = options
        })
        lib.showContext("vehiclesCommand")
    end

    self.toggleRadioCommand = function(source, args, rawCommand)
        self.radio.disabled = not self.radio.disabled
        SetResourceKvp("radioDisabled", self.radio.disabled and "true" or "false")
        if self.radio.disabled and cache.vehicle  then
            SetVehRadioStation(cache.vehicle, "OFF")
        end
        TriggerEvent("ox_lib:notify", {
            title = self.radio.disabled and "Radio disattivata" or "Radio attivata",
            type = "success"
        })
    end

    self.musicOnlyCommand = function(source, args, rawCommand)
        self.radio.musicOnly = not self.radio.musicOnly
        SetResourceKvp("radioMusicOnly", self.radio.musicOnly and "true" or "false")
        for i = 0, #self.radio.stations do
            SetRadioStationMusicOnly(self.radio.stations[i], self.radio.musicOnly)
        end
        TriggerEvent("ox_lib:notify", {
            title = self.radio.musicOnly and "Solo musica attivato" or "Solo musica disattivato",
            type = "success"
        })
    end

    -- self.registerManageVehicleMenu = function(vehicle)
    --     local items = {
    --         {
    --             label = "Porta 1",
    --             icon = "lock",
    --         },
    --         {
    --             label = "Porta 2",
    --             icon = "radio",
    --         }
    --     }
    --     lib.registerRadial({
    --         id = "manageVehicleMenu",
    --         items = items
    --     })
    -- end

    self.registerVehiclesMenu = function(vehicle)
        local items = {
            {
                label = "Elenco Posseduti",
                icon = "list",
                onSelect = function()
                    self.vehiclesCommand()
                end
            },
            {
                label = "Elenco Lavorativi",
                icon = "briefcase",
                onSelect = function()
                    self.vehiclesCommand(true)
                end
            },
            {
                label = "Impostazioni Radio",
                icon = "radio",
                menu = "radioMenu"
            }
        }
        -- if vehicle then
        --     self.registerManageVehicleMenu(vehicle)
        --     table.insert(items, {
        --         label = "Gestione Veicolo",
        --         icon = "gears",
        --         menu = "manageVehicleMenu"
        --     })
        -- end
        lib.registerRadial({
            id = "vehiclesMenu",
            items = items
        })
        
    end
    self.registerVehiclesMenu(cache.vehicle)

    self.onVehicleCache = function(value)
        if cache.vehicle and DoesEntityExist(cache.vehicle) then
            self.saveVehicleProperties(cache.vehicle)
            self.registerVehiclesMenu()
        end
        if value and DoesEntityExist(value) then
            if self.radio.disabled then
                SetVehRadioStation(value, "OFF")
            end
            for i = 0, #self.radio.stations do
                SetRadioStationMusicOnly(self.radio.stations[i], self.radio.musicOnly)
            end
            SetVehicleRadioLoud(value, true)
            self.saveVehicleProperties(value)
            self.registerVehiclesMenu(value)
        end
    end

    self.saveVehiclePropertiesFromNetworkId = function(netId)
        if not NetworkDoesEntityExistWithNetworkId(netId) then
            return
        end
        local vehicle = NetworkGetEntityFromNetworkId(netId)
        if DoesEntityExist(vehicle) then
            self.saveVehicleProperties(vehicle)
        end
    end

    self.setVehicleProperties = function(netId, properties)
        if not NetworkDoesEntityExistWithNetworkId(netId) then
            return
        end
        local vehicle = NetworkGetEntityFromNetworkId(netId)
        if DoesEntityExist(vehicle) then
            lib.setVehicleProperties(vehicle, properties)
        end
    end

    self.vehiclekey = function(data, slot)
        if not slot.metadata or not slot.metadata.model or not slot.metadata.plate then
            return
        end
        local vehicles = lib.getNearbyVehicles(GetEntityCoords(cache.ped), 20.0, true)
        for i = 1, #vehicles do
            local vehicle = vehicles[i].vehicle
            local model = GetEntityModel(vehicle)
            local plate = GetVehicleNumberPlateText(vehicle)
            if model == slot.metadata.model and plate == slot.metadata.plate then
                local anim = { dict = "anim@mp_player_intmenu@key_fob@", name = "fob_click" }
                lib.requestAnimDict(anim.dict)
                TaskPlayAnim(cache.ped, anim.dict, anim.name, 3.0, 3.0, 1000, 49, 0, false, false, false)
                RemoveAnimDict(anim.dict)
                local isClosed = GetVehicleDoorLockStatus(vehicle) == 1
                CreateThread(function()
                    for i = 1, 2 do
                        Wait(200)
                        SetVehicleLights(vehicle, 2)
                        Wait(200)
                        SetVehicleLights(vehicle, 0)
                    end
                end)
                SetVehicleDoorsLocked(vehicle, isClosed and 2 or 1)
                if isClosed then
                    for i = 0, 7 do
                        SetVehicleDoorShut(vehicle, i, false)
                    end
                    for i = 0, 7 do
                        if IsVehicleWindowIntact(vehicle, i) then
                            RollUpWindow(vehicle, i)
                        end
                    end
                end
                TriggerEvent("ox_lib:notify", {
                    title = isClosed and "Veicolo chiuso" or "Veicolo aperto",
                    icon = isClosed and "lock" or "unlock",
                    type = "success"
                })
                self.saveVehicleProperties(vehicle)
                break
            end
        end
    end

    return self
end

VEHICLES = CreateClass()
VEHICLES_CL.getVehicleDefaultProperties = VEHICLES.getVehicleDefaultProperties
VEHICLES_CL.saveVehiclePropertiesFromNetworkId = VEHICLES.saveVehiclePropertiesFromNetworkId
VEHICLES_CL.setVehicleProperties = VEHICLES.setVehicleProperties

lib.onCache("vehicle", VEHICLES.onVehicleCache)

RegisterCommand("toggleradio", VEHICLES.toggleRadioCommand)
RegisterCommand("musiconly", VEHICLES.musicOnlyCommand)

exports("vehiclekey", VEHICLES.vehiclekey)

lib.registerRadial({
    id = "radioMenu",
    items = {
        {
            label = "Attiva/Disattiva",
            icon = "volume-off",
            onSelect = VEHICLES.toggleRadioCommand
        },
        {
            label = "Solo Musica",
            icon = "music",
            onSelect = VEHICLES.musicOnlyCommand
        }
    }
})

lib.addRadialItem({
    {
        id = "vehicles",
        label = "Veicoli",
        icon = "car",
        menu = "vehiclesMenu"
    },
})