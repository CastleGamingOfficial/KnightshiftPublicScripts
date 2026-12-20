function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, { __sub = function(a, b) return vec3(a.x - b.x, a.y - b.y, a.z - b.z) end, __len = function(a) return math.sqrt(a.x ^ 2 + a.y ^ 2 + a.z ^ 2) end }) end
vec4 = vec3

local handlers = {}
lib = { callback = { register = function(name, fn) handlers[name] = fn end } }
locale = function(key, ...) return key end
Config = {
    Job = { requireDuty = true },
    Vehicles = { { model = 'dump' } },
    Management = {
        enabled = true, job = 'roadworks', label = 'RD', interactDistance = 2.0,
        hire = { grade = 0, maxDistance = 5.0 },
        bossMenu = { coords = vec3(0, 0, 0) },
        locker = { enabled = true, coords = vec3(10, 0, 0), personal = true, slots = 5, weight = 5 },
        garage = { enabled = true, coords = vec3(20, 0, 0), spawn = vec4(20, 0, 0, 0), returnDistance = 15.0 },
    },
}

local positions = { [1] = vec3(0, 0, 0), [2] = vec3(1, 0, 0), [3] = vec3(20, 0, 0), [700] = vec3(20, 0, 0) }
local players = {
    [1] = { PlayerData = { citizenid = 'BOSS', source = 1, charinfo = { firstname = 'B', lastname = 'B' }, job = { name = 'roadworks', isboss = true, onduty = true, grade = { level = 4 } } } },
    [2] = { PlayerData = { citizenid = 'NEW', source = 2, charinfo = { firstname = 'N', lastname = 'N' }, job = { name = 'unemployed' } } },
    [3] = { PlayerData = { citizenid = 'WORKER', source = 3, charinfo = { firstname = 'W', lastname = 'W' }, job = { name = 'roadworks', onduty = true, grade = { level = 0 } } } },
}
local members = {
    { citizenid = 'BOSS', grade = 4 }, { citizenid = 'WORKER', grade = 0 }, { citizenid = 'CHIEF', grade = 4 },
}
local added, removed = {}, {}
local spawned = 0

exports = { qbx_core = {
    GetPlayer = function(_, src) return players[src] end,
    GetPlayerByCitizenId = function(_, cid) for _, p in pairs(players) do if p.PlayerData.citizenid == cid then return p end end end,
    GetOfflinePlayer = function() return nil end,
    GetGroupMembers = function() return members end,
    AddPlayerToJob = function(_, cid, job, grade) added[#added + 1] = { cid, job, grade } return true end,
    SetPlayerPrimaryJob = function() end,
    RemovePlayerFromJob = function(_, cid) removed[#removed + 1] = cid return true end,
}, qbx_vehiclekeys = { GiveKeys = function() end }, ox_inventory = { RegisterStash = function() end } }
GetPlayers = function() return { '1', '2', '3' } end
GetPlayerPed = function(src) return src end
GetEntityCoords = function(ped) return positions[ped] or vec3(999, 0, 0) end
GetCurrentResourceName = function() return 'ks_roadworks' end
GetResourceState = function() return 'started' end
TriggerClientEvent = function() end
AddEventHandler = function() end
DoesEntityExist = function() return true end
DeleteEntity = function() end
SetVehicleNumberPlateText = function() end
Entity = function() return { state = { set = function() end } } end
qbx = { spawnVehicle = function() spawned = spawned + 1 return 7, 700 end }
source = 1

dofile('ks_roadworks/server/management.lua')
local p = 'ks_roadworks:management:'

local nearby = handlers[p .. 'nearby'](1)
assert(nearby.ok and #nearby.players == 1 and nearby.players[1].source == 2)
assert(handlers[p .. 'nearby'](3).reason == 'mgmt_not_boss')

assert(handlers[p .. 'hire'](1, 2).ok and added[1][1] == 'NEW' and added[1][3] == 0)
assert(handlers[p .. 'hire'](3, 2).reason == 'mgmt_not_boss')
assert(handlers[p .. 'hire'](1, 1).reason == 'mgmt_failed')

local employees = handlers[p .. 'employees'](1)
assert(#employees.employees == 2)
assert(handlers[p .. 'fire'](1, 'BOSS').reason == 'mgmt_cannot_fire_self')
assert(handlers[p .. 'fire'](1, 'CHIEF').reason == 'mgmt_cannot_fire_senior')
assert(handlers[p .. 'fire'](1, 'WORKER').ok and removed[1] == 'WORKER')
assert(handlers[p .. 'fire'](3, 'BOSS').reason == 'mgmt_not_boss')

assert(handlers[p .. 'locker'](3).reason == 'mgmt_too_far')
positions[3] = vec3(10, 0, 0)
assert(handlers[p .. 'locker'](3).id == 'ks_roadworks_locker_WORKER')
assert(handlers[p .. 'locker'](2).reason == 'mgmt_not_employee')

positions[3] = vec3(20, 0, 0)
assert(handlers[p .. 'garageTake'](3, 'adder').reason == 'mgmt_failed')
assert(handlers[p .. 'garageTake'](3, 'dump').ok and spawned == 1)
assert(handlers[p .. 'garageTake'](3, 'dump').reason == 'mgmt_garage_have')
assert(handlers[p .. 'garageStore'](3).ok)
assert(handlers[p .. 'garageStore'](3).reason == 'mgmt_garage_none')
print('ok')
