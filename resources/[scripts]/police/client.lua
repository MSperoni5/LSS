-- TunnelV2 = module("lib/TunnelV2")
-- POLICE_CL = {}
-- TunnelV2.bindInterface("POLICE_CL", POLICE_CL)
-- POLICE_SV = TunnelV2.getInterface("POLICE_SV")

-- local function CreateClass()
--     local self = {}



--     return self
-- end

-- POLICE = CreateClass()

local hasFired = false
local isWanted = false

local function getNearestsCops()
    local cops = {}
    local pool = GetGamePool("CPed")
    for i = 1, #pool do
        local ped = pool[i]
        local pedType = GetPedType(ped)
        if pedType == 6 or pedType == 27 then
            table.insert(cops, ped)
        end
    end
    return cops
end

local function setCopsAggressive(cops, boolean)
    print("setCopsAggressive", boolean)
    for i = 1, #cops do
        local cop = cops[i]
        ClearPedTasks(cop)
        if boolean then
            TaskCombatPed(cop, cache.ped, 0, 16)
        else
            TaskAimGunAtEntity(cop, cache.ped, -1, true)
        end
    end
end

CreateThread(function()
    while true do
        local hasFiredOld = hasFired
        local isWantedOld = isWanted
        isWanted = GetPlayerWantedLevel(cache.playerId) > 0
        if isWantedOld ~= isWanted then
            print("isWanted", isWanted)
            hasFired = false
        end
        if isWanted then
            local cops = getNearestsCops()
            if not hasFired then
                for i = 1, #cops do
                    local cop = cops[i]
                    if IsPedShooting(cache.ped) and IsPedFacingPed(cop, cache.ped, 90.0) and HasEntityClearLosToEntity(cop, cache.ped, 17) then
                        hasFired = true
                        break
                    end
                end
            end
            setCopsAggressive(cops, hasFired)
        end
        Wait(0)
    end
end)

RegisterCommand("wanted", function()
    print("ora")
    ClearPlayerWantedLevel(cache.playerId)
    SetPlayerWantedLevel(cache.playerId, 3, false) -- 5 star wanted level
end)