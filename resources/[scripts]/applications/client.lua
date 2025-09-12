TunnelV2 = module("lib/TunnelV2")
APPLICATIONS_CL = {}
TunnelV2.bindInterface("APPLICATIONS_CL", APPLICATIONS_CL)
APPLICATIONS_SV = TunnelV2.getInterface("APPLICATIONS_SV")

local function CreateClass()
    local self = {}

    self.sendApplication = function(zone)
        -- TODO: Controllare che non abbia già un application in corso
        local firstname, lastname = exports.players:getName()
        local age = exports.players:getAge()
        local input = lib.inputDialog("Application per " .. exports.jobs:getJobLabel(zone.job), {
            -- Nome e Cognome
            -- Età
            -- Numero di telefono
            -- Disponibilità oraria giornaliera (media)
            -- Hai precedenti penali? Se sì, specifica
            -- Hai esperienza pregressa in questo settore? Se sì, descrivila brevemente
            -- Perché desideri lavorare per noi?
            -- Quali sono i tuoi punti di forza e le tue debolezze?
            -- Sei disponibile a lavorare su turni anche notturni e festivi?
            -- Sei automunito o possiedi una patente valida?
            { type = "input", label = "Nome e Cognome", description = "", default = firstname .. " " .. lastname, required = true, min = 3, max = 50 }, 
            { type = "number", label = "Età", description = "", default = age, required = true, min = 18, max = 100, step = 1 },
            { type = "input", label = "Numero di telefono", description = "", placeholder = "55500000", required = true, min = 8, max = 8 },
            { type = "number", label = "Disponibilità oraria giornaliera (media)", description = "", default = 1, required = true, min = 1, max = 24, step = 1 },
            { type = "textarea", label = "Hai precedenti penali? Se sì, specifica:", description = "", autosize = true, min = 5, max = 250 },
            { type = "textarea", label = "Hai esperienza pregressa in questo settore? Se sì, descrivila brevemente:", description = "", autosize = true, min = 5, max = 250 },
            { type = "textarea", label = "Perché desideri lavorare per noi?", description = "", required = true, autosize = true, min = 5, max = 250 },
            { type = "textarea", label = "Quali sono i tuoi punti di forza e le tue debolezze?", description = "", required = true, autosize = true, min = 5, max = 250 },
            { type = "select", label = "Sei disponibile a lavorare su turni anche notturni e festivi?", options = { { value = "true", label = "Si" }, { value = "false", label = "No" } }, required = true },
            { type = "select", label = "Sei automunito o possiedi una patente valida?", options = { { value = "true", label = "Si" }, { value = "false", label = "No" } }, required = true },

            -- {type = 'input', label = 'Text input', description = 'Some input description', required = true, min = 4, max = 16},
            -- {type = 'number', label = 'Number input', description = 'Some number description', icon = 'hashtag'},
            -- {type = 'checkbox', label = 'Simple checkbox'},
            -- {type = 'color', label = 'Colour input', default = '#eb4034'},
            -- {type = 'date', label = 'Date input', icon = {'far', 'calendar'}, default = true, format = "DD/MM/YYYY"}
        })
    end

    self.viewApplications = function(i)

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

    self.addZones = function()
        for i = 1, #cfg["Applications"] do
            local zone = cfg["Applications"][i]
            table.insert(self.zones, exports.ox_target:addSphereZone({
                coords = zone.coords,
                radius = zone.radius or 3.0,
                name = "Applications",
                debug = false,
                drawSprite = true,
                options = {
                    {
                        label = "Invia Application",
                        icon = "fa-solid fa-file-signature",
                        distance = zone.radius or 3.0,
                        onSelect = function(data)
                            self.sendApplication(zone)
                        end
                    },
                    {
                        label = "Visualizza Applications",
                        icon = "fa-solid fa-list",
                        distance = zone.radius or 3.0,
                        canInteract = function(entity, distance, coords, name, bone)
                            return exports.jobs:hasPermission(zone.job .. ".applications")
                        end,
                        onSelect = function(data)
                            self.viewApplications(zone)
                        end
                    }
                }
            }))
        end
    end

    self.init = function()
        print("Inizializzazione...")
        self.removeZones()
        self.addZones()
    end

    return self
end

APPLICATIONS = CreateClass()

LoadConfigurationFile({ "Applications" }, APPLICATIONS.init)