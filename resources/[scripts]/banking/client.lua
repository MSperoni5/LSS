TunnelV2 = module("lib/TunnelV2")
BANKING_CL = {}
TunnelV2.bindInterface("BANKING_CL", BANKING_CL)
BANKING_SV = TunnelV2.getInterface("BANKING_SV")

local function CreateClass()
    local self = {}

    self.player = {}

    self.getMoney = function()
        return self.player.bank or 0
    end

    self.canAfford = function(amount)
        return self.getMoney() >= amount
    end

    self.getOptions = function(isATM)
        return {
            {
                title = "Saldo: " .. self.getMoney() .. "$",
                description = "Questo è il tuo saldo attuale",
                icon = "wallet",
                canView = function()
                    return true
                end,
            },
            {
                title = "Preleva",
                description = "Preleva denaro dal tuo conto",
                icon = "coins",
                arrow = true,
                canView = function()
                    return true
                end,
                onSelect = function()
                    local max = self.getMoney()
                    if max > 0 then
                        local amount = lib.inputDialog("Preleva Denaro", {
                            { type = "number", label = "Importo", description = "Inserisci l\'importo che vuoi prelevare", required = true, min = 1, max = max },
                        })
                        if amount then
                            BANKING_SV.withdraw(amount[1])
                        end
                        self.openBank(isATM)
                    else
                        TriggerEvent("ox_lib:notify", {
                            title = "Non hai denaro nel conto",
                            type = "error"
                        })
                    end
                end,
            },
            {
                title = "Deposita",
                description = "Deposita denaro nel tuo conto",
                icon = "piggy-bank",
                arrow = true,
                canView = function()
                    return not isATM
                end,
                onSelect = function()
                    local max = exports.ox_inventory:Search("count", "money")
                    if max > 0 then
                        local amount = lib.inputDialog("Deposita Denaro", {
                            { type = "number", label = "Importo", description = "Inserisci l'importo che vuoi depositare", required = true, min = 1, max = max },
                        })
                        if amount then
                            BANKING_SV.deposit(amount[1])
                        end
                        self.openBank(isATM)
                    else
                        TriggerEvent("ox_lib:notify", {
                            title = "Non hai contanti con te",
                            type = "error"
                        })
                    end
                end,
            },
            {
                title = "Bonifico",
                description = "Invia denaro ad un altro giocatore",
                icon = "globe",
                arrow = true,
                canView = function()
                    return not isATM
                end,
                onSelect = function()
                    local max = self.getMoney()
                    if max > 0 then
                        local amount = lib.inputDialog("Bonifico", {
                            { type = "number", label = "Destinatario", description = "Inserisci l'id del giocatore a cui vuoi inviare il denaro", required = true, min = 1 },
                            { type = "number", label = "Importo", description = "Inserisci l'importo che vuoi inviare", required = true, min = 1, max = max },
                        })
                        if amount then
                            BANKING_SV.transfer(amount[1], amount[2])
                        end
                        self.openBank(isATM)
                    else
                        TriggerEvent("ox_lib:notify", {
                            title = "Non hai denaro nel conto",
                            type = "error"
                        })
                    end
                end,
            }
        }
    end

    self.openBank = function(isATM)
        local options = self.getOptions(isATM)
        local temp = {}
        for i = 1, #options do
            if options[i].canView() then
                table.insert(temp, options[i])
            end
        end

        lib.registerContext({
            id = "openBank",
            title = isATM and "ATM" or "Banca",
            options = temp
        })
        lib.showContext("openBank")
    end

    self.blips = {}

    self.removeBlips = function()
        for i = 1, #self.blips do
            if self.blips[i] and DoesBlipExist(self.blips[i]) then
                RemoveBlip(self.blips[i])
            end
        end
        self.blips = {}
    end

    self.addBlip = function(label, coords)
        local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(blip, 108)
        SetBlipDisplay(blip, 2)
        SetBlipScale(blip, 1.0)
        SetBlipColour(blip, 2)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(label)
        EndTextCommandSetBlipName(blip)
        SetBlipCategory(blip, 15)
        table.insert(self.blips, blip)
    end

    self.zones = {}

    self.removeZones = function()
        for i = 1, #self.zones do
            if self.zones[i] then
                exports.ox_target:removeZone(self.zones[i])
            end
        end
        self.zones = {}
    end

    self.setupBanks = function()
        exports.ox_target:addModel(cfg["Banking"].ATMs, {
            {
                label = "ATM",
                name = "ATMs",
                icon = "fa-solid fa-dollar-sign",
                distance = 2.0,
                onSelect = function(data)
                    ClearPedTasks(cache.ped)
                    local anim = { dict = "amb@prop_human_atm@male@enter", anim = "enter", flag = 16 }
                    lib.requestAnimDict(anim.dict)
                    TaskPlayAnim(cache.ped, anim.dict, anim.anim, 8.0, 8.0, -1, anim.flag, 0, false, false, false)
                    RemoveAnimDict(anim.dict)
                    self.openBank(true)
                end,
            }
        })

        self.removeBlips()
        self.removeZones()
        for i = 1, #cfg["Banking"].Banks do
            local bank = cfg["Banking"].Banks[i]
            if bank.label then
                self.addBlip(bank.label, bank.coords)
            end
            table.insert(self.zones, exports.ox_target:addSphereZone({
                coords = bank.coords,
                radius = bank.radius or 3.0,
                name = "Banks",
                debug = false,
                drawSprite = true,
                options = {
                    {
                        label = "Banca",
                        icon = "fa-solid fa-dollar-sign",
                        distance = bank.radius or 3.0,
                        onSelect = function(data)
                            self.openBank(false)
                        end
                    }
                }
            }))
        end
    end

    self.update = function(bank)
        self.player = {
            bank = bank,
        }
    end

    self.init = function()
        print("Inizializzazione...")
        self.setupBanks()
    end

    if exports.players:isPlaying() then
        TriggerEvent("playerLoaded")
        TriggerServerEvent("playerLoaded")
    end

    return self
end

BANKING = CreateClass()

BANKING_CL.update = BANKING.update

LoadConfigurationFile({ "Banking" }, BANKING.init)