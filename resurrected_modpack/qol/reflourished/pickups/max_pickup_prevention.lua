local function MaxPickupEnabler()

local MaxPickupProtection = {}
local mod = IsaacReflourished



local SOUL_HEARTS = {
    [HeartSubType.HEART_SOUL] = 2,
    [HeartSubType.HEART_HALF_SOUL] = 1,
    [HeartSubType.HEART_BLACK] = 2,
    [HeartSubType.HEART_BLENDED] = 2,
}

local RED_HEARTS = {
    [HeartSubType.HEART_FULL] = 2,
    [HeartSubType.HEART_HALF] = 1,
    [HeartSubType.HEART_DOUBLEPACK] = 4,
    [HeartSubType.HEART_BLENDED] = 2,
    [HeartSubType.HEART_SCARED] = 2,
    [HeartSubType.HEART_ROTTEN] = 1
}


local STAT_UPS = {
    [1] = CacheFlag.CACHE_DAMAGE,
    [2] = CacheFlag.CACHE_FIREDELAY,
    [3] = CacheFlag.CACHE_RANGE,
    [4] = CacheFlag.CACHE_SPEED,
    [5] = CacheFlag.CACHE_LUCK,
    [6] = CacheFlag.CACHE_SHOTSPEED
}

local CANT_TAKE_RED = {
    [HealthType.COIN] = true,
    [HealthType.LOST] = true,
    [HealthType.SOUL] = true
}

local CANT_TAKE_SOUL = {
    [HealthType.BONE] = true,
    [HealthType.COIN] = true,
}

---@param pickup EntityPickup
---@param collider Entity
function MaxPickupProtection:PickupCollision(pickup, collider)
    if not pickup:Exists() then return end
    local player = collider:ToPlayer()
    if not player then return end

    local dropPressed = Input.GetActionValue(ButtonAction.ACTION_DROP, player.ControllerIndex) == 1.0
    
    local variant = pickup.Variant
    local subtype = pickup.SubType

    if variant == PickupVariant.PICKUP_POOP and player:GetPoopMana() >= player:GetMaxPoopMana() then
        if not dropPressed then
            return false
        end
    end

    if variant == PickupVariant.PICKUP_BOMB and subtype ~= BombSubType.BOMB_GIGA and player:GetNumBombs() >= player:GetMaxBombs() then
        if not dropPressed then
            return false
        end
    end

    if variant == PickupVariant.PICKUP_BOMB and subtype == BombSubType.BOMB_GOLDEN and player:HasGoldenBomb() then
        if not dropPressed then
            return false
        end
    end

    if variant == PickupVariant.PICKUP_COIN and player:GetNumCoins() >= player:GetMaxCoins() then
        local keeperOverride = false
        if player:GetHealthType() == HealthType.COIN and player:GetHearts() < player:GetMaxHearts() then
            keeperOverride = true
        end
        if not keeperOverride and not dropPressed then
            return false
        end
    end

    if variant == PickupVariant.PICKUP_KEY and player:GetNumKeys() >= player:GetMaxKeys() then
        if not dropPressed then
            return false
        end
    end

    if variant == PickupVariant.PICKUP_KEY and subtype == KeySubType.KEY_CHARGED then
        local needsCharge = false
        for i, slot in pairs(ActiveSlot) do
            if (player:GetActiveItem(slot)) and player:NeedsCharge(slot) then
                needsCharge = true
            end
        end

        if not needsCharge and not dropPressed then
            return false
        end
    end

    if variant == PickupVariant.PICKUP_KEY and subtype == KeySubType.KEY_GOLDEN and player:HasGoldenKey() then
        if not dropPressed then
            return false
        end
    end

    -- if variant == PickupVariant.PICKUP_HEART and dropPressed then
    --     local healthType = player:GetHealthType()
    --     local canPickRed = player:CanPickRedHearts()
    --     local canPickSoul = player:CanPickSoulHearts()

    --     local forcePickup = false
    --     local cantTake = false

    --     if subtype == HeartSubType.HEART_ROTTEN then
    --         if not player:CanPickRottenHearts() then
    --             forcePickup = true
    --             cantTake = CANT_TAKE_RED[healthType]
    --         end

    --     elseif subtype == HeartSubType.HEART_BLENDED then
    --         if not canPickRed and not canPickSoul then
    --             forcePickup = true
    --             cantTake = CANT_TAKE_RED[healthType] or CANT_TAKE_SOUL[healthType]
    --         end

    --     elseif RED_HEARTS[subtype] then
    --         if not canPickRed then
    --             forcePickup = true
    --             cantTake = CANT_TAKE_RED[healthType]
    --         end

    --     elseif SOUL_HEARTS[subtype] then
    --         if not canPickSoul then
    --             forcePickup = true
    --             cantTake = CANT_TAKE_SOUL[healthType]
    --         end
    --     end

    --     if forcePickup and not cantTake then
    --         MaxPickupProtection:ForcePickup(pickup, player)
    --         return true
    --     end
    -- end
end
mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, MaxPickupProtection.PickupCollision)


-- ---@param pickup EntityPickup
-- ---@param player EntityPlayer
-- function MaxPickupProtection:ForcePickup(pickup, player)
--     local sprite = pickup:GetSprite()
--     local canPick = true
--     if (sprite:IsPlaying("Appear") and not sprite:WasEventTriggered("DropSound")) or sprite:IsPlaying("Collect") then
--         canPick = false
--     end

--     local variant = pickup.Variant
--     local subtype = pickup.SubType

--     if sprite:IsPlaying("Collect") then
--         pickup.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
--         pickup.Velocity = Vector.Zero
--         return false
--     end

--     local isShopItem = pickup:IsShopItem()
--     local price = 0
--     if isShopItem then
--         price = pickup.Price
--         if player:GetNumCoins() < price then
--             canPick = false
--         end
--     end

--     if canPick then
--         if pickup:IsShopItem() then
--             local game = Game()
--             local room = game:GetRoom()
--             if price > 0 then
--                 player:AddCoins(-price)
--             end
--             if player:HasTrinket(TrinketType.TRINKET_STORE_CREDIT) then
--                 local isGold = player:HasGoldenTrinket(TrinketType.TRINKET_STORE_CREDIT)
--                 player:TryRemoveTrinket(TrinketType.TRINKET_STORE_CREDIT)
--                 if isGold then
--                     player:AddTrinket(TrinketType.TRINKET_STORE_CREDIT, false)
--                 end
--             end
--             -- if game:IsGreedMode() or PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_RESTOCK) then
--             --     local roomSave = PibersMod.SaveManager.GetRoomSave()
--             --     local pickupData = {
--             --         Variant = variant,
--             --         SubType = subtype,
--             --         Position = position,
--             --         Price = price,
--             --         Frame = Isaac.GetFrameCount(),
--             --         RoomSeed = room:GetDecorationSeed(),
--             --         DoPoof = true
--             --     }
--             --     roomSave.pickupToRestock = roomSave.pickupToRestock or {}
--             --     roomSave.pickupToRestock[#roomSave.pickupToRestock+1] = pickupData
--             -- end
--             pickup:Remove()
--         else
--             pickup.Velocity = Vector.Zero
--             pickup.Touched = true
--             pickup.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
--             sprite:Play("Collect", true)
--             pickup:Die() --this will remove the pickup but let it continue playing the animation
--         end
        
--         if variant == PickupVariant.PICKUP_HEART and RED_HEARTS[subtype] then
--             player:AddHearts(RED_HEARTS[subtype])
--             SFXManager():Play(SoundEffect.SOUND_BOSS2_BUBBLES)
--             if player:HasCollectible(CollectibleType.COLLECTIBLE_CANDY_HEART) then
--                 local heartValue = RED_HEARTS[subtype]
--                 for i = 1, heartValue do
--                     local rng = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_CANDY_HEART)
--                     local num = rng:RandomInt(6) + 1

--                     player:AddCandyHeartBonus(STAT_UPS[num], 1)
--                 end
--             end
--         elseif variant == PickupVariant.PICKUP_HEART and SOUL_HEARTS[subtype] then
--             if subtype ~= HeartSubType.HEART_BLENDED then
--                 player:AddSoulHearts(SOUL_HEARTS[subtype])
--             end
--             SFXManager():Play(SoundEffect.SOUND_HOLY)
--             if player:HasCollectible(CollectibleType.COLLECTIBLE_SOUL_LOCKET) then
--                 local soulHeartValue = SOUL_HEARTS[subtype]
--                 print("soul value", soulHeartValue)
--                 for i = 1, soulHeartValue do
--                     local rng = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SOUL_LOCKET)
--                     local num = rng:RandomInt(6) + 1
--                     print("rand", num)

--                     player:AddSoulLocketBonus(STAT_UPS[num], 1)
--                 end
--             end
--         end
--         return true
--     end
-- end


-- function PibersMod:CheckPickupRestock()
-- 	local roomSave = PibersMod.SaveManager.GetRoomSave()
-- 	if roomSave.pickupToRestock and #roomSave.pickupToRestock >= 1 then
-- 		for i=1, #roomSave.pickupToRestock do
-- 			if roomSave.pickupToRestock[i] then
-- 				if Isaac.GetFrameCount() >= roomSave.pickupToRestock[i].Frame + 60 then
-- 					local game = Game()
-- 					local rng = RNG(roomSave.pickupToRestock.RoomSeed)
-- 					local position = roomSave.pickupToRestock[i].Position
-- 					local respawnedPickup = game:Spawn(EntityType.ENTITY_PICKUP, roomSave.pickupToRestock[i].Variant or 0, position, Vector.Zero, nil, roomSave.pickupToRestock[i].SubType or 0, rng):ToPickup()
-- 					if roomSave.pickupToRestock[i].DoPoof then
-- 						game:Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOF01, position, Vector.Zero, nil, 0, rng)
-- 					end
-- 					if respawnedPickup and respawnedPickup:Exists() then
-- 						respawnedPickup.Price = roomSave.pickupToRestock[i].Price or 5
-- 					end
-- 					roomSave.pickupToRestock[i] = nil
-- 				end
-- 			end
-- 		end
-- 	end
-- end
-- PibersMod:AddCallback(ModCallbacks.MC_POST_UPDATE, PibersMod.CheckPickupRestock)
-- PibersMod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, PibersMod.CheckPickupRestock)


-- mod:AddCallback(ModCallbacks.MC_HUD_RENDER, function()
--     local player = Isaac.GetPlayer()
--     local pos = Isaac.WorldToScreen(player.Position)
--     local ctrlHeld = Input.GetActionValue(ButtonAction.ACTION_DROP, player.ControllerIndex) == 1.0
--     if ctrlHeld then
--         Isaac.RenderScaledText("Drop Held", pos.X-25, pos.Y-40, 0.7, 0.7, 1, 1, 1, 1)
--     else
--         Isaac.RenderScaledText("Drop Released", pos.X-25, pos.Y-40, 0.7, 0.7, 1, 1, 1, 1)
--     end

-- end)


end
return MaxPickupEnabler