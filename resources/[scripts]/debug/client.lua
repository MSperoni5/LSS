TunnelV2 = module("lib/TunnelV2")
DEBUG_CL = {}
TunnelV2.bindInterface("DEBUG_CL", DEBUG_CL)
DEBUG_SV = TunnelV2.getInterface("DEBUG_SV")

local function CreateClass()
    local self = {}

    self.debug = false

    self.toggle = function()
        self.debug = not self.debug
        exports.ox_target:removeGlobalOption("debug")
        if self.debug then
            exports.ox_target:addGlobalOption({
                {
                    name = "debug",
                    label = "Modello",
                    onSelect = function(data)
                        print(data.entity)
                        lib.setClipboard(GetEntityArchetypeName(data.entity))
                    end,
                },
                {
                    name = "debug",
                    label = "Coordinate",
                    onSelect = function(data)
                        lib.setClipboard(tostring(GetEntityCoords(data.entity)))
                    end,
                },
                {
                    name = "debug",
                    label = "Prendi Offset dall'entità",
                    onSelect = function(data)
                        local playerPed = PlayerPedId()
                        local playerCoords = GetEntityCoords(playerPed)
                        local offset = GetOffsetFromEntityGivenWorldCoords(data.entity, playerCoords.x, playerCoords.y, playerCoords.z)


                        -- local heading = GetEntityHeading(objects[j]) + offset.w questo è l'heading da raggiungere tu mi devi trovare offset.w
                        local heading = GetEntityHeading(data.entity) - GetEntityHeading(playerPed)
                        print(vector4(offset.x, offset.y, offset.z, heading)) 
                    end,
                }
            })
        end
    end

    return self
end

DEBUG = CreateClass()

RegisterCommand("debug", DEBUG.toggle)