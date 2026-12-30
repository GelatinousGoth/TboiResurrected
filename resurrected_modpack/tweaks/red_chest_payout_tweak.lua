local TR_Manager = require("resurrected_modpack.manager")
local mod = TR_Manager:RegisterMod("Red Chest Payout Tweak", 1)

--for when the player doesnt has guppy's eye

local redChestOpened = false
local otherPickups = {}

function mod:RedChestOpen(pickup)
    redChestOpened = true
end
mod:AddCallback(ModCallbacks.MC_PRE_OPEN_CHEST, mod.RedChestOpen, PickupVariant.PICKUP_REDCHEST)

function mod:RedChestSpawn(pickup)
    if pickup.SubType ~= HeartSubType.HEART_SOUL or not redChestOpened-- Heart spawns before chest is opened
    then return end
    if pickup.FrameCount ~= 1 then
        pickup:GetData().RedChestPayoutTweak = true
    elseif pickup.FrameCount ~= 2 then
        if not pickup:GetData().RedChestPayoutTweak then return end
        for _, otherPickup in ipairs(Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_HEART, HeartSubType.HEART_SOUL)) do
            if otherPickup:GetData().RedChestPayoutTweak then
                table.insert(otherPickups, otherPickup:ToPickup())
            end
        end
        if #otherPickups == 2 then
            pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_HEART, HeartSubType.HEART_BLACK)
            for _, pickup in ipairs(otherPickups) do
                if pickup.SubType == HeartSubType.HEART_SOUL then
                    pickup:Remove()
                end
            end
        end
        pickup:GetData().RedChestPayoutTweak = false
    end
end
mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, mod.RedChestSpawn, PickupVariant.PICKUP_HEART)

function mod:RedChestCount()
    if redChestOpened == true then
        Isaac.CreateTimer(function ()
            redChestOpened = false
            otherPickups = {}
        end, 1, 1, true)
    end
end
mod:AddCallback(ModCallbacks.MC_POST_UPDATE, mod.RedChestCount)

--for when the player has guppy's eye
local blacklistedEntries = {
    [dump({
        {EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_HEART, HeartSubType.HEART_SOUL},
        {EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_HEART, HeartSubType.HEART_SOUL}
    })] =
    {
        {EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_HEART, HeartSubType.HEART_BLACK},
    }
}

---@param lootList LootList
function mod:redChestCheckLootList(pickup, lootList)
    if not PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_GUPPYS_EYE) then return end
    if not (pickup.Type == EntityType.ENTITY_PICKUP and pickup.Variant == PickupVariant.PICKUP_REDCHEST) then return end
    local lootListEntries = lootList:GetEntries()
    local entries = {}
    for _, lootListEntry in ipairs(lootListEntries) do
        local newEntry = {lootListEntry:GetType(), lootListEntry:GetVariant(), lootListEntry:GetSubType()}
        table.insert(entries, newEntry)
    end
    local entriesList = dump(entries)

    if blacklistedEntries[entriesList] then
        local correctLoot = Isaac.Spawn(pickup.Type, pickup.Variant, pickup.SubType, pickup.Position, pickup.Velocity, nil)
        pickup:Remove()
        correctLoot:GetData().RedChestPayout = blacklistedEntries[entriesList]
    end

end
mod:AddCallback(ModCallbacks.MC_POST_PICKUP_GET_LOOT_LIST, mod.redChestCheckLootList)

function mod:pickupCorrectLootList(pickup)
    if not PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_GUPPYS_EYE) then return end
    local payout = pickup:GetData().RedChestPayout
    if not payout then return end
    local newLoot = LootList()
    for _, payoutEntry in ipairs(payout) do
        newLoot:PushEntry(payoutEntry[1], payoutEntry[2], payoutEntry[3])
    end
    return newLoot
end
mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_GET_LOOT_LIST, mod.pickupCorrectLootList)