TunnelV2 = module("lib/TunnelV2")
METALDETECTORS_CL = {}
TunnelV2.bindInterface("METALDETECTORS_CL", METALDETECTORS_CL)
METALDETECTORS_SV = TunnelV2.getInterface("METALDETECTORS_SV")

local function CreateClass()
    local self = {}

    self.entitiesBoxes = {}

    self.doesEntityBoxExist = function(entity)
        return self.entitiesBoxes[entity] ~= nil
    end

    self.removeEntityBox = function(entity)
        if self.doesEntityBoxExist(entity) then
            self.entitiesBoxes[entity]:remove()
            self.entitiesBoxes[entity] = nil
        end
    end

    self.removeAllOldEntitiesBoxes = function(pool)
        for entity, box in pairs(self.entitiesBoxes) do
            local found = false
            for i = 1, #pool do
                if pool[i] == entity then
                    found = true
                    break
                end
            end
            if not found then
                self.removeEntityBox(entity)
            end
        end
    end

    self.removeAllEntitiesBoxes = function()
        for entity, box in pairs(self.entitiesBoxes) do
            self.removeEntityBox(entity)
        end
    end

    self.addEntityBox = function(entity)
        local model = cfg["MetalDetectors"].Models[GetEntityModel(entity)]
        if not self.doesEntityBoxExist(entity) and model then
            local coords = GetOffsetFromEntityInWorldCoords(entity, model.offset.x, model.offset.y, model.offset.z)
            FreezeEntityPosition(entity, true)
            self.entitiesBoxes[entity] = lib.zones.box({
                coords = coords,
                size = model.size,
                rotation = GetEntityHeading(entity),
                onEnter = function(box)
                    METALDETECTORS_SV._onPedEnterMetalDetector(coords)
                end,
                debug = cfg["MetalDetectors"].Debug
            })
        end
    end

    self.soundAlarm = function(coords)
        local soundId = GetSoundId()
        PlaySoundFromCoord(soundId, "VEHICLES_HORNS_AMBULANCE_WARNING", coords.x, coords.y, coords.z, nil, false, 10.0, false)
        CreateThread(function()
            Wait(1000)
            StopSound(soundId)
            ReleaseSoundId(soundId)
        end)
    end

    self.init = function()
        CreateThread(function()
            while true do
                local pool = GetGamePool("CObject")
                self.removeAllOldEntitiesBoxes(pool)
                for i = 1, #pool do
                    self.addEntityBox(pool[i])
                end
                Wait(cfg["MetalDetectors"].Debug and 0 or 5000)
            end
        end)
    end

    self.init()

    self.onConfigRefresh = function()
        self.removeAllEntitiesBoxes()
    end

    self.onResourceStop = function(resourceName)
        if resourceName == GetCurrentResourceName() then
            self.removeAllEntitiesBoxes()
        end
    end

    return self
end

METALDETECTORS = CreateClass()

METALDETECTORS_CL.soundAlarm = METALDETECTORS.soundAlarm

LoadConfigurationFile({ "MetalDetectors" }, METALDETECTORS.onConfigRefresh)

AddEventHandler("onResourceStop", METALDETECTORS.onResourceStop)