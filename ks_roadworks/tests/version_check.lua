-- Run from the repository root with: lua5.4 ks_roadworks/tests/version_check.lua
local printed, callback = {}, nil
local realPrint = print

function print(msg) printed[#printed + 1] = msg end
function GetCurrentResourceName() return 'ks_test' end
function GetResourceMetadata() return CURRENT end
local waits = 0
function Wait()
    waits = waits + 1
    if waits % 2 == 0 then error('stop') end -- end the periodic loop after the first check
end
function CreateThread(fn) threadFn = fn end
function RegisterCommand() end
function PerformHttpRequest(_, cb) callback = cb end
json = { decode = function(body) return { tag_name = body } end }
ServerConfig = { VersionCheck = { enabled = true, repo = 'owner/repo', intervalHours = 1 } }

local function run(current, latest, status)
    CURRENT, printed = current, {}
    dofile('ks_roadworks/server/version.lua')
    pcall(threadFn)
    callback(status or 200, latest)
    return printed[#printed]
end

assert(run('0.3.1', 'v0.3.1'):find('Up to date', 1, true))
assert(run('0.3.1', 'v0.4.0'):find('UPDATE AVAILABLE: v0.4.0', 1, true))
assert(run('0.10.0', 'v0.9.0'):find('Newer than', 1, true), 'numeric (not lexical) comparison')
assert(run('0.3.1', nil, 404):find('Could not check', 1, true))

realPrint('version check tests passed')
