-- Track generation (Catmull-Rom closed spline, arc-length resampled)
local M = {}

local function catmull_closed(pts, per)
    local out = {}
    local m = #pts
    for i = 1, m do
        local a = pts[(i - 2) % m + 1]
        local b = pts[i]
        local c = pts[i % m + 1]
        local d = pts[(i + 1) % m + 1]
        for k = 0, per - 1 do
            local t = k / per
            local t2 = t * t
            local t3 = t2 * t
            local x = 0.5 * ((2 * b[1]) + (-a[1] + c[1]) * t + (2 * a[1] - 5 * b[1] + 4 * c[1] - d[1]) * t2 + (-a[1] + 3 * b[1] - 3 * c[1] + d[1]) * t3)
            local z = 0.5 * ((2 * b[2]) + (-a[2] + c[2]) * t + (2 * a[2] - 5 * b[2] + 4 * c[2] - d[2]) * t2 + (-a[2] + 3 * b[2] - 3 * c[2] + d[2]) * t3)
            out[#out + 1] = { x, z }
        end
    end
    return out
end

local function resample(dense, n)
    local m = #dense
    local seg = {}
    local total = 0
    for i = 1, m do
        local a = dense[i]
        local b = dense[i % m + 1]
        local d = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
        seg[i] = d
        total = total + d
    end
    if total <= 0 then
        return {}
    end
    local step = total / n
    local out = {}
    local ci = 1
    local dist = 0
    for k = 0, n - 1 do
        local t = k * step
        while ci <= m and dist + seg[ci] < t do
            dist = dist + seg[ci]
            ci = ci + 1
        end
        if ci > m then
            ci = 1
            dist = 0
        end
        local a = dense[ci]
        local b = dense[ci % m + 1]
        local f = 0
        if seg[ci] > 0.00001 then
            f = (t - dist) / seg[ci]
        end
        out[k + 1] = { a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f }
    end
    return out
end

-- builds the point list for the given map and point count
function M.build(map, n)
    local dense = catmull_closed(map.pts, 24)
    return resample(dense, n)
end

-- bounds of a point list: returns cx, cz, size
function M.bounds(S)
    local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
    for i = 1, #S do
        local p = S[i]
        if p[1] < x0 then x0 = p[1] end
        if p[1] > x1 then x1 = p[1] end
        if p[2] < z0 then z0 = p[2] end
        if p[2] > z1 then z1 = p[2] end
    end
    local w = math.max(x1 - x0, z1 - z0)
    if w <= 0 then w = 1 end
    return (x0 + x1) / 2, (z0 + z1) / 2, w
end

return M
