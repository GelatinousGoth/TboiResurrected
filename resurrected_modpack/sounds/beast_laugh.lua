local TR_Manager = require("resurrected_modpack.manager")
local mod = TR_Manager:RegisterMod("Beast Laughs", 1)

local sfx = SFXManager()
local BEASTLAUGH = Isaac.GetSoundIdByName("BeastLaugh")
local beastHasLaughed = 0

function mod:BeastLaughSound(npc)
	if npc.Type == 951 and npc.Variant == 100 and npc:GetSprite():IsPlaying("Laugh") and beastHasLaughed == 0 then
		sfx:Play(BEASTLAUGH, 1, 0, false, 1, 0)
		beastHasLaughed = 1
	end
	if npc.Type == 951 and npc.Variant == 100 and npc:GetSprite():IsPlaying("Idle") then
		beastHasLaughed = 0
	end
end

mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, mod.BeastLaughSound, 951)