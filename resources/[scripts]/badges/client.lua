TunnelV2 = module("lib/TunnelV2")
BADGES_CL = {}
TunnelV2.bindInterface("BADGES_CL", BADGES_CL)
BADGES_SV = TunnelV2.getInterface("BADGES_SV")

local function CreateClass()
    local self = {}

    self.inAction = false
    self.entities = {}
    self.anim = {
        dict = "paper_1_rcm_alt1-9",
        name = "player_one_dual-9"   
    }

    self.deleteAllEntities = function()
        for i = 1, #self.entities do
            if self.entities[i] and DoesEntityExist(self.entities[i]) then
                SetEntityAsMissionEntity(self.entities[i], false, true)
                DeleteEntity(self.entities[i])
            end
        end
    end

    self.badge = function(data, slot)
        if self.inAction or cache.vehicle or IsPedArmed(cache.ped, 4) then return end
        if not slot.metadata or not slot.metadata.badgeType then return end
        self.inAction = true
        local hash = GetHashKey(slot.metadata.badgeType)
        lib.requestModel(hash)
        local object = CreateObjectNoOffset(hash, 0.0, 0.0, 0.0, true, false, false)
        while not DoesEntityExist(object) do Wait(0) end
        table.insert(self.entities, object)
        SetModelAsNoLongerNeeded(hash)
        AttachEntityToEntity(object, cache.ped, GetPedBoneIndex(cache.ped, 28422), 0.1, -0.01, -0.05, 90.0, -1.90, 125.0, true, true, false, true, 1, true)
        lib.requestAnimDict(self.anim.dict)
        TaskPlayAnim(cache.ped, self.anim.dict, self.anim.name, 3.0, 1.0, -1, 48, 0.0, 0.0, 0.0, 0.0)
        Wait(3000)
        RemoveAnimDict(self.anim.dict)
        ClearPedTasks(cache.ped)
        SetEntityAsMissionEntity(object, false, true)
        DeleteObject(object)
        self.inAction = false
    end

    self.onResourceStop = function(resource)
        if resource == GetCurrentResourceName() then
            self.deleteAllEntities()
        end
    end

    return self
end

BADGES = CreateClass()

AddEventHandler("onResourceStop", BADGES.onResourceStop)

exports("badge", BADGES.badge)

-- prop_bcso_badge
-- prop_doa_badge
-- prop_dppd_badge
-- prop_fibb_badge
-- prop_iaa_badge
-- prop_lsia_badge
-- prop_lspd_badge
-- prop_lspp_badge
-- prop_lssd_badge
-- prop_nysp_badge
-- prop_pia_badge
-- prop_rhpd_badge
-- prop_sahp_badge
-- prop_sasp_badge
-- prop_saspa_badge