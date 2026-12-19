local P = Config.Props
if not P or not P.enabled then return end

local placing = false

local function notify(message, messageType)
    lib.notify({
        title = locale('brand_title'),
        description = message,
        type = messageType or 'inform',
        duration = 4500,
    })
end

local function getAvailableItems(category)
    local available = {}
    for _, item in ipairs(category.items) do
        if IsModelInCdimage(joaat(item.model)) then
            available[#available + 1] = item
        end
    end
    return available
end

local function cameraRaycast(ped, maxDistance)
    local origin = GetGameplayCamCoord()
    local rotation = GetGameplayCamRot(2)
    local pitch, yaw = math.rad(rotation.x), math.rad(rotation.z)
    local cosPitch = math.abs(math.cos(pitch))
    local direction = vec3(-math.sin(yaw) * cosPitch, math.cos(yaw) * cosPitch, math.sin(pitch))
    local destination = origin + direction * (maxDistance + 10.0)

    local handle = StartExpensiveSynchronousShapeTestLosProbe(
        origin.x, origin.y, origin.z, destination.x, destination.y, destination.z, 1 | 16, ped, 4)
    local _, hit, endCoords = GetShapeTestResult(handle)
    return hit == 1, endCoords
end

local function startPlacement(item)
    if placing then return end
    local ped = cache.ped
    if cache.vehicle then
        return notify(locale('props_err_in_vehicle'), 'error')
    end

    local hash = joaat(item.model)
    if not lib.requestModel(hash, 5000) then
        return notify(locale('props_err_spawn'), 'error')
    end

    placing = true
    local origin = GetEntityCoords(ped)
    local ghost = CreateObject(hash, origin.x, origin.y, origin.z, false, false, false)
    SetEntityCollision(ghost, false, false)
    FreezeEntityPosition(ghost, true)
    SetEntityVisible(ghost, false, false)

    local heading = GetEntityHeading(ped)
    local shownText
    local startedAt = GetGameTimer()

    while placing do
        Wait(0)
        ped = cache.ped
        local playerCoords = GetEntityCoords(ped)
        local hit, coords = cameraRaycast(ped, P.maxPlaceDistance)
        local valid = false

        if hit then
            SetEntityCoordsNoOffset(ghost, coords.x, coords.y, coords.z, false, false, false)
            SetEntityHeading(ghost, heading)
            PlaceObjectOnGroundProperly(ghost)
            valid = #(playerCoords - GetEntityCoords(ghost)) <= P.maxPlaceDistance
        end

        SetEntityVisible(ghost, hit, false)
        SetEntityAlpha(ghost, valid and 170 or 60, false)

        local text = valid and locale('props_placing_hint', item.label) or locale('props_placing_invalid', item.label)
        if text ~= shownText then
            lib.showTextUI(text)
            shownText = text
        end

        DisableControlAction(0, 24, true)
        DisableControlAction(0, 25, true)
        DisableControlAction(0, 140, true)
        DisableControlAction(0, 141, true)
        DisableControlAction(0, 142, true)
        DisableControlAction(0, 257, true)
        DisableControlAction(0, 263, true)

        if IsControlPressed(0, 174) then heading = (heading + 1.5) % 360.0 end
        if IsControlPressed(0, 175) then heading = (heading - 1.5) % 360.0 end

        if GetGameTimer() - startedAt > 250 then
            if IsControlJustPressed(0, 191) and valid then
                local result = lib.callback.await('ks_roadworks:props:place', false, item.id, GetEntityCoords(ghost), GetEntityHeading(ghost))
                if result and result.ok then
                    notify(locale('props_placed', result.label, result.count, result.max), 'success')
                else
                    notify(result and result.reason or locale('props_err_invalid'), 'error')
                end
            elseif IsControlJustPressed(0, 177) or cache.vehicle or IsEntityDead(ped) then
                placing = false
            end
        end
    end

    lib.hideTextUI()
    DeleteEntity(ghost)
    SetModelAsNoLongerNeeded(hash)
end

local function pickupNearest()
    local result = lib.callback.await('ks_roadworks:props:pickupNearest', false)
    if result and result.ok then
        notify(locale('props_picked_up', result.label), 'success')
    else
        notify(result and result.reason or locale('props_none_nearby'), 'error')
    end
end

local function removeAll(count)
    local confirmed = lib.alertDialog({
        header = locale('props_remove_all_title'),
        content = locale('props_remove_all_confirm', count),
        centered = true,
        cancel = true,
    })
    if confirmed ~= 'confirm' then return end

    local result = lib.callback.await('ks_roadworks:props:removeAll', false)
    if result and result.ok then
        notify(locale('props_removed_all', result.removed), 'success')
    end
end

local function openMenu()
    local info = lib.callback.await('ks_roadworks:props:info', false)
    if not info or not info.ok then
        return notify(info and info.reason or locale('props_err_disabled'), 'inform')
    end

    local options = {
        {
            title = locale('props_placed_count', info.count, info.max),
            icon = 'list',
            readOnly = true,
        },
    }

    for _, category in ipairs(P.categories) do
        local available = getAvailableItems(category)
        if #available > 0 then
            local categoryOptions = {}
            for _, item in ipairs(available) do
                categoryOptions[#categoryOptions + 1] = {
                    title = item.label,
                    description = item.description,
                    icon = item.icon or category.icon,
                    onSelect = function()
                        lib.hideContext(false)
                        startPlacement(item)
                    end,
                }
            end

            local menuId = 'ks_roadworks_props_' .. category.id
            lib.registerContext({
                id = menuId,
                title = category.label,
                menu = 'ks_roadworks_props',
                options = categoryOptions,
            })
            options[#options + 1] = {
                title = category.label,
                description = locale('props_category_count', #available),
                icon = category.icon,
                menu = menuId,
                arrow = true,
            }
        end
    end

    options[#options + 1] = {
        title = locale('props_pickup_title'),
        description = locale('props_pickup_desc'),
        icon = 'hand',
        onSelect = pickupNearest,
    }
    options[#options + 1] = {
        title = locale('props_remove_all_title'),
        icon = 'trash',
        disabled = info.count == 0,
        onSelect = function() removeAll(info.count) end,
    }

    lib.registerContext({
        id = 'ks_roadworks_props',
        title = locale('props_menu_title'),
        options = options,
    })
    lib.showContext('ks_roadworks_props')
end

RegisterCommand(P.command or 'roadworks', openMenu, false)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    placing = false
    lib.hideTextUI()
end)
