TunnelV2 = module("lib/TunnelV2")
WHEELCHAIRS_SV = {}
TunnelV2.bindInterface("WHEELCHAIRS_SV", WHEELCHAIRS_SV)
WHEELCHAIRS_CL = TunnelV2.getInterface("WHEELCHAIRS_CL")

local function CreateClass()
    local self = {}

    self.wheelchairs = {}

    self.updateWheelchair = function(netId, inUse)
        local src = source
        if self.wheelchairs[netId] and not inUse then
            self.wheelchairs[netId] = nil
        elseif inUse then
            self.wheelchairs[netId] = src
        end
    end

    self.isInUse = function(netId)
        return self.wheelchairs[netId]
    end

    self.giveWheelchair = function()
        local src = source
        if not exports.ox_inventory:CanCarryItem(src, "wheelchair", 1) then
            TriggerClientEvent("ox_lib:notify", src, {
                title = "Non hai abbastanza spazio",
                type = "error"
            })
            return false
        end
        exports.ox_inventory:AddItem(src, "wheelchair", 1)
        return true
    end

    self.playerDropped = function(reason)
        local src = source
        for netId, target in pairs(self.wheelchairs) do
            if src == target then
                self.wheelchairs[netId] = false
                break
            end
        end
    end

    return self
end

WHEELCHAIRS = CreateClass()
WHEELCHAIRS_SV.updateWheelchair = WHEELCHAIRS.updateWheelchair
WHEELCHAIRS_SV.isInUse = WHEELCHAIRS.isInUse
WHEELCHAIRS_SV.giveWheelchair = WHEELCHAIRS.giveWheelchair

AddEventHandler("playerDropped", WHEELCHAIRS.playerDropped)