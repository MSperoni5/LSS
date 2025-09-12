TunnelV2 = module("lib/TunnelV2")
WHEELCHAIRS_CL = {}
TunnelV2.bindInterface("WHEELCHAIRS_CL", WHEELCHAIRS_CL)
WHEELCHAIRS_SV = TunnelV2.getInterface("WHEELCHAIRS_SV")

local function CreateClass()
    local self = {}

    self.wheelchairModel = `prop_wheelchair_01`
    self.animDict = { 
        sit = "missfinale_c2leadinoutfin_c_int",
        pickUp = "anim@heists@box_carry@",
        take = "pickup_object"
    }
    
    self.loadModel = function(model)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(0)
        end
    end

    self.loadAnimDict = function(animDict)
        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do
            Wait(0)
        end
    end

    self.deleteWheelchair = function(entity)
        if entity and DoesEntityExist(entity) then
            SetEntityAsMissionEntity(entity, false, true)
            DeleteEntity(entity)
        end
    end

    self.createWheelchair = function(coords)
        coords = coords or vector3(0.0, 0.0, 0.0)
        self.loadModel(self.wheelchairModel)
        local entity = CreateObjectNoOffset(self.wheelchairModel, coords, true, true, false)
        SetModelAsNoLongerNeeded(self.wheelchairModel)
        return entity
    end

    self.sit = function(entity)
        NetworkRegisterEntityAsNetworked(entity)
        while not NetworkGetEntityIsNetworked(entity) do
            Wait(0)
        end
        local netId = NetworkGetNetworkIdFromEntity(entity)
        if WHEELCHAIRS_SV.isInUse(entity) then
            return TriggerEvent("ox_lib:notify", {
                title = "La carrozzina è in uso",
                type = "error"
            })
        end
        WHEELCHAIRS_SV._updateWheelchair(netId, true)
        NetworkRequestControlOfEntity(entity)
        self.loadAnimDict(self.animDict.sit)
        AttachEntityToEntity(cache.ped, entity, 0, 0, 0.0, 0.4, 0.0, 0.0, 180.0, 0.0, false, false, false, false, 2, true)
        local entityHeading = GetEntityHeading(entity)
        while IsEntityAttachedToEntity(cache.ped, entity) do
            local speed = -0.01
            if IsControlPressed(0, 21) then
                speed = -0.02
            end
            if IsControlPressed(1,  34) then
                entityHeading = entityHeading + 0.4
                if entityHeading > 360 then
                    entityHeading = 0
                end
                SetEntityHeading(entity,  entityHeading)
                if speed < -0.015 then
                    speed = -0.015
                end
            end
            if IsControlPressed(1,  9) then
                entityHeading = entityHeading - 0.4
                if entityHeading < 0 then
                    entityHeading = 360
                end
                SetEntityHeading(entity,  entityHeading)
                if speed < -0.015 then
                    speed = -0.015
                end
            end
            if IsControlPressed(0, 32) then
                local x, y, z  = table.unpack(GetEntityCoords(entity) + GetEntityForwardVector(entity) * speed)
                SetEntityCoords(entity, x, y, z)
                PlaceObjectOnGroundProperly(entity)
            end
            if IsControlPressed(0, 33) then
                local x, y, z  = table.unpack(GetEntityCoords(entity) + GetEntityForwardVector(entity) * 0.005)
                SetEntityCoords(entity, x, y, z)
                PlaceObjectOnGroundProperly(entity)
            end
            if IsPedDeadOrDying(cache.ped) then
                DetachEntity(cache.ped, true, true)
            end
            if not IsEntityPlayingAnim(cache.ped, self.animDict.sit, "_leadin_loop2_lester", 3) then
                TaskPlayAnim(cache.ped, self.animDict.sit, "_leadin_loop2_lester", 8.0, 8.0, -1, 69, 1, false, false, false)
            end
            if IsControlJustPressed(0, 73) then
                DetachEntity(cache.ped, true, true)
                local x, y, z = table.unpack(GetEntityCoords(entity) + GetEntityForwardVector(entity) * - 0.7)
                SetEntityCoords(cache.ped, x, y, z)
            end
            Wait(0)
        end
        StopAnimTask(cache.ped, self.animDict.sit, "_leadin_loop2_lester", 1.0)
        RemoveAnimDict(self.animDict.sit)
        WHEELCHAIRS_SV._updateWheelchair(netId, false)
    end

    self.pickUp = function(entity)
        NetworkRegisterEntityAsNetworked(entity)
        while not NetworkGetEntityIsNetworked(entity) do
            Wait(0)
        end
        local netId = NetworkGetNetworkIdFromEntity(entity)
        if WHEELCHAIRS_SV.isInUse(entity) then
            return TriggerEvent("ox_lib:notify", {
                title = "La carrozzina è in uso",
                type = "error"
            })
        end
        WHEELCHAIRS_SV._updateWheelchair(netId, true)
        NetworkRequestControlOfEntity(entity)
        self.loadAnimDict(self.animDict.pickUp)
        AttachEntityToEntity(entity, cache.ped, GetPedBoneIndex(cache.ped, 28422), 0.0, -0.3, -0.73, 195.0, 180.0, 180.0, 0.0, false, false, true, false, 2, true)
        while IsEntityAttachedToEntity(entity, cache.ped) do
            if not IsEntityPlayingAnim(cache.ped, self.animDict.pickUp, "idle", 3) then
                TaskPlayAnim(cache.ped, self.animDict.pickUp, "idle", 8.0, 8.0, -1, 50, 0, false, false, false)
            end
            if IsPedDeadOrDying(cache.ped) then
                DetachEntity(entity, true, true)
            end
            if IsControlJustPressed(0, 73) then
                DetachEntity(entity, true, true)
            end
            Wait(0)
        end
        StopAnimTask(cache.ped, self.animDict.pickUp, "idle", 1.0)
        RemoveAnimDict(self.animDict.pickUp)
        WHEELCHAIRS_SV._updateWheelchair(netId, false)
    end
    
    self.take = function(entity)
        NetworkRegisterEntityAsNetworked(entity)
        while not NetworkGetEntityIsNetworked(entity) do
            Wait(0)
        end
        local netId = NetworkGetNetworkIdFromEntity(entity)
        if WHEELCHAIRS_SV.isInUse(entity) then
            return TriggerEvent("ox_lib:notify", {
                title = "La carrozzina è in uso",
                type = "error"
            })
        end
        if WHEELCHAIRS_SV.giveWheelchair() then
            self.loadAnimDict(self.animDict.take)
            TaskPlayAnim(cache.ped, self.animDict.take, "pickup_low", 2.0, 2.0, -1, 0, 0, false, false, false)
            RemoveAnimDict(self.animDict.take)
            self.deleteWheelchair(entity)
        end
    end

    self.wheelchair = function(data, slot)
        exports.ox_inventory:useItem(data, function(data)
            if data then
                self.pickUp(self.createWheelchair())
            end
        end)
    end

    exports.ox_target:addModel(self.wheelchairModel, {
        {
            label = "Usa",
            icon = "fa-solid fa-wheelchair",
            distance = 2.0,
            onSelect = function(data)
                self.sit(data.entity)
            end,
        },
        {
            label = "Porta",
            icon = "fa-solid fa-up-down-left-right",
            distance = 2.0,
            onSelect = function(data)
                self.pickUp(data.entity)
            end,
        },
        {
            label = "Prendi",
            icon = "fa-solid fa-hand-fist",
            distance = 2.0,
            onSelect = function(data)
                self.take(data.entity)
            end,
        }
    })

    return self
end

WHEELCHAIRS = CreateClass()

exports("wheelchair", WHEELCHAIRS.wheelchair)