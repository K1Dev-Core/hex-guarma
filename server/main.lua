local Core = exports.vorp_core:GetCore()


function  GetPlayerFromId(src) 
    local user = Core.getUser(src) --[[@as User]]  
    if not user then return false end -- is player in session?
    local character = user.getUsedCharacter --[[@as Character]]
    return {
        source = src,
        identifier = character.identifier,
        name = (character.firstname or "กำลังสร้างตัวละคร..").."  "..(character.lastname or " "),
        job = character.job,
        jobGrade = character.jobGrade,
        jobLabel = character.jobLabel,
        money = character.money,
        group = character.group,
        gold = character.gold
    }
end

local TeleportServer = {}
TeleportServer.__index = TeleportServer

function TeleportServer:new()
    local self = setmetatable({}, TeleportServer)
    self.teleportLocations = {}

    return self
end

function TeleportServer:init()
    if not Config.TeleportSystem.enabled then return end
    
    self.teleportLocations = Config.TeleportSystem.teleportLocations
    self:registerEvents()
end

function TeleportServer:registerEvents()
    RegisterNetEvent('teleportSystem:requestTeleport')
    AddEventHandler('teleportSystem:requestTeleport', function(locationData)
        local source = source
        self:handleTeleportRequest(source, locationData)
    end)
    
    RegisterNetEvent('teleportSystem:teleportComplete')
    AddEventHandler('teleportSystem:teleportComplete', function(locationData)
        local source = source
        self:handleTeleportComplete(source, locationData)
    end)
end

function TeleportServer:handleTeleportRequest(source, locationData)
    if not self:validateLocation(locationData) then
        return
    end
    

    
    if not self:checkPlayerMoney(source, locationData.price) then
        self:sendTeleportFailed(source, "เงินไม่เพียงพอสำหรับการเดินทาง")
        return
    end
    
    if not self:deductPlayerMoney(source, locationData.price) then
        return
    end
    

    self:teleportPlayer(source, locationData)
end

function TeleportServer:validateLocation(locationData)
    for _, location in ipairs(self.teleportLocations) do
        if location.name == locationData.name and location.price == locationData.price then
            return true
        end
    end
    return false
end




function TeleportServer:checkPlayerMoney(source, amount)
    local money = self:getPlayerMoney(source)
    return money >= amount
end

function TeleportServer:getPlayerMoney(source)
    local player = GetPlayerFromId(source)
    return player.money or 0
end

function TeleportServer:deductPlayerMoney(source, amount)
    local user = Core.getUser(source) --[[@as User]]  
    if not user then return end -- is player in session?
    local character = user.getUsedCharacter --[[@as Character]]
    character.removeCurrency(0, amount)
    return true
end

function TeleportServer:teleportPlayer(source, locationData)
    TriggerClientEvent('teleportSystem:teleportPlayer', source, locationData)

end

function TeleportServer:sendTeleportFailed(source, reason)
    TriggerClientEvent('teleportSystem:teleportFailed', source, reason)
end

function TeleportServer:handleTeleportComplete(source, locationData)

end

local teleportServer = TeleportServer:new()
teleportServer:init()
