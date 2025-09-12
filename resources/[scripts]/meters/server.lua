TunnelV2 = module("lib/TunnelV2")
METERS_SV = {}
TunnelV2.bindInterface("METERS_SV", METERS_SV)
METERS_CL = TunnelV2.getInterface("METERS_CL")

local function CreateClass()
    local self = {}

    self.ownedVehicles = {}
    self.localVehicles = {}

    self.initializeVehicle = function(plate, meters)
        if not self.ownedVehicles[plate] then
            self.ownedVehicles[plate] = meters
            METERS_CL._update(-1, { self.ownedVehicles, self.localVehicles })
        end
    end

    self.update = function(netId, plate, distance, isVehicleOwned)
        local src = source
        local playerPed = GetPlayerPed(src)
        local vehicle = NetworkGetEntityFromNetworkId(netId)
        
        if GetPedInVehicleSeat(vehicle, -1) ~= playerPed then
            return
        end

        if isVehicleOwned then
            if not self.ownedVehicles[plate] then
                self.ownedVehicles[plate] = 0
            else
                self.ownedVehicles[plate] = self.ownedVehicles[plate] + distance
            end

            METERS_CL._update(-1, { self.ownedVehicles, self.localVehicles })

            if GetResourceState("vehicles") == "started" then
                exports.vehicles:setVehicleMeters(plate, self.ownedVehicles[plate])
            end

        else
            if not self.localVehicles[netId] then
                self.localVehicles[netId] = 0
            else
                self.localVehicles[netId] = self.localVehicles[netId] + distance
            end

            METERS_CL._update(-1, { self.ownedVehicles, self.localVehicles })
        end
    end

    self.requestUpdate = function()
        local src = source
        METERS_CL._update(src, { self.ownedVehicles, self.localVehicles })
    end

    self.init = function()
        if GetResourceState("vehicles") == "started" then
            local vehicles = exports.vehicles:getVehicles()
            for plate, data in pairs(vehicles) do
                if not self.ownedVehicles[plate] then
                    self.ownedVehicles[plate] = data.meters
                end
            end
        end
    end

    self.init()

    return self
end

METERS = CreateClass()
METERS_SV.update = METERS.update
METERS_SV.requestUpdate = METERS.requestUpdate

exports("initializeVehicle", METERS.initializeVehicle)