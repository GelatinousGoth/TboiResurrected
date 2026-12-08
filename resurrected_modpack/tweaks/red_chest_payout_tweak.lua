local TR_Manager = require("resurrected_modpack.manager")
local mod = TR_Manager:RegisterMod("Red Chest Payout Tweak", 1)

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
    local payout = pickup:GetData().RedChestPayout
    if not payout then return end
    local newLoot = LootList()
    for _, payoutEntry in ipairs(payout) do
        newLoot:PushEntry(payoutEntry[1], payoutEntry[2], payoutEntry[3])
    end
    return newLoot
end
mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_GET_LOOT_LIST, mod.pickupCorrectLootList)