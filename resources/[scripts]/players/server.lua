TunnelV2 = module("lib/TunnelV2")
PLAYERS_SV = {}
TunnelV2.bindInterface("PLAYERS_SV", PLAYERS_SV)
PLAYERS_CL = TunnelV2.getInterface("PLAYERS_CL")

local function CreateClass()
    local self = {}

    self.players = {}

    self.getSourceFromIdentifier = function(identifier)
        for src, data in pairs(self.players) do
            if data.identifier == identifier then
                return src
            end
        end
        return nil
    end
    
    self.getPlayingPlayers = function()
        local playingPlayers = {}
        for src, data in pairs(self.players) do
            if data.playing then
                table.insert(playingPlayers, {
                    source = src,
                    identifier = data.identifier,
                    name = data.firstname .. " " .. data.lastname,
                })
            end
        end
        return playingPlayers
    end

    self.rechar = function(appearance)
        local src = source

        if not self.players[src] then return end

        self.players[src].appearance = appearance
        exports.oxmysql:execute("UPDATE players SET appearance = ? WHERE identifier = ? LIMIT 1", { json.encode(self.players[src].appearance), self.players[src].identifier })
        PLAYERS_CL._update(src, { self.players[src].firstname, self.players[src].lastname, self.players[src].age, self.players[src].appearance, self.players[src].outfits, self.players[src].playing })
    end

    self.recharCommand = function(source, args, rawCommand)
        local target = (string.lower(args[1]) == "me" and source ~= 0) and source or tonumber(args[1])
        if not target then return end
        PLAYERS_CL._rechar(target, {})
    end

    self.spawnPlayer = function(src)
        if not self.players[src] then return end

        exports.oxmysql:scalar("SELECT coords FROM players WHERE identifier = ? LIMIT 1", { self.players[src].identifier }, function(result)
            self.players[src].playing = true
            if not result then
                exports.oxmysql:execute("UPDATE players SET coords = ? WHERE identifier = ? LIMIT 1", { json.encode(cfg["Players"].Spawn), self.players[src].identifier })
                PLAYERS_CL._spawnPlayer(src, { cfg["Players"].Spawn.coords, cfg["Players"].Spawn.heading })                
            else
                result = json.decode(result)
                PLAYERS_CL._spawnPlayer(src, { result.coords, result.heading })
            end
            PLAYERS_CL._update(src, { self.players[src].firstname, self.players[src].lastname, self.players[src].age, self.players[src].appearance, self.players[src].outfits, self.players[src].playing })
            exports.ox_inventory:setPlayerInventory({
                source = src,
                identifier = self.players[src].identifier,
                name = self.players[src].firstname .. " " .. self.players[src].lastname
            })
        end)
    end

    self.createIdentity = function(firstname, lastname, age, appearance)
        local src = source

        if not self.players[src] then return end
        
        self.players[src].firstname = firstname
        self.players[src].lastname = lastname
        self.players[src].age = age
        self.players[src].appearance = appearance
        self.players[src].outfits = {}
        self.players[src].playing = false

        exports.oxmysql:execute("INSERT INTO players (identifier, firstname, lastname, age, appearance, outfits) VALUES (?, ?, ?, ?, ?, ?)", { self.players[src].identifier, self.players[src].firstname, self.players[src].lastname, self.players[src].age, json.encode(self.players[src].appearance), json.encode(self.players[src].outfits) })
        self.spawnPlayer(src)
        PLAYERS_CL._update(src, { self.players[src].firstname, self.players[src].lastname, self.players[src].age, self.players[src].appearance, self.players[src].outfits, self.players[src].playing })
    end

    self.saveOutfit = function(name, model, components, props)
        local src = source

        if not self.players[src] then return end

        table.insert(self.players[src].outfits, {
            name = name,
            model = model,
            components = components,
            props = props,
        })
        exports.oxmysql:execute("UPDATE players SET outfits = ? WHERE identifier = ? LIMIT 1", { json.encode(self.players[src].outfits), self.players[src].identifier })
        PLAYERS_CL._update(src, { self.players[src].firstname, self.players[src].lastname, self.players[src].age, self.players[src].appearance, self.players[src].outfits, self.players[src].playing })
    end

    self.deleteOutfit = function(index)
        local src = source

        if not self.players[src] then return end

        table.remove(self.players[src].outfits, index)
        exports.oxmysql:execute("UPDATE players SET outfits = ? WHERE identifier = ? LIMIT 1", { json.encode(self.players[src].outfits), self.players[src].identifier })
        PLAYERS_CL._update(src, { self.players[src].firstname, self.players[src].lastname, self.players[src].age, self.players[src].appearance, self.players[src].outfits, self.players[src].playing })
    end

    self.exportOutfit = function(name, model, components, props)
        local src = source

        if not self.players[src] then return end

        if exports.ox_inventory:CanCarryItem(src, "outfit", 1) then
            exports.ox_inventory:AddItem(src, "outfit", 1, {
                description = "Nome: " .. name,
                name = name,
                o_model = model,
                o_components = components,
                o_props = props
            })
        end
    end

    self.getName = function(src)
        if not self.players[src] then return end
        return self.players[src].firstname, self.players[src].lastname
    end

    self.playerConnected = function()
        local src = source
        local identifier = GetPlayerIdentifierByType(src, "steam")

        self.players[src] = {
            identifier = identifier,
            firstname = nil,
            lastname = nil,
            age = nil,
            appearance = nil,
            outfits = nil,
            playing = false,
        }

        exports.oxmysql:fetch("SELECT firstname, lastname, age, appearance, outfits FROM players WHERE identifier = ? LIMIT 1", { identifier }, function(result)
            if result and result[1] then
                self.players[src].firstname = result[1].firstname
                self.players[src].lastname = result[1].lastname
                self.players[src].age = result[1].age
                self.players[src].appearance = json.decode(result[1].appearance) or {}
                self.players[src].outfits = json.decode(result[1].outfits) or {}
                self.players[src].playing = false
                self.spawnPlayer(src)
                PLAYERS_CL._update(src, { self.players[src].firstname, self.players[src].lastname, self.players[src].age, self.players[src].appearance, self.players[src].outfits, self.players[src].playing })
            else
                PLAYERS_CL._createIdentity(src, {})
            end
        end)
    end

    self.reset = function()
        self.players = {}
    end

    self.init = function()
        print("Inizializzazione...")
        self.reset()
    end

    self.playerDropped = function(reason)
        local src = source

        if not self.players[src] then return end

        TriggerClientEvent("playerLogout", src)

        if self.players[src].playing then
            local playerPed = GetPlayerPed(src)
            exports.oxmysql:execute("UPDATE players SET coords = ? WHERE identifier = ? LIMIT 1", { 
                json.encode({
                    coords = GetEntityCoords(playerPed), 
                    heading = GetEntityHeading(playerPed)
                }), 
                self.players[src].identifier 
            })
        end

        self.players[src] = nil
    end

    self.onResourceStop = function(resourceName)
        if resourceName == GetCurrentResourceName() then
            for src, _ in pairs(self.players) do
                if self.players[src].playing then
                    local playerPed = GetPlayerPed(src)
                    exports.oxmysql:execute("UPDATE players SET coords = ? WHERE identifier = ? LIMIT 1", { 
                        json.encode({
                            coords = GetEntityCoords(playerPed), 
                            heading = GetEntityHeading(playerPed)
                        }), 
                        self.players[src].identifier 
                    })
                end
            end
        end
    end

    self.init()

    return self
end

PLAYERS = CreateClass()

PLAYERS_SV.playerConnected = PLAYERS.playerConnected
PLAYERS_SV.createIdentity = PLAYERS.createIdentity
PLAYERS_SV.rechar = PLAYERS.rechar
PLAYERS_SV.saveOutfit = PLAYERS.saveOutfit
PLAYERS_SV.deleteOutfit = PLAYERS.deleteOutfit
PLAYERS_SV.exportOutfit = PLAYERS.exportOutfit

LoadConfigurationFile({ "Players" })

RegisterCommand("rechar", PLAYERS.recharCommand, true)

AddEventHandler("playerDropped", PLAYERS.playerDropped)
AddEventHandler("onResourceStop", PLAYERS.onResourceStop)

exports("getSourceFromIdentifier", PLAYERS.getSourceFromIdentifier)
exports("getPlayingPlayers", PLAYERS.getPlayingPlayers)
exports("getName", PLAYERS.getName)