TunnelV2 = module("lib/TunnelV2")
FUEL_SV = {}
TunnelV2.bindInterface("FUEL_SV", FUEL_SV)
FUEL_CL = TunnelV2.getInterface("FUEL_CL")

local function CreateClass()
    local self = {}

    self.payFuel = function(coords, fuelToAdd, isVehicleTermic)
        local src = source
        local price = math.ceil(fuelToAdd) * (isVehicleTermic and cfg["Fuel"].Price or 1)
        if exports.ox_inventory:Search(src, "count", "money") >= price then
            exports.ox_inventory:RemoveItem(src, "money", price)
        elseif exports.banking:canAfford(src, price) then
            exports.banking:pay(src, price)
        else
            return false
        end
        -- for i = 1, #cfg["Fuel"].Locations do
        --     if #(coords - cfg["Fuel"].Locations[i].Coords) <= cfg["Fuel"].Locations[i].Radius and cfg["Fuel"].Locations[i].Job then
        --         exports["gcl_miscs"]:AddMoneyToSociety(cfg["Fuel"].Locations[i].Job, math.floor(price * cfg["Fuel"].Percentage))
        --         break
        --     end
        -- end
        return true
    end

    self.setFuel = function(netId, fuelToSet)
        local src = source
        local vehicle = NetworkGetEntityFromNetworkId(netId)
        if DoesEntityExist(vehicle) then
            FUEL_CL._setFuel(-1, {netId, fuelToSet})
        end
    end

    self.setFueling = function(netId, bool)
        local vehicle = NetworkGetEntityFromNetworkId(netId)
        if DoesEntityExist(vehicle) then
            Entity(vehicle).state.fueling = bool
        end
    end

    self.buyTank = function()
        local src = source
        local inv = exports.ox_inventory:GetInventory(src)
        local tankWeight = math.ceil(cfg["Fuel"].Weight.Tank + (cfg["Fuel"].Weight.PerLiter * (100.0))) 
        if not exports.ox_inventory:CanCarryItem(src, "fueltank", 1) or (inv.weight + tankWeight) > inv.maxWeight then
            return TriggerClientEvent("ox_lib:notify", src, {
                title = "Non hai abbastanza spazio nell'inventario",
                type = "error"
            })
        end        
        local price = (cfg["Fuel"].Price * 100) + cfg["Fuel"].TankDifference
        if exports.ox_inventory:Search(src, "count", "money") >= price then
            exports.ox_inventory:RemoveItem(src, "money", price)
        elseif exports.banking:canAfford(src, price) then
            exports.banking:pay(src, price)
        else
            return TriggerClientEvent("ox_lib:notify", src, {
                title = "Non hai abbastanza soldi per comprare una tanica",
                type = "error"
            })
        end
        -- local coords = GetEntityCoords(GetPlayerPed(src))
        -- for i = 1, #cfg["Fuel"].Locations do
        --     if #(coords - cfg["Fuel"].Locations[i].Coords) <= cfg["Fuel"].Locations[i].Radius and cfg["Fuel"].Locations[i].Job then
        --         exports["gcl_miscs"]:AddMoneyToSociety(cfg["Fuel"].Locations[i].Job, math.floor(price * cfg["Fuel"].Percentage))
        --         break
        --     end
        -- end
        inv = exports.ox_inventory:GetInventory(src)
        if not exports.ox_inventory:CanCarryItem(src, "fueltank", 1) or (inv.weight + tankWeight) > inv.maxWeight then
            return TriggerClientEvent("ox_lib:notify", src, {
                title = "Non hai abbastanza spazio nell'inventario",
                type = "error"
            })
        end
        exports.ox_inventory:AddItem(src, "fueltank", 1, { 
            durability = 100.0,
            weight = tankWeight
        })
        TriggerClientEvent("ox_lib:notify", src, {
            title = "Hai acquistato una tanica per " .. price .. "$",
            type = "success"
        })
    end

    self.useTankFuel = function(item, fuelToAdd)
        local src = source
        local serverItems = exports.ox_inventory:Search(src, "slots", "fueltank")
        if not serverItems then return false end
        for i = 1, #serverItems do
            if serverItems[i].slot == item.slot then
                if serverItems[i].metadata.durability - fuelToAdd <= 0 then
                    exports.ox_inventory:RemoveItem(src, "fueltank", 1)
                else
                    exports.ox_inventory:SetMetadata(src, serverItems[i].slot, { 
                        durability = serverItems[i].metadata.durability - fuelToAdd, 
                        weight = math.ceil(cfg["Fuel"].Weight.Tank + (cfg["Fuel"].Weight.PerLiter * (serverItems[i].metadata.durability - fuelToAdd))) 
                    })
                end
                return true
            end
        end
        return false
    end

    return self
end

FUEL = CreateClass()
FUEL_SV.payFuel = FUEL.payFuel
FUEL_SV.setFuel = FUEL.setFuel
FUEL_SV.setFueling = FUEL.setFueling
FUEL_SV.buyTank = FUEL.buyTank
FUEL_SV.useTankFuel = FUEL.useTankFuel

LoadConfigurationFile({ "Fuel" })