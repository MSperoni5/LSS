TunnelV2 = module("lib/TunnelV2")
POPULATION_CL = {}
TunnelV2.bindInterface("POPULATION_CL", POPULATION_CL)
POPULATION_SV = TunnelV2.getInterface("POPULATION_SV")

local function CreateClass()
    local self = {}

    self.population = {}

    self.loadModel = function(model)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(0)
        end
    end

    self.reset = function()
        for index, data in pairs(self.population) do
            SetEntityAsMissionEntity(data.entity, false, true)
            DeleteEntity(data.entity)
        end
        self.population = {}
    end

    self.hi = function(coords, freezed)
        ClearPedTasks(self.population[coords].entity)
        if IsPedFacingPed(self.population[coords].entity, cache.ped, 90.0) and HasEntityClearLosToEntity(self.population[coords].entity, cache.ped, 17) then
            PlayPedAmbientSpeechNative(self.population[coords].entity, "GENERIC_HI", "SPEECH_PARAMS_FORCE_NORMAL")
        end
        if not freezed then
            TaskTurnPedToFaceEntity(self.population[coords].entity, cache.ped, -1)
        end
        self.population[coords].hi = true
        self.population[coords].bye = false
    end

    self.bye = function(coords, heading)
        ClearPedTasks(self.population[coords].entity)
        if IsPedFacingPed(self.population[coords].entity, cache.ped, 90.0) and HasEntityClearLosToEntity(self.population[coords].entity, cache.ped, 17) then
            PlayPedAmbientSpeechNative(self.population[coords].entity, "GENERIC_BYE", "SPEECH_PARAMS_FORCE_NORMAL")
        end
        TaskAchieveHeading(self.population[coords].entity, heading, 5000)
        self.population[coords].hi = false
        self.population[coords].bye = true
    end

    self.loop = function()
        CreateThread(function()
            while true do
                local found = false
                local cooldown = 250
                local playerCoords = GetEntityCoords(cache.ped)
                for i = 1, #cfg["Population"] do
                    local locations = {}
                    if cfg["Population"][i].coords then
                        table.insert(locations, cfg["Population"][i].coords)
                    elseif cfg["Population"][i].entityModel then
                        local objects = GetGamePool("CObject")
                        for j = 1, #objects do
                            if GetEntityModel(objects[j]) == cfg["Population"][i].entityModel then
                                local offset = cfg["Population"][i].offset or vector4(0.0, 0.0, 0.0, 0.0)
                                local coords = GetOffsetFromEntityInWorldCoords(objects[j], offset.x, offset.y, offset.z)
                                local heading = GetEntityHeading(objects[j]) + offset.w
                                table.insert(locations, vector4(coords.x, coords.y, coords.z, heading))
                                FreezeEntityPosition(objects[j], true)
                            end
                        end
                    end
                    for j = 1, #locations do
                        local coords = vec3(locations[j].x, locations[j].y, locations[j].z)
                        local heading = locations[j].w
                        if #(coords - playerCoords) <= 50.0 then
                            if not self.population[coords] then
                                self.loadModel(cfg["Population"][i].model)
                                local entity = CreatePed(4, cfg["Population"][i].model, coords.x, coords.y, coords.z - 0.9, heading, false, false)
                                while not DoesEntityExist(entity) do
                                    Wait(0)
                                end
                                SetModelAsNoLongerNeeded(cfg["Population"][i].model)
                                SetPedDefaultComponentVariation(entity)
                                SetEntityInvincible(entity, true)
                                SetPedCanRagdoll(entity, false)
                                SetBlockingOfNonTemporaryEvents(entity, true)
                                SetEntityNoCollisionEntity(entity, cache.ped, false)
                                if cfg["Population"][i].target then
                                    local options = cfg["Population"][i].target(entity)
                                    if options and #options > 0 then
                                        exports.ox_target:addLocalEntity(entity, options)
                                    end
                                end
                                self.population[coords] = { entity = entity, hi = false, bye = true }
                            else
                                local insideInterior = GetInteriorFromEntity(cache.ped) ~= 0
                                local interiorId = GetInteriorAtCoords(coords)
                                local playerInteriorId = GetInteriorAtCoords(playerCoords)
                                local roomId = GetRoomKeyFromEntity(self.population[coords].entity)
                                local playerRoomId = GetRoomKeyFromEntity(cache.ped)
                                if #(coords - GetEntityCoords(self.population[coords].entity)) > 0.1 and GetScriptTaskStatus(self.population[coords].entity, "SCRIPT_TASK_GO_STRAIGHT_TO_COORD") == 7 then
                                    TaskGoStraightToCoord(self.population[coords].entity, coords.x, coords.y, coords.z, 1.0, -1, heading, 0.0)
                                end
                                if cfg["Population"][i].room then
                                    if insideInterior and interiorId == playerInteriorId and roomId == playerRoomId and not self.population[coords].hi then
                                        self.hi(coords, cfg["Population"][i].freezed)
                                    elseif (roomId ~= playerRoomId or not insideInterior or interiorId ~= playerInteriorId) and self.population[coords].hi then
                                        self.bye(coords, heading)
                                    end
                                elseif cfg["Population"][i].radius then
                                    if #(coords - playerCoords) <= cfg["Population"][i].radius then
                                        if not self.population[coords].hi then
                                            self.hi(coords, cfg["Population"][i].freezed)
                                        end
                                    elseif self.population[coords].hi then
                                        self.bye(coords, heading)
                                    end
                                else
                                    if insideInterior and interiorId == playerInteriorId and not self.population[coords].hi then
                                        self.hi(coords, cfg["Population"][i].freezed)
                                    elseif (not insideInterior or interiorId ~= playerInteriorId) and not self.population[coords].bye then
                                        self.bye(coords, heading)
                                    end
                                end
                            end
                            found = true
                        elseif self.population[coords] then
                            SetEntityAsMissionEntity(self.population[coords].entity, false, true)
                            DeleteEntity(self.population[coords].entity)
                            self.population[coords] = nil
                        end 
                    end
                end
                if not found then
                    cooldown = 500
                end
                Wait(cooldown)
            end
        end)
    end

    self.init = function()
        print("Inizializzazione...")
        self.reset()
    end

    self.onResourceStop = function()
        self.reset()
    end

    self.loop()

    return self
end

POPULATION = CreateClass()

LoadConfigurationFile({ "Population" }, POPULATION.init)

AddEventHandler("onResourceStop", POPULATION.onResourceStop)