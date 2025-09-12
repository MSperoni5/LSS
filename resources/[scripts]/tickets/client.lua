TunnelV2 = module("lib/TunnelV2")
TICKETS_CL = {}
TunnelV2.bindInterface("TICKETS_CL", TICKETS_CL)
TICKETS_SV = TunnelV2.getInterface("TICKETS_SV")

local function CreateClass()
    local self = {}

    self.init = function()
        print("Inizializzazione...")
        exports.ox_target:addModel({ `prop_parknmeter_01`, `prop_parknmeter_02`, `prop_park_ticket_01` }, {
            {
                label = "Parchimetro",
                name = "Tickets",
                icon = "fa-solid fa-ticket",
                distance = 2.0,
                onSelect = function(data)
                    local streetName, crossingRoad = GetStreetNameAtCoord(data.coords.x, data.coords.y, data.coords.z)
                    streetName = GetStreetNameFromHashKey(streetName)
                    local input = lib.inputDialog("Parchimetro di " .. streetName .. " ($1/min)", {
                        { type = "input", label = "Targa", description = "", required = true, min = 1, max = 8 }, 
                        { type = "number", label = "Giorni", description = "", default = 0, min = 0, max = 364, step = 1 },
                        { type = "number", label = "Ore", description = "", default = 0, min = 0, max = 23, step = 1 },
                        { type = "number", label = "Minuti", description = "", default = 0, min = 0, max = 59, step = 1 },
                    })
                    if not input then return end
                    if input[2] == 0 and input[3] == 0 and input[4] == 0 then 
                        return TriggerEvent("ox_lib:notify", {
                            title = "Durata del ticket non valida",
                            type = "error",
                        })
                    end
                    TICKETS_SV._createTicket(string.upper(input[1]), input[2], input[3], input[4], streetName)
                end,
            }
        })
    end

    self.init()

    return self
end

TICKETS = CreateClass()