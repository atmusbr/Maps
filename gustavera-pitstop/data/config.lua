Config = {}

Config.FadeOutTime = 250
Config.FadeInTime = 250
Config.TeleportDelay = 800

Config.Elevators = {

    -- ===== GROUND FLOOR =====
    {
        coords = vector3(717.89, -1373.71, 31.62),
        floors = {
            {
                label = "Second Floor",
                coords = vector4(720.73, -1388.95, 38.01, 0.0)
            },
            {
                label = "Third Floor",
                coords = vector4(728.57, -1387.22, 45.02, 0.0)
            },
            {
                label = "Helipad",
                coords = vector4(717.25, -1374.31, 50.93, 0.0)
            }
        }
    },

    -- ===== SECOND FLOOR =====
    {
        coords = vector3(720.73, -1388.95, 38.01),
        floors = {
            {
                label = "Ground Floor",
                coords = vector4(717.89, -1373.71, 31.62, 0.0)
            },
            {
                label = "Third Floor",
                coords = vector4(728.57, -1387.22, 45.02, 0.0)
            },
            {
                label = "Helipad",
                coords = vector4(717.25, -1374.31, 50.93, 0.0)
            }
        }
    },

    -- ===== THIRD FLOOR =====
    {
        coords = vector3(728.57, -1387.22, 45.02),
        floors = {
            {
                label = "Ground Floor",
                coords = vector4(717.89, -1373.71, 31.62, 0.0)
            },
            {
                label = "Second Floor",
                coords = vector4(720.73, -1388.95, 38.01, 0.0)
            },
            {
                label = "Helipad",
                coords = vector4(717.25, -1374.31, 50.93, 0.0)
            }
        }
    },

    -- ===== HELIPAD =====
    {
        coords = vector3(717.25, -1374.31, 50.93),
        floors = {
            {
                label = "Ground Floor",
                coords = vector4(717.89, -1373.71, 31.62, 0.0)
            },
            {
                label = "Second Floor",
                coords = vector4(720.73, -1388.95, 38.01, 0.0)
            },
            {
                label = "Third Floor",
                coords = vector4(728.57, -1387.22, 45.02, 0.0)
            }
        }
    }
}
