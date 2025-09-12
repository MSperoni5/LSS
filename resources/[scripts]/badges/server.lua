TunnelV2 = module("lib/TunnelV2")
BADGES_SV = {}
TunnelV2.bindInterface("BADGES_SV", BADGES_SV)
BADGES_CL = TunnelV2.getInterface("BADGES_CL")

local function CreateClass()
    local self = {}

    return self
end

BADGES = CreateClass()

local badgeTypes = {
    ["prop_bcso_badge"] = true,
    ["prop_doa_badge"] = true,
    ["prop_dppd_badge"] = true,
    ["prop_fibb_badge"] = true,
    ["prop_iaa_badge"] = true,
    ["prop_lsia_badge"] = true,
    ["prop_lspd_badge"] = true,
    ["prop_lspp_badge"] = true,
    ["prop_lssd_badge"] = true,
    ["prop_nysp_badge"] = true,
    ["prop_pia_badge"] = true,
    ["prop_rhpd_badge"] = true,
    ["prop_sahp_badge"] = true,
    ["prop_sasp_badge"] = true,
    ["prop_saspa_badge"] = true,
}

RegisterCommand("badge", function(source, args, rawCommand)
    local badgeType = args[1]
    if not badgeTypes[badgeType] then return end
    print("Adding badge to player")
    exports.ox_inventory:AddItem(source, "badge", 1, {
        badgeType = badgeType, 
        image = badgeType
    })
end, true)