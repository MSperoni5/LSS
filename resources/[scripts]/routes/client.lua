local function CreateClass()
    local self = {}

    self.defaultColours = {
        r = 148,
        g = 79,
        b = 230
    }
    self.colour = {
        r = tonumber(GetResourceKvpString("Kvp:routeColourR")) or self.defaultColours.r,
        g = tonumber(GetResourceKvpString("Kvp:routeColourG")) or self.defaultColours.g,
        b = tonumber(GetResourceKvpString("Kvp:routeColourB")) or self.defaultColours.b
    }
    self.defaultOpacity = 255
    self.opacity = tonumber(GetResourceKvpString("Kvp:routeOpacity")) or self.defaultOpacity
    local routeKvp = GetResourceKvpString("Kvp:routeOn")
    self.routeOn = routeKvp and (routeKvp == "true" and true or false) or true
    self.maxPointsToRender = 50
    self.blips = {
        icon = nil,
        radar = nil
    }
    
    self.getActiveWaypoint = function()
        local waypointHandle = GetFirstBlipInfoId(8)
        if waypointHandle ~= 0 then
            return GetBlipInfoIdCoord(waypointHandle)
        end
        return nil
    end

    self.setVisible = function(bool)
        self.routeOn = bool
        SetResourceKvp("Kvp:routeOn", tostring(self.routeOn))
    end
    
    self.setColour = function(r, g, b)
        r = tonumber(r) or self.defaultColours.r
        g = tonumber(g) or self.defaultColours.g
        b = tonumber(b) or self.defaultColours.b
        self.colour = { r = r, g = g, b = b }
        SetResourceKvp("Kvp:routeColourR", tostring(r))
        SetResourceKvp("Kvp:routeColourG", tostring(g))
        SetResourceKvp("Kvp:routeColourB", tostring(b))
        ReplaceHudColourWithRgba(142, r, g, b)
        local currentWaypoint = self.getActiveWaypoint()
        if currentWaypoint then
            DeleteWaypoint()
            SetNewWaypoint(currentWaypoint.x, currentWaypoint.y)
            if self.blips.icon and DoesBlipExist(self.blips.icon) then
                SetBlipColour(self.blips.icon, self.rgbToHex(r, g, b))
            end
            if self.blips.radar and DoesBlipExist(self.blips.radar) then
                SetBlipColour(self.blips.radar, self.rgbToHex(r, g, b))
            end
        end
    end

    self.setOpacity = function(opacity)
        self.opacity = opacity or self.defaultOpacity
        SetResourceKvp("Kvp:routeOpacity", tostring(self.opacity))
    end
    
    self.showPointsInRoute = function(endPoint)
        local playerCoords = GetEntityCoords(PlayerPedId())
        local distance = #(playerCoords - vector3(endPoint.x, endPoint.y, endPoint.z))
        local distanceBetweenPoints = 5.0
        local points = {}
        local oldPoint = nil
        for i = 0, math.min(distance, distanceBetweenPoints * self.maxPointsToRender), distanceBetweenPoints do
            local retval, result = GetPosAlongGpsTypeRoute(false, i, 0)
            if retval and oldPoint ~= result then
                table.insert(points, result)
                oldPoint = result
            end
        end
        local temp = {}
        for i = #points, 2, -1 do
            local direction
            if i == #points then
                direction = vector3(endPoint.x - points[i].x, endPoint.y - points[i].y, endPoint.z - points[i].z)
            else
                direction = vector3(points[i].x - points[i - 1].x, points[i].y - points[i - 1].y, points[i].z - points[i - 1].z)
            end
            local dirX, dirY, dirZ = direction.x, direction.y, direction.z
            local heading = math.deg(math.atan2(dirY, dirX))
            table.insert(temp, { x = points[i - 1].x, y = points[i - 1].y, z = points[i - 1].z, dirX = dirX, dirY = dirY, dirZ = dirZ, heading = heading })
        end
        table.sort(temp, function(a, b)
            return #(playerCoords - vector3(a.x, a.y, a.z)) < #(playerCoords - vector3(b.x, b.y, b.z))
        end)
        for i = 1, math.min(#temp, self.maxPointsToRender) do
            DrawMarker(2, temp[i].x, temp[i].y, temp[i].z + 0.5, temp[i].dirX, temp[i].dirY, temp[i].dirZ, 90.0, 0.0, temp[i].heading + 90.0, 2.0, 1.0, 2.0, self.colour.r, self.colour.g, self.colour.b, self.opacity, false, false, 2, false, false, false, false)
        end
    end

    self.rgbToHex = function(r, g, b)
        r = math.max(0, math.min(255, r))
        g = math.max(0, math.min(255, g))
        b = math.max(0, math.min(255, b))
        return tonumber(string.format("0x%02X%02X%02XFF", r, g, b))
    end

    self.loop = function()
        CreateThread(function()
            local lastCoords = nil
            self.setColour(self.colour.r, self.colour.g, self.colour.b)
            while true do
                local cooldown = 0
                local playerPed = PlayerPedId()
                local currentWaypoint = self.getActiveWaypoint() -- Ottieni il waypoint attivo corrente
                if currentWaypoint then
                    if currentWaypoint ~= lastCoords and (self.blips.icon and DoesBlipExist(self.blips.icon) and self.blips.radar and DoesBlipExist(self.blips.radar)) then
                        if self.blips.icon and DoesBlipExist(self.blips.icon) then
                            RemoveBlip(self.blips.icon)
                            self.blips.icon = nil
                        end
                        if self.blips.radar and DoesBlipExist(self.blips.radar) then
                            RemoveBlip(self.blips.radar)
                            self.blips.radar = nil
                        end
                    end
                    if not self.blips.icon or not DoesBlipExist(self.blips.icon) then
                        self.blips.icon = AddBlipForCoord(currentWaypoint.x, currentWaypoint.y, currentWaypoint.z)
                        SetBlipDisplay(self.blips.icon, 8)
                        SetBlipSprite(self.blips.icon, 162)
                        SetBlipColour(self.blips.icon, self.rgbToHex(self.colour.r, self.colour.g, self.colour.b))
                        SetBlipAsShortRange(self.blips.icon, false)
                        SetBlipScale(self.blips.icon, 1.0)
                        lastCoords = currentWaypoint
                    end
                    if not self.blips.radar or not DoesBlipExist(self.blips.radar) then
                        self.blips.radar = AddBlipForCoord(currentWaypoint.x, currentWaypoint.y, currentWaypoint.z)
                        SetBlipDisplay(self.blips.radar, 8)
                        SetBlipSprite(self.blips.radar, 161)
                        SetBlipColour(self.blips.radar, self.rgbToHex(self.colour.r, self.colour.g, self.colour.b))
                        SetBlipAsShortRange(self.blips.radar, true)
                        SetBlipScale(self.blips.radar, 1.0)
                        lastCoords = currentWaypoint
                    end
                    local vehicle = GetVehiclePedIsIn(playerPed, false)
                    if self.routeOn and DoesEntityExist(vehicle) and GetVehicleClass(vehicle) ~= 13 then
                        self.showPointsInRoute(currentWaypoint)
                    else
                        cooldown = 100
                    end
                else
                    if self.blips.icon and DoesBlipExist(self.blips.icon) then
                        RemoveBlip(self.blips.icon)
                        self.blips.icon = nil
                    end
                    if self.blips.radar and DoesBlipExist(self.blips.radar) then
                        RemoveBlip(self.blips.radar)
                        self.blips.radar = nil
                    end
                    cooldown = 100
                end
                Wait(cooldown)
            end
        end)
    end

    self.openWaypointSettings = function(source, args, rawCommand)
        local input = lib.inputDialog("Impostazioni Waypoint", {
            { type = "checkbox", label = "Waypoint 3D", checked = self.routeOn },
            { type = "color", label = "Colore Waypoint", format = "rgb", default = string.format("rgb(%s, %s, %s)", self.colour.r, self.colour.g, self.colour.b) },
            { type = "slider", label = "Opacità Waypoint 3D", default = self.opacity, min = 1, max = 255, step = 1 },
            { type = "checkbox", label = "Reimposta Waypoint" },
        })
        if input then
            if input[4] then
                self.setVisible(true)
                self.setColour()
                self.setOpacity()
                lib.notify({
                    id = "resetRoute",
                    title = "Impostazioni Waypoint reimpostate.",
                    type = "success",
                    duration = 5000
                })
                return
            end
            if input[1] ~= nil and input[1] ~= self.routeOn then
                self.setVisible(input[1])
                lib.notify({
                    id = "toggleRoute",
                    title = self.routeOn and "Waypoint 3D attivato." or "Waypoint 3D disattivato.",
                    type = "success",
                    duration = 5000
                })
            end
            if input[2] then
                local r, g, b = string.match(input[2], 'rgb%((%d+), (%d+), (%d+)%)')
                r = tonumber(r)
                g = tonumber(g)
                b = tonumber(b)
                if (r and r ~= self.colour.r) or (g and g ~= self.colour.g) or (b and b ~= self.colour.b) then
                    self.setColour(r, g, b)
                    lib.notify({
                        id = "changedColour",
                        title = "Cambiato colore del Waypoint.",
                        type = "success",
                        duration = 5000
                    })
                end
            end
            if input[3] and input[3] ~= self.opacity then
                self.setOpacity(input[3])
                lib.notify({
                    id = "changedOpacity",
                    title = "Cambiata opacità del Waypoint 3D.",
                    type = "success",
                    duration = 5000
                })
            end
        end
    end

    self.init = function()
        print("Inizializzazione")
        self.loop()
    end

    self.init()

    return self
end

ROUTES = CreateClass()

RegisterCommand("waypoint", ROUTES.openWaypointSettings)