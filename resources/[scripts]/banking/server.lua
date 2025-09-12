TunnelV2 = module("lib/TunnelV2")
BANKING_SV = {}
TunnelV2.bindInterface("BANKING_SV", BANKING_SV)
BANKING_CL = TunnelV2.getInterface("BANKING_CL")

local function CreateClass()
    local self = {}

    self.players = {}

    self.getMoney = function(src)
        return self.players[src]?.bank or 0
    end

    self.add = function(src, amount)
        if self.players[src] and amount > 0 then
            self.players[src].bank = self.players[src].bank + amount
            self.saveAndUpdate(src)
            return true
        end
        return false
    end

    self.pay = function(src, amount)
        if self.players[src] and amount > 0 then
            self.players[src].bank = self.players[src].bank - amount
            if self.players[src].bank < 0 then
                self.players[src].bank = 0
            end
            self.saveAndUpdate(src)
            return true
        end
        return false
    end

    self.canAfford = function(src, amount)
        return self.getMoney(src) >= amount
    end

    self.withdraw = function(amount)
        local src = source
        if not self.players[src] then return end
        if self.getMoney(src) >= amount then
            self.players[src].bank = self.players[src].bank - amount
            if self.players[src].bank < 0 then
                self.players[src].bank = 0
            end
            exports.ox_inventory:AddItem(src, "money", amount)
            self.saveAndUpdate(src)
        end
    end

    self.deposit = function(amount)
        local src = source
        if not self.players[src] then return end
        if exports.ox_inventory:Search(src, "count", "money") >= amount then
            self.players[src].bank = self.players[src].bank + amount
            exports.ox_inventory:RemoveItem(src, "money", amount)
            self.saveAndUpdate(src)
        end
    end

    self.transfer = function(target, amount)
        local src = source
        if not self.players[src] then return end
        if not self.players[target] then 
            return TriggerClientEvent("ox_lib:notify", src, {
                title = "Il giocatore non è online",
                type = "error"
            })
        end
        if src == target then
            return TriggerClientEvent("ox_lib:notify", src, {
                title = "Non puoi inviare denaro a te stesso",
                type = "error"
            })
        end
        if self.getMoney(src) >= amount then
            self.players[src].bank = self.players[src].bank - amount
            self.players[target].bank = self.players[target].bank + amount
            self.saveAndUpdate(src)
            self.saveAndUpdate(target)
            TriggerClientEvent("ox_lib:notify", src, {
                title = "Hai inviato " .. amount .. "$ tramite bonifico bancario",
                type = "success"
            })
            TriggerClientEvent("ox_lib:notify", target, {
                title = "Hai ricevuto " .. amount .. "$ tramite bonifico bancario",
                type = "success"
            })
        end
    end

    self.playerLoaded = function()
        local src = source
        local identifier = GetPlayerIdentifierByType(src, "steam")

        self.players[src] = {
            identifier = identifier,
            bank = 0
        }

        exports.oxmysql:scalar("SELECT bank FROM players WHERE identifier = ? LIMIT 1", { identifier }, function(result)
            if not result then
                self.players[src].bank = cfg["Banking"].DefaultAmount
                exports.oxmysql:execute("UPDATE players SET bank = ? WHERE identifier = ? LIMIT 1", { cfg["Banking"].DefaultAmount, identifier })
            else
                self.players[src].bank = tonumber(result)
            end
            BANKING_CL._update(src, { self.players[src].bank, self.players[src].permissions })
        end)
    end

    self.saveAndUpdate = function(src)
        if not self.players[src] then return end
        exports.oxmysql:execute("UPDATE players SET bank = ? WHERE identifier = ? LIMIT 1", { self.players[src].bank, self.players[src].identifier })
        BANKING_CL._update(src, { self.players[src].bank })
    end

    self.playerDropped = function(reason)
        local src = source
        if not self.players[src] then return end
        self.players[src] = nil
    end

    return self
end

BANKING = CreateClass()

-- BANKING_SV.playerConnected = BANKING.playerConnected
BANKING_SV.withdraw = BANKING.withdraw
BANKING_SV.deposit = BANKING.deposit
BANKING_SV.transfer = BANKING.transfer

LoadConfigurationFile({ "Banking" })

RegisterNetEvent("playerLoaded", BANKING.playerLoaded)
AddEventHandler("playerDropped", BANKING.playerDropped)

exports("getMoney", BANKING.getMoney)
exports("add", BANKING.add)
exports("pay", BANKING.pay)
exports("canAfford", BANKING.canAfford)