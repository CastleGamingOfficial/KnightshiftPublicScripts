Config = {}

-- YOUR INFO HERE: your server's name (used in Discord logs)
Config.ServerName = 'Your Info Here'

Config.Job = {
    name = 'roadworks',
    requireJob = true,
    requireDuty = true,
}

Config.Depots = {
    {
        id = 'ls_roadworks',
        label = 'LS Roadworks Depot',
        pedCoords = vector4(153.00, -3211.68, 5.91, 274.5),
        vehicleSpawn = vector4(141.12, -3204.31, 5.85, 267.5),
        pedModel = 's_m_y_construct_01',
    },
    {
        id = 'sandy_roadworks',
        label = 'Sandy Shores Roadworks Yard',
        pedCoords = vector4(1190.00, 2716.00, 38.22, 180.0),
        vehicleSpawn = vector4(1198.00, 2711.00, 38.22, 270.0),
        pedModel = 's_m_y_construct_01',
    },
    {
        id = 'paleto_roadworks',
        label = 'Paleto Roadworks Yard',
        pedCoords = vector4(-300.00, 6264.00, 31.50, 135.0),
        vehicleSpawn = vector4(-306.00, 6258.00, 31.50, 45.0),
        pedModel = 's_m_y_construct_01',
    },
}

Config.Vehicles = {
    { model = 'dump', label = 'HVY Dump Truck', description = 'Vanilla GTA construction dump truck' },
    { model = 'bulldozer', label = 'HVY Bulldozer', description = 'Vanilla GTA construction bulldozer' },
    { model = 'tiptruck', label = 'Brute Tipper', description = 'Vanilla GTA construction tipper truck' },
    { model = 'mixer', label = 'HVY Cement Mixer', description = 'Vanilla GTA cement mixer' },
    { model = 'utillitruck', label = 'Vapid Utility Truck', description = 'Vanilla GTA utility truck with cherry picker' },
    { model = 'utillitruck2', label = 'Vapid Utility Cargo Truck', description = 'Vanilla GTA utility truck with cargo bed' },
    { model = 'utillitruck3', label = 'Vapid Utility Van', description = 'Vanilla GTA utility van' },
}

Config.Contracts = {
    {
        id = 'potholes',
        label = 'Pothole Repair',
        description = 'Patch potholes across downtown Los Santos.',
        perTask = 150,
        completionBonus = 300,
    },
    {
        id = 'markings',
        label = 'Road Marking',
        description = 'Repaint worn road markings.',
        perTask = 125,
        completionBonus = 250,
    },
    {
        id = 'barriers',
        label = 'Barrier Repair',
        description = 'Replace damaged barriers and roadside safety equipment.',
        perTask = 175,
        completionBonus = 350,
    },
}

Config.Areas = {
    {
        id = 'downtown',
        label = 'Downtown Los Santos',
        description = 'Pothole repair assignment in downtown Los Santos.',
        contractId = 'potholes',
        tasks = {
            { label = 'Patch pothole', coords = vector4(211.20, -865.20, 30.40, 0.0), duration = 9000 },
            { label = 'Patch pothole', coords = vector4(268.10, -935.70, 29.00, 0.0), duration = 9000 },
            { label = 'Patch pothole', coords = vector4(336.00, -1005.80, 29.20, 0.0), duration = 9000 },
            { label = 'Patch pothole', coords = vector4(409.00, -1068.10, 29.30, 0.0), duration = 9000 },
        },
    },
    {
        id = 'mission_row',
        label = 'Mission Row',
        description = 'Road marking assignment around Mission Row.',
        contractId = 'markings',
        tasks = {
            { label = 'Paint road marking', coords = vector4(101.40, -1135.90, 29.30, 0.0), duration = 8000 },
            { label = 'Paint road marking', coords = vector4(146.50, -1247.20, 29.10, 0.0), duration = 8000 },
            { label = 'Paint road marking', coords = vector4(198.70, -1361.70, 28.90, 0.0), duration = 8000 },
            { label = 'Paint road marking', coords = vector4(252.80, -1432.10, 28.80, 0.0), duration = 8000 },
        },
    },
    {
        id = 'del_perro',
        label = 'Del Perro',
        description = 'Barrier repair assignment along Del Perro.',
        contractId = 'barriers',
        tasks = {
            { label = 'Repair barrier', coords = vector4(-66.30, -1682.10, 29.20, 0.0), duration = 10000 },
            { label = 'Repair barrier', coords = vector4(-126.40, -1732.70, 29.30, 0.0), duration = 10000 },
            { label = 'Repair barrier', coords = vector4(-203.20, -1778.20, 29.40, 0.0), duration = 10000 },
        },
    },
    {
        id = 'sandy_shores',
        label = 'Sandy Shores',
        description = 'Pothole repair assignment in Sandy Shores.',
        contractId = 'potholes',
        tasks = {
            { label = 'Patch pothole', coords = vector4(1538.20, 3592.40, 35.20, 0.0), duration = 9000 },
            { label = 'Patch pothole', coords = vector4(1600.70, 3645.80, 35.10, 0.0), duration = 9000 },
            { label = 'Patch pothole', coords = vector4(1674.10, 3702.40, 35.00, 0.0), duration = 9000 },
        },
    },
    {
        id = 'grapeseed',
        label = 'Grapeseed',
        description = 'Road marking assignment in Grapeseed.',
        contractId = 'markings',
        tasks = {
            { label = 'Paint road marking', coords = vector4(2424.80, 4528.30, 36.10, 0.0), duration = 8000 },
            { label = 'Paint road marking', coords = vector4(2467.20, 4582.60, 36.00, 0.0), duration = 8000 },
            { label = 'Paint road marking', coords = vector4(2519.40, 4638.20, 35.90, 0.0), duration = 8000 },
        },
    },
    {
        id = 'paleto_bay',
        label = 'Paleto Bay',
        description = 'Barrier repair assignment around Paleto Bay.',
        contractId = 'barriers',
        tasks = {
            { label = 'Repair barrier', coords = vector4(-205.20, 6408.70, 31.30, 0.0), duration = 10000 },
            { label = 'Repair barrier', coords = vector4(-150.40, 6458.20, 31.40, 0.0), duration = 10000 },
            { label = 'Repair barrier', coords = vector4(-82.80, 6512.90, 31.50, 0.0), duration = 10000 },
        },
    },
}

Config.HUD = {
    enabled = true,
}

Config.Blips = {
    depot = { sprite = 478, color = 5, scale = 0.75 },
    task = { sprite = 1, color = 5, scale = 0.85 },
    returnDepot = { sprite = 478, color = 2, scale = 0.9 },
}

-- Speed lock for the work vehicles (the models in Config.Vehicles). Players physically cannot exceed it.
-- A vehicle is capped at the highway speed on freeways/highways and at the city speed on every other road.
Config.SpeedLimit = {
    enabled = true,
    unit = 'mph', -- 'mph' or 'kmh': the unit of highway and city below
    highway = 45, -- on interstates, highways and freeways
    city = 25,    -- on every other road
    highwayPatterns = { 'fwy', 'freeway', 'hwy', 'highway', 'route', 'interstate' }, -- street names containing any of these count as highway
    highwayStreets = {}, -- exact street names to treat as highway, e.g. { 'Joshua Rd' }
    cityStreets = {},    -- exact street names forced to the city limit
    extraModels = {},    -- extra vehicle spawn names to limit besides Config.Vehicles
}

-- Management: boss menu (hire/fire), locker room and job garage. Move any location by changing its coords.
-- Stand where you want it in-game, copy your coordinates and paste them here (garage.spawn is where the vehicle appears).
-- YOUR INFO HERE: set the boss menu, locker and garage coordinates for your depots
Config.Management = {
    enabled = true,
    job = 'roadworks',          -- Job managed here. Only its members can use the locker room and garage; only its bosses the boss menu.
    label = 'Roads Department',
    interactDistance = 2.0,   -- How close players must be to use a location
    hire = {
        grade = 0,            -- Grade new hires start at
        maxDistance = 5.0,    -- The new hire must be this close to the boss
    },
    bossMenu = {
        enabled = true,
        label = 'Roads Department Management',
        coords = vector3(158.00, -3208.00, 5.91),
        blip = { sprite = 351, color = 5, scale = 0.7 }, -- Remove this line to hide the blip
    },
    locker = {
        enabled = true,       -- Needs ox_inventory
        label = 'Roads Department Locker Room',
        coords = vector3(158.00, -3214.00, 5.91),
        personal = true,      -- true = one stash per player, false = one shared stash
        slots = 50,
        weight = 100000,
        blip = { sprite = 366, color = 5, scale = 0.7 },
    },
    garage = {
        enabled = true,
        label = 'Roads Department Garage',
        coords = vector3(147.00, -3204.00, 5.91),
        spawn = vector4(141.12, -3200.00, 5.85, 267.5),    -- Where the vehicle appears
        returnDistance = 15.0, -- How close the vehicle must be to the garage to store it
        blip = { sprite = 357, color = 5, scale = 0.7 },
    },
}

Config.Controls = {
    interact = 'E',
}

Config.Limits = {
    taskDistance = 25.0,
    depotDistance = 35.0,
    maxShiftSeconds = 1800,
}

-- Roadworks props menu (/roadworks). Models that do not exist in your game build are hidden automatically.
Config.Props = {
    enabled = true,
    command = 'roadworks',
    requireJob = true,         -- true = only the roadworks job (Config.Job.name) can use the menu; false = any citizen
    maxPerPlayer = 25,         -- Props one player can have placed at once
    maxPlaceDistance = 12.0,   -- Max distance from the player when placing
    pickupDistance = 4.0,      -- Max distance from the player when picking up
    lifetimeMinutes = 60,      -- Auto-remove placed props after this long (0 = never)
    removeOnDisconnect = true, -- Remove a player's props when they leave
    jobCanRemoveAny = true,    -- On-duty roadworks workers may pick up anyone's props
    adminAce = 'ks_roadworks.props.admin', -- ACE that may pick up anyone's props
    categories = {
        {
            id = 'cones', label = 'Cones', icon = 'triangle-exclamation',
            items = {
                { id = 'cone_large', label = 'Traffic Cone (Large)', model = 'prop_roadcone02a' },
                { id = 'cone_medium', label = 'Traffic Cone (Medium)', model = 'prop_roadcone02b' },
                { id = 'cone_small', label = 'Traffic Cone (Small)', model = 'prop_roadcone01a' },
            },
        },
        {
            id = 'barriers', label = 'Barriers', icon = 'road-barrier',
            items = {
                { id = 'barrier_work_a', label = 'Work Barrier', model = 'prop_barrier_work01a' },
                { id = 'barrier_work_b', label = 'Work Barrier (Striped)', model = 'prop_barrier_work05' },
                { id = 'barrier_work_c', label = 'Work Barrier (Long)', model = 'prop_barrier_work06a' },
                { id = 'barrier_plastic', label = 'Plastic Barrier', model = 'prop_mp_barrier_02b' },
                { id = 'barrier_concrete', label = 'Concrete Barrier', model = 'prop_barier_conc_01a' },
            },
        },
        {
            id = 'signs', label = 'Signs', icon = 'sign-hanging',
            items = {
                { id = 'sign_construction', label = 'Construction Sign', model = 'prop_consign_01b' },
                { id = 'sign_road', label = 'Road Sign', model = 'prop_sign_road_01a' },
                { id = 'traffic_divider', label = 'Traffic Divider', model = 'prop_trafficdiv_01' },
            },
        },
        {
            id = 'lights', label = 'Lights', icon = 'lightbulb',
            items = {
                { id = 'worklight_a', label = 'Work Light', model = 'prop_worklight_01a' },
                { id = 'worklight_b', label = 'Tripod Work Light', model = 'prop_worklight_03b' },
                { id = 'warning_light', label = 'Warning Light', model = 'prop_warninglight_01' },
            },
        },
        {
            id = 'equipment', label = 'Equipment', icon = 'screwdriver-wrench',
            items = {
                { id = 'generator', label = 'Generator', model = 'prop_generator_03b' },
                { id = 'cement_bags', label = 'Cement Bags', model = 'prop_cementbags01' },
                { id = 'skip', label = 'Skip Bin', model = 'prop_skip_01a' },
                { id = 'portaloo', label = 'Portable Toilet', model = 'prop_portaloo_01a' },
            },
        },
    },
}
