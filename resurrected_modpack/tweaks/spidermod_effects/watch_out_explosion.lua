local TR_Manager = require("resurrected_modpack.manager")
local mod = TR_Manager:RegisterMod("Watch Out, Explosion!", 1)

local warnVar = Isaac.GetEntityVariantByName("WarningCircleFull")

function mod:BombInit(bomb)
    local warn = Isaac.Spawn(EntityType.ENTITY_EFFECT, warnVar, 0, bomb.Position, Vector.Zero, nil)
    warn.DepthOffset = -300
    warn:GetData().WOE = {}
    warn:GetData().WOE.Ref = EntityRef(bomb)
end

function mod:WarnUpdate(warn)
    if warn.State == 1 then return end
    local bombRef = warn:GetData().WOE.Ref
    local bomb = bombRef.Entity:ToBomb()
    if bomb:IsDead() then warn:Remove() warn.State = 1 end
    if bomb:GetSprite():GetAnimation() == "Defuse" then warn:Remove() warn.State = 1 end -- for FF's copper bombs
    warn.Position = bomb.Position
end

function mod:Enable()
    if not PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_SPIDER_MOD, true) then return end
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, mod.WarnUpdate, warnVar)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_INIT, mod.BombInit)
end
mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, mod.Enable, CollectibleType.COLLECTIBLE_SPIDER_MOD)
mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, mod.Enable)

function mod:Disable()
    if PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_SPIDER_MOD, true) then return end
    mod:RemoveCallback(ModCallbacks.MC_POST_EFFECT_RENDER, mod.WarnUpdate)
    mod:RemoveCallback(ModCallbacks.MC_POST_BOMB_INIT, mod.BombInit)
end
mod:AddCallback(ModCallbacks.MC_POST_TRIGGER_COLLECTIBLE_REMOVED, mod.Disable, CollectibleType.COLLECTIBLE_SPIDER_MOD)
