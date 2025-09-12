local _CreateCam = CreateCam
local _CreateCamWithParams = CreateCamWithParams
local _DestroyAllCams = DestroyAllCams
local _DestroyCam = DestroyCam
local _SetPedArmour = SetPedArmour
local _AddArmourToPed = AddArmourToPed


_G.CreateCam = function(...)
    exports["HZ-AntiCheatV2"]:SetBypass("freecam", true)
    Wait(100)

    return _CreateCam(...)
end

_G.CreateCamWithParams = function(...)
    exports["HZ-AntiCheatV2"]:SetBypass("freecam", true)
    Wait(100)

    return _CreateCamWithParams(...)
end

_G.DestroyAllCams = function(...)
    _DestroyAllCams(...)
    Wait(100)

    return exports["HZ-AntiCheatV2"]:SetBypass("freecam", false)
end

_G.DestroyCam = function(...)
    _DestroyCam(...)
    Wait(100)

    return exports["HZ-AntiCheatV2"]:SetBypass("freecam", false)
end

_G.SetPedArmour = function(...)
    exports["HZ-AntiCheatV2"]:SetBypass("armor", true)
    Wait(100)
    _SetPedArmour(...)
    Wait(100)

    return exports["HZ-AntiCheatV2"]:SetBypass("armor", false)
end

_G.AddArmourToPed = function(...)
    exports["HZ-AntiCheatV2"]:SetBypass("armor", true)
    Wait(100)
    _AddArmourToPed(...)
    Wait(100)

    return exports["HZ-AntiCheatV2"]:SetBypass("armor", false)
end

