TunnelV2 = module("lib/TunnelV2")
SHOPS_SV = {}
TunnelV2.bindInterface("SHOPS_SV", SHOPS_SV)
SHOPS_CL = TunnelV2.getInterface("SHOPS_CL")

local function CreateClass()
    local self = {}

    self.init = function()
        print("Inizializzazione...")
        while GetResourceState("ox_inventory") ~= "started" do
            Wait(0)
        end
        for i = 1, #cfg["Shops"].Types do
            local shop = cfg["Shops"].Types[i]
            exports.ox_inventory:RegisterShop(shop.id, {
                name = shop.name or 'Shop',
                inventory = shop.inventory,
            })
        end
    end

    self.onResourceStart = function(resourceName)
        if resourceName ~= "ox_inventory" or not cfg then
            return
        end
        self.init()
    end

    return self
end

SHOPS = CreateClass()

LoadConfigurationFile({ "Shops" }, SHOPS.init)

AddEventHandler("onResourceStart", SHOPS.onResourceStart)