TunnelV2 = module("lib/TunnelV2")
NEWSPAPERS_CL = {}
TunnelV2.bindInterface("NEWSPAPERS_CL", NEWSPAPERS_CL)
NEWSPAPERS_SV = TunnelV2.getInterface("NEWSPAPERS_SV")

local function CreateClass()
    local self = {}

    self.opened = false
    self.prop = nil
    self.newspaperModel = `prop_cliff_paper`

    self.animationLoop = function()
        CreateThread(function()
            self.opened = true
            local createProp = function()
                lib.requestModel(self.newspaperModel)
                self.prop = CreateObject(self.newspaperModel, 0.0, 0.0, 0.0, true, true, true)
                SetModelAsNoLongerNeeded(self.newspaperModel)
                AttachEntityToEntity(self.prop, cache.ped, GetPedBoneIndex(cache.ped, 60309), 0.097, -0.028, -0.017, 107.4008, 3.2712, -10.508, true, true, false, true, 1, true)
            end
            while self.opened do
                if not IsEntityPlayingAnim(cache.ped, "amb@world_human_clipboard@male@idle_a", "idle_a", 3) then
                    lib.requestAnimDict("amb@world_human_clipboard@male@idle_a")
                    TaskPlayAnim(cache.ped, "amb@world_human_clipboard@male@idle_a", "idle_a", 8.0, -8.0, -1, 1, 0, false, false, false)
                end
                if not DoesEntityExist(self.prop) then
                    createProp()
                end
                Wait(0)
            end
            if DoesEntityExist(self.prop) then
                SetEntityAsMissionEntity(self.prop, false, true)
                DeleteEntity(self.prop)
            end
            StopAnimTask(cache.ped, "amb@world_human_clipboard@male@idle_a", "idle_a", 1.0)
            RemoveAnimDict("amb@world_human_clipboard@male@idle_a")
        end)
    end

    self.closeNUI = function(data, cb)
        self.opened = false
        SetNuiFocus(false, false)
        cb("ok")
    end

    self.openNUI = function(link)
        if self.opened then return end
        self.animationLoop()
        SetNuiFocus(true, true)
        SetCursorLocation(0.5, 0.5)
        SendNUIMessage({
            action = "Show",
            link = link
        })
    end

    self.onResourceStop = function(resource)
        if resource ~= GetCurrentResourceName() then 
            return
        end
        if self.prop and DoesEntityExist(self.prop) then
            SetEntityAsMissionEntity(self.prop, false, true)
            DeleteEntity(self.prop)
        end
    end

    self.newspaper = function(data, slot)        
        if not slot.metadata or not slot.metadata.link then
            return TriggerEvent("ox_lib:notify", {
                title = "Questo giornale è strapppato",
                type = "error",
            })
        end
        self.openNUI(slot.metadata.link)
    end

    return self
end

NEWSPAPERS = CreateClass()

RegisterNUICallback("Close", NEWSPAPERS.closeNUI)

AddEventHandler("onResourceStop", NEWSPAPERS.onResourceStop)

exports("newspaper", NEWSPAPERS.newspaper)

-- https://docs.google.com/document/d/e/2PACX-1vQi--m1wUWg79FdMyz7yTvHUiMOjuNAl00NU6D5blK5r1NtVy5hCCQ_EtiOVyNLZAALGuxrbdReLssS/pub?embedded=true