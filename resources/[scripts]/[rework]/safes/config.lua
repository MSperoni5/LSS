Config = {
    Debug = false,
    Text = "Press ~INPUT_CONTEXT~ to open the safe",
    Key = 38,
    Default = {
        slots = 20,
        maxWeight = 100000,
    },
    Locations = {
        {
            required = {
                uniqueId = "safe1",
                label = "Safe",
                coords = vector4(1221.9130, 2739.7939, 38.0065, 269.2584),
            },
            optional = {
                slots = 10, -- optional or use Config.Default.slots
                maxWeight = 50000, -- optional or use Config.Default.maxWeight
                canInteract = function() -- optional or return true
                    return true
                end
            }
        },
    }
}