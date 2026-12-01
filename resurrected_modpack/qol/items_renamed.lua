local TR_Manager = require("resurrected_modpack.manager")
 
local ModName = "Items Renamed"
local mod = TR_Manager:RegisterMod(ModName, 1)
local LockCallbackRecord = false

local itemConfig = Isaac.GetItemConfig()

local items
local trinkets
local cards
local pills

function mod:InitItemsRenamed()
    -- {itemId, 'name', 'desc'}
    items = {
        {CollectibleType.COLLECTIBLE_ISAACS_HEART, "Veyeral Heart", "Void Rains Upon It"},
        {CollectibleType.COLLECTIBLE_PYRO, "Arson", "99 Bombs"},
        {CollectibleType.COLLECTIBLE_HOT_BOMBS, "Flare Bombs", "Incendiary Blast +5 Bombs"},
        {CollectibleType.COLLECTIBLE_PSY_FLY, "Grey Matter", "Cerebral Discharge"},
		{CollectibleType.COLLECTIBLE_SMALL_ROCK, "Small Rock", "Dmg Up? I can't remember"},
		{CollectibleType.COLLECTIBLE_BRITTLE_BONES, "Vitamin Deficiency", "Brittle Bones..."},
		{CollectibleType.COLLECTIBLE_BROWN_NUGGET, "Seed Packet", "Protect Your Lawn!"},
		{CollectibleType.COLLECTIBLE_COMPASS, "Moral Compass", "Tell Right from Wrong"},
    }

    if FiendFolio then
        local ffItems = {
            {FiendFolio.ITEM.COLLECTIBLE.CHIRUMIRU, "Blue Milk", "HP + DMG Up, Perfect Freeze"},
            {FiendFolio.ITEM.COLLECTIBLE.COOL_SUNGLASSES, "Cool Shades", "Gold Rush"},
            {FiendFolio.ITEM.COLLECTIBLE.GLIZZY, "SPAM!", "Hunger Down"},
            {FiendFolio.ITEM.COLLECTIBLE.SMASH_TROPHY, "Fighter's Trophy", "It's The Winner!"},
            {FiendFolio.ITEM.COLLECTIBLE.AZURITE_SPINDOWN, "Spherical Dice", "-0.1"},
            {FiendFolio.ITEM.COLLECTIBLE.GOLDSHI_LUNCH, "Packed Lunch", "HP Up + Energy Up!"},
            {FiendFolio.ITEM.COLLECTIBLE.GRIDDLED_CORN, "Hellhound Kibble", "DMG Up + It's all burnt"},
			{FiendFolio.ITEM.COLLECTIBLE.RANDY_THE_SNAIL, "Immortal Snail", "Unstoppable force"},
			{FiendFolio.ITEM.COLLECTIBLE.GREG_THE_EGG, "Suprise Egg", "A Hutts hatching"},
			{FiendFolio.ITEM.COLLECTIBLE.SMALL_WOOD, "Wooden Plank", "Ouch, I've got a Splinter"},
			{FiendFolio.ITEM.COLLECTIBLE.SMALL_PIPE, "Loose Pipe", "Congratulations on the Pipe!"},
			{FiendFolio.ITEM.COLLECTIBLE.FENDS_MOP, "The Mop", "Clean Thy Enemy"},
			{FiendFolio.ITEM.COLLECTIBLE.EMOJI_GLASSES, "Emoji Glasses", "Web Hieroglyphs"},		
			{FiendFolio.ITEM.COLLECTIBLE.FUN_PIZZA, "Gummy Pizza Slice", "Chewy..."},		
			{FiendFolio.ITEM.COLLECTIBLE.PAGEANT_BOY_2, "Make-Believe Boy", "A Fall from Grace"},		
			{FiendFolio.ITEM.COLLECTIBLE.SIDEWAYS_ONION, "Inside-Out Onion", "Tears Up... Sideways"},		
			{FiendFolio.ITEM.COLLECTIBLE.FRIENDS_FIREBALL_FORMULA, "Fireball Formula", "Things are Heating Up!"},		
			{FiendFolio.ITEM.COLLECTIBLE.GRANDPAS_GATLING_GUN, "Gatling Gun", "Not So Mini Gun"},		
			{FiendFolio.ITEM.COLLECTIBLE.STORY_OF_UNDERTALE, "The Under Tale", "Written by W.G.D."},		
			{FiendFolio.ITEM.COLLECTIBLE.IMP_SODA_TRICKY_CHERRY, "UBER ENERGY", "A Refreshing blast of Power"},	
			{FiendFolio.ITEM.COLLECTIBLE.GKUNHOMDIMA, "Dwarf Planet", "G!kún||'hòmdímà"},
			{FiendFolio.ITEM.COLLECTIBLE.ONION_DISC, "Malformed Onion", "Tears Up, Trial Onions?"},
			{FiendFolio.ITEM.COLLECTIBLE.ANARCHISTS_EASY_BAKE, "Knock-Off Easy-Bake", "Summon Bombs, Kids Edition!"},
			{FiendFolio.ITEM.COLLECTIBLE.DEVILSKNIFE, "Devil's Knife", "The World Revolving"},
			{FiendFolio.ITEM.COLLECTIBLE.BOTTLE_CAP, "Bottle Cap", "Fiend a penny"},
			{FiendFolio.ITEM.COLLECTIBLE.KALU, "Trauma Dog", "Dog-Eat-Dog World"},		
			{FiendFolio.ITEM.COLLECTIBLE.KALUS_HEAD, "Man's Best Friend", "Horrifying Visage"},	
            {FiendFolio.ITEM.COLLECTIBLE.KALUS_TAIL, "Writhing Tail", "They Love Chasing It"},
            {FiendFolio.ITEM.COLLECTIBLE.KALUS_EYE, "All-Seeing Eye", "Tears Up, Seeing Ghosts"},
            {FiendFolio.ITEM.COLLECTIBLE.KALUS_WICKED_PAW, "Wicked Paw", "Malignant Converter"},
            {FiendFolio.ITEM.COLLECTIBLE.KALUS_HARVESTED_NOSE, "Snout of the Harvester", "Sniffing out Treasure!"},
            {FiendFolio.ITEM.COLLECTIBLE.KALUS_HEART, "Still-Beating Heart", "Power of Rot"},
			{FiendFolio.ITEM.COLLECTIBLE.OPHIUCHUS, "Serpens", "Snake Bearer"},
        }
        for _, itemInfo in ipairs(ffItems) do
            table.insert(items, itemInfo)
        end
    end

    if Epiphany then
        local epiphanyItems = {
            {Epiphany.Item.ZIP_BOMBS.ID, "Sequence Bombs", "Recursive blast +5 bombs"},
            {Epiphany.Item.PLASMA_BALL.ID, "Tesla Coil", "Conductive tears"},
			{Epiphany.Item.D5.ID, "D0", "Reroll trinkets"},
        }
        for _, itemInfo in ipairs(epiphanyItems) do
            table.insert(items, itemInfo)
        end
    end

    if REVEL then
        local reveltems = {
            --{REVEL.ITEM.ITEM_NAME, "Example name", "Example description"}
        }
        for _, itemInfo in ipairs(reveltems) do
            table.insert(items, itemInfo)
        end
    end

    if Retribution then
        local retItems = {
            {Retribution.Item.MELATONIN, "Xanax", "Out cold..."},
        }
        for _, itemInfo in ipairs(retItems) do
            table.insert(items, itemInfo)
        end
    end

    trinkets = {
        {TrinketType.TRINKET_NOSE_GOBLIN, "Mucus", "Nose Goblin"},
		{TrinketType.TRINKET_MOMS_PEARL, "Clam Pearl", "It Emanates Purity"},
		{TrinketType.TRINKET_MYSTERIOUS_PAPER, "Blank Paper", "???"},
		{TrinketType.TRINKET_BROKEN_ANKH, "Shattered Ankh", "Eternal Life?"},
		{TrinketType.TRINKET_BROKEN_PADLOCK, "Faulty Padlock", "Bombs Are Key"},
    }

    if FiendFolio then
        local ffTrinkets = {
            {FiendFolio.ITEM.TRINKET.ETERNAL_CAR_BATTERY, "Overcharged Battery", "Potentially Dangerous"},
            {FiendFolio.ITEM.TRINKET.SWALLOWED_M90, "Replica Gun", "Keep Away From Children"},
			{FiendFolio.ITEM.TRINKET.NOTABLE_ALBUM, "Notable Album", "The Bugs"},
			{FiendFolio.ITEM.TRINKET.TROLL_PENNY, "Troll Face", "U Mad Bro?"},
			{FiendFolio.ITEM.TRINKET.TATTY_CLEAT, "Cleats", "Shoe Spikes"},
			{FiendFolio.ITEM.TRINKET.DOG_PENNY, "Annoying Dog", "Doge Dollars"},
			{FiendFolio.ITEM.TRINKET.FACEBOOK_PENNY, "Lowercase f", "Wealth of Friends"},
			{FiendFolio.ITEM.TRINKET.BERRY_PENNY, "Wildberry", "Better Out than In"},
			{FiendFolio.ITEM.TRINKET.MAP_PENNY, "Cardboard Penny", "It's scribbled on..."},
			{FiendFolio.ITEM.TRINKET.DADS_LOST_PENNY, "Dad's Lost Coin 2", "I Forgot This..."},
			{FiendFolio.ITEM.TRINKET.KALUS_TONGUE, "Salivary Gland", "Ritual Feasting"},
			{FiendFolio.ITEM.TRINKET.KALUS_CLAW, "Dog Claw", "Needs to be Trimmed"},
			{FiendFolio.ITEM.TRINKET.REDHAND, "Red Hand", "Caught You!"},
			{FiendFolio.ITEM.TRINKET.JUSTICE_AXE, "Old Hammer", "Dusty..."},
			{FiendFolio.ITEM.TRINKET.STACK_OF_PENNY, "Stack of Pennies", "Wealth in numbers"},
			{FiendFolio.ITEM.TRINKET.SPADE_OF_CLUBS, "No. of Suits", "Bombs are, Key are; Bombs."},
			{FiendFolio.ITEM.TRINKET.SHARPSHOOTING_PENNY, "Illegal Penny", "Wealth of lawbreaking"},
        }
        for _, trinketInfo in ipairs(ffTrinkets) do
            table.insert(trinkets, trinketInfo)
        end
    end

    if Epiphany then
        local epiphanyTrinkets = {
            --{Epiphany.Trinket.TRINKET_NAME.ID, "Example name", "Example description"}
        }
        for _, trinketInfo in ipairs(epiphanyTrinkets) do
            table.insert(trinkets, trinketInfo)
        end
    end

    if REVEL then
        local revelTrinkets = {
            --{REVEL.ITEM.TRINKET_NAME, "Example name", "Example description"}
        }
        for _, trinketInfo in ipairs(revelTrinkets) do
            table.insert(trinkets, trinketInfo)
        end
    end

    if Retribution then
        local retTrinkets = {
            {Retribution.Trinket.SALT_LICK, "Raw Morsel", "Shot speed down"},
        }
        for _, trinketInfo in ipairs(retTrinkets) do
            table.insert(trinkets, trinketInfo)
        end
    end

    -- Cards

    cards = {
        {Card.CARD_QUEEN_OF_HEARTS, "Business Card", "The Pink Vice"},
		{Card.CARD_HUGE_GROWTH, "Vast Growth", "Become Immense!"},
    }

    if FiendFolio then
        local ffCards = {
		    {FiendFolio.ITEM.CARD.GLASS_AZURITE_SPINDOWN, "Glass Spherical Dice", "-0.1"},
		    {FiendFolio.ITEM.CARD.HORSE_PUSHPOP, "Glue Stick", "Sticky Situation"},
			{FiendFolio.ITEM.CARD.CARDJITSU_SOCCER, "Sports Card", "SOCCER"},
			{FiendFolio.ITEM.CARD.KING_OF_CLUBS, "Argine", "Queen Regina"},
			{FiendFolio.ITEM.CARD.KING_OF_DIAMONDS, "Gilded Card", "Mint Condition Foil"},
			{FiendFolio.ITEM.CARD.GROTTO_BEAST, "Flooped Creature", "Card Wars!"},
			{FiendFolio.ITEM.CARD.THIRTEEN_OF_STARS, "Jack Of All Trades", "Master Of None"},
			{FiendFolio.ITEM.CARD.YELLOW_CAR, "Expresso", "Caffeine Delivery"},
			{FiendFolio.ITEM.CARD.REVERSE_KING_OF_PENTACLES, "Stone Slab", "Press Q to Chisel"},
        }

        for _, cardInfo in ipairs(ffCards) do
            table.insert(cards, cardInfo)
        end
    end

    if Epiphany then
        local epiphanyCards = {
            --{Epiphany.Card.TRINKET_NAME.ID, "Example name", "Example description"}
        }
        for _, cardInfo in ipairs(epiphanyCards) do
            table.insert(cards, cardInfo)
        end
    end

    if REVEL then
        local revelCards = {
            --{REVEL.POCKETITEM.CARD_NAME, "Example name", "Example description"}
        }
        for _, cardInfo in ipairs(revelCards) do
            table.insert(cards, cardInfo)
        end
    end

    if Retribution then
        local retCards = {
            --{Retribution.Card.CARD_NAME, "Example name", "Example description"}
            --{Retribution.Rune.RUNE_NAME, "Example name", "Example description"}
        }
        for _, cardInfo in ipairs(retCards) do
            table.insert(cards, cardInfo)
        end
    end


    for _, cardInfo in ipairs(cards) do
        local cardConfig = itemConfig:GetCard(cardInfo[1])
        cardConfig.Name = cardInfo[2]
        cardConfig.Description = cardInfo[3]
    end

    -- Pills

    pills = {
        {PillEffect.PILLEFFECT_LARGER, "Eat Me!", "One Makes You Larger"},
		{PillEffect.PILLEFFECT_SMALLER, "Drink Me!", "One Makes You Small"},
    }

    if FiendFolio then
        local ffPills = {

        }

        for _, pillInfo in ipairs(ffPills) do
            table.insert(pills, pillInfo)
        end
    end

    if Epiphany then
        local epiphanyPills = {
            -- epiphany doesn't add any pills, remove this if you see fit
        }
        for _, pillInfo in ipairs(epiphanyPills) do
            table.insert(pills, pillInfo)
        end
    end

    if REVEL then
        local revelPills = {
            -- revelations doesn't add any pills, remove this if you see fit
        }
        for _, pillInfo in ipairs(revelPills) do
            table.insert(pills, pillInfo)
        end
    end

    if Retribution then
        local retPills = {
            --{Retribution.Pill.PILL_NAME, "Example name", "Example description"}
        }
        for _, pillInfo in ipairs(retPills) do
            table.insert(pills, pillInfo)
        end
    end

    for _, pillInfo in ipairs(pills) do
        local pillConfig = itemConfig:GetPillEffect(pillInfo[1])
        pillConfig.Name = pillInfo[2]
    end

    local game = Game()
    if EID then
    local pickup = EntityType.ENTITY_PICKUP
        -- Adds trinkets defined in trinkets
        for _, trinket in ipairs(trinkets) do
            local EIDdescription = EID:getDescriptionObj(pickup, PickupVariant.PICKUP_TRINKET, trinket[1], nil, false).Description
            EID:addTrinket(trinket[1], EIDdescription, trinket[2], "en_us")
        end

        -- Adds items defined in items
        for _, item in ipairs(items) do
            local EIDdescription = EID:getDescriptionObj(pickup, PickupVariant.PICKUP_COLLECTIBLE, item[1], nil, false).Description
            EID:addCollectible(item[1], EIDdescription, item[2], "en_us")
        end
        -- Adds cards defined in cards
        for _, card in ipairs(cards) do
            local EIDdescription = EID:getDescriptionObj(pickup, PickupVariant.PICKUP_TAROTCARD, card[1], nil, false).Description
            EID:addCard(card[1], EIDdescription, card[2], "en_us")
        end
    end

    if Encyclopedia then
        -- Adds trinkets defined in trinkets
        for _,trinket in ipairs(trinkets) do
            Encyclopedia.UpdateTrinket(trinket[1], {
                Name = trinket[2],
                Description = trinket[3],
            })
        end

        -- Adds items defined in items
        for _, item in ipairs(items) do
            Encyclopedia.UpdateItem(item[1], {
                Name = item[2],
                Description = item[3],
            })
        end
    end

    -- Handle displaying trinket names

    if #trinkets ~= 0 then
        local t_queueLastFrame
        local t_queueNow
        local function DisplayNewTrinketInfo(_, player)
            t_queueNow = player.QueuedItem.Item
            if (t_queueNow ~= nil) then
                for _, trinket in ipairs(trinkets) do
                    if (t_queueNow.ID == trinket[1] and t_queueNow:IsTrinket() and t_queueLastFrame == nil) then
                        game:GetHUD():ShowItemText(trinket[2], trinket[3])
                    end
                end
            end
            t_queueLastFrame = t_queueNow
        end
        mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, DisplayNewTrinketInfo, nil, ModName, LockCallbackRecord)
    end

    -- Handle displaying item names

    if #items ~= 0 then
        local i_queueLastFrame
        local i_queueNow
        local function DisplayNewCollectibleInfo(_, player)
            i_queueNow = player.QueuedItem.Item
            if (i_queueNow ~= nil) then
                for _, item in ipairs(items) do
                    if (i_queueNow.ID == item[1] and i_queueNow:IsCollectible() and i_queueLastFrame == nil) then
                        game:GetHUD():ShowItemText(item[2], item[3])
                    end
                end
            end
            i_queueLastFrame = i_queueNow
        end
        mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, DisplayNewCollectibleInfo, nil, ModName, LockCallbackRecord)
    end
end

mod:AddCallback(ModCallbacks.MC_POST_MODS_LOADED, mod.InitItemsRenamed)

-- Adds pills defined in pills
function mod:EIDPillNames()
    if not EID then return end
    local pillsEID = {}
    for _, pill in ipairs(pills) do
        local pillID = Game():GetItemPool():GetPillColor(pill[1])
        if pillID == -1 then goto continue end --not in the pill pool
        if pillID == 14 then goto continue end --in the golden pill pool
        local addPill = {
            {pillID, pill[1], pill[2]}
        }
        table.insert(pillsEID, addPill[1])
        ::continue::
    end

    for _, pill in ipairs(pillsEID) do
        local EIDdescription = EID:getDescriptionObj(5, PickupVariant.PICKUP_PILL, pill[1]).Description
        EID:addPill(pill[2], EIDdescription, pill[3], "en_us")
    end
end
mod:AddPriorityCallback(ModCallbacks.MC_POST_GAME_STARTED, CallbackPriority.LATE, mod.EIDPillNames)
