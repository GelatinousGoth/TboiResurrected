local TR_Manager = require("resurrected_modpack.manager")
local mod = TR_Manager:RegisterMod("Monstro Suckers", 1)


local monstroSuckers = {}
mod:AddCallback(ModCallbacks.MC_POST_NPC_INIT, function(_, npc)

    if npc.Type ~= EntityType.ENTITY_SUCKER then return end

    if npc.SpawnerEntity and npc.SpawnerEntity:IsBoss() and npc.SpawnerType == EntityType.ENTITY_MONSTRO2 then

        local ptrHash = GetPtrHash(npc.SpawnerEntity)

        if not monstroSuckers[ptrHash] then
            monstroSuckers[ptrHash] = 1
        else
            monstroSuckers[ptrHash] = (monstroSuckers[ptrHash] + 1)
        end
        if monstroSuckers[ptrHash] % 2 == 0 then
            npc:Morph(npc.Type, 2, 0, -1)
        else
            npc:Remove()
        end
    end

end)