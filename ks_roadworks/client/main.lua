local activeShift = nil
local nearDepot = nil
local nearTask = false
local textUiShown = false
local depotPoints = {}

local function notify(message, messageType)
    lib.notify({
        title = locale('brand_title'),
        description = message,
        type = messageType or 'inform',
        duration = 4500,
    })
end

local function hasRoadworksJob()
    if not QBX or not QBX.PlayerData or table.type(QBX.PlayerData) == 'empty' then return false end
    local job = QBX.PlayerData.job
    return job and job.name == Config.Job.name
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

local function getCurrentTask()
    if not activeShift or activeShift.readyToReturn then return end
    local area = getArea(activeShift.areaId)
    return area and area.tasks[activeShift.taskIndex]
end

local function drawHudText(x, y, text, scale, r, g, b)
    SetTextFont(4)
    SetTextScale(scale, scale)
    SetTextColour(r, g, b, 255)
    SetTextOutline()
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

local function setWaypoint(coords)
    if not coords then return end
    SetNewWaypoint(coords.x, coords.y)
end

local function showDepotPrompt(stationIndex)
    nearDepot = stationIndex
    if textUiShown then return end
    lib.showTextUI('[E] Roadworks Depot')
    textUiShown = true
end

local function hideDepotPrompt()
    nearDepot = nil
    if textUiShown then
        lib.hideTextUI()
        textUiShown = false
    end
end

local function openVehicleMenu(stationIndex, areaId)
    local options = {}
    for i = 1, #Config.Vehicles do
        local vehicle = Config.Vehicles[i]
        options[#options + 1] = {
            title = vehicle.label,
            description = vehicle.description,
            icon = 'fa-solid fa-truck',
            onSelect = function()
                local res = lib.callback.await('ks_roadworks:server:startShift', false, stationIndex, vehicle.model, areaId)
                if not res or not res.ok then
                    notify(res and res.reason or 'The Roadworks shift could not start.', 'error')
                    return
                end

                local vehicleEntity = lib.waitFor(function()
                    if NetworkDoesEntityExistWithNetworkId(res.netId) then
                        local entity = NetToVeh(res.netId)
                        if entity ~= 0 and DoesEntityExist(entity) then
                            return entity
                        end
                    end
                end, 'Failed to resolve Roadworks vehicle', 5000)

                if not vehicleEntity then
                    lib.callback.await('ks_roadworks:server:cancelShift', false)
                    notify('The Roadworks vehicle could not be resolved.', 'error')
                    return
                end

                activeShift = {
                    contractId = res.contractId,
                    areaId = res.areaId,
                    areaLabel = res.areaLabel,
                    taskIndex = res.taskIndex,
                    tasks = res.tasks,
                    readyToReturn = false,
                    vehicle = vehicleEntity,
                    vehicleModel = res.vehicleModel,
                    netId = res.netId,
                    stationIndex = res.stationIndex,
                }

                setWaypoint(activeShift.tasks[activeShift.taskIndex].coords)
                notify('Roadworks shift started. Follow the task marker.', 'success')
            end,
        }
    end

    lib.registerContext({
        id = 'ks_roadworks_vehicles',
        title = 'Choose Roadworks Vehicle',
        options = options,
    })
    lib.showContext('ks_roadworks_vehicles')
end

local function openAreaMenu(stationIndex)
    local options = {}
    for i = 1, #Config.Areas do
        local area = Config.Areas[i]
        local contract = getContract(area.contractId)
        options[#options + 1] = {
            title = area.label,
            description = ('%s - %s'):format(contract and contract.label or 'Roadworks', area.description),
            icon = 'fa-solid fa-road',
            onSelect = function()
                openVehicleMenu(stationIndex, area.id)
            end,
        }
    end

    lib.registerContext({
        id = 'ks_roadworks_areas',
        title = 'Roadworks Area Assignments',
        options = options,
    })
    lib.showContext('ks_roadworks_areas')
end

local function cancelShift()
    local res = lib.callback.await('ks_roadworks:server:cancelShift', false)
    if res and res.ok then
        activeShift = nil
        nearTask = false
        notify('Roadworks shift cancelled.', 'inform')
    end
end

local function finishShift()
    local res = lib.callback.await('ks_roadworks:server:finishShift', false)
    if not res or not res.ok then
        notify(res and res.reason or 'The Roadworks shift could not finish.', 'error')
        return
    end

    activeShift = nil
    nearTask = false
    notify(('Roadworks shift complete. $%s bonus paid.'):format(res.paid or 0), 'success')
end

local function openDepotMenu()
    if not nearDepot then return end
    if not hasRoadworksJob() then
        notify('You need the Roadworks job.', 'error')
        return
    end

    local state = lib.callback.await('ks_roadworks:server:getState', false)
    if not state then return end

    activeShift = state.active
    local options = {}

    options[#options + 1] = {
        title = state.onDuty and 'Go Off Duty' or 'Go On Duty',
        description = state.onDuty and 'Stop accepting Roadworks assignments.' or 'Start accepting Roadworks assignments.',
        icon = state.onDuty and 'fa-solid fa-toggle-off' or 'fa-solid fa-toggle-on',
        onSelect = function()
            local res = lib.callback.await('ks_roadworks:server:setDuty', false, not state.onDuty)
            if res and res.ok then
                notify(res.onDuty and 'Roadworks duty started.' or 'Roadworks duty ended.', 'success')
            else
                notify(res and res.reason or 'Duty could not be changed.', 'error')
            end
        end,
    }

    if state.onDuty and not state.active then
        options[#options + 1] = {
            title = 'Start Roadworks Assignment',
            description = 'Choose a specific San Andreas area and assigned vehicle.',
            icon = 'fa-solid fa-road',
            onSelect = function()
                openAreaMenu(nearDepot)
            end,
        }
    elseif state.active then
        local area = getArea(state.active.areaId)
        options[#options + 1] = {
            title = area and area.label or 'Active Roadworks Area',
            description = state.active.readyToReturn and 'Return to the depot.' or ('Task %s of %s'):format(state.active.taskIndex, #state.active.tasks),
            icon = 'fa-solid fa-list-check',
        }
        options[#options + 1] = {
            title = 'Cancel Shift',
            description = 'Delete the assigned Roadworks vehicle.',
            icon = 'fa-solid fa-xmark',
            onSelect = cancelShift,
        }
        if state.active.readyToReturn then
            options[#options + 1] = {
                title = 'Finish Shift',
                description = 'Return the vehicle and collect the completion bonus.',
                icon = 'fa-solid fa-check',
                onSelect = finishShift,
            }
        end
    end

    lib.registerContext({
        id = 'ks_roadworks_depot',
        title = Config.Depots[nearDepot].label,
        options = options,
    })
    lib.showContext('ks_roadworks_depot')
end

local function completeTask()
    if not activeShift or not nearTask then return end

    local task = getCurrentTask()
    if not task then return end

    local success = lib.progressCircle({
        duration = task.duration or 9000,
        position = 'bottom',
        useWhileDead = false,
        canCancel = true,
        disable = {
            car = true,
            move = true,
            combat = true,
        },
        anim = {
            dict = 'anim@amb@business@meth@meth_monitoring_cooking@',
            clip = 'check_progress',
        },
    })

    if not success then
        notify('Roadworks task cancelled.', 'error')
        return
    end

    local res = lib.callback.await('ks_roadworks:server:completeTask', false)
    if not res or not res.ok then
        notify(res and res.reason or 'The Roadworks task could not be completed.', 'error')
        return
    end

    activeShift.taskIndex = res.taskIndex
    activeShift.readyToReturn = res.readyToReturn
    notify(('Roadworks task complete. $%s paid.'):format(res.paid or 0), 'success')

    if activeShift.readyToReturn then
        local depot = Config.Depots[activeShift.stationIndex]
        if depot then setWaypoint(depot.pedCoords) end
    else
        setWaypoint(activeShift.tasks[activeShift.taskIndex].coords)
    end
end

lib.addKeybind({
    name = 'ks_roadworks_interact',
    description = 'Interact with Roadworks depot or task',
    defaultMapper = 'keyboard',
    defaultKey = Config.Controls.interact,
    onPressed = function()
        if nearDepot then
            openDepotMenu()
        elseif nearTask then
            completeTask()
        end
    end,
})

CreateThread(function()
    for i = 1, #Config.Depots do
        local depot = Config.Depots[i]
        local blip = AddBlipForCoord(depot.pedCoords.x, depot.pedCoords.y, depot.pedCoords.z)
        SetBlipSprite(blip, Config.Blips.depot.sprite)
        SetBlipColour(blip, Config.Blips.depot.color)
        SetBlipScale(blip, Config.Blips.depot.scale)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(depot.label)
        EndTextCommandSetBlipName(blip)

        depotPoints[#depotPoints + 1] = lib.points.new({
            coords = depot.pedCoords.xyz,
            distance = 12.0,
            onEnter = function()
                showDepotPrompt(i)
            end,
            onExit = function()
                hideDepotPrompt()
            end,
        })
    end
end)

CreateThread(function()
    while true do
        local sleep = 500
        nearTask = false

        if activeShift then
            local task = getCurrentTask()
            if task then
                local coords = task.coords
                local distance = #(GetEntityCoords(cache.ped) - coords.xyz)
                if distance < 45.0 then
                    sleep = 0
                    DrawMarker(
                        1,
                        coords.x, coords.y, coords.z - 1.0,
                        0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                        5.0, 5.0, 1.5,
                        255, 180, 40, 130,
                        false, false, 2, false, nil, nil, false
                    )
                end
                if distance <= 3.5 then
                    nearTask = true
                    if not textUiShown then
                        lib.showTextUI('[E] Complete Roadworks Task')
                        textUiShown = true
                    end
                elseif textUiShown and not nearDepot then
                    lib.hideTextUI()
                    textUiShown = false
                end
            elseif activeShift.readyToReturn then
                local depot = Config.Depots[activeShift.stationIndex]
                if depot then
                    local distance = #(GetEntityCoords(cache.ped) - depot.pedCoords.xyz)
                    if distance < 45.0 then
                        sleep = 0
                        DrawMarker(
                            1,
                            depot.pedCoords.x, depot.pedCoords.y, depot.pedCoords.z - 1.0,
                            0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                            6.0, 6.0, 1.5,
                            60, 220, 120, 130,
                            false, false, 2, false, nil, nil, false
                        )
                    end
                end
            end

            if Config.HUD.enabled then
                sleep = 0
                local area = getArea(activeShift.areaId)
                local header = area and area.label or 'Roadworks'
                local status
                if activeShift.readyToReturn then
                    status = 'Return to the Roadworks depot'
                else
                    status = ('Task %s of %s'):format(activeShift.taskIndex, #activeShift.tasks)
                end
                drawHudText(0.015, 0.042, header, 0.42, 255, 255, 255)
                drawHudText(0.015, 0.068, status, 0.36, 200, 225, 255)
            end
        end

        Wait(sleep)
    end
end)
