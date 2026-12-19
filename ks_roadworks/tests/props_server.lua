-- Run from the repository root with: lua5.4 ks_roadworks/tests/props_server.lua
local vector = {}
vector.__index = vector
vector.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, vector) end
vector.__len = function(v) return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z) end
function vector3(x, y, z) return setmetatable({ x = x, y = y, z = z }, vector) end
local realType = type
function type(v)
    if realType(v) == 'table' and getmetatable(v) == vector then return 'vector3' end
    return realType(v)
end

local players = {
    [1] = { citizenid = 'A', job = { name = 'citizen', onduty = true }, ace = false, coords = vector3(0, 0, 0) },
    [2] = { citizenid = 'B', job = { name = 'roadworks', onduty = true }, ace = false, coords = vector3(1, 0, 0) },
    [3] = { citizenid = 'C', job = { name = 'citizen', onduty = true }, ace = true, coords = vector3(2, 0, 0) },
}
local entities, nextEntity, handlers, dropped, clock = {}, 100, {}, nil, 0

Config = {
    Job = { name = 'roadworks', requireDuty = true },
    Props = {
        enabled = true, requireJob = false, maxPerPlayer = 2, maxPlaceDistance = 12.0, pickupDistance = 4.0,
        lifetimeMinutes = 0, removeOnDisconnect = true, jobCanRemoveAny = true, adminAce = 'ks.admin',
        categories = { { id = 'c', label = 'C', items = { { id = 'cone', label = 'Cone', model = 'cone_model' } } } },
    },
}

lib = { callback = { register = function(name, fn) handlers[name] = fn end } }
function locale(key) return key end
exports = setmetatable({}, { __index = function() return {
    GetPlayer = function(_, source)
        local p = players[source]
        return p and { PlayerData = { citizenid = p.citizenid, job = p.job } } or nil
    end } end })
function joaat(s) return s end
function CreateObjectNoOffset(_, x, y, z)
    nextEntity = nextEntity + 1
    entities[nextEntity] = { coords = vector3(x, y, z) }
    return nextEntity
end
function DoesEntityExist(e) return entities[e] ~= nil end
function DeleteEntity(e) entities[e] = nil end
function GetEntityCoords(e) return entities[e] and entities[e].coords or players[e - 1000].coords end
function GetPlayerPed(source) return players[source] and source + 1000 or 0 end
function NetworkGetNetworkIdFromEntity(e) return e end
function SetEntityHeading() end
function FreezeEntityPosition() end
function IsPlayerAceAllowed(source, ace) return players[source].ace and ace == 'ks.admin' end
function GetGameTimer() return clock end
function Wait() end
function CreateThread() end
function GetCurrentResourceName() return 'ks_roadworks' end
function AddEventHandler(name, fn) if name == 'playerDropped' then dropped = fn end end

dofile('ks_roadworks/server/props.lua')

local function call(name, source, ...)
    clock = clock + 1000
    return handlers['ks_roadworks:props:' .. name](source, ...)
end
local function place(source, coords) return call('place', source, 'cone', coords or vector3(3, 0, 0), 90.0) end
local function entityCount()
    local n = 0
    for _ in pairs(entities) do n = n + 1 end
    return n
end

assert(place(1).ok, 'citizen can place a prop')
assert(not call('place', 1, 'bogus', vector3(3, 0, 0), 0.0).ok, 'unknown prop rejected')
assert(not place(1, vector3(500, 0, 0)).ok, 'far placement rejected')
assert(not place(1, vector3(0 / 0, 0, 0)).ok, 'NaN coordinates rejected')
assert(place(1).ok, 'second prop placed')
assert(not place(1).ok, 'per-player limit enforced')
assert(call('info', 1).count == 2, 'info reports count')

players[3].coords = vector3(40, 0, 0)
assert(not call('pickupNearest', 3).ok, 'out of range cannot pick up')
players[3].coords = vector3(3, 0, 0)
assert(call('pickupNearest', 3).ok, "admin ACE can pick up anyone's prop")
assert(call('info', 1).count == 1, 'count decreases after pickup')

players[2].coords = vector3(3, 0, 0)
assert(call('pickupNearest', 2).ok, 'on-duty roadworks worker can pick up')
assert(call('info', 1).count == 0)
assert(place(1).ok)
players[2].job.onduty = false
assert(not call('pickupNearest', 2).ok, "off-duty worker cannot pick up others' props")

Config.Props.requireJob = true
assert(not place(1).ok, 'job requirement enforced')
local denied = call('info', 1)
assert(not denied.ok and denied.reason == 'props_err_job', 'non-roadworks player is told to work for the roads department')
assert(call('info', 2).reason == 'props_err_duty', 'off-duty worker is told to go on duty')
players[2].job.onduty = true
assert(call('info', 2).ok, 'on-duty roadworks worker can open the menu')
Config.Props.requireJob = false

assert(call('removeAll', 1).removed == 1, 'removeAll removes own props')
assert(entityCount() == 0)
assert(place(1).ok)
assert(entityCount() == 1)
_G.source = 1
dropped()
assert(entityCount() == 0, 'props removed on disconnect')

print('roadworks props server tests passed')
