TunnelV2 = module("lib/TunnelV2")
HUD_CL = {}
TunnelV2.bindInterface("HUD_CL", HUD_CL)
HUD_SV = TunnelV2.getInterface("HUD_SV")

local function CreateClass()
    local self = {}

    -- self.onBeltCommand = function()

    -- end

    self.getMinimapDimensions = function()
        local safezoneSize = GetSafeZoneSize()
        local aspectRatio = GetAspectRatio(false)

        if aspectRatio > 2 then aspectRatio = 16 / 9 end

        local screenWidth, screenHeight = GetActiveScreenResolution()
        local xScale = 1.0 / screenWidth
        local yScale = 1.0 / screenHeight
        local minimap = {
            width = xScale * (screenWidth / (4 * aspectRatio)),
            height = yScale * (screenHeight / 5.674),
            leftX = xScale * (screenWidth * (1.0 / 20.0 * ((math.abs(safezoneSize - 1.0)) * 10))),
            bottomY = 1.0 - yScale * (screenHeight * (1.0 / 20.0 * ((math.abs(safezoneSize - 1.0)) * 10)))
        }
        
        if aspectRatio > 2 then
            minimap.leftX = minimap.leftX + minimap.width * 0.845
            minimap.width = minimap.width * 0.76
        elseif aspectRatio > 1.8 then
            minimap.leftX = minimap.leftX + minimap.width * 0.2225
            minimap.width = minimap.width * 0.995
        end
        
        minimap.topY = minimap.bottomY - minimap.height

        return {
            width = minimap.width * screenWidth, -- px
            height = minimap.height * screenHeight, -- px
            left = minimap.leftX * 100, -- %
            top = minimap.topY * 100 -- %
        }
    end

    self.customWeaponMovement = GetResourceKvpString("customWeaponMovement") == "true"

    self.toggleCustomWeaponMovement = function()
        self.customWeaponMovement = not self.customWeaponMovement
        SetResourceKvp("customWeaponMovement", self.customWeaponMovement and "true" or "false")
        TriggerEvent("ox_lib:notify", {
            title = "Presa arma: " .. (self.customWeaponMovement and "attivata" or "disattivata"),
            type = "success"
        })
    end

    self.aimAnim = GetResourceKvpString("aimAnim") or nil
    self.aimWeapons = { `WEAPON_PISTOL`, `WEAPON_COMBATPISTOL`, `WEAPON_APPISTOL`, `WEAPON_PISTOL50`, `WEAPON_SNSPISTOL`, `WEAPON_HEAVYPISTOL`, `WEAPON_VINTAGEPISTOL`, `WEAPON_MARKSMANPISTOL`, `WEAPON_MACHINEPISTOL`, `WEAPON_VINTAGEPISTOL`, `WEAPON_PISTOL_MK2`, `WEAPON_SNSPISTOL_MK2`, `WEAPON_FLAREGUN`, `WEAPON_STUNGUN`, `WEAPON_REVOLVER` }
    self.aimAnims = {
        ["Gangster"] = {
            dict = "combat@aim_variations@1h@gang",
            anim = "aim_variation_a"
        },
        ["Cowboy"] = {
            dict = "combat@aim_variations@1h@hillbilly",
            anim = "aim_variation_a"
        }
    }

    self.setAimAnim = function(anim)
        self.aimAnim = anim
        SetResourceKvp("aimAnim", anim)
        TriggerEvent("ox_lib:notify", {
            title = "Cambiato stile mira in: " .. anim,
            type = "success"
        })
    end

    self.updateAimAnim = function()
        if self.aimAnim and self.aimAnims[self.aimAnim] then
            local anim = self.aimAnims[self.aimAnim]
            local _, hash = GetCurrentPedWeapon(cache.ped, true)
            if 
                not IsPedDeadOrDying(cache.ped, true)
                and IsPedArmed(cache.ped, 4)
                and lib.table.contains(self.aimWeapons, hash)
                and not cache.vehicle
                and IsPlayerFreeAiming(cache.playerId)
                and not GetIsTaskActive(cache.ped, 3)
            then
                if not IsEntityPlayingAnim(cache.ped, anim.dict, anim.anim, 3) then
                    lib.requestAnimDict(anim.dict)
                    TaskPlayAnim(cache.ped, anim.dict, anim.anim, 8.0, 2.5, -1, 49, 0, 0, 0, 0)
                    RemoveAnimDict(anim.dict)
                    SetEnableHandcuffs(cache.ped, true)
                end
            elseif IsEntityPlayingAnim(cache.ped, anim.dict, anim.anim, 3) then
                ClearPedSecondaryTask(cache.ped)
                SetEnableHandcuffs(cache.ped, false)
            end
        end
    end

    self.loadClipSet = function(clipSet)
        RequestClipSet(clipSet)
        while not HasClipSetLoaded(clipSet) do
            Wait(0)
        end
    end

    self.aim = {
        ing = false,
        intensity = 0.1,
        focus = {
            can = true,
            ing = false,
            msMaxDuration = 5000,
            msCooldown = 10000,
            timer = 0,
        }
    }
    self.weaponsNoShaking = { `weapon_dagger`, `weapon_bat`, `weapon_bottle`, `weapon_crowbar`, `weapon_unarmed`, `weapon_flashlight`, `weapon_golfclub`, `weapon_hammer`, `weapon_hatchet`, `weapon_knuckle`, `weapon_knife`, `weapon_machete`, `weapon_switchblade`, `weapon_nightstick`, `weapon_wrench`, `weapon_battleaxe`, `weapon_poolcue`, `weapon_stone_hatchet`, `weapon_candycane`, `weapon_petrolcan`, `gadget_parachute`, `weapon_hazardcan`, `weapon_fertilizercan` }

    self.updateAimShaking = function()
        local _, hash = GetCurrentPedWeapon(cache.ped, true)
        if not lib.table.contains(self.weaponsNoShaking, hash) then
            if IsPlayerFreeAiming(cache.playerId) then
                if not self.aim.focus.can and IsControlJustReleased(0, 19) then
                    self.aim.focus.can = true
                end
                if IsControlPressed(0, 19) and self.aim.focus.can then
                    local timer = GetGameTimer()
                    if not self.aim.focus.ing then
                        if timer - self.aim.focus.timer > self.aim.focus.msCooldown then
                            -- print("Inizio focus")
                            AnimpostfxPlay("FocusIn", 1000, true)
                            self.aim.focus.ing = true
                            self.aim.focus.timer = GetGameTimer()
                        else
                            self.aim.focus.can = not IsControlPressed(0, 19)
                        end
                    else
                        if timer - self.aim.focus.timer > self.aim.focus.msMaxDuration then
                            AnimpostfxStop("FocusIn")
                            AnimpostfxPlay("FocusOut", 1000, false)
                            CreateThread(function()
                                Wait(1000)
                                AnimpostfxStop("FocusOut")
                            end)
                            -- print("Fine focus forzato")
                            self.aim.focus.ing = false
                            self.aim.focus.can = not IsControlPressed(0, 19)
                            self.aim.focus.timer = GetGameTimer()
                        end
                    end
                else
                    if self.aim.focus.ing then
                        AnimpostfxStop("FocusIn")
                        AnimpostfxPlay("FocusOut", 1000, false)
                        CreateThread(function()
                            Wait(1000)
                            AnimpostfxStop("FocusOut")
                        end)
                        -- print("Fine focus voluto")
                        self.aim.focus.ing = false
                        self.aim.focus.can = not IsControlPressed(0, 19)
                    end
                end
                if self.aim.focus.ing then
                    if self.aim.ing then
                        self.aim.ing = false
                        StopGameplayCamShaking(false)
                    end
                else
                    if not self.aim.ing then
                        self.aim.ing = true
                        ShakeGameplayCam("DRUNK_SHAKE", self.aim.intensity)
                    end
                end
            else
                if self.aim.focus.ing then
                    AnimpostfxStop("FocusIn")
                    AnimpostfxPlay("FocusOut", 1000, false)
                    CreateThread(function()
                        Wait(1000)
                        AnimpostfxStop("FocusOut")
                    end)
                    self.aim.focus.ing = false
                    self.aim.focus.can = not IsControlPressed(0, 19)
                    self.aim.focus.timer = 0
                end
                if self.aim.ing then
                    self.aim.ing = false
                    StopGameplayCamShaking(false)
                end
            end
        else
            if self.aim.focus.ing then
                self.aim.focus.ing = false
            end
            if self.aim.ing then
                self.aim.ing = false
                StopGameplayCamShaking(false)
            end
        end
    end

    self.init = function()
        CreateThread(function()
            while true do
                -- aim shaking
                self.updateAimShaking()

                -- weapon movement
                if self.customWeaponMovement and IsPedArmed(cache.ped, 4) and not cache.vehicle then
                    self.loadClipSet("move_ped_wpn_jerrycan_generic")
                    SetPedWeaponMovementClipset(cache.ped, "move_ped_wpn_jerrycan_generic", 0.50)
                    RemoveClipSet("move_ped_wpn_jerrycan_generic")
                else
                    ResetPedWeaponMovementClipset(cache.ped, 0.0)
                end

                -- aim anim
                self.updateAimAnim()

                -- cover
                SetPedConfigFlag(cache.ped, 245, true)
                if IsPedInCover(cache.ped, 1) and not IsPedAimingFromCover(cache.ped, 1) then
                    HideHudComponentThisFrame(14)
                end	

                -- disablita capriola
                if IsPedArmed(cache.ped, 4) and IsControlPressed(0, 25) then
                    DisableControlAction(0, 22, true)
                end

                -- disabilita auto helmet
                SetPedConfigFlag(cache.ped, 35, false)
                
                -- radar
                DisplayRadar(cache.vehicle and true or false)

                -- disabilita climbing veloce
                if IsPlayerClimbing(cache.playerId) and IsControlPressed(0, 32) then
                    DisableControlAction(0, 21, true)
                end

                local speed, fuel, metricMeasurements, waypoint, meters = 0, { enabled = false, level = 0 }, ShouldUseMetricMeasurements(), { direction = false, distance = "" }, 0
                if cache.vehicle and DoesEntityExist(cache.vehicle) then
                    speed = GetEntitySpeed(cache.vehicle)
                    speed = metricMeasurements and speed * 3.6 or speed * 2.236936
                    speed = math.floor(speed)
                    fuel = {
                        termic = not GetIsVehicleElectric(GetEntityModel(cache.vehicle)),
                        level = math.ceil(GetVehicleFuelLevel(cache.vehicle))
                    }

                    if GetResourceState("meters") == "started" then
                        meters = exports.meters:getVehicleMeters(cache.vehicle)
                    end
                    if ShouldUseMetricMeasurements() then
                        local km = meters / 1000
                        meters = string.format("%.0fkm", km)
                    else
                        local mi = meters / 1609.344
                        meters = string.format("%.0fmi", mi)
                    end

                    local function getWaypointCoords()
                        local waypointHandle = GetFirstBlipInfoId(8)
                        if waypointHandle ~= 0 then
                            return GetBlipInfoIdCoord(waypointHandle)
                        end
                        return nil
                    end
                    local waypointCoords = getWaypointCoords()
                    if waypointCoords then
                        local retval, direction, vehicle, distToNxJunction = GenerateDirectionsToCoord(waypointCoords.x, waypointCoords.y, waypointCoords.z, false)
                        local arrows = {
                            [5] = "circle-up",
                            [2] = "circle-up",
                            [1] = "circle-down",
                            [3] = "circle-left",
                            [4] = "circle-right",
                            [6] = "circle-left",
                            [7] = "circle-right"
                        }
                        if arrows[direction] then
                            local function MetersToFeet(meters)
                                return meters / 0.3048
                            end
                            local function Dist(a, b)
                                local rx = a.x - b.x
                                local ry = a.y - b.y
                                local rz = a.z - b.z
                                return math.sqrt(rx * rx + ry * ry + rz * rz)
                            end
                            local distance = math.round(Dist(GetEntityCoords(cache.ped), waypointCoords))
                            local result = nil
                            if metricMeasurements then
                                local km = distance / 1000
                                if km >= 1 then
                                    result = string.format("%.2fkm", km)
                                else
                                    result = string.format("%dm", distance)
                                end
                            else
                                local mi = distance / 1609.344
                                if mi >= 0.10 then
                                    result = string.format("%.2fmi", mi)
                                else
                                    result = string.format("%.0fft", MetersToFeet(distance))
                                end
                            end
                            waypoint.direction = arrows[direction]
                            waypoint.distance = result
                        end
                    end
                end

                -- hud
                SendNUIMessage({
                    action = "Update",
                    minimap = self.getMinimapDimensions(),
                    hide = IsRadarHidden() or IsPauseMenuActive(),
                    vehicle = cache.vehicle,
                    speed = speed,
                    fuel = fuel,
                    metricMeasurements = metricMeasurements,
                    waypoint = waypoint,
                    meters = meters,
                })
                Wait(0)
            end
        end)
    end

    self.onResourceStop = function(resource)
        if resource ~= GetCurrentResourceName() then
            return 
        end
        AnimpostfxStop("FocusIn")
        AnimpostfxStop("FocusOut")
    end
    
    self.init()

    return self
end

HUD = CreateClass()

AddEventHandler("onResourceStop", HUD.onResourceStop)

-- RegisterCommand("belt", HUD.onBeltCommand)
-- RegisterKeyMapping("belt", "Sicurezza veicolo", "keyboard", "B")

lib.registerRadial({
    id = "aimMenu",
    items = {
        {
            label = "Professionale",
            icon = "user-tie",
            onSelect = function()
                HUD.setAimAnim("Professionale") 
            end
        },
        {
            label = "Gangster",
            icon = "skull",
            onSelect = function()
                HUD.setAimAnim("Gangster")
            end
        },
        {
            label = "Cowboy",
            icon = "hat-cowboy",
            onSelect = function()
                HUD.setAimAnim("Cowboy")
            end
        },
    }
})

lib.registerRadial({
    id = "preferencesMenu",
    items = {
        {
            label = "Stile Mira",
            icon = "crosshairs",
            menu = "aimMenu"
        },
        {
            label = "Presa Arma",
            icon = "person-rifle",
            onSelect = HUD.toggleCustomWeaponMovement
        },
        {
            label = "Waypoint",
            icon = "map-location-dot",
            onSelect = function()
                ExecuteCommand("waypoint")
            end
        },
    }
})

lib.addRadialItem({
    {
        id = "preferences",
        label = "Preferenze",
        icon = "star",
        menu = "preferencesMenu"
    },
})

-- wx = {}

-- wx.drunkAimingPower = 0.1
-- wx.whitelistedWeapons = {}

-- local drunkAiming = false
    
-- function Drunk()
--     local playerPed = PlayerPedId()
--     local playerId = PlayerId()

--     local _, weapon = GetCurrentPedWeapon(cache.ped, false)
--     if not wx.whitelistedWeapons[weapon] then
--         if IsPlayerFreeAiming(playerId) then
--             DrunkRecoil()
--         else
--             if drunkAiming then
--                 drunkAiming = false
--                 StopGameplayCamShaking(false)
--             end
--         end
--     end
-- end

-- function DrunkRecoil()
--     if not drunkAiming then
--         drunkAiming = true
--         ShakeGameplayCam("DRUNK_SHAKE", wx.drunkAimingPower)
--     end
-- end

-- Citizen.CreateThread(function()
--     while true do
--         Citizen.Wait(0)
--         local sleep = true
--         if IsPedArmed(PlayerPedId(), 6) then
--             sleep = false
--             Drunk()
--         end
--         if sleep then
--             Wait(1000)
--         end
--     end
-- end)