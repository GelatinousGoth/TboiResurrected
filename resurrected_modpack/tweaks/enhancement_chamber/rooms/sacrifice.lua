--[[ Sacrifice ]]--
local mod = EnhancementChamber
local game = Game()
local sound = SFXManager()
local music = MusicManager()
local didRunThisFloor = false


-- Checks when sacrifice room requirement is done
---@param verify boolean
local function sacrificeCondition(verify)
    local level = game:GetLevel()

    if verify then -- check condition

        local roomCount = 0
        local clearedRoomCount = 0
        local hasSacrificeRoom = false

        for i = 0, level:GetRooms().Size - 1 do
            local roomDesc = level:GetRooms():Get(i)
            -- Counts normal and miniboss rooms
            if roomDesc.Data.Type == RoomType.ROOM_SACRIFICE then
                hasSacrificeRoom = true
            end
        end

        if hasSacrificeRoom then
            if roomCount == clearedRoomCount then
                sound:Play(47, 1, 2, false, 0.5, 0)
                game:ShakeScreen(15)
                level:SetStateFlag(LevelStateFlag.STATE_GREED_MONSTRO_SPAWNED, true)
                if MinimapAPI then
                    for _, getRoom in ipairs(MinimapAPI:GetLevel()) do
                        if getRoom.Type == RoomType.ROOM_SACRIFICE then getRoom.PermanentIcons = {"SacrificeRoom"} end
                    end
                end
            end
        end
    else -- ignore condition
        level:SetStateFlag(LevelStateFlag.STATE_GREED_MONSTRO_SPAWNED, true)
        if MinimapAPI then
            for _, getRoom in ipairs(MinimapAPI:GetLevel()) do
                if getRoom.Type == RoomType.ROOM_SACRIFICE then getRoom.PermanentIcons = {"SacrificeRoom"} end
            end
        end
    end
end

-- Sacrifice Door
---@param door GridEntityDoor
function mod:sacrificeDoorRender(door)
    local level = game:GetLevel()
    local room = level:GetCurrentRoom()

    -- Sacrifice Room Door
    if (room:GetType() == RoomType.ROOM_DEFAULT and door.TargetRoomType == RoomType.ROOM_SACRIFICE) or
    (room:GetType() == RoomType.ROOM_SACRIFICE and door.TargetRoomType == RoomType.ROOM_DEFAULT) or
    (room:GetType() == RoomType.ROOM_SHOP and door.TargetRoomType == RoomType.ROOM_SACRIFICE) or -- greed mode check 
    (room:GetType() == RoomType.ROOM_SACRIFICE and door.TargetRoomType == RoomType.ROOM_SHOP) then
        if level:GetStateFlag(LevelStateFlag.STATE_GREED_MONSTRO_SPAWNED) then
            local sprite = door:GetSprite()
            if sprite:GetFilename() ~= "gfx/sacrifice_door.anm2" then
                sprite:Load("gfx/sacrifice_door.anm2", true)
                if level:GetStateFlag(LevelStateFlag.STATE_GREED_MONSTRO_SPAWNED) then
                    sprite:Play("Opened", true)
                else
                    sprite:SetFrame("Opened", 0)
                end
            end
        else
            door:Close(true)
            local sprite = door:GetSprite()
            if sprite:GetFilename() ~= "gfx/sacrifice_door.anm2" then sprite:Load("gfx/sacrifice_door.anm2", true) end
            sprite:SetFrame("Closed", 0)
        end
    end
end
mod:AddCallback(ModCallbacks.MC_PRE_GRID_ENTITY_DOOR_RENDER, mod.sacrificeDoorRender, GridEntityType.GRID_DOOR)
mod:AddCallback(ModCallbacks.MC_POST_GRID_ENTITY_DOOR_RENDER, mod.sacrificeDoorRender, GridEntityType.GRID_DOOR)

mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, function()
    didRunThisFloor = false
    --print("did run is post new level")
end)

-- Sacrifice Condition
function mod:sacrificeRoomClear(gridIndex, roomShape)
    local level = game:GetLevel()
    local room = game:GetRoom()
    local neighbor = level:GetCurrentRoomDesc():GetNeighboringRooms()
    for doorSlot, neighborDesc in pairs(neighbor) do
        --print("for works")
        local roomType = neighborDesc.Data.Type
        if (roomType == RoomType.ROOM_BOSS) or (room:GetType() == RoomType.ROOM_BOSS) then
        if didRunThisFloor == false then
        didRunThisFloor = true
        --print(didRunThisFloor)
        return sacrificeCondition(true) 
        end
        elseif didRunThisFloor == true then

            return sacrificeCondition(false)
        end
end
end
mod:AddCallback(ModCallbacks.MC_PRE_SPAWN_CLEAN_AWARD, mod.sacrificeRoomClear)


function mod:sacRoomSoftlock()
    if didRunThisFloor == true then return end
    if Game():GetRoom():GetType() == RoomType.ROOM_SACRIFICE then
        if didRunThisFloor then return end
        sacrificeCondition(true)
        didRunThisFloor = true
    end
end
mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, mod.sacRoomSoftlock)


mod:AddCallback(ModCallbacks.MC_POST_START_GREED_WAVE, function(_)
    local wave = game:GetLevel().GreedModeWave
    if didRunThisFloor then return end
    if game.Difficulty == Difficulty.DIFFICULTY_GREED then
        if wave == 8 then
            if didRunThisFloor then return end
            mod:AddCallback(ModCallbacks.MC_POST_UPDATE, mod.greedModeSac)
        end
    elseif game.Difficulty == Difficulty.DIFFICULTY_GREEDIER then
        if wave == 9 then
            if didRunThisFloor then return end
            mod:AddCallback(ModCallbacks.MC_POST_UPDATE, mod.greedModeSac)
        end
    end
end)

function mod:greedModeSac()
    local room = game:GetRoom()
    if room:IsClear() then
        sacrificeCondition(true)
        didRunThisFloor = true
        mod:RemoveCallback(ModCallbacks.MC_POST_UPDATE, mod.greedModeSac)
    end
end