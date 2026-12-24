local function SleepForCrackedKeyEnabler()

local Sleep = {}
local mod = IsaacReflourished


local function RemoveOneConsumable()
    for _, e in ipairs(Isaac.FindByType(EntityType.ENTITY_PICKUP)) do
        if e:Exists() and (e.Variant == PickupVariant.PICKUP_TAROTCARD or e.Variant == PickupVariant.PICKUP_PILL) then
            return e:Remove()
        end
    end
    for _, p in ipairs(PlayerManager.GetPlayers()) do
        for slot = 0, 3 do
            if p:GetCard(slot) > 0 or p:GetPill(slot) > 0 then
                return p:RemovePocketItem(slot)
            end
        end
    end
end

function Sleep:PostSleep(giantbookID)
    if giantbookID ~= Giantbook.SLEEP_NIGHTMARE then return end
    Isaac.CreateTimer(function() 
        local trinkets = Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET)
        if #trinkets <= 0 then return end

        local removeConsumable = IsaacReflourished:GetSettingsValue("SleepCrackedKeyRemoveConsumable") == 2
        if removeConsumable then
            RemoveOneConsumable()
        end

        for _, trinket in pairs(trinkets) do
            trinket:ToPickup():Morph(5, PickupVariant.PICKUP_TAROTCARD, Card.CARD_CRACKED_KEY)
        end
    end, 1, 1, true)
end
mod:AddCallback(ModCallbacks.MC_POST_ITEM_OVERLAY_SHOW, Sleep.PostSleep)

end
return SleepForCrackedKeyEnabler