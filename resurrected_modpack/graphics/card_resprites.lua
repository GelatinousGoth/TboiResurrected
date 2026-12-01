local TR_Manager = require("resurrected_modpack.manager")

local mod = TR_Manager:RegisterMod("Card Resprite", 1)
mod.LockCallbackRecord = true

local itemConfig = Isaac.GetItemConfig()

local BusinessCardBack = Isaac.GetEntitySubTypeByName("BusinessCardBack")
local SportsCardBack = Isaac.GetEntitySubTypeByName("SportsCardBack")
local FloopedCreatureCardBack = Isaac.GetEntitySubTypeByName("FloopedCreatureCardBack")
local GoldCardBack = Isaac.GetEntitySubTypeByName("GoldCardBack")
local StoneSlabCardBack = Isaac.GetEntitySubTypeByName("StoneSlabCardBack")
local ExpressoCardBack = Isaac.GetEntitySubTypeByName("ExpressoCardBack")
local LuckyDuckBack = Isaac.GetEntitySubTypeByName("LuckyDuckCardBack")
local PushPopBack = Isaac.GetEntitySubTypeByName("PushPopCardBack")
local GlassD6Back = Isaac.GetEntitySubTypeByName("GlassD6")
local GlassD4Back = Isaac.GetEntitySubTypeByName("GlassD4")
local GlassD8Back = Isaac.GetEntitySubTypeByName("GlassD8")
local GlassD100Back = Isaac.GetEntitySubTypeByName("GlassD100")
local GlassD10Back = Isaac.GetEntitySubTypeByName("GlassD10")
local GlassD20Back = Isaac.GetEntitySubTypeByName("GlassD20")
local GlassD12Back = Isaac.GetEntitySubTypeByName("GlassD12")
local GlassSpindownBack = Isaac.GetEntitySubTypeByName("GlassSpindown")
local GlassAzuriteSpindownBack = Isaac.GetEntitySubTypeByName("GlassAzuriteSpindown")
local GlassD2Back = Isaac.GetEntitySubTypeByName("GlassD2")
local GlassD5Back = Isaac.GetEntitySubTypeByName("GlassD5")
local GlassD3Back = Isaac.GetEntitySubTypeByName("GlassD3")
local D10ShardBack = Isaac.GetEntitySubTypeByName("D10Shard")
local EternalShardBack = Isaac.GetEntitySubTypeByName("EternalShard")
local D8ShardBack = Isaac.GetEntitySubTypeByName("D8Shard")

---@type table<integer, string>
local cardFronts = {}
---@type table<integer, integer>
local cardBacks = {}

local animationNames = {} --Internal Use Only, do not edit

--wtf is this indentation
function mod:InitCardResprites()
    cardBacks[Card.CARD_QUEEN_OF_HEARTS] = BusinessCardBack

    if FiendFolio then
cardBacks[FiendFolio.ITEM.CARD.CARDJITSU_SOCCER] = SportsCardBack
cardBacks[FiendFolio.ITEM.CARD.GROTTO_BEAST] = FloopedCreatureCardBack
cardBacks[FiendFolio.ITEM.CARD.KING_OF_DIAMONDS] = GoldCardBack
cardBacks[FiendFolio.ITEM.CARD.REVERSE_KING_OF_PENTACLES] = StoneSlabCardBack
cardBacks[FiendFolio.ITEM.CARD.YELLOW_CAR] = ExpressoCardBack
cardBacks[FiendFolio.ITEM.CARD.LUCKY_DUCK] = LuckyDuckBack
cardBacks[FiendFolio.ITEM.CARD.HORSE_PUSHPOP] = PushPopBack
cardBacks[FiendFolio.ITEM.CARD.GLASS_D6] = GlassD6Back
cardBacks[FiendFolio.ITEM.CARD.GLASS_D4] = GlassD4Back
cardBacks[FiendFolio.ITEM.CARD.GLASS_D8] = GlassD8Back
cardBacks[FiendFolio.ITEM.CARD.GLASS_D100] = GlassD100Back
cardBacks[FiendFolio.ITEM.CARD.GLASS_D10] = GlassD10Back
cardBacks[FiendFolio.ITEM.CARD.GLASS_D20] = GlassD20Back
cardBacks[FiendFolio.ITEM.CARD.GLASS_D12] = GlassD12Back
cardBacks[FiendFolio.ITEM.CARD.GLASS_SPINDOWN] = GlassSpindownBack
cardBacks[FiendFolio.ITEM.CARD.GLASS_AZURITE_SPINDOWN] = GlassAzuriteSpindownBack
cardBacks[FiendFolio.ITEM.CARD.GLASS_D2] = GlassD2Back
cardBacks[FiendFolio.ITEM.CARD.GLASS_D5] = GlassD5Back
cardBacks[FiendFolio.ITEM.CARD.GLASS_D3] = GlassD3Back
cardBacks[FiendFolio.ITEM.CARD.D10_SHARD] = D10ShardBack
cardBacks[FiendFolio.ITEM.CARD.ETERNAL_SHARD] = EternalShardBack
cardBacks[FiendFolio.ITEM.CARD.D8_SHARD] = D8ShardBack

cardFronts[FiendFolio.ITEM.CARD.THREE_OF_HEARTS] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.THREE_OF_SPADES] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.THREE_OF_DIAMONDS] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.THREE_OF_CLUBS] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.MISPRINTED_JOKER] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.CARDJITSU_SOCCER] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.CARDJITSU_FLOORING_UPGRADE] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.THIRTEEN_OF_STARS] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.HORSE_PUSHPOP] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.KING_OF_DIAMONDS] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GROTTO_BEAST] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.KING_OF_CLUBS] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.REVERSE_KING_OF_PENTACLES] = "gfx/alt_fiend_folio_cards_2.png"
cardFronts[FiendFolio.ITEM.CARD.YELLOW_CAR] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.LUCKY_DUCK] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_D6] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_D4] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_D8] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_D100] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_D10] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_D20] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_D12] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_SPINDOWN] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_AZURITE_SPINDOWN] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_D2] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_D5] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.GLASS_D3] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.D10_SHARD] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.ETERNAL_SHARD] = "gfx/alt_fiend_folio_cards.png"
cardFronts[FiendFolio.ITEM.CARD.D8_SHARD] = "gfx/alt_fiend_folio_cards.png"
end

    for card, cardBack in pairs(cardBacks) do
        itemConfig:GetCard(card).PickupSubtype = cardBack
    end

    for card, cardFront in pairs(cardFronts) do
local cardConfig = itemConfig:GetCard(card)
        cardConfig.ModdedCardFront:ReplaceSpritesheet(0, cardFront, true)
animationNames[cardConfig.HudAnim] = card
    end
end

mod:AddCallback(ModCallbacks.MC_POST_MODS_LOADED, mod.InitCardResprites)

function mod:UpdateHeldSprite(player)
local heldSprite = player:GetHeldSprite()
local overlayAnimationData = heldSprite:GetOverlayAnimationData()

if overlayAnimationData then
local heldCard = animationNames[overlayAnimationData:GetName()]
if heldCard then -- Unfortunately the held card is not a moving animation hence there is no way to check if the animation is on it's first frame or not
heldSprite:ReplaceSpritesheet(0, cardFronts[heldCard], true)
end
end
end
mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, mod.UpdateHeldSprite)

mod.LockCallbackRecord = false