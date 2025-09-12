local function MetersToFeet(meters)
    return meters / 0.3048
end

local function Dist(a, b)
    local rx = a.x - b.x
    local ry = a.y - b.y
    local rz = a.z - b.z
    return math.sqrt(rx * rx + ry * ry + rz * rz)
end

lib.getFormattedDistanceLabel = function(a, b)
    local distance = math.round(Dist(a, b))
    if ShouldUseMetricMeasurements() then
        return string.format("%dm", distance)
    else
        return string.format("%.0fft", MetersToFeet(distance))
    end
end

return lib.getFormattedDistanceLabel