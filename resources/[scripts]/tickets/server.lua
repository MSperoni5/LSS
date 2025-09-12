TunnelV2 = module("lib/TunnelV2")
TICKETS_SV = {}
TunnelV2.bindInterface("TICKETS_SV", TICKETS_SV)
TICKETS_CL = TunnelV2.getInterface("TICKETS_CL")

local function CreateClass()
    local self = {}

    self.createTicket = function(plate, days, hours, minutes, streetName)
        local src = source
        local endTicket = os.date("%d/%m/%Y alle %H:%M", os.time() + (days * 86400) + (hours * 3600) + (minutes * 60))
        local price = math.floor(days * 1440 + hours * 60 + minutes)
        
        if exports.ox_inventory:Search(src, "count", "money") < price then
            return TriggerClientEvent("ox_lib:notify", src, {
                title = "Non hai abbastanza soldi, ti servono $" .. price .. " per acquistare il ticket",
                type = "error",
            })
        end

        if exports.ox_inventory:CanCarryItem(src, "ticket", 1) then
            exports.ox_inventory:RemoveItem(src, "money", price)
            exports.ox_inventory:AddItem(src, "ticket", 1, {
                description = "Valido per veicolo targato " .. plate .. " fino al " .. endTicket .. " per " .. streetName .. "",
            })
        end
    end

    return self
end

TICKETS = CreateClass()

TICKETS_SV.createTicket = TICKETS.createTicket

RegisterCommand("disabilityticket", function(source, args, rawCommand)
    local src = source
    local target = (string.lower(args[1]) == "me" and source ~= 0) and source or tonumber(args[1])
    local plate = args[2]
    if not plate then return end
    plate = string.upper(plate)
    local date = os.date("%d/%m/%Y", os.time())
    local firstname, lastname = exports.players:getName(target)
    if not firstname or not lastname then
        return TriggerClientEvent("ox_lib:notify", src, {
            title = "Giocatore non trovato",
            type = "error",
        })
    end
    if exports.ox_inventory:CanCarryItem(src, "disabilityticket", 1) then
        exports.ox_inventory:AddItem(src, "disabilityticket", 1, {
            description = "Emesso in data " .. date .. " a nome di " .. firstname .. " " .. lastname .. " per veicolo targato " .. plate,
        })
    end
end, true)