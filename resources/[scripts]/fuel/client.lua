TunnelV2 = module("lib/TunnelV2")
FUEL_CL = {}
TunnelV2.bindInterface("FUEL_CL", FUEL_CL)
FUEL_SV = TunnelV2.getInterface("FUEL_SV")

local function CreateClass()
    local self = {}

    self.inAction = false

    self.refuelVehicleWithTank = function(vehicle)
        local item = exports.ox_inventory:Search("slots", "fueltank")
        if vehicle and DoesEntityExist(vehicle) and not self.inAction and item and item[1] then
            local currentFuel = GetVehicleFuelLevel(vehicle)
            if currentFuel >= 100 then
                return TriggerEvent("ox_lib:notify", {
                    title = "Il veicolo è già rifornito al massimo",
                    type = "error"
                })
            end
            self.inAction = true
            if NetworkGetEntityIsNetworked(vehicle) then
                Entity(vehicle).state.fueling = true
                FUEL_SV._setFueling(NetworkGetNetworkIdFromEntity(vehicle), true)
            end
            local amountOfFuelAvailable = item[1].metadata.durability
            local duration = math.min(amountOfFuelAvailable, 100 - currentFuel) / cfg["Fuel"].Speed.step * cfg["Fuel"].Speed.time
            local timer = GetGameTimer() + duration
            TaskTurnPedToFaceEntity(cache.ped, vehicle, 1000)
            Wait(1000)
            lib.progressCircle({
                duration = duration,
                label = "Rifornendo Veicolo...",
                position = "bottom",
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                    car = true,
                    combat = true,
                },
                anim = {
                    dict = "timetable@gardener@filling_can",
                    clip = "gar_ig_5_filling_can",
                    flag = 1
                },
            })
            local fuelToAdd = (duration - (timer - GetGameTimer())) * (math.min(amountOfFuelAvailable, 100 - currentFuel)) / duration
            local fuelToSet = currentFuel + fuelToAdd + 0.0
            if fuelToSet > 100 then
                fuelToSet = 100.0
            end
            local canUse = FUEL_SV.useTankFuel(item[1], fuelToAdd)
            if canUse then
                if #(GetEntityCoords(cache.ped) - GetEntityCoords(vehicle)) <= 121 then
                    SetVehicleFuelLevel(vehicle, fuelToSet)
                    if NetworkGetEntityIsNetworked(vehicle) then
                        FUEL_SV._setFuel(NetworkGetNetworkIdFromEntity(vehicle), fuelToSet)
                    end
                    TriggerEvent("ox_lib:notify", {
                        title = "Hai rifornito il veicolo di " .. math.ceil(fuelToAdd) .. "L",
                        type = "success"
                    })
                end
            else
                TriggerEvent("ox_lib:notify", {
                    title = "Si è verificato un errore con la tanica.",
                    type = "error"
                })
            end
            self.inAction = false
            if NetworkGetEntityIsNetworked(vehicle) then
                Entity(vehicle).state.fueling = false
                FUEL_SV._setFueling(NetworkGetNetworkIdFromEntity(vehicle), false)
            end
        end
    end

    self.refuelVehicle = function(coords)
        local vehicle = GetVehiclePedIsIn(cache.ped, true)
        local isVehicleTermic = not GetIsVehicleElectric(GetEntityModel(vehicle))
        if vehicle and DoesEntityExist(vehicle) and #(coords - GetEntityCoords(vehicle)) <= 5.0 and not self.inAction then
            local currentFuel = GetVehicleFuelLevel(vehicle)
            if currentFuel >= 100 then
                return TriggerEvent("ox_lib:notify", {
                    title = isVehicleTermic and "Il veicolo è già rifornito al massimo" or "Il veicolo è già ricaricato al massimo",
                    type = "error"
                })
            end 
            self.inAction = true
            if NetworkGetEntityIsNetworked(vehicle) then
                Entity(vehicle).state.fueling = true
                FUEL_SV._setFueling(NetworkGetNetworkIdFromEntity(vehicle), true)
            end
            local duration = (100 - currentFuel) / cfg["Fuel"].Speed.step * cfg["Fuel"].Speed.time
            if not isVehicleTermic then
                duration = duration * 10
            end
            local timer = GetGameTimer() + duration
            TaskTurnPedToFaceEntity(cache.ped, vehicle, 1000)
            Wait(1000)
            lib.progressCircle({
                duration = duration,
                label = isVehicleTermic and "Rifornendo Veicolo..." or "Ricaricando Veicolo...",
                position = "bottom",
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                    car = true,
                    combat = true,
                },
                anim = {
                    dict = "timetable@gardener@filling_can", 
                    clip = "gar_ig_5_filling_can",
                    flag = 1
                },
            })
            local fuelToAdd = (duration - (timer - GetGameTimer())) * (100 - currentFuel) / duration
            local fuelToSet = currentFuel + fuelToAdd + 0.0
            if fuelToSet > 100 then
                fuelToSet = 100.0
            end
            local canPay = FUEL_SV.payFuel(coords, fuelToAdd, isVehicleTermic)
            if canPay then
                if #(coords - GetEntityCoords(vehicle)) <= 5.0 then
                    SetVehicleFuelLevel(vehicle, fuelToSet)
                    if NetworkGetEntityIsNetworked(vehicle) then
                        FUEL_SV._setFuel(NetworkGetNetworkIdFromEntity(vehicle), fuelToSet)
                    end
                    TriggerEvent("ox_lib:notify", {
                        title = isVehicleTermic and "Hai rifornito il veicolo di " .. math.ceil(fuelToAdd) .. "L per " .. math.ceil(fuelToAdd) * cfg["Fuel"].Price .. "$." or "Hai ricaricato il veicolo di " .. math.ceil(fuelToAdd) .. "kWh per " .. math.ceil(fuelToAdd) .. "$.",
                        type = "success"
                    })
                end
            else
                TriggerEvent("ox_lib:notify", {
                    title = isVehicleTermic and "Non hai abbastanza soldi per rifornire il veicolo." or "Non hai abbastanza soldi per ricaricare il veicolo.",
                    type = "error"
                })
            end
            self.inAction = false
            if NetworkGetEntityIsNetworked(vehicle) then
                Entity(vehicle).state.fueling = false
                FUEL_SV._setFueling(NetworkGetNetworkIdFromEntity(vehicle), false)
            end
        end
    end

    self.init = function()
        print("Inizializzazione")
        exports.ox_target:addModel(cfg["Fuel"].ElectricCharges.model, {
			{
				icon = "fas fa-bolt-lightning",
				label = "Ricarica Veicolo",
                name = "Fuel",
                distance = 3.0,
                canInteract = function(entity)
                    local vehicle = GetVehiclePedIsIn(cache.ped, true)
                    local isVehicleTermic = not GetIsVehicleElectric(GetEntityModel(vehicle))
                    return vehicle and DoesEntityExist(vehicle) and #(GetEntityCoords(entity) - GetEntityCoords(vehicle)) <= 5.0 and not self.inAction and IsPedOnFoot(cache.ped) and not Entity(vehicle).state.fueling and not isVehicleTermic
				end,
				onSelect = function(data)
                    self.refuelVehicle(GetEntityCoords(data.entity))
                end
            },
        })
        exports.ox_target:addModel(cfg["Fuel"].PumpModels, {
			{
				icon = "fas fa-gas-pump",
				label = "Rifornisci Veicolo",
                name = "Fuel",
                distance = 3.0,
                canInteract = function(entity)
                    local vehicle = GetVehiclePedIsIn(cache.ped, true)
                    local isVehicleTermic = not GetIsVehicleElectric(GetEntityModel(vehicle))
                    return vehicle and DoesEntityExist(vehicle) and #(GetEntityCoords(entity) - GetEntityCoords(vehicle)) <= 5.0 and not self.inAction and IsPedOnFoot(cache.ped) and not Entity(vehicle).state.fueling and isVehicleTermic
				end,
				onSelect = function(data)
                    self.refuelVehicle(GetEntityCoords(data.entity))
                end
            },
            {
                icon = "fas fa-hand-holding-dollar",
                label = "Compra Tanica",
                name = "Fuel",
                distance = 3.0,
                canInteract = function(entity)
                    return IsPedOnFoot(cache.ped) and not self.inAction and GetEntityModel(entity) ~= cfg["Fuel"].ElectricCharges.model
                end,
                onSelect = function(data)
                    if lib.alertDialog({
                        header = "ATTENZIONE",
                        content = "Sei sicuro di voler comprare una tanica per " .. (cfg["Fuel"].Price * 100) + cfg["Fuel"].TankDifference .. "$?",
                        centered = true,
                        cancel = true
                    }) == "confirm" then
                        FUEL_SV._buyTank()
                    end
                end
            }
        })
        exports.ox_target:addGlobalVehicle({
            icon = 'fas fa-gas-pump',
            label = "Rifornisci Veicolo",
            name = "Fuel",
            distance = 3.0,
            canInteract = function(entity)
                return IsPedOnFoot(cache.ped) and not self.inAction and not GetIsVehicleElectric(GetEntityModel(entity)) and not Entity(entity).state.fueling and exports.ox_inventory:Search("count", "fueltank") > 0
            end,
            onSelect = function(data)
                self.refuelVehicleWithTank(data.entity)
            end
        })
        SetFuelConsumptionState(true)
        SetFuelConsumptionRateMultiplier(cfg["Fuel"].ConsumptionRateMultiplier)
    end

    self.electricChargesBlips = {}
    self.electricCharges = {}

    self.removeElectricCharges = function()
        for i = 1, #self.electricChargesBlips do
            if self.electricChargesBlips[i] and DoesBlipExist(self.electricChargesBlips[i]) then
                RemoveBlip(self.electricChargesBlips[i])
            end
        end
        self.electricChargesBlips = {}
        for i = 1, #self.electricCharges do
            if self.electricCharges[i] and DoesEntityExist(self.electricCharges[i]) then
                SetEntityAsMissionEntity(self.electricCharges[i], false, true)
                DeleteEntity(self.electricCharges[i])
            end
        end
        self.electricCharges = {}
    end

    self.addElectricCharges = function()
        self.removeElectricCharges()
        for i = 1, #cfg["Fuel"].ElectricCharges.list do
            local blip = AddBlipForCoord(cfg["Fuel"].ElectricCharges.list[i])
            SetBlipSprite(blip, 354)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 1.0)
            SetBlipColour(blip, 74)
            SetBlipAsShortRange(blip, true)
            SetBlipCategory(blip, 16)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Electric Charger")
            EndTextCommandSetBlipName(blip)
            table.insert(self.electricChargesBlips, blip)

            lib.requestModel(cfg["Fuel"].ElectricCharges.model)
            local obj = CreateObject(cfg["Fuel"].ElectricCharges.model, cfg["Fuel"].ElectricCharges.list[i].x, cfg["Fuel"].ElectricCharges.list[i].y, cfg["Fuel"].ElectricCharges.list[i].z - 1.0, false, false, false)
            while not DoesEntityExist(obj) do
                Wait(0)
            end
            table.insert(self.electricCharges, obj)
            SetModelAsNoLongerNeeded(cfg["Fuel"].ElectricCharges.model)
            SetEntityHeading(obj, cfg["Fuel"].ElectricCharges.list[i].w + 180.0)
        end
    end

    self.setFuel = function(netId, fuelToSet)
        if NetworkDoesNetworkIdExist(netId) then
            local vehicle = NetworkGetEntityFromNetworkId(netId)
            if vehicle and DoesEntityExist(vehicle) then
                SetVehicleFuelLevel(vehicle, fuelToSet)
            end
        end
    end

    self.loop = function()
        CreateThread(function()
            while true do
                local vehicle = GetVehiclePedIsIn(cache.ped, false)
                if vehicle and DoesEntityExist(vehicle) and GetPedInVehicleSeat(vehicle, -1) == cache.ped and NetworkGetEntityIsNetworked(vehicle) and not Entity(vehicle).state.fueling then
                    local isVehicleTermic = not GetIsVehicleElectric(GetEntityModel(vehicle))
                    if not isVehicleTermic then
                        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fPetrolConsumptionRate", 1.0)
                    end
                    FUEL_SV._setFuel(NetworkGetNetworkIdFromEntity(vehicle), GetVehicleFuelLevel(vehicle))
                end
                Wait(1000)
            end
        end)
    end

    self.onConfigRefresh = function()
        self.addElectricCharges()
        self.init()
        self.loop() 
    end

    self.onResourceStop = function(resourceName)
        if resourceName ~= GetCurrentResourceName() then
            return
        end
        self.removeElectricCharges()
    end

    return self
end

FUEL = CreateClass()
FUEL_CL.setFuel = FUEL.setFuel

LoadConfigurationFile({ "Fuel" }, FUEL.onConfigRefresh)
AddEventHandler("onResourceStop", FUEL.onResourceStop)