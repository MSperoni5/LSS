TunnelV2 = module("lib/TunnelV2")
SPEEDTRAPS_CL = {}
TunnelV2.bindInterface("SPEEDTRAPS_CL", SPEEDTRAPS_CL)
SPEEDTRAPS_SV = TunnelV2.getInterface("SPEEDTRAPS_SV")

local function CreateClass()
    local self = {}

    self.zones = {}
    self.entities = {}

    self.removeEntities = function()
        for i = 1, #self.entities do
            if self.entities[i] and DoesEntityExist(self.entities[i]) then
                SetEntityAsMissionEntity(self.entities[i], false, true)
                DeleteEntity(self.entities[i])
            end
        end
        self.entities = {}
    end

    self.getHeadingFromCoords = function(coordA, coordB)
        local dx = coordB.x - coordA.x
        local dy = coordB.y - coordA.y
        local heading = math.deg(math.atan2(dy, dx))
        if heading < 0 then
            heading = heading + 360
        end
        return heading
    end

    self.addEntities = function()
        self.removeEntities()
        for i = 1, #cfg["SpeedTraps"].Locations do
            lib.requestModel(cfg["SpeedTraps"].Model)
            local obj = CreateObject(cfg["SpeedTraps"].Model, cfg["SpeedTraps"].Locations[i].coords.x, cfg["SpeedTraps"].Locations[i].coords.y, cfg["SpeedTraps"].Locations[i].coords.z - 1.0, false, false, false)
            while not DoesEntityExist(obj) do
                Wait(0)
            end
            table.insert(self.entities, obj)
            SetEntityHeading(obj, self.getHeadingFromCoords(cfg["SpeedTraps"].Locations[i].coords, cfg["SpeedTraps"].Locations[i].points[2]) + 90.0)
            FreezeEntityPosition(obj, true)
            SetModelAsNoLongerNeeded(cfg["SpeedTraps"].Model)
        end
    end

    self.removeZones = function()
        for i = 1, #self.zones do
            if self.zones[i] then
                self.zones[i]:remove()
            end
        end
        self.zones = {}
    end

    self.stopCapturing = function()
        self.capturing = false
    end

    self.getVehicleLightsSnapshot = function(vehicle)
        local snapshot = {}
        local _, low, high = GetVehicleLightsState(vehicle)
        snapshot.headlights = (low == 1)
        snapshot.highbeams = (high == 1)
        snapshot.brakes = IsControlPressed(0, 72)
        snapshot.interior = IsVehicleInteriorLightOn(vehicle)
        snapshot.neons = {}
        for i = 0, 3 do
            snapshot.neons[i] = IsVehicleNeonLightEnabled(vehicle, i)
        end
        return snapshot
    end

    self.startCapturing = function(i)
        if self.capturing then return end
        CreateThread(function()
            self.capturing = true
            while self.capturing do
                local entity = GetVehiclePedIsIn(cache.ped, false)
                if entity and DoesEntityExist(entity) and GetPedInVehicleSeat(entity, -1) == cache.ped then
                    local mph = math.floor(GetEntitySpeed(entity) * 2.236936)
                    if mph > cfg["SpeedTraps"].Locations[i].speed then
                        local vehicle = {
                            coords = GetEntityCoords(entity),
                            rotation = GetEntityRotation(entity),
                            properties = lib.getVehicleProperties(entity),
                            lights = self.getVehicleLightsSnapshot(entity),
                            mph = mph,
                        }
                        local passengers = {}
                        for seat = -1, GetVehicleMaxNumberOfPassengers(entity) - 1 do
                            local ped = GetPedInVehicleSeat(entity, seat)
                            if ped and DoesEntityExist(ped) then
                                table.insert(passengers, { seat = seat, appearance = exports["fivem-appearance"]:getPedAppearance(ped) })
                            end
                        end
                        local weatherType1, weatherType2, percentWeather2 = GetWeatherTypeTransition()
                        local hours, minutes = GetClockHours(), GetClockMinutes()
                        print("parte")
                        SPEEDTRAPS_SV._sendSceneData({
                            i = i,
                            vehicle = vehicle,
                            passengers = passengers,
                            weather = {
                                type1 = weatherType1,
                                type2 = weatherType2,
                                percent2 = percentWeather2
                            },
                            time = {
                                hours = hours,
                                minutes = minutes
                            }
                        })
                        self.capturing = false
                    end
                else
                    Wait(1000)
                end
                Wait(0)
            end
        end)
    end

    self.addZones = function()
        self.removeZones()
        for i = 1, #cfg["SpeedTraps"].Locations do
            local points = cfg["SpeedTraps"].Locations[i].points
            table.insert(points, vec(cfg["SpeedTraps"].Locations[i].coords.x, cfg["SpeedTraps"].Locations[i].coords.y, cfg["SpeedTraps"].Locations[i].coords.z))
            table.insert(self.zones, lib.zones.poly({
                points = points,
                thickness = 5,
                debug = cfg["SpeedTraps"].Debug,
                onEnter = function(poly)
                    self.startCapturing(i)
                end,
                onExit = function(poly)
                    self.capturing = false
                end
            }))
        end
    end

    self.init = function()
        print("Inizializzazione...")
        self.addEntities()
        self.addZones()
    end

    self.onResourceStop = function(resourceName)
        if (GetCurrentResourceName() ~= resourceName) then
            return
        end
        self.removeEntities()
        self.removeZones()
    end

    return self
end

SPEEDTRAPS = CreateClass()

LoadConfigurationFile({ "SpeedTraps" }, SPEEDTRAPS.init)

AddEventHandler("onResourceStop", SPEEDTRAPS.onResourceStop)

-- SPEEDTRAPS_SV._setRoutingBucket()

-- local scene = '{"i":1,"passengers":[{"seat":-1,"appearance":{"faceFeatures":{"nosePeakSize":0.1,"chinBoneLenght":0.3,"chinHole":0,"noseBoneHigh":0.3,"nosePeakLowering":-0.1,"noseBoneTwist":-0.5,"neckThickness":1,"cheeksWidth":-0.2,"jawBoneBackSize":-0.5,"eyeBrownForward":-0.5,"lipsThickness":-0.5,"chinBoneSize":0.5,"chinBoneLowering":-0.6,"jawBoneWidth":-0.3,"cheeksBoneWidth":-0.4,"eyeBrownHigh":0.1,"cheeksBoneHigh":0.4,"nosePeakHigh":-0.5,"eyesOpening":-0.4,"noseWidth":0.3},"components":[{"texture":0,"component_id":0,"drawable":0},{"texture":0,"component_id":1,"drawable":0},{"texture":0,"component_id":2,"drawable":48},{"texture":0,"component_id":3,"drawable":0},{"texture":7,"component_id":4,"drawable":22},{"texture":0,"component_id":5,"drawable":0},{"texture":0,"component_id":6,"drawable":7},{"texture":0,"component_id":7,"drawable":0},{"texture":0,"component_id":8,"drawable":15},{"texture":0,"component_id":9,"drawable":0},{"texture":0,"component_id":10,"drawable":0},{"texture":0,"component_id":11,"drawable":93}],"headOverlays":{"moleAndFreckles":{"style":3,"opacity":0.7,"color":0},"beard":{"style":7,"opacity":1,"color":6},"bodyBlemishes":{"style":0,"opacity":0,"color":0},"complexion":{"style":8,"opacity":0.6,"color":0},"lipstick":{"style":0,"opacity":0,"color":0},"sunDamage":{"style":0,"opacity":0,"color":0},"ageing":{"style":0,"opacity":0,"color":0},"chestHair":{"style":0,"opacity":1,"color":6},"blush":{"style":0,"opacity":0,"color":0},"blemishes":{"style":0,"opacity":0,"color":0},"makeUp":{"style":0,"opacity":0,"color":0},"eyebrows":{"style":20,"opacity":1,"color":6}},"tattoos":[],"headBlend":{"shapeMix":0.9,"skinSecond":2,"skinMix":0,"shapeSecond":32,"shapeFirst":24,"skinFirst":32},"props":[{"texture":-1,"prop_id":0,"drawable":-1},{"texture":0,"prop_id":1,"drawable":5},{"texture":-1,"prop_id":2,"drawable":-1},{"texture":0,"prop_id":6,"drawable":10},{"texture":-1,"prop_id":7,"drawable":-1}],"model":"mp_m_freemode_01","hair":{"style":48,"color":55,"highlight":56},"eyeColor":-1}}],"vehicle":{"rotation":{"x":-0.92865413427352,"y":1.53577327728271,"z":-31.68809700012207},"lights":{"brakes":1,"interior":false,"neons":{"1":false,"2":false,"3":false,"0":false},"headlights":true,"highbeams":false},"mph":61,"properties":{"extras":[],"modHorns":-1,"modSmokeEnabled":false,"modDashboard":-1,"tyres":[],"modEngineBlock":-1,"modRearBumper":-1,"modFrontWheels":9,"paintType2":7,"modSuspension":-1,"oilLevel":5,"modTrunk":-1,"color1":5,"engineHealth":997,"wheelWidth":0.61999750137329,"modArchCover":-1,"modTransmission":2,"modRoofLivery":-1,"wheelColor":5,"paintType1":7,"modTank":-1,"modDoorR":-1,"xenonColor":255,"interiorColor":0,"modTrimB":-1,"bodyHealth":531,"tyreSmokeColor":[255,255,255],"modRoof":-1,"dirtLevel":15,"modLivery":-1,"dashboardColor":0,"modShifterLeavers":-1,"modSpoilers":-1,"doors":[],"modLightbar":-1,"modRightFender":-1,"modHydrolic":-1,"fuelLevel":55,"modTurbo":false,"modBrakes":2,"modWindows":-1,"driftTyres":false,"modCustomTiresF":false,"modCustomTiresR":false,"modSubwoofer":-1,"modArmor":4,"modAPlate":-1,"modXenon":false,"modSeats":-1,"doorLockStatus":1,"model":1741861769,"modDial":-1,"modHood":1,"color2":5,"modSpeakers":-1,"modFrontBumper":0,"plate":"40ZLE130","modFrame":-1,"wheelSize":0.80599987506866,"neonEnabled":[false,false,false,false],"wheels":3,"modNitrous":-1,"plateIndex":0,"modAirFilter":-1,"modVanityPlate":-1,"modGrille":-1,"modPlateHolder":-1,"windows":[],"bulletProofTyres":true,"modFender":-1,"modSteeringWheel":-1,"modEngine":3,"windowTint":-1,"modOrnaments":-1,"modHydraulics":false,"modExhaust":-1,"modBackWheels":-1,"modAerials":-1,"modTrimA":-1,"neonColor":[255,0,255],"modSideSkirt":-1,"modStruts":-1,"tankHealth":991,"modDoorSpeaker":-1,"pearlescentColor":5},"coords":{"x":1522.56396484375,"y":848.1353759765625,"z":76.50486755371094}},"time":{"minutes":59,"hours":0},"weather":{"type2":-1368164796,"type1":-1368164796,"percent2":0.13600333034992}}'
-- scene = json.decode(scene)

-- setVehicleLightsSnapshot = function(vehicle, snapshot)
--     SetVehicleLights(vehicle, snapshot.headlights and 2 or 4)
--     SetVehicleFullbeam(vehicle, snapshot.highbeams or false)
--     SetVehicleBrakeLights(vehicle, snapshot.brakes == 1 or false)
--     SetVehicleInteriorlight(vehicle, snapshot.interior or false)
--     for i = 0, 3 do
--         SetVehicleNeonLightEnabled(vehicle, i, snapshot.neons[i] or false)
--     end
-- end

-- lib.requestModel(scene.vehicle.properties.model)
-- local vehicle = CreateVehicle(scene.vehicle.properties.model, scene.vehicle.coords.x, scene.vehicle.coords.y, scene.vehicle.coords.z, 0.0, false, false)
-- while not DoesEntityExist(vehicle) do
--     Wait(0)
-- end
-- SetModelAsNoLongerNeeded(scene.vehicle.properties.model)
-- SetEntityRotation(vehicle, scene.vehicle.rotation.x, scene.vehicle.rotation.y, scene.vehicle.rotation.z, 2, true)
-- lib.setVehicleProperties(vehicle, scene.vehicle.properties)
-- FreezeEntityPosition(vehicle, true)

-- local peds = {}
-- for i = 1, #scene.passengers do
--     local model = GetHashKey(scene.passengers[i].appearance.model)
--     lib.requestModel(model)
--     local ped = CreatePed(4, model, scene.vehicle.coords.x, scene.vehicle.coords.y, scene.vehicle.coords.z, 0.0, false, false)
--     while not DoesEntityExist(ped) do
--         Wait(0)
--     end
--     table.insert(peds, ped)
--     SetModelAsNoLongerNeeded(model)
--     exports["fivem-appearance"]:setPedAppearance(ped, scene.passengers[i].appearance)
--     SetPedIntoVehicle(ped, vehicle, scene.passengers[i].seat)
--     SetEntityInvincible(ped, true)
--     FreezeEntityPosition(ped, true)
--     SetBlockingOfNonTemporaryEvents(ped, true)
--     TaskStandStill(ped, -1)
--     SetEntityDrawOutline(ped, true)
-- end

-- fov = { max = 30.0, min = 5.0 }

-- currentFov = fov.max
-- local cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", cfg["SpeedTraps"].Locations[scene.i].coords.x, cfg["SpeedTraps"].Locations[scene.i].coords.y, cfg["SpeedTraps"].Locations[scene.i].coords.z + 1.0, 0.0, 0.0, 0.0, currentFov, false, 0)
-- SetCamActive(cam, true)
-- RenderScriptCams(true, false, 0, true, true)


-- local headingto = SPEEDTRAPS.getHeadingFromCoords(cfg["SpeedTraps"].Locations[scene.i].coords, GetEntityCoords(vehicle)) - 90.0
-- SetCamRot(cam, 0.0, 0.0, headingto, 2)

-- zoomspeed = 10.0

-- hideHUDThisFrame = function()
--     HideHelpTextThisFrame()
--     HideHudAndRadarThisFrame()
--     HideHudComponentThisFrame(1) -- Wanted Stars
--     HideHudComponentThisFrame(2) -- Weapon icon
--     HideHudComponentThisFrame(3) -- Cash
--     HideHudComponentThisFrame(4) -- MP CASH
--     HideHudComponentThisFrame(6)
--     HideHudComponentThisFrame(7)
--     HideHudComponentThisFrame(8)
--     HideHudComponentThisFrame(9)
--     HideHudComponentThisFrame(13) -- Cash Change
--     HideHudComponentThisFrame(11) -- Floating Help Text
--     HideHudComponentThisFrame(12) -- more floating help text
--     HideHudComponentThisFrame(15) -- Subtitle Text
--     HideHudComponentThisFrame(18) -- Game Stream
--     HideHudComponentThisFrame(19) -- weapon wheel
-- end

-- handleZoom = function(cam)
--     if IsDisabledControlJustPressed(0, 241) then -- Scrollup
--         currentFov = math.max(currentFov - zoomspeed, fov.min)
--     end
--     if IsDisabledControlJustPressed(0, 242) then
--         currentFov = math.min(currentFov + zoomspeed, fov.max)
--     end
--     local current_fov = GetCamFov(cam)
--     if math.abs(currentFov - current_fov) < 0.1 then
--         currentFov = current_fov
--     end
--     SetCamFov(cam, current_fov + (currentFov - current_fov) * 0.05)
-- end

-- Citizen.CreateThread(function()
--     StartAudioScene("DLC_MPHEIST_TRANSITION_TO_APT_FADE_IN_RADIO_SCENE")
--     SetStaticEmitterEnabled("LOS_SANTOS_VANILLA_UNICORN_01_STAGE",false)
--     SetStaticEmitterEnabled("LOS_SANTOS_VANILLA_UNICORN_02_MAIN_ROOM",false)
--     SetStaticEmitterEnabled("LOS_SANTOS_VANILLA_UNICORN_03_BACK_ROOM",false)
--     SetAmbientZoneListStatePersistent("AZL_DLC_Hei4_Island_Disabled_Zones",false,true)
--     SetAmbientZoneListStatePersistent("AZL_DLC_Hei4_Island_Zones",true,true)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_STREETRACE",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_SALTON_DIRT_BIKE",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_SALTON",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_POLICE_NEXT_TO_CAR",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_POLICE_CAR",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_POLICE_BIKE",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_MILITARY_PLANES_SMALL",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_MILITARY_PLANES_BIG",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_MECHANIC",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_EMPTY",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_BUSINESSMEN",false)
--     SetScenarioTypeEnabled("WORLD_VEHICLE_BIKE_OFF_ROAD_RACE",false)
--     StartAudioScene("FBI_HEIST_H5_MUTE_AMBIENCE_SCENE")
--     StartAudioScene("CHARACTER_CHANGE_IN_SKY_SCENE")
--     SetAudioFlag("PoliceScannerDisabled",true)
--     SetAudioFlag("DisableFlightMusic",true)
--     SetPlayerCanUseCover(PlayerId(),false)
--     SetRandomEventFlag(false)
--     SetDeepOceanScaler(0.0)
-- end)

-- -- fai si che si possa zommare e muovere la telecamera con mouse e rotella di 90 gradi con il mouse (in totale cioè 45 a sinistra e 45 a destra)
-- CreateThread(function()
--     while true do
--         setVehicleLightsSnapshot(vehicle, scene.vehicle.lights)
--         DisableAllControlActions(0)
--         handleZoom(cam)
--         hideHUDThisFrame()
--         NetworkOverrideClockTime(scene.time.hours, scene.time.minutes, 0)
--         SetWeatherTypeTransition(scene.weather.type1, scene.weather.type2, scene.weather.percent2)
--         Wait(0)
--     end
-- end)

-- AddEventHandler("onResourceStop", function(resourceName)
--     if (GetCurrentResourceName() ~= resourceName) then
--         return
--     end
--     if DoesEntityExist(vehicle) then
--         SetEntityAsMissionEntity(vehicle, false, true)
--         DeleteEntity(vehicle)
--     end
--     for i = 1, #peds do
--         if DoesEntityExist(peds[i]) then
--             SetEntityAsMissionEntity(peds[i], false, true)
--             DeleteEntity(peds[i])
--         end
--     end
-- end)