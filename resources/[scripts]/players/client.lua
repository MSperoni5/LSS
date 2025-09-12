TunnelV2 = module("lib/TunnelV2")
PLAYERS_CL = {}
TunnelV2.bindInterface("PLAYERS_CL", PLAYERS_CL)
PLAYERS_SV = TunnelV2.getInterface("PLAYERS_SV")

local function CreateClass()
    local self = {}

    self.player = {}

    self.isPlaying = function()
        return self.player.playing
    end

    self.createIdentity = function()
        Wait(5000)
        local input = nil
        while not input do
            input = lib.inputDialog("Identità Personaggio", {
                { type = "input", label = "Nome", description = "Inserisci il nome che vuoi dare al tuo personaggio", placeholder = "Mario", required = true, min = 3, max = 50 },
                { type = "input", label = "Cognome", description = "Inserisci il cognome che vuoi dare al tuo personaggio", placeholder = "Rossi", required = true, min = 2, max = 50 },
                { type = "number", label = "Età", description = "Inserisci l'età che vuoi dare al tuo personaggio", required = true, min = 18, max = 100, step = 1 },
            })
            Wait(0)
        end
        local firstname, lastname, age = input[1], input[2], input[3]
        firstname = firstname:gsub("(%a)([%w_']*)", function(first, rest) return first:upper() .. rest:lower() end)
        lastname = lastname:gsub("(%a)([%w_']*)", function(first, rest) return first:upper() .. rest:lower() end) 
        local spawned = false
        exports.spawnmanager:spawnPlayer({
            x = cfg["Players"].PlayerCustomization.coords.x,
            y = cfg["Players"].PlayerCustomization.coords.y,
            z = cfg["Players"].PlayerCustomization.coords.z,
            heading = cfg["Players"].PlayerCustomization.heading,
            model = `mp_m_freemode_01`,
            skipFade = true
        }, function()
            spawned = true
        end)
        while not spawned do
            Wait(0)
        end
        local modelHash = GetHashKey("mp_m_freemode_01")
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Wait(0)
        end
        SetPlayerModel(PlayerId(), modelHash)
        SetPedDefaultComponentVariation(PlayerPedId())
        SetModelAsNoLongerNeeded(modelHash)
        DoScreenFadeIn(150)
        local appearance = nil
        while not appearance do
            exports["fivem-appearance"]:startPlayerCustomization(function(newAppearance)
                appearance = newAppearance
            end, {
                ped = true,
                headBlend = true,
                faceFeatures = true,
                headOverlays = true,
                components = true,
                props = true,
                tattoos = true
            })
            Wait(0)
        end
        PLAYERS_SV._createIdentity(firstname, lastname, age, appearance)
        DoScreenFadeOut(0)
    end

    self.spawnPlayer = function(coords, heading)
        local spawned = false
        exports.spawnmanager:spawnPlayer({
            x = coords.x,
            y = coords.y,
            z = coords.z,
            heading = heading,
            model = `mp_m_freemode_01`,
            skipFade = true
        }, function()
            spawned = true
        end)
        while not spawned do
            Wait(0)
        end
        if self.player.appearance then
            exports["fivem-appearance"]:setPlayerAppearance(self.player.appearance)
            TriggerEvent("reloadPlayer")
        end
        local playerPed = PlayerPedId()
        Citizen.InvokeNative(0xAAB3200ED59016BC, playerPed, 1, 1)
        while GetPlayerSwitchState() ~= 5 do
            Wait(0)
        end
        DoScreenFadeIn(150)
        Citizen.InvokeNative(0xD8295AF639FD9CB8, playerPed)
        TriggerEvent("playerLoaded")
        TriggerServerEvent("playerLoaded")
    end
 
    self.rechar = function()
        exports["fivem-appearance"]:startPlayerCustomization(function(newAppearance)
            if newAppearance then
                PLAYERS_SV._rechar(newAppearance)
            else
                exports["fivem-appearance"]:setPlayerAppearance(self.player.appearance)
                TriggerEvent("reloadPlayer")
            end
        end, {
            ped = true,
            headBlend = true,
            faceFeatures = true,
            headOverlays = true,
            components = true,
            props = true,
            tattoos = true
        })
    end

    self.update = function(firstname, lastname, age, appearance, outfits, playing)
        self.player = {
            firstname = firstname,
            lastname = lastname,
            age = age,
            appearance = appearance,
            outfits = outfits,
            playing = playing
        }
        if self.player.appearance then
            exports["fivem-appearance"]:setPlayerAppearance(self.player.appearance)
            TriggerEvent("reloadPlayer")
        end
    end

    self.reset = function()
        self.player = {
            firstname = nil,
            lastname = nil,
            age = nil,
            appearance = nil,
            outfits = nil,
            playing = false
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

    self.addBlip = function(label, coords, sprite, colour, category)
        local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(blip, sprite)
        SetBlipDisplay(blip, 2)
        SetBlipScale(blip, 1.0)
        SetBlipColour(blip, colour)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(label)
        EndTextCommandSetBlipName(blip)
        SetBlipCategory(blip, category)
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

    self.playToggleEmote = function(e)
        local Ped = PlayerPedId()
        while not HasAnimDictLoaded(e.Dict) do RequestAnimDict(e.Dict) Wait(100) end
        if IsPedInAnyVehicle(Ped) then e.Move = 51 end
        TaskPlayAnim(Ped, e.Dict, e.Anim, 3.0, 3.0, e.Dur, e.Move, 0, false, false, false)
        local Pause = e.Dur-500 if Pause < 500 then Pause = 500 end
        Wait(Pause)
    end

    self.openWardrobe = function()
        local options = {
            {
                title = "Salva",
                description = "Salva l'outfit corrente",
                icon = "floppy-disk",
                onSelect = function()
                    local input = lib.inputDialog("Salva Outfit", {
                        { type = "input", label = "Nome", description = "Inserisci il nome che vuoi dare all'outfit", placeholder = "Casual 1", required = true, min = 3, max = 50 },
                    })
                    if input and input[1] then
                        PLAYERS_SV.saveOutfit(input[1], GetEntityModel(cache.ped), exports["fivem-appearance"]:getPedComponents(cache.ped), exports["fivem-appearance"]:getPedProps(cache.ped))
                    end
                    self.openWardrobe()
                end
            },
        }
        lib.registerContext({
            id = "openWardrobe",
            title = "Guardaroba",
            options = options,
        })
        for i = 1, #self.player.outfits do
            local outfit = self.player.outfits[i]
            if outfit then
                lib.registerContext({
                    id = "outfit:" .. i,
                    title = outfit.name,
                    onBack = function()
                        self.openWardrobe()
                    end,
                    menu = "onBack",
                    options = {
                        {
                            title = "Indossa",
                            description = "Indossa l'outfit",
                            icon = "tshirt",
                            onSelect = function()
                                if tostring(outfit.model) ~= tostring(GetEntityModel(cache.ped)) then
                                    return TriggerEvent("ox_lib:notify", {
                                        title = "Non puoi indossare questo outfit",
                                        type = "error",
                                    })
                                end                                    
                                self.playToggleEmote({Dict = "anim_heist@hs3f@ig12_change_clothes@", Anim = "short_action_01_male", Move = 1, Dur = 4000})
                                exports["fivem-appearance"]:setPedComponents(cache.ped, outfit.components)
                                exports["fivem-appearance"]:setPedProps(cache.ped, outfit.props)
                                TriggerEvent("reloadPlayer")
                                PLAYERS_SV._rechar(exports["fivem-appearance"]:getPedAppearance(cache.ped))
                            end
                        },
                        {
                            title = "Esporta",
                            description = "Esporta l'outfit",
                            icon = "file-export",
                            onSelect = function()
                                PLAYERS_SV._exportOutfit(outfit.name, outfit.model, outfit.components, outfit.props)
                                self.openWardrobe()
                            end
                        },
                        {
                            title = "Elimina",
                            description = "Elimina l'outfit",
                            icon = "trash",
                            onSelect = function()
                                PLAYERS_SV.deleteOutfit(i)
                                self.openWardrobe()
                            end
                        }
                    }
                })    
                table.insert(options, {
                    title = outfit.name,
                    arrow = true,
                    menu = "outfit:" .. i,
                })
            end
        end
        lib.registerContext({
            id = "openWardrobe",
            title = "Guardaroba",
            options = options
        })
        lib.showContext("openWardrobe")
    end

    self.outfit = function(data, slot)
        local metadata = nil
        local items = exports.ox_inventory:Search("slots", "outfit")
        for _, v in pairs(items) do
            if v.slot == slot.slot then
                metadata = v.metadata
                break
            end
        end
        if tostring(metadata.o_model) ~= tostring(GetEntityModel(cache.ped)) then
            return TriggerEvent("ox_lib:notify", {
                title = "Non puoi indossare questo outfit",
                type = "error",
            })
        end
        exports.ox_inventory:useItem(data, function(data)
            if data and data.metadata.o_components and data.metadata.o_props then
                -- local old = {
                --     components = exports["fivem-appearance"]:getPedComponents(cache.ped),
                --     props = exports["fivem-appearance"]:getPedProps(cache.ped)
                -- }
                self.playToggleEmote({Dict = "anim_heist@hs3f@ig12_change_clothes@", Anim = "short_action_01_male", Move = 1, Dur = 4000})
                exports["fivem-appearance"]:setPedComponents(cache.ped, data.metadata.o_components)
                exports["fivem-appearance"]:setPedProps(cache.ped, data.metadata.o_props)
                TriggerEvent("reloadPlayer")
                PLAYERS_SV._rechar(exports["fivem-appearance"]:getPedAppearance(cache.ped))
                -- PLAYERS_SV._exportOutfit("Personali", GetEntityModel(cache.ped), old.components, old.props)
            end
        end)
    end

    self.loadZones = function()
        self.removeBlips()
        self.removeZones()
        for i = 1, #cfg["Appearance"].BarberShops do
            local barber = cfg["Appearance"].BarberShops[i]
            if barber.label then
                self.addBlip(barber.label, barber.coords, 71, 17, 12)
            end
            table.insert(self.zones, exports.ox_target:addSphereZone({
                coords = barber.coords,
                radius = barber.radius or 3.0,
                name = "BarberShops",
                debug = false,
                drawSprite = true,
                options = {
                    {
                        label = "Barbiere",
                        icon = "fa-solid fa-scissors",
                        distance = barber.radius or 3.0,
                        onSelect = function(data)
                            exports["fivem-appearance"]:startPlayerCustomization(function(newAppearance)
                                if newAppearance then
                                    PLAYERS_SV._rechar(newAppearance)
                                else
                                    exports["fivem-appearance"]:setPlayerAppearance(self.player.appearance)
                                    TriggerEvent("reloadPlayer")
                                end
                            end, {
                                ped = false,
                                headBlend = false,
                                faceFeatures = false,
                                headOverlays = true,
                                components = false,
                                props = false,
                                tattoos = false
                            })
                        end
                    }
                }
            }))
        end
        for i = 1, #cfg["Appearance"].TattooShops do
            local tattoo = cfg["Appearance"].TattooShops[i]
            if tattoo.label then
                self.addBlip(tattoo.label, tattoo.coords, 75, 49, 13)
            end
            table.insert(self.zones, exports.ox_target:addSphereZone({
                coords = tattoo.coords,
                radius = tattoo.radius or 2.0,
                name = "TattooShops",
                debug = false,
                drawSprite = true,
                options = {
                    {
                        label = "Tatuatore",
                        icon = "fa-solid fa-paint-brush",
                        distance = tattoo.radius or 2.0,
                        onSelect = function(data)
                            exports["fivem-appearance"]:startPlayerCustomization(function(newAppearance)
                                if newAppearance then
                                    PLAYERS_SV._rechar(newAppearance)
                                else
                                    exports["fivem-appearance"]:setPlayerAppearance(self.player.appearance)
                                    TriggerEvent("reloadPlayer")
                                end
                            end, {
                                ped = false,
                                headBlend = false,
                                faceFeatures = false,
                                headOverlays = false,
                                components = false,
                                props = false,
                                tattoos = true
                            })
                        end
                    }
                }
            }))
        end
        for i = 1, #cfg["Appearance"].ClothingShops do
            local clothing = cfg["Appearance"].ClothingShops[i]
            if clothing.label then            
                self.addBlip(clothing.label, clothing.coords, 73, 18, 14)
            end
            table.insert(self.zones, exports.ox_target:addSphereZone({
                coords = clothing.coords,
                radius = clothing.radius or 3.0,
                name = "ClothingShops",
                debug = false,
                drawSprite = true,
                options = {
                    {
                        label = "Negozio di Abbigliamento",
                        icon = "fa-solid fa-store",
                        distance = clothing.radius or 2.0,
                        onSelect = function(data)
                            exports["fivem-appearance"]:startPlayerCustomization(function(newAppearance)
                                if newAppearance then
                                    PLAYERS_SV._rechar(newAppearance)
                                    local input = lib.inputDialog("Salva Outfit", {
                                        { type = "input", label = "Nome", description = "Inserisci il nome che vuoi dare all'outfit", placeholder = "Casual 1", required = true, min = 3, max = 50 },
                                    })
                                    if input and input[1] then
                                        PLAYERS_SV._saveOutfit(input[1], GetEntityModel(cache.ped), exports["fivem-appearance"]:getPedComponents(cache.ped), exports["fivem-appearance"]:getPedProps(cache.ped))
                                    end
                                else
                                    exports["fivem-appearance"]:setPlayerAppearance(self.player.appearance)
                                    TriggerEvent("reloadPlayer")
                                end
                            end, {
                                ped = false,
                                headBlend = false,
                                faceFeatures = false,
                                headOverlays = false,
                                components = true,
                                props = true,
                                tattoos = false
                            })
                        end
                    },
                    {
                        label = "Guardaroba",
                        icon = "fa-solid fa-shirt",
                        distance = clothing.radius or 2.0,
                        onSelect = function(data)
                            self.openWardrobe()
                        end
                    }
                }
            }))
        end
    end

    self.getName = function()
        return self.player.firstname, self.player.lastname
    end

    self.getAge = function()
        return self.player.age
    end

    self.init = function()
        print("Inizializzazione...")
        self.reset()
        while not NetworkIsPlayerActive(PlayerId()) and not NetworkIsSessionActive() do
            Wait(0)
        end
        NetworkSetFriendlyFireOption(true)
        SetCanAttackFriendly(PlayerPedId(), true, true) 
        SetPlayerHealthRechargeMultiplier(PlayerId(), 0.0)
        BusyspinnerOff()
        DoScreenFadeOut(0)
        PLAYERS_SV._playerConnected()
    end

    self.onClientMapStart = function()
        exports.spawnmanager:setAutoSpawn(false)
    end

    self.init()

    return self
end

PLAYERS = CreateClass()

PLAYERS_CL.update = PLAYERS.update
PLAYERS_CL.createIdentity = PLAYERS.createIdentity
PLAYERS_CL.spawnPlayer = PLAYERS.spawnPlayer
PLAYERS_CL.rechar = PLAYERS.rechar

LoadConfigurationFile({ "Players", "Appearance" }, PLAYERS.loadZones)

AddEventHandler("onClientMapStart", PLAYERS.onClientMapStart)

exports("outfit", PLAYERS.outfit)
exports("isPlaying", PLAYERS.isPlaying)
exports("getName", PLAYERS.getName)
exports("getAge", PLAYERS.getAge)