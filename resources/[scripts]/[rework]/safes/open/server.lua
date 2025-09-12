function registerInventory(uniqueId, label, slots, maxWeight)
    if GetResourceState("ox_inventory") == "started" then
        exports.ox_inventory:RegisterStash(uniqueId, label, slots, maxWeight)
    end
end