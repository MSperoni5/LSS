TunnelV2 = module("lib/TunnelV2")
BLIPS_CL = {}
TunnelV2.bindInterface("BLIPS_CL", BLIPS_CL)
BLIPS_SV = TunnelV2.getInterface("BLIPS_SV")

local function CreateClass()
    local self = {}

    self.blips = {}

    self.removeBlips = function()
        for i = 1, #self.blips do
            if self.blips[i] and DoesBlipExist(self.blips[i]) then
                RemoveBlip(self.blips[i])
            end
        end
        self.blips = {}
    end

    self.addBlip = function(i)
        local blip = AddBlipForCoord(cfg["Blips"][i].coords.x, cfg["Blips"][i].coords.y, cfg["Blips"][i].coords.z)
        SetBlipSprite(blip, cfg["Blips"][i].sprite)
        SetBlipDisplay(blip, cfg["Blips"][i].display)
        SetBlipScale(blip, cfg["Blips"][i].scale)
        SetBlipColour(blip, cfg["Blips"][i].colour)
        SetBlipAsShortRange(blip, cfg["Blips"][i].shortRange)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(cfg["Blips"][i].name)
        EndTextCommandSetBlipName(blip)
        if cfg["Blips"][i].category then
            SetBlipCategory(blip, cfg["Blips"][i].category)
        end
        table.insert(self.blips, blip)
    end

    self.setupYourBlip = function()
        CreateThread(function()
            local opened = false
            while true do
                local open = IsPauseMenuActive()
                local cooldown = 0
                if not opened and open and GetResourceState("players") == 'started' then
                    local firstname, lastname = exports.players:getName()
                    local playerBlip = GetMainPlayerBlipId()
                    if DoesBlipExist(playerBlip) then
                        BeginTextCommandSetBlipName("STRING")
                        AddTextComponentString(firstname .. " " .. lastname)
                        EndTextCommandSetBlipName(playerBlip)
                    end
                    opened = true
                    cooldown = 1000
                end
                opened = open
                Wait(cooldown)
            end
        end)
    end

    self.init = function()
        print("Inizializzazione...")
        self.removeBlips()
        for i = 1, #cfg["Blips"] do
            self.addBlip(i)
        end
    end

    self.setupYourBlip()

    return self
end

BLIPS = CreateClass()

LoadConfigurationFile({ "Blips" }, BLIPS.init)