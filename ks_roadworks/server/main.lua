local activeJobs = {}
local spawningJobs = {}

local function getPlayer(source)
    return exports.qbx_core:GetPlayer(source)
end

local function getJob(player)
    return player and player.PlayerData and player.PlayerData.job
end

local function hasRoadworksJob(player)
    local job = getJob(player)
    if not job or job.name ~= Config.Job.name then
        return false, 'You need the Roadworks job.'
    end
    if Config.Job.requireDuty and not job.onduty then
        return false, 'You must be on duty.'
    end
    return true
end

local function getContract(contractId)
    for i = 1, #Config.Contracts do
        if Config.Contracts[i].id == contractId then
            return Config.Contracts[i]
        end
    end
end

local function getArea(areaId)
    for i = 1, #Config.Areas do
        if Config.Areas[i].id == areaId then
            return Config.Areas[i]
        end
    end
end

local function getVehicle(vehicleModel)
    for i = 1, #Config.Vehicles do
        if Config.Vehicles[i].model == vehicleModel then
            return Config.Vehicles[i]
        end
    end
end

local function getDepot(stationIndex)
    return Config.Depots[tonumber(stationIndex)]
end

local function isNearDepot(source, depot)
    local ped = GetPlayerPed(source)
    if ped == 0 then return false end
    return #(GetEntityCoords(ped) - depot.pedCoords.xyz) <= Config.Limits.depotDistance
end

local function removeKeys(source, vehicle)
    if GetResourceState('qbx_vehiclekeys') ~= 'started' then return end
    pcall(function()
        exports.qbx_vehiclekeys:RemoveKeys(source, vehicle, true)
    end)
end

local function cleanupJob(source, job)
    if not job then return end
    if job.vehicle and DoesEntityExist(job.vehicle) then
        removeKeys(source, job.vehicle)
        DeleteEntity(job.vehicle)
    end
    activeJobs[source] = nil
end

local function activeState(source)
    local job = activeJobs[source]
    if not job then return nil end
    local contract = getContract(job.contractId)
    local area = getArea(job.areaId)
    return {
        contractId = job.contractId,
        contractLabel = contract and contract.label,
        areaId = job.areaId,
        areaLabel = area and area.label,
        taskIndex = job.taskIndex,
        tasks = area and area.tasks,
        readyToReturn = job.readyToReturn,
        netId = job.netId,
        vehicleModel = job.vehicleModel,
        stationIndex = job.stationIndex,
    }
end

lib.callback.register('ks_roadworks:server:getState', function(source)
    local player = getPlayer(source)
    local job = getJob(player)
    return {
        onDuty = job and job.name == Config.Job.name and job.onduty == true,
        active = activeState(source),
    }
end)

lib.callback.register('ks_roadworks:server:setDuty', function(source, onDuty)
    local player = getPlayer(source)
    local job = getJob(player)
    if not job or job.name ~= Config.Job.name then
        return { ok = false, reason = 'You need the Roadworks job.' }
    end

    exports.qbx_core:SetJobDuty(source, onDuty == true)
    return { ok = true, onDuty = onDuty == true }
end)

lib.callback.register('ks_roadworks:server:startShift', function(source, stationIndex, vehicleModel, areaId)
    local player = getPlayer(source)
    local ok, reason = hasRoadworksJob(player)
    if not ok then return { ok = false, reason = reason } end

    local depot = getDepot(stationIndex)
    local vehicleConfig = getVehicle(vehicleModel)
    local area = getArea(areaId)
    local contract = area and getContract(area.contractId)
    if not depot or not vehicleConfig or not area or not contract then
        return { ok = false, reason = 'Invalid Roadworks assignment.' }
    end

    if activeJobs[source] or spawningJobs[source] then
        return { ok = false, reason = 'You already have an active Roadworks shift.' }
    end

    if not isNearDepot(source, depot) then
        return { ok = false, reason = 'You must be at the Roadworks depot.' }
    end

    spawningJobs[source] = true
    local netId, vehicle = qbx.spawnVehicle({
        model = vehicleModel,
        spawnSource = depot.vehicleSpawn,
        warp = false,
    })
    spawningJobs[source] = nil

    if not netId or netId == 0 or not vehicle or not DoesEntityExist(vehicle) then
        return { ok = false, reason = 'The Roadworks vehicle could not be dispatched.' }
    end

    local plate = ('%s%04d'):format(ServerConfig.PlatePrefix or 'RW', math.random(0, 9999))
    SetVehicleNumberPlateText(vehicle, plate)
    Entity(vehicle).state:set('fuel', 100.0, true)

    if GetResourceState('qbx_vehiclekeys') == 'started' then
        exports.qbx_vehiclekeys:GiveKeys(source, vehicle, true)
    else
        TriggerClientEvent('vehiclekeys:client:SetOwner', source, plate)
    end

    activeJobs[source] = {
        vehicle = vehicle,
        netId = netId,
        vehicleModel = vehicleModel,
        contractId = area.contractId,
        areaId = areaId,
        taskIndex = 1,
        readyToReturn = false,
        startedAt = os.time(),
        stationIndex = stationIndex,
    }

    return {
        ok = true,
        netId = netId,
        contractId = area.contractId,
        areaId = areaId,
        areaLabel = area.label,
        taskIndex = 1,
        tasks = area.tasks,
        vehicleModel = vehicleModel,
        stationIndex = stationIndex,
    }
end)

lib.callback.register('ks_roadworks:server:completeTask', function(source)
    local player = getPlayer(source)
    local ok, reason = hasRoadworksJob(player)
    if not ok then return { ok = false, reason = reason } end

    local job = activeJobs[source]
    if not job then return { ok = false, reason = 'No active Roadworks shift.' } end

    local contract = getContract(job.contractId)
    local area = getArea(job.areaId)
    local task = area and area.tasks[job.taskIndex]
    if not task then return { ok = false, reason = 'No current Roadworks task.' } end

    local ped = GetPlayerPed(source)
    if ped == 0 or #(GetEntityCoords(ped) - task.coords.xyz) > Config.Limits.taskDistance then
        return { ok = false, reason = 'You are too far from the Roadworks task.' }
    end

    local paid = contract.perTask or 0
    if paid > 0 then
        player.Functions.AddMoney('bank', paid, 'ks-roadworks-task')
    end

    job.taskIndex = job.taskIndex + 1
    if job.taskIndex > #area.tasks then
        job.readyToReturn = true
    end

    return {
        ok = true,
        paid = paid,
        taskIndex = job.taskIndex,
        readyToReturn = job.readyToReturn,
    }
end)

lib.callback.register('ks_roadworks:server:finishShift', function(source)
    local player = getPlayer(source)
    local ok, reason = hasRoadworksJob(player)
    if not ok then return { ok = false, reason = reason } end

    local job = activeJobs[source]
    if not job then return { ok = false, reason = 'No active Roadworks shift.' } end
    if not job.readyToReturn then return { ok = false, reason = 'Finish every Roadworks task first.' } end

    local depot = getDepot(job.stationIndex)
    if not depot or not isNearDepot(source, depot) then
        return { ok = false, reason = 'Return to the Roadworks depot.' }
    end

    local contract = getContract(job.contractId)
    local bonus = contract and contract.completionBonus or 0
    if bonus > 0 then
        player.Functions.AddMoney('bank', bonus, 'ks-roadworks-completion')
    end

    cleanupJob(source, job)
    return { ok = true, paid = bonus }
end)

lib.callback.register('ks_roadworks:server:cancelShift', function(source)
    local job = activeJobs[source]
    if not job then return { ok = true } end
    cleanupJob(source, job)
    return { ok = true }
end)

AddEventHandler('playerDropped', function()
    local source = source
    cleanupJob(source, activeJobs[source])
end)
