local TeleportSystem = {}
TeleportSystem.__index = TeleportSystem

function TeleportSystem:new()
    local self = setmetatable({}, TeleportSystem)
    self.isMenuOpen = false
    self.menuLocations = {}
    self.teleportLocations = {}
    self.currentLocation = nil
    self.blips = {}
    self.radiusBlips = {}
    self.openToggleUI = nil
    self.bordPrompts = GetRandomIntInRange(0, 0xffffff)
    return self
end

local teleportSystem = nil

function TeleportSystem:init()
    if not Config.TeleportSystem.enabled then return end
    
    self:createMenuLocations()
    self:createBlips()
    self:createPrompt()
    self:startLocationThread()
end

function TeleportSystem:createMenuLocations()
    for i, location in ipairs(Config.TeleportSystem.openMenuLocations) do
        self.menuLocations[i] = {
            coords = location.coords,
            name = location.name,
            availableLocations = location.availableLocations
        }
    end
end

function TeleportSystem:createBlips()
    self.blips = {}
    self.radiusBlips = {}
    for i, location in ipairs(Config.TeleportSystem.openMenuLocations) do
        if location.blip then
            local blip = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, location.coords.x, location.coords.y, location.coords.z)
            SetBlipSprite(blip, GetHashKey("blip_ambient_warp"), true)
            SetBlipScale(blip, 0.9)
            Citizen.InvokeNative(0x9CB1A1623062F402, blip, location.blip.name)
            
            local radiusBlip = Citizen.InvokeNative(0x45F13B7E0A15C880, 2033377404,
                vector3(location.coords.x, location.coords.y, location.coords.z), 25.0)
            
            self.blips[i] = blip
            self.radiusBlips[i] = radiusBlip
        end
    end
end

function TeleportSystem:createPrompt()
    Citizen.CreateThread(function()
        local str = 'Teleport System'
        self.openToggleUI = PromptRegisterBegin()
        PromptSetControlAction(self.openToggleUI, 0xC7B5340A)
        str = CreateVarString(10, 'LITERAL_STRING', str)
        PromptSetText(self.openToggleUI, str)
        PromptSetEnabled(self.openToggleUI, true)
        PromptSetVisible(self.openToggleUI, true)
        PromptSetStandardMode(self.openToggleUI, 1)
        PromptSetGroup(self.openToggleUI, self.bordPrompts)
        PromptRegisterEnd(self.openToggleUI)
        PromptSetStandardizedHoldMode(self.openToggleUI, GetHashKey("MEDIUM_TIMED_EVENT"))
    end)
end

function TeleportSystem:startLocationThread()
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(0)
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local nearLocation = false
            
            for i, location in ipairs(self.menuLocations) do
                local distance = #(playerCoords - location.coords)
                
                if distance < 10.0 then 
                    Citizen.InvokeNative(0x2A32FAA57B937173,
                    -1795314153,
                    location.coords.x,
                    location.coords.y ,
                    location.coords.z - 5.0,
                    0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                    0.2,
                    0.2,
                    5.0,
                    255, 0, 0,
                    50,
                    false, false, 2, false, nil, nil, false
                )
                end
                if distance < 3.0 then
                    nearLocation = true
                    local label = CreateVarString(10, 'LITERAL_STRING', '~o~ Teleport System ~q~')
                    PromptSetEnabled(self.openToggleUI, true)
                    PromptSetVisible(self.openToggleUI, true)
                    PromptSetActiveGroupThisFrame(self.bordPrompts, label)
                    
                    if PromptHasHoldModeCompleted(self.openToggleUI) and not IsPedDeadOrDying(playerPed, true) and IsPedStopped(playerPed) then
                        self:openMenu()
                        Wait(3000)
                    end
                    break
                end
            end
            
            if not nearLocation then
                PromptSetEnabled(self.openToggleUI, false)
                PromptSetVisible(self.openToggleUI, false)
            end
        end
    end)
end

function TeleportSystem:showHelpText(text)
    SendNUIMessage({
        type = "showText3D",
        text = text
    })
end

function TeleportSystem:hideHelpText()
    SendNUIMessage({
        type = "hideText3D"
    })
end

function TeleportSystem:openMenu()
    if self.isMenuOpen then return end
    
    self.isMenuOpen = true
    self.teleportLocations = {}
    
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    for _, menuLocation in ipairs(self.menuLocations) do
        local distance = #(playerCoords - menuLocation.coords)
        if distance < 3.0 then
            print(string.format("[TeleportSystem] Player near %s, checking available locations...", menuLocation.name))
            
            for _, teleportLocation in ipairs(Config.TeleportSystem.teleportLocations) do
                local teleportDistance = #(playerCoords - teleportLocation.coords)
                print(string.format("[TeleportSystem] Checking %s - Distance: %.2f, Available: %s", 
                    teleportLocation.name, teleportDistance, tostring(self:isLocationAvailable(menuLocation, teleportLocation.name))))
                
                if teleportDistance > 50.0 and self:isLocationAvailable(menuLocation, teleportLocation.name) then
                    print(string.format("[TeleportSystem] Adding %s to teleport list", teleportLocation.name))
                    table.insert(self.teleportLocations, teleportLocation)
                else
                    print(string.format("[TeleportSystem] Skipping %s - Distance: %.2f, Available: %s", 
                        teleportLocation.name, teleportDistance, tostring(self:isLocationAvailable(menuLocation, teleportLocation.name))))
                end
            end
            break
        end
    end
    PlaySoundFrontend("INFO_HIDE", "HUD_SHOP_SOUNDSET", true,1)
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = "openTeleportMenu",
        locations = self.teleportLocations
    })
    AnimpostfxPlay("PhotoMode_Bounds")
end

function TeleportSystem:isLocationAvailable(menuLocation, locationName)
    if not menuLocation.availableLocations then
        print(string.format("[TeleportSystem] No availableLocations defined for %s, allowing all", menuLocation.name))
        return true
    end
    
    print(string.format("[TeleportSystem] Checking if %s is in availableLocations for %s", locationName, menuLocation.name))
    print(string.format("[TeleportSystem] Available locations: %s", table.concat(menuLocation.availableLocations, ", ")))
    
    for _, availableName in ipairs(menuLocation.availableLocations) do
        if availableName == locationName then
            print(string.format("[TeleportSystem] ✓ %s is available from %s", locationName, menuLocation.name))
            return true
        end
    end
    
    print(string.format("[TeleportSystem] ✗ %s is NOT available from %s", locationName, menuLocation.name))
    return false
end

function TeleportSystem:closeMenu()
    if not self.isMenuOpen then return end
    
    self.isMenuOpen = false
    SetNuiFocus(false, false)
    PlaySoundFrontend("INFO_HIDE", "HUD_SHOP_SOUNDSET", true,1)
    SendNUIMessage({
        type = "closeTeleportMenu"
    })
    AnimpostfxStop("PhotoMode_Bounds")
end

function TeleportSystem:teleportPlayer(locationData)
    local playerPed = PlayerPedId()
    local coords = locationData.coords
    local heading = locationData.heading or 0.0
    
    self:closeMenu()
    
    FreezeEntityPosition(playerPed,true)
    DoScreenFadeOut(3000)
    Citizen.Wait(3000)
    
    SetEntityCoords(playerPed, coords.x, coords.y, coords.z, false, false, false, true)
    SetEntityHeading(playerPed, heading)
    
    if locationData.guarma then
        Citizen.InvokeNative(0xA657EC9DBC6CC900, 1935063277)
        Citizen.InvokeNative(0xE8770EE02AEE45C2, 1)
        Citizen.InvokeNative(0x74E2261D2A66849A, true)
    else
        Citizen.InvokeNative(0x74E2261D2A66849A, 0)
        Citizen.InvokeNative(0xA657EC9DBC6CC900, -1868977180)
        Citizen.InvokeNative(0xE8770EE02AEE45C2, 0)
    end
    
    Citizen.Wait(500)
    local coords = GetEntityCoords(PlayerPedId())
    cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", 621.67,374.08,873.24, 300.00,0.00,0.00, 100.00, false, 0) -- CAMERA COORDS
    PointCamAtCoord(cam, coords.x,coords.y,coords.z+200)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 1, true, true)
    DoScreenFadeIn(500)
    Citizen.Wait(500)
    
    cam3 = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coords.x,coords.y,coords.z+200, 300.00,0.00,0.00, 100.00, false, 0)
    PointCamAtCoord(cam3, coords.x,coords.y,coords.z+200)
    SetCamActiveWithInterp(cam3, cam, 3700, true, true)
    Citizen.Wait(3700)
    
    cam2 = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coords.x,coords.y,coords.z+200, 300.00,0.00,0.00, 100.00, false, 0)
    PointCamAtCoord(cam2, coords.x,coords.y,coords.z+2)
    SetCamActiveWithInterp(cam2, cam3, 3700, true, true)
    RenderScriptCams(false, true, 500, true, true)
    Citizen.Wait(500)
    SetCamActive(cam, false)
    DestroyCam(cam, true)
    DestroyCam(cam2, true)
    DestroyCam(cam3, true)
    DoScreenFadeIn(1000)
    
    FreezeEntityPosition(playerPed,false)
    TriggerServerEvent('teleportSystem:teleportComplete', locationData)
end

function TeleportSystem:removeBlips()
    if self.blips then
        for _, blip in pairs(self.blips) do
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
            end
        end
        self.blips = {}
    end
    
    if self.radiusBlips then
        for _, radiusBlip in pairs(self.radiusBlips) do
            if DoesBlipExist(radiusBlip) then
                RemoveBlip(radiusBlip)
            end
        end
        self.radiusBlips = {}
    end
end

RegisterNUICallback('teleportSystem:closeMenu', function(data, cb)
    if teleportSystem then
        teleportSystem:closeMenu()
    end
    cb('ok')
end)

RegisterNUICallback('teleportSystem:sfx', function(data, cb)
    if teleportSystem then
        PlaySoundFrontend("BET_PROMPT", "HUD_POKER", true, 1)
    end
    cb('ok')
end)


RegisterNUICallback('teleportSystem:teleport', function(data, cb)
    local locationData = data.location
    if teleportSystem then
        TriggerServerEvent('teleportSystem:requestTeleport', locationData)
    end
    cb('ok')
end)

RegisterNetEvent('teleportSystem:teleportPlayer')
AddEventHandler('teleportSystem:teleportPlayer', function(locationData)
    if teleportSystem then
        teleportSystem:teleportPlayer(locationData)
    end
end)

RegisterNetEvent('teleportSystem:teleportFailed')
AddEventHandler('teleportSystem:teleportFailed', function(reason)
    if teleportSystem then
        teleportSystem:closeMenu()
    end

end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if teleportSystem then
            teleportSystem:removeBlips()
        end
    end
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if teleportSystem then
            teleportSystem:removeBlips()
        end
    end
end)

Citizen.CreateThread(function()
    teleportSystem = TeleportSystem:new()
    teleportSystem:init()
end)
