TunnelV2 = module("lib/TunnelV2")
CRUTCHES_CL = {}
TunnelV2.bindInterface("CRUTCHES_CL", CRUTCHES_CL)
CRUTCHES_SV = TunnelV2.getInterface("CRUTCHES_SV")

local function CreateClass()
    local self = {}

    self.currentResource = GetCurrentResourceName()
    self.crutchObject = nil
    self.clipSet = "move_lester_CaneUp"
    self.crutchModel = `prop_mads_crutch01`
    self.unarmed = `WEAPON_UNARMED`
    self.disableSprint = true
    self.disableWeapons = true
    self.localization = {
        ["ragdoll"] = "Non puoi usare la stampella mentre sei in ragdoll",
        ["falling"] = "Non puoi usare la stampella mentre stai cadendo",
        ["combat"] = "Non puoi usare la stampella mentre sei in combattimento",
        ["dead"] = "Non puoi usare la stampella mentre sei morto",
        ["vehicle"] = "Non puoi usare la stampella mentre sei in un veicolo",
        ["weapon"] = "Non puoi usare la stampella mentre hai una arma in mano",    
    }
    self.isUsingCrutch = false
    self.crutchObject = nil
    self.walkStyle = nil

    self.loadClipSet = function(clipSet)
        RequestClipSet(clipSet)
        while not HasClipSetLoaded(clipSet) do
            Wait(0)
        end
    end

    self.loadModel = function(model)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(0)
        end
    end

    self.deleteCrutchObject = function()
        if self.crutchObject and DoesEntityExist(self.crutchObject) then
            SetEntityAsMissionEntity(self.crutchObject, false, true)
            DeleteEntity(self.crutchObject)
        end
    end

    self.createCrutch = function()
        self.loadModel(self.crutchModel)
        self.crutchObject = CreateObjectNoOffset(self.crutchModel, vector3(0.0, 0.0, 0.0), true, true, false)
        SetModelAsNoLongerNeeded(self.crutchModel)
        AttachEntityToEntity(self.crutchObject, cache.ped, 70, 1.18, -0.36, -0.20, -20.0, -87.0, -20.0, true, true, false, true, 1, true)
    end

    self.frameThread = function()
        CreateThread(function()
            while self.isUsingCrutch do
                SetPedCanPlayAmbientAnims(cache.ped, false)
                Wait(0)
            end
        end)
    end

    self.mainThread = function()
        CreateThread(function()
            while self.isUsingCrutch do
                local hasWeapon, _weaponHash = GetCurrentPedWeapon(cache.ped, true)
                if hasWeapon then
                    if self.disableWeapons then
                        TriggerEvent("ox_inventory:disarm", true)
                    elseif not self.isCrutchHidden then
                        self.isCrutchHidden = true
                        self.deleteCrutchObject()
                    end
                elseif IsPedInAnyVehicle(cache.ped, true) then
                    if not self.isCrutchHidden then
                        self.isCrutchHidden = true
                        self.deleteCrutchObject()
                    end
                elseif not DoesEntityExist(self.crutchObject) then
                    Wait(750)
                    self.createCrutch()
                    self.isCrutchHidden = false
                elseif not IsEntityAttachedToEntity(self.crutchObject, cache.ped) then
                    self.deleteCrutchObject()
                    self.createCrutch()
                end
                Wait(250)
            end
        end)
    end

    self.canPlayerEquipCrutch = function()
        local hasWeapon, _weaponHash = GetCurrentPedWeapon(cache.ped, true)
        if hasWeapon then
            return false, self.localization["weapon"]
        elseif IsPedInAnyVehicle(cache.ped, false) then
            return false, self.localization["vehicle"]
        elseif IsEntityDead(cache.ped) then
            return false, self.localization["dead"]
        elseif IsPedInMeleeCombat(cache.ped) then
            return false, self.localization["combat"]
        elseif IsPedFalling(cache.ped) then
            return false, self.localization["falling"]
        elseif IsPedRagdoll(cache.ped) then
            return false, self.localization["ragdoll"]
        end
        return true
    end

    self.equipCrutch = function()
        local canEquip, msg = self.canPlayerEquipCrutch()
        if not canEquip then
            TriggerEvent("ox_lib:notify", {
                title = msg,
                type = "error"
            })
            return
        end

        self.loadClipSet(self.clipSet)
        SetPedMovementClipset(cache.ped, self.clipSet, 1.0)
        RemoveClipSet(self.clipSet)

        self.createCrutch()
        self.isUsingCrutch = true

        if self.disableSprint then
            SetPlayerSprint(PlayerId(), false)
        end

        self.frameThread()
        self.mainThread()
    end

    self.unequipCrutch = function()
        self.isUsingCrutch = false
        self.deleteCrutchObject()

        if self.disableSprint then
            SetPlayerSprint(PlayerId(), true)
        end

        if self.walkStyle then
            self.loadClipSet(self.walkStyle)
            SetPedMovementClipset(cache.ped, self.walkStyle, 1.0)
            RemoveClipSet(self.walkStyle)
        else
            ResetPedMovementClipset(cache.ped, 1.0)
        end
    end

    self.toggleCrutch = function()
        if self.isUsingCrutch then
            self.unequipCrutch()
        else
            self.equipCrutch()
        end
    end

    self.setWalkStyle = function(walkStyle)
        self.walkStyle = walkStyle
    end

    self.onResourceStop = function(resource)
        if resource ~= self.currentResource then
            return
        end
        self.unequipCrutch()
    end

    return self
end

CRUTCHES = CreateClass()

exports("setWalkStyle", CRUTCHES.setWalkStyle)
exports("equipCrutch", CRUTCHES.equipCrutch)
exports("unequipCrutch", CRUTCHES.unequipCrutch)
exports("toggleCrutch", CRUTCHES.toggleCrutch)

RegisterNetEvent("crutches:equipCrutch", CRUTCHES.equipCrutch)
RegisterNetEvent("crutches:unequipCrutch", CRUTCHES.unequipCrutch)
RegisterNetEvent("crutches:toggleCrutch", CRUTCHES.toggleCrutch)

AddEventHandler("onResourceStop", CRUTCHES.onResourceStop)