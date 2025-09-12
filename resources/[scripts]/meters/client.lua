TunnelV2 = module("lib/TunnelV2")
METERS_CL = {}
TunnelV2.bindInterface("METERS_CL", METERS_CL)
METERS_SV = TunnelV2.getInterface("METERS_SV")

local function CreateClass()
    local self = {}

    self.ownedVehicles = {}
    self.localVehicles = {}

    self.update = function(ownedVehicles, localVehicles)
        self.ownedVehicles = ownedVehicles
        self.localVehicles = localVehicles
    end

    self.dist = function(a, b)
        local rx = a.x - b.x
        local ry = a.y - b.y
        local rz = a.z - b.z
        return math.sqrt(rx * rx + ry * ry + rz * rz)
    end

    self.getVehicleMeters = function(vehicle)
        if not vehicle or not DoesEntityExist(vehicle) or not NetworkGetEntityIsNetworked(vehicle) then
            return 0
        end
        local netId = NetworkGetNetworkIdFromEntity(vehicle)
        local plate = GetVehicleNumberPlateText(vehicle)
        return self.ownedVehicles[plate] or self.localVehicles[netId] or 0
    end

    self.updateVehicleLoop = function()
        CreateThread(function()
            local oldCoords = nil
            while true do
                local vehicle = GetVehiclePedIsIn(cache.ped, true)
                if vehicle and DoesEntityExist(vehicle) and GetPedInVehicleSeat(vehicle, -1) == cache.ped and NetworkGetEntityIsNetworked(vehicle) then
                    local netId = NetworkGetNetworkIdFromEntity(vehicle)
                    local vehicleCoords = GetEntityCoords(vehicle)
                    local plate = GetVehicleNumberPlateText(vehicle)
                    local isVehicleOwned = self.ownedVehicles[plate] ~= nil
                    if isVehicleOwned then
                        if oldCoords and oldCoords ~= vehicleCoords then
                            local distance = math.round(self.dist(oldCoords, vehicleCoords))
                            METERS_SV._update(netId, plate, distance, isVehicleOwned)
                        end
                    else
                        if not self.localVehicles[netId] then
                            -- Fare qualcosa di randomico e non 0
                            METERS_SV._update(netId, plate, 0, isVehicleOwned)
                        end
                        if oldCoords and oldCoords ~= vehicleCoords then
                            local distance = math.round(self.dist(oldCoords, vehicleCoords))
                            METERS_SV._update(netId, plate, distance, isVehicleOwned)
                        end
                    end
                    oldCoords = vehicleCoords
                else
                    oldCoords = nil
                end
                Wait(1000)
            end
        end)
    end

    self.init = function()
        print("Inizializzazione...")
        self.updateVehicleLoop()
        METERS_SV._requestUpdate()
    end

    self.init()

    return self
end

METERS = CreateClass()
METERS_CL.update = METERS.update

exports("getVehicleMeters", METERS.getVehicleMeters)

-- local function MetersToFeet(meters)
--     return meters / 0.3048
-- end

-- local function Dist(a, b)
--     local rx = a.x - b.x
--     local ry = a.y - b.y
--     local rz = a.z - b.z
--     return math.sqrt(rx * rx + ry * ry + rz * rz)
-- end

-- CreateThread(function()
--     local vehicles = {}
--     local oldCoords = nil
--     while true do
--         local vehicle = GetVehiclePedIsIn(cache.ped, true)
--         if vehicle and DoesEntityExist(vehicle) and GetPedInVehicleSeat(vehicle, -1) == cache.ped then
--             local vehicleCoords = GetEntityCoords(vehicle)
--             local plate = GetVehicleNumberPlateText(vehicle)
--             if not vehicles[plate] then
--                 vehicles[plate] = 0
--             end
--             if oldCoords and oldCoords ~= vehicleCoords then
--                 local distance = math.round(Dist(oldCoords, vehicleCoords))
--                 print(distance)
--                 vehicles[plate] = vehicles[plate] + distance
--             end
--             oldCoords = vehicleCoords

--             local result = nil
--             if ShouldUseMetricMeasurements() then
--                 local km = vehicles[plate] / 1000
--                 result = string.format("%.0fkm", km)
--             else
--                 local mi = vehicles[plate] / 1609.344
--                 result = string.format("%.0fmi", mi)
--             end
--             print("Meters", vehicles[plate])
--             print(plate, result)
--         else
--             oldCoords = nil
--         end
--         Wait(1000)
--     end
-- end)