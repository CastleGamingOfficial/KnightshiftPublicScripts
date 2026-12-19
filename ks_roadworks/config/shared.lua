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
        perTask = 1100,
        completionBonus = 2200,
    },
    {
        id = 'markings',
        label = 'Road Marking',
        description = 'Repaint worn road markings.',
        perTask = 950,
        completionBonus = 1900,
    },
    {
        id = 'barriers',
        label = 'Barrier Repair',
        description = 'Replace damaged barriers and roadside safety equipment.',
        perTask = 1250,
        completionBonus = 2500,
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

Config.Controls = {
    interact = 'E',
}

Config.Limits = {
    taskDistance = 25.0,
    depotDistance = 35.0,
    maxShiftSeconds = 1800,
}
