TunnelV2 = module("lib/TunnelV2")
JOBS_SV = {}
TunnelV2.bindInterface("JOBS_SV", JOBS_SV)
JOBS_CL = TunnelV2.getInterface("JOBS_CL")

local function CreateClass()
    local self = {}

    self.players = {}

    self.getJobs = function(src)
        return self.players[src]?.jobs
    end

    self.hasJob = function(src, job)
        return self.players[src].jobs[job] ~= nil
    end

    self.hasPermission = function(src, permission)
        return self.players[src].permissions[permission] ~= nil
    end

    self.hasAtLeastGrade = function(src, job, grade)
        return self.players[src].jobs[job] >= grade
    end

    self.getGrade = function(src, job)
        return self.players[src].jobs[job]
    end

    self.getJobLabel = function(job)
        return cfg["Jobs"][job].label
    end

    self.getGradeLabel = function(job, grade)
        return cfg["Jobs"][job].grades[grade].label
    end

    self.doesJobExist = function(job)
        return cfg["Jobs"][job] ~= nil
    end

    self.getUsersWithJob = function(job)
        local list = {}
        for src, player in pairs(self.players) do
            if self.hasJob(src, job) then
                table.insert(list, src)
            end
        end
        return list
    end

    self.getUsersWithPermission = function(permission)
        local list = {}
        for src, player in pairs(self.players) do
            if self.hasPermission(src, permission) then
                table.insert(list, src)
            end
        end
    end

    self.addJob = function(src, job, grade)
        grade = tonumber(grade)
        if not self.players[src] or not cfg["Jobs"][job] or not grade or not cfg["Jobs"][job].grades[grade] then return end
        self.players[src].jobs[job] = grade
        self.updatePermissions(src)
        self.saveAndUpdate(src)
    end

    self.removeJob = function(src, job)
        if not self.players[src] or not cfg["Jobs"][job] then return end
        if self.players[src].jobs[job] then
            self.players[src].jobs[job] = nil
            self.updatePermissions(src)
            self.saveAndUpdate(src)
        end
    end

    self.addJobCommand = function(source, args, rawCommand)
        local target = (string.lower(args[1]) == "me" and source ~= 0) and source or tonumber(args[1])
        local job, grade = args[2], tonumber(args[3])
        self.addJob(target, job, grade)
    end

    self.removeJobCommand = function(source, args, rawCommand)
        local target = (string.lower(args[1]) == "me" and source ~= 0) and source or tonumber(args[1])
        local job = args[2]
        self.removeJob(target, job)
    end

    self.myJobsCommand = function(source, args, rawCommand)
        if not args[1] then args[1] = source end
        local target = (string.lower(args[1]) == "me" and source ~= 0) and source or tonumber(args[1])
        if not self.players[target] then return end
        JOBS_CL._myJobs(target, { target, self.players[target].jobs, self.players[target].permissions })
    end

    self.playerLoaded = function()
        local src = source
        local identifier = GetPlayerIdentifierByType(src, "steam")

        self.players[src] = {
            identifier = identifier,
            jobs = {},
            permissions = {}
        }

        exports.oxmysql:scalar("SELECT jobs FROM players WHERE identifier = ? LIMIT 1", { identifier }, function(result)
            if not result then
                exports.oxmysql:execute("UPDATE players SET jobs = ? WHERE identifier = ? LIMIT 1", { json.encode({}), identifier })
            else
                result = json.decode(result)
                if result then
                    local jobs, permissions = {}, {}
                    for job, grade in pairs(result) do
                        grade = tonumber(grade)
                        if cfg?["Jobs"]?[job]?.grades?[grade] then
                            jobs[job] = grade
                            if cfg?["Jobs"]?[job]?.grades[grade]?.permissions then
                                for i = 1, #cfg["Jobs"][job].grades[grade].permissions do
                                    permissions[cfg["Jobs"][job].grades[grade].permissions[i]] = true
                                end
                            end
                        end
                    end
                    self.players[src].jobs = jobs
                    self.players[src].permissions = permissions
                end                
            end
            JOBS_CL._update(src, { self.players[src].jobs, self.players[src].permissions })
            TriggerEvent("jobsUpdate", src, self.players[src].jobs)
        end)
    end

    self.updatePermissions = function(src)
        if not self.players[src] then return end
        local temp = {}
        for job, grade in pairs(self.players[src].jobs) do
            grade = tonumber(grade)
            if cfg["Jobs"][job].grades[grade].permissions then
                for i = 1, #cfg["Jobs"][job].grades[grade].permissions do
                    temp[cfg["Jobs"][job].grades[grade].permissions[i]] = true
                end
            end
        end
        self.players[src].permissions = temp
    end

    self.saveAndUpdate = function(src)
        if not self.players[src] then  return end
        exports.oxmysql:execute("UPDATE players SET jobs = ? WHERE identifier = ? LIMIT 1", { json.encode(self.players[src].jobs), self.players[src].identifier })
        JOBS_CL._update(src, { self.players[src].jobs, self.players[src].permissions })
        TriggerEvent("jobsUpdate", src, self.players[src].jobs)
    end

    self.reset = function()
        self.players = {}
    end

    self.init = function()
        print("Inizializzazione...")
        self.reset()
    end

    self.playerDropped = function(reason)
        local src = source
        if not self.players[src] then return end
        self.players[src] = nil
    end

    return self
end

JOBS = CreateClass()
-- JOBS_SV.playerConnected = JOBS.playerConnected

LoadConfigurationFile({ "Jobs" }, JOBS.init)

RegisterCommand("addjob", JOBS.addJobCommand, true)
RegisterCommand("removejob", JOBS.removeJobCommand, true)
RegisterCommand("myjobs", JOBS.myJobsCommand, true)

RegisterNetEvent("playerLoaded", JOBS.playerLoaded)
AddEventHandler("playerDropped", JOBS.playerDropped)

exports("getJobs", JOBS.getJobs)
exports("hasJob", JOBS.hasJob)
exports("hasPermission", JOBS.hasPermission)
exports("hasAtLeastGrade", JOBS.hasAtLeastGrade)
exports("getGrade", JOBS.getGrade)
exports("getJobLabel", JOBS.getJobLabel)
exports("getGradeLabel", JOBS.getGradeLabel)
exports("getUsersWithJob", JOBS.getUsersWithJob)
exports("getUsersWithPermission", JOBS.getUsersWithPermission)
exports("doesJobExist", JOBS.doesJobExist)