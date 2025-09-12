TunnelV2 = module("lib/TunnelV2")
SPEEDTRAPS_SV = {}
TunnelV2.bindInterface("SPEEDTRAPS_SV", SPEEDTRAPS_SV)
SPEEDTRAPS_CL = TunnelV2.getInterface("SPEEDTRAPS_CL")

local function CreateClass()
    local self = {}
    
    self.buckets = {}
    -- self.scenes = {}
    self.cooldowns = {
        data = {},
        time = 60000
    }

    self.sendSceneData = function(data)
        print("non funziona dio maiale")
        local src = source
        print("arriva")
        if self.cooldowns.data[src] and (GetGameTimer() - self.cooldowns.data[src]) < self.cooldowns.time then
            return
        end
        self.cooldowns.data[src] = GetGameTimer()
        print("Speedtrap data saved:", json.encode(data))

        local id = MySQL.insert.await("INSERT INTO speedtraps (scene) VALUES (?)", { json.encode(data) })
        print(id, type(id))
    end

    self.resetRoutingBuckets = function()
        for i = 1, #self.buckets do
            SetPlayerRoutingBucket(self.buckets[i], 0)
        end
        self.buckets = {}
    end

    self.setRoutingBucket = function(bucket)
        local src = source
        local id = math.random(1000, 9999)
        while self.buckets[id] do
            id = math.random(1000, 9999)
            Wait(0)
        end
        SetPlayerRoutingBucket(src, id)
        SetRoutingBucketPopulationEnabled(id, false)
        table.insert(self.buckets, src)
    end

    self.onResourceStop = function(resourceName)
        if GetCurrentResourceName() ~= resourceName then
            return
        end
        self.resetRoutingBuckets()
    end

    return self
end

SPEEDTRAPS = CreateClass()
SPEEDTRAPS_SV.setCapturing = SPEEDTRAPS.setCapturing
SPEEDTRAPS_SV.sendSceneData = SPEEDTRAPS.sendSceneData
SPEEDTRAPS_SV.setRoutingBucket = SPEEDTRAPS.setRoutingBucket

AddEventHandler('onResourceStop', SPEEDTRAPS.onResourceStop)