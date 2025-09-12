TunnelV2 = module("lib/TunnelV2")
JOBS_CL = {}
TunnelV2.bindInterface("JOBS_CL", JOBS_CL)
JOBS_SV = TunnelV2.getInterface("JOBS_SV")

local function CreateClass()
    local self = {}

    self.player = {}

    self.hasJob = function(job)
        return self.player.jobs[job] ~= nil
    end

    self.hasPermission = function(permission)
        return self.player.permissions[permission] ~= nil
    end

    self.hasAtLeastGrade = function(job, grade)
        return self.player.jobs[job] >= grade
    end

    self.getGrade = function(job)
        return self.player.jobs[job]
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

    self.myJobs = function(target, jobs, permissions)
        local tempJobs, tempPermissions = {}, {}
        for job, grade in pairs(jobs) do
            table.insert(tempJobs, { label = self.getJobLabel(job) .. " - " .. self.getGradeLabel(job, grade) .. "  [" .. job .. ":" .. grade .. "]" })
        end
        for permission, _ in pairs(permissions) do
            table.insert(tempPermissions, { label = permission })
        end
        lib.inputDialog("Giocatore ID: " .. target, {
            { type = "select", label = "Lavori", description = "Elenco dei lavori", options = tempJobs },
            { type = "select", label = "Permessi", description = "Elenco dei permessi", options = tempPermissions },
        })
    end

    self.update = function(jobs, permissions)
        self.player = {
            jobs = jobs,
            permissions = permissions
        }
        TriggerEvent("jobsUpdate", self.player.jobs)
    end

    self.reset = function()
        self.player = {
            jobs = {},
            permissions = {}
        }
    end

    self.init = function()
        print("Inizializzazione...")
        self.reset()
        if exports.players:isPlaying() then
            TriggerEvent("playerLoaded")
            TriggerServerEvent("playerLoaded")
        end
    end

    return self
end

JOBS = CreateClass()

JOBS_CL.update = JOBS.update
JOBS_CL.myJobs = JOBS.myJobs

LoadConfigurationFile({ "Jobs" }, JOBS.init)

exports("hasJob", JOBS.hasJob)
exports("hasPermission", JOBS.hasPermission)
exports("hasAtLeastGrade", JOBS.hasAtLeastGrade)
exports("getGrade", JOBS.getGrade)
exports("getJobLabel", JOBS.getJobLabel)
exports("getGradeLabel", JOBS.getGradeLabel)
exports("doesJobExist", JOBS.doesJobExist)