Config = {}

Config.TeleportSystem = {
    enabled = true,
    
    menuKey = 'Enter',
    
    openMenuLocations = {
        {
            name = "Guarma Station",
            coords = vector3(1268.3412, -6853.4697, 43.3185),
            heading = 0.0,
            blip = {
                name = "Station"
            },
            availableLocations = {
                "Blackwater",
                "Saint Denis"
            }
        },
        {
            name = "Saint Denis Station",
            coords = vector3(2705.3889, -1532.5363, 44.1572),
            heading = 0.0,
            blip = {
                name = "Station"
            },
            availableLocations = {
                "Guarma"
            }
        },
        {
            name = "Blackwater Station",
            coords = vector3(-683.8626, -1242.7163, 43.1097),
            heading = 0.0,
            blip = {
                name = "Station"
            },
            availableLocations = {
                "Guarma"

            }
        },
    },
    
        teleportLocations = {
        {
            name = "Guarma",
            description = "เกาะกลางทะเล",
            coords = vector3(1268.3412, -6853.4697, 43.3185),
            heading = 0.0,
            price = 50,
            guarma = true
        },
        {
            name = "Saint Denis",
            description = "เมืองใหญ่ที่มีความเจริญรุ่งเรือง",
            coords = vector3(2705.3889, -1532.5363, 44.1572),
            heading = 0.0,
            price = 50,
            guarma = false
        },
        {
            name = "Blackwater",
            description = "เมืองแห่งน้ำดำ",
            coords = vector3(-683.8626, -1242.7163, 43.1097),
            heading = 0.0,
            price = 60,
            guarma = false
        },
       
    }
}