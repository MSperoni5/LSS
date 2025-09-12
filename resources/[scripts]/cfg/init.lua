if not _VERSION:find('5.4') then
    error('Lua 5.4 must be enabled in the resource manifest!', 2)
end

local resourceName = GetCurrentResourceName()
local configResourceName = 'cfg'

if resourceName == configResourceName then return end

if cfg then
    error(("Cannot load " .. configResourceName .. " more than once.\n\tRemove any duplicate entries from '@%s/fxmanifest.lua'"):format(resourceName))
end

if GetResourceState(configResourceName) ~= 'started' then
    error('^1' .. configResourceName .. ' must be started before this resource.^0', 0)
end

cfg = nil

local function get(fileName)
    local file = LoadResourceFile(configResourceName, "shared/" .. fileName .. ".lua")

    if not file then
        file = LoadResourceFile(configResourceName, "server/" .. fileName .. ".lua")
    end
    
    if file then
        return assert(load(file))()
    end
    return nil
end

function LoadConfigurationFile(fileName, onConfigUpdate)
    
    if GetResourceState(configResourceName) == "started" then
        cfg = {}
        if type(fileName) == "table" then
            for _, v in ipairs(fileName) do
                cfg[v] = get(v)
            end
        elseif type(fileName) == "string" then
            cfg = get(fileName)
        end
        print("cfg loaded")
        if onConfigUpdate then
            onConfigUpdate()
        end
    end

    AddEventHandler("onResourceStart", function(resource)
        if resource == configResourceName then
            cfg = {}
            if type(fileName) == "table" then
                for _, v in ipairs(fileName) do
                    cfg[v] = get(v)
                end
            elseif type(fileName) == "string" then
                cfg = get(fileName)
            end
            print("cfg loaded")
            if onConfigUpdate then
                onConfigUpdate()
            end
        end
    end)
end