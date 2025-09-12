TunnelV2 = module("lib/TunnelV2")
SHOPS_CL = {}
TunnelV2.bindInterface("SHOPS_CL", SHOPS_CL)
SHOPS_SV = TunnelV2.getInterface("SHOPS_SV")

local function CreateClass()
    local self = {}

    self.getNameFromId = function(id)
        for i = 1, #cfg["Shops"].Types do
            if cfg["Shops"].Types[i].id == id then
                return cfg["Shops"].Types[i].name or "Shop"
            end
        end
        return "Shop"
    end

    self.getTarget = function(id)
        return {
            {
                label = self.getNameFromId(id),
                icon = "fa-solid fa-cart-shopping",
                distance = 2.5,
                onSelect = function(data)
                    exports.ox_inventory:openInventory('shop', { type = id })
                end,
            },
        }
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

    self.setupZones = function()
        self.removeBlips()
        self.removeZones()
        for i = 1, #cfg["Shops"].Zones do
            local shop = cfg["Shops"].Zones[i]
            if shop.label then
                self.addBlip(shop.label, shop.coords)
            end
            table.insert(self.zones, exports.ox_target:addSphereZone({
                coords = shop.coords,
                radius = shop.radius or 3.0,
                name = "Shops",
                debug = false,
                drawSprite = true,
                options = {
                    {
                        label = self.getNameFromId(shop.id),
                        icon = "fa-solid fa-cart-shopping",
                        distance = shop.radius or 3.0,
                        onSelect = function(data)
                            exports.ox_inventory:openInventory('shop', { type = shop.id })
                        end
                    }
                }
            }))
        end
    end

    self.models = {}
    
    self.removeModels = function()
        for i = 1, #self.models do
            exports.ox_target:removeModel(self.models[i].model, self.models[i].name)
        end
        self.models = {}
    end

    self.setupModels = function()
        self.removeModels()
        for i = 1, #cfg["Shops"].Models do
            local shop = cfg["Shops"].Models[i]
            local name = "shops:" .. i
            exports.ox_target:addModel(shop.model, {
                {
                    name = name,
                    label = self.getNameFromId(shop.id),
                    icon = "fa-solid fa-cart-shopping",
                    distance = shop.radius or 2.0,
                    onSelect = function(data)
                        exports.ox_inventory:openInventory('shop', { type = shop.id })
                    end,
                }
            })
            table.insert(self.models, { model = shop.model, name = name })
        end
    end

    self.init = function()
        print("Inizializzazione...")
        self.setupZones()
        self.setupModels()
    end

    return self
end

SHOPS = CreateClass()

LoadConfigurationFile({ "Shops" }, SHOPS.init)

exports("getTarget", SHOPS.getTarget)