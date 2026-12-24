local function SecondAngelEnabler()

local SecondAngelGuarantee = {}
local mod = IsaacReflourished
local save = IsaacReflourished.SaveManager


--[[
    Save Data (resets on new run):

        EnteredDevilDeal
        RecentDevilDealSpawned
        AngelBonusActive


        On devil deal spawn, mark RecentDevilDealSpawned true.
        
        On entering devil deal, mark EnteredDevilDeal true.
        On taking any devil deal (using internal flag), set EnteredDevilDeal to true.

        On new floor, if RecentDevilDealSpawned, and EnteredDevilDeal is false, then set AngelBonusActive to true.
        On new floor set RecentDevilDealSpawned to false always.

        If AngelBonusActive is true, then set the game's angel replace chance to 100%.

        On any deal spawned, set AngelBonusActive to false.
        On any deal entered, set AngelBonusActive to false.
--]]

local DevilDealsBought = 0

-- ---@param pickup EntityPickup
-- ---@param collider Entity
-- ---@param low any
-- function SecondAngelGuarantee:PreBuyItem(pickup, collider, low)
--     local player = collider:ToPlayer()
--     if not player then return end
--     if pickup.Variant ~= PickupVariant.PICKUP_COLLECTIBLE then return end
--     if pickup.Price > PickupPrice.PRICE_ONE_HEART then return end
--     DevilDealsBought = Game():GetDevilRoomDeals()

-- end
-- mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, SecondAngelGuarantee.PreBuyItem)


-- Test seed with XL CH3: GTWL C7ZC
-- Low key i should just check if GetDevilRoomdDeals is true every frame and if so and if AngelBonusActive, then remove that and the angel chance bonus
-- Or at least do it on new room
function SecondAngelGuarantee:BuyItem(pickup, player, moneySpent)
    if Game():GetDevilRoomDeals() > 0 then
        local runSave = save.GetRunSave()
        if not runSave then return end
        if runSave.AngelBonusActive and runSave.AngelBonusActive == true then
            runSave.AngelBonusActive = false
            Game():GetLevel():AddAngelRoomChance(-1)
        end
    end
end
mod:AddCallback(ModCallbacks.MC_POST_PICKUP_SHOP_PURCHASE, SecondAngelGuarantee.BuyItem, PickupVariant.PICKUP_COLLECTIBLE)

function SecondAngelGuarantee:NewLevel()
    local runSave = save.GetRunSave()
    if not runSave then return end

    if Game():GetStateFlag(GameStateFlag.STATE_DEVILROOM_VISITED) then
        runSave.EverEnteredDevilDeal = true
    end
    if Game():GetDevilRoomDeals() > 0 then 
        runSave.EverEnteredDevilDeal = true
    end


    if runSave.RecentDevilDealSpawned and runSave.RecentDevilDealSpawned == true
    and (not runSave.EverEnteredDevilDeal) then
        runSave.AngelBonusActive = true

    end
    runSave.RecentDevilDealSpawned = false

    if runSave.AngelBonusActive and runSave.AngelBonusActive == true then
        Game():GetLevel():AddAngelRoomChance(1)
    end

end
mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, SecondAngelGuarantee.NewLevel)


local function DoorCheck(door)
    if door.TargetRoomIndex ~= GridRooms.ROOM_DEVIL_IDX then return end --Both angel and devil deals share the same roomIndex

    local runSave = save.GetRunSave()
    if runSave.AngelBonusActive then
        Game():GetLevel():AddAngelRoomChance(-1)
        runSave.AngelBonusActive = false
    end

    if door.TargetRoomType == RoomType.ROOM_DEVIL then
        runSave.RecentDevilDealSpawned = true
        if not runSave.EverEnteredDevilDeal then
            runSave.AngelBonusActive = true
            Game():GetLevel():AddAngelRoomChance(1)
        end
    end
end


function SecondAngelGuarantee:DoorSpawn()

    for slot = 0, DoorSlot.NUM_DOOR_SLOTS - 1 do
        local door = Game():GetRoom():GetDoor(slot) and Game():GetRoom():GetDoor(slot):ToDoor()
        if door then
            DoorCheck(door)
        end
    end
end
mod:AddPriorityCallback(ModCallbacks.MC_PRE_SPAWN_CLEAN_AWARD, CallbackPriority.EARLY, SecondAngelGuarantee.DoorSpawn)


function SecondAngelGuarantee:NewRoom()
    local room = Game():GetRoom()
    local roomType = room:GetType()
    if roomType == RoomType.ROOM_DEVIL or roomType == RoomType.ROOM_ANGEL then
        local runSave = save.GetRunSave()

        if runSave.AngelBonusActive then
            Game():GetLevel():AddAngelRoomChance(-1)
            runSave.AngelBonusActive = false
        end

        if roomType == RoomType.ROOM_DEVIL then
            runSave.EverEnteredDevilDeal = true
        end
    end
end
mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, SecondAngelGuarantee.NewRoom
)

-- function SecondAngelGuarantee:HudRender()

--     local runSave = save.GetRunSave()
--     local AngelBonusActive = tostring(runSave.AngelBonusActive)
--     local RecentDevilDealSpawned = tostring(runSave.RecentDevilDealSpawned)
--     local EverEnteredDevilDeal = tostring(runSave.EverEnteredDevilDeal)

--     Isaac.RenderText("AngelBonusActive: " .. AngelBonusActive, 70, 50, 1, 1, 1, 1)
    
--     Isaac.RenderText("RecentDevilDealSpawned: " .. RecentDevilDealSpawned, 70, 60, 1, 1, 1, 1)
    
--     Isaac.RenderText("EverEnteredDevilDeal: " .. EverEnteredDevilDeal, 70, 70, 1, 1, 1, 1)

-- end
-- mod:AddCallback(ModCallbacks.MC_HUD_RENDER, SecondAngelGuarantee.HudRender)

end
return SecondAngelEnabler