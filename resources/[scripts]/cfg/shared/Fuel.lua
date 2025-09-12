return {
    ConsumptionRateMultiplier = 5.0,
    Price = 5, -- x * 100 = tot costo per fare il pieno
    TankDifference = 250, -- Costo della benzina in più per fare il pieno con la tanica
    -- Percentage = 0.4, -- 40% del costo del pieno va alla società
    Weight = {
        Tank = 1000,
        PerLiter = 75,
    },
    Speed = {
        step = 0.25,
        time = 100
    },
    PumpModels = {
        `prop_gas_pump_old2`,
        `prop_gas_pump_1a`,
        `prop_vintage_pump`,
        `prop_gas_pump_old3`,
        `prop_gas_pump_1c`,
        `prop_gas_pump_1b`,
        `prop_gas_pump_1d`,
        `amb_rox_caspump_pf`,
    },
    ElectricCharges = {
        model = `electric_charger`,
        list = {
            vector4(273.3730, -1237.8024, 29.3304, 179.8507),
            vector4(-341.3528, -1472.3612, 30.7501, 268.9634),
            vector4(-48.7843, -1764.1855, 29.3537, 48.2793),
            vector4(-51.1420, -1766.9803, 29.2634, 46.7385),
            vector4(61.8719, 2786.8955, 57.8881, 231.1089),
            vector4(1065.0557, 2673.7681, 39.5011, 175.6964),
            vector4(2661.0054, 3265.3552, 55.2406, 148.6953),
            vector4(1988.8694, 3780.8931, 32.1808, 120.3749),
            vector4(1693.5493, 4920.3208, 42.0781, 145.5342),
            vector4(1691.7469, 6434.3579, 32.7640, 62.9514),
            vector4(173.7915, 6631.0381, 31.7490, 224.7764),
            vector4(-2527.1938, 2319.7876, 33.2153, 357.7408),
            vector4(-1818.6677, 797.9404, 138.1477, 312.6684),
            vector4(-1414.5201, -277.7718, 46.3786, 220.8448),
            vector4(-2074.4250, -298.5709, 13.3160, 173.1205),
            vector4(-2071.1279, -298.9230, 13.3160, 173.1325),
            vector4(-704.7203, -934.8678, 19.2119, 90.4310),
            vector4(834.0972, -1035.1227, 27.1568, 91.2501),
            vector4(1156.4635, -327.8140, 69.2150, 191.5281),
            vector4(1152.9452, -328.5226, 69.2099, 193.4569),
            vector4(649.0845, 284.0090, 103.3331, 150.8523),
            vector4(2561.1687, 354.9568, 108.6203, 268.5895),
            vector4(-49.0322, -1118.6021, 26.4311, 2.8384),
        }
    },
    -- Locations = {
    --     {
    --         Job = "benzinaio1036",
    --         Coords = vector3(2005.2584228516, 3774.0378417969, 32.403942108154),
    --         Radius = 25.0
    --     },
    --     {
    --         Job = "benzinaio1001",
    --         Coords = vector3(-2554.9580078125, 2334.52734375, 33.07799911499),
    --         Radius = 25.0
    --     },
    --     {
    --         Job = "benzinaio937",
    --         Coords = vector3(1039.4710693359, 2670.6687011719, 39.550708770752),
    --         Radius = 25.0
    --     },
    -- }
}