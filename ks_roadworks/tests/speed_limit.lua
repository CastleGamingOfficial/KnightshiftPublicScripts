dofile('ks_roadworks/shared/speedlimit.lua')

local cfg = {
    highway = 75, city = 35,
    highwayPatterns = { 'fwy', 'freeway', 'hwy', 'highway', 'route', 'interstate' },
    highwayStreets = { 'Joshua Rd' },
    cityStreets = { 'Great Ocean Highway Service Rd' },
}

assert(KsSpeedLimit.limitFor('Olympic Fwy', cfg) == 75)
assert(KsSpeedLimit.limitFor('Great Ocean Hwy', cfg) == 75)
assert(KsSpeedLimit.limitFor('Route 68', cfg) == 75)
assert(KsSpeedLimit.limitFor('Joshua Rd', cfg) == 75)
assert(KsSpeedLimit.limitFor('Great Ocean Highway Service Rd', cfg) == 35)
assert(KsSpeedLimit.limitFor('Vespucci Blvd', cfg) == 35)
assert(KsSpeedLimit.limitFor('', cfg) == 35)
assert(KsSpeedLimit.limitFor(nil, cfg) == 35)

local names = KsSpeedLimit.modelNames({ { model = 'Dump' }, { model = 'mixer' } }, { 'Plow' })
assert(names.dump and names.mixer and names.plow and not names.adder)
print('ok')
