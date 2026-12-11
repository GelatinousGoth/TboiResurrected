local TR_Manager = require("resurrected_modpack.manager")
local mod = TR_Manager:RegisterMod("Izzy Dances", 1)
local izVar = Isaac.GetEntityVariantByName("izzyisakoi")
local string = {[1] = Keyboard.KEY_I, [2] = Keyboard.KEY_Z, [3] = Keyboard.KEY_Z, [4] = Keyboard.KEY_Y}
local TIME_ON_SCREEN = 3.5 --seconds
mod.LetterStatus = 1

local function spawnIz()
    local room = Game():GetRoom()
    local topLeft = room:GetTopLeftPos()
    local spawnPos = Vector(topLeft.X + 80, room:GetBottomRightPos().Y - 42)
    Isaac.Spawn(EntityType.ENTITY_SHOPKEEPER, izVar, 0, spawnPos, Vector(0,0), nil)
    mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, mod.onNpcUpdate, EntityType.ENTITY_SHOPKEEPER)
end

function mod:CheckForTyping()
    if mod.LetterStatus == 5 then
        spawnIz()
        mod:RemoveCallback(ModCallbacks.MC_POST_UPDATE, mod.CheckForTyping)
    return end
    if Input.IsButtonTriggered(string[mod.LetterStatus], 0) then
        mod.LetterStatus = mod.LetterStatus + 1
    end
end

function mod:onNewRoom()
    mod.LetterStatus = 1
    local level = Game():GetLevel()
    if level:GetStage() ~= LevelStage.STAGE1_1 then return end
    if level:GetStartingRoomIndex() == level:GetCurrentRoomIndex() then
        mod:AddCallback(ModCallbacks.MC_POST_UPDATE, mod.CheckForTyping)
    else
        mod:RemoveCallback(ModCallbacks.MC_POST_UPDATE, mod.CheckForTyping)
    end
end
mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, mod.onNewRoom)

function mod:onNpcUpdate(npc)
    if npc.Variant ~= izVar then return end

    if not npc:GetSprite():IsPlaying("Idle") then
        npc:GetSprite():Play("Idle")
    end

    if npc.FrameCount > 30*TIME_ON_SCREEN then
        Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOF01, 0, npc.Position, Vector.Zero, nil)
        npc:Remove()
        mod:RemoveCallback(ModCallbacks.MC_NPC_UPDATE, mod.onNpcUpdate)
    end
end

