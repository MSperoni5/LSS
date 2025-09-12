TunnelV2 = module("lib/TunnelV2")
BINOCULARS_CL = {}
TunnelV2.bindInterface("BINOCULARS_CL", BINOCULARS_CL)
BINOCULARS_SV = TunnelV2.getInterface("BINOCULARS_SV")

local function CreateClass()
    local self = {}

    self.fov = { max = 70.0, min = 5.0 }
    self.zoomspeed = 10.0
    self.speed = { lr = 8.0, ud = 8.0 }
    self.active = false
    self.currentFov = (self.fov.max + self.fov.min) * 0.5

    self.hideHUDThisFrame = function()
        HideHelpTextThisFrame()
        HideHudAndRadarThisFrame()
        HideHudComponentThisFrame(1) -- Wanted Stars
        HideHudComponentThisFrame(2) -- Weapon icon
        HideHudComponentThisFrame(3) -- Cash
        HideHudComponentThisFrame(4) -- MP CASH
        HideHudComponentThisFrame(6)
        HideHudComponentThisFrame(7)
        HideHudComponentThisFrame(8)
        HideHudComponentThisFrame(9)
        HideHudComponentThisFrame(13) -- Cash Change
        HideHudComponentThisFrame(11) -- Floating Help Text
        HideHudComponentThisFrame(12) -- more floating help text
        HideHudComponentThisFrame(15) -- Subtitle Text
        HideHudComponentThisFrame(18) -- Game Stream
        HideHudComponentThisFrame(19) -- weapon wheel
    end

    self.checkInputRotation = function(cam, zoom)
        local rightAxisX = GetDisabledControlNormal(0, 220)
        local rightAxisY = GetDisabledControlNormal(0, 221)
        local rotation = GetCamRot(cam, 2)
        if rightAxisX ~= 0.0 or rightAxisY ~= 0.0 then
            new_z = rotation.z + rightAxisX * -1.0 * (self.speed.ud) * (zoom + 0.1)
            new_x = math.max(math.min(20.0, rotation.x + rightAxisY * -1.0 * (self.speed.lr) * (zoom + 0.1)), -89.5)
            SetCamRot(cam, new_x, 0.0, new_z, 2)
        end
    end

    self.handleZoom = function(cam)
        if IsDisabledControlJustPressed(0, 241) then -- Scrollup
            self.currentFov = math.max(self.currentFov - self.zoomspeed, self.fov.min)
        end
        if IsDisabledControlJustPressed(0, 242) then
            self.currentFov = math.min(self.currentFov + self.zoomspeed, self.fov.max)
        end
        local current_fov = GetCamFov(cam)
        if math.abs(self.currentFov - current_fov) < 0.1 then
            self.currentFov = current_fov
        end
        SetCamFov(cam, current_fov + (self.currentFov - current_fov) * 0.05)
    end

    self.binocular = function()
        if self.active or IsPedArmed(cache.ped, 4) then return end
        CreateThread(function()
            self.active = true
            if not cache.vehicle then
                TaskStartScenarioInPlace(cache.ped, "WORLD_HUMAN_BINOCULARS", 0, true)
                PlayPedAmbientSpeechNative(cache.ped, "GENERIC_CURSE_MED", "SPEECH_PARAMS_FORCE")
            end
            Wait(1500)
            SetTimecycleModifier("default")
            SetTimecycleModifierStrength(0.3)
            local scaleform = RequestScaleformMovie("BINOCULARS")
            while not HasScaleformMovieLoaded(scaleform) do
                Wait(0)
            end
            local cam = CreateCam("DEFAULT_SCRIPTED_FLY_CAMERA", true)
            AttachCamToEntity(cam, cache.ped, 0.0 , 0.0, 1.0, true)
            SetCamRot(cam, 0.0, 0.0, GetEntityHeading(cache.ped))
            SetCamFov(cam, self.currentFov)
            RenderScriptCams(true, false, 0, 1, 0)
            PushScaleformMovieFunction(scaleform, "SET_CAM_LOGO")
            PushScaleformMovieFunctionParameterInt(0) -- 0 for nothing, 1 for LSPD logo
            PopScaleformMovieFunctionVoid()
            LocalPlayer.state:set("invBusy", true, true)
            while self.active do
                DisableAllControlActions(0)
                if IsDisabledControlJustPressed(0, 177) then -- Toggle binoculars
                    PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", false)
                    ClearPedTasks(cache.ped)
                    self.active = false
                end
                local zoom = (1.0 / (self.fov.max - self.fov.min)) * (self.currentFov - self.fov.min)
                self.checkInputRotation(cam, zoom)
                self.handleZoom(cam)
                self.hideHUDThisFrame()
                DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255)
                Wait(0)
            end
            ClearTimecycleModifier()
            RenderScriptCams(false, false, 0, 1, 0)
            SetScaleformMovieAsNoLongerNeeded(scaleform)
            DestroyCam(cam, false)
            SetNightvision(false)
            SetSeethrough(false)
            self.currentFov = (self.fov.max + self.fov.min) * 0.5
            Wait(2000)
            LocalPlayer.state:set("invBusy", false, true)
        end)
    end

    return self
end

BINOCULARS = CreateClass()

exports("binocular", BINOCULARS.binocular)