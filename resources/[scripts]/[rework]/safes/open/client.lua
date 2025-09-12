function openInventory(uniqueId)
    if GetResourceState("ox_inventory") == "started" then
        exports.ox_inventory:openInventory("stash", { id = uniqueId })
    end
end

function hasInventoryOpen(uniqueId)
    return GetResourceState("ox_inventory") == "started" and LocalPlayer.state.invOpen or false
end

function disableControlsNotLooped()
    
end

function disableControlsLooped()
    DisableControlAction(0, 199, true)
    DisableControlAction(0, 200, true)
end

function enableControlsNotLooped()

end