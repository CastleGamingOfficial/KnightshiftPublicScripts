local placed = {}   -- [netId] = { entity, citizenid, itemId, label, placedAt }
local counts = {}   -- [citizenid] = number of placed props
local lastPlace = {}
local items = {}

local P = Config.Props
if not P or not P.enabled then return end

for _, category in ipairs(P.categories) do
    for _, item in ipairs(category.items) do
        items[item.id] = item
    end
end

local function getPlayer(source)
    return exports.qbx_core:GetPlayer(source)
end

local function getCitizenId(source)
    local player = getPlayer(source)
    return player and player.PlayerData and player.PlayerData.citizenid
end

local function hasRoadworksJob(source)
    local player = getPlayer(source)
    local job = player and player.PlayerData and player.PlayerData.job
    if not job or job.name ~= Config.Job.name then return false, 'job' end
    if Config.Job.requireDuty and not job.onduty then return false, 'duty' end
    return true
end

local function canUse(source)
    if not getCitizenId(source) then return false, locale('props_err_invalid') end
    if P.requireJob then
        local hasJob, missing = hasRoadworksJob(source)
        if not hasJob then
            return false, locale(missing == 'duty' and 'props_err_duty' or 'props_err_job')
        end
    end
    return true
end

local function canRemove(source, citizenid, data)
    if data.citizenid == citizenid then return true end
    if P.adminAce and IsPlayerAceAllowed(source, P.adminAce) then return true end
    return P.jobCanRemoveAny and hasRoadworksJob(source) or false
end

local function removeProp(netId)
    local data = placed[netId]
    if not data then return end
    if DoesEntityExist(data.entity) then DeleteEntity(data.entity) end
    placed[netId] = nil
    counts[data.citizenid] = math.max(0, (counts[data.citizenid] or 1) - 1)
end

local function removeOwned(citizenid)
    local removed = 0
    for netId, data in pairs(placed) do
        if data.citizenid == citizenid then
            removeProp(netId)
            removed = removed + 1
        end
    end
    return removed
end

lib.callback.register('ks_roadworks:props:info', function(source)
    local ok, reason = canUse(source)
    if not ok then return { ok = false, reason = reason } end
    return { ok = true, count = counts[getCitizenId(source)] or 0, max = P.maxPerPlayer }
end)

lib.callback.register('ks_roadworks:props:place', function(source, itemId, coords, heading)
    local ok, reason = canUse(source)
    if not ok then return { ok = false, reason = reason } end

    local item = items[itemId]
    if not item or type(coords) ~= 'vector3' or type(heading) ~= 'number' then
        return { ok = false, reason = locale('props_err_invalid') }
    end

    local ped = GetPlayerPed(source)
    if ped == 0 or not (#(GetEntityCoords(ped) - coords) <= P.maxPlaceDistance + 3.0) then
        return { ok = false, reason = locale('props_err_too_far') }
    end

    local now = GetGameTimer()
    if lastPlace[source] and now - lastPlace[source] < 300 then
        return { ok = false, reason = locale('props_err_cooldown') }
    end
    lastPlace[source] = now

    local citizenid = getCitizenId(source)
    if (counts[citizenid] or 0) >= P.maxPerPlayer then
        return { ok = false, reason = locale('props_err_limit', P.maxPerPlayer) }
    end
    counts[citizenid] = (counts[citizenid] or 0) + 1

    local entity = CreateObjectNoOffset(joaat(item.model), coords.x, coords.y, coords.z, true, true, false)
    local tries = 0
    while entity ~= 0 and not DoesEntityExist(entity) and tries < 50 do
        Wait(10)
        tries = tries + 1
    end

    if entity == 0 or not DoesEntityExist(entity) then
        counts[citizenid] = math.max(0, counts[citizenid] - 1)
        return { ok = false, reason = locale('props_err_spawn') }
    end

    SetEntityHeading(entity, heading + 0.0)
    FreezeEntityPosition(entity, true)

    local netId = NetworkGetNetworkIdFromEntity(entity)
    placed[netId] = {
        entity = entity,
        citizenid = citizenid,
        itemId = item.id,
        label = item.label,
        placedAt = os.time(),
    }
    return { ok = true, label = item.label, count = counts[citizenid], max = P.maxPerPlayer }
end)

lib.callback.register('ks_roadworks:props:pickupNearest', function(source)
    local ok, reason = canUse(source)
    if not ok then return { ok = false, reason = reason } end

    local ped = GetPlayerPed(source)
    if ped == 0 then return { ok = false, reason = locale('props_err_invalid') } end
    local origin = GetEntityCoords(ped)
    local citizenid = getCitizenId(source)

    local bestId, bestDistance
    for netId, data in pairs(placed) do
        if not DoesEntityExist(data.entity) then
            removeProp(netId)
        elseif canRemove(source, citizenid, data) then
            local distance = #(GetEntityCoords(data.entity) - origin)
            if distance <= P.pickupDistance and (not bestDistance or distance < bestDistance) then
                bestId, bestDistance = netId, distance
            end
        end
    end

    if not bestId then return { ok = false, reason = locale('props_none_nearby') } end
    local label = placed[bestId].label
    removeProp(bestId)
    return { ok = true, label = label }
end)

lib.callback.register('ks_roadworks:props:removeAll', function(source)
    local ok, reason = canUse(source)
    if not ok then return { ok = false, reason = reason } end
    return { ok = true, removed = removeOwned(getCitizenId(source)) }
end)

AddEventHandler('playerDropped', function()
    local source = source
    lastPlace[source] = nil
    if P.removeOnDisconnect then
        local citizenid = getCitizenId(source)
        if citizenid then removeOwned(citizenid) end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for netId in pairs(placed) do removeProp(netId) end
end)

CreateThread(function()
    local lifetime = (tonumber(P.lifetimeMinutes) or 0) * 60
    if lifetime <= 0 then return end
    while true do
        Wait(30000)
        local now = os.time()
        for netId, data in pairs(placed) do
            if now - data.placedAt >= lifetime then removeProp(netId) end
        end
    end
end)
