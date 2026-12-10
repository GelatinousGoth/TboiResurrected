local TR_Manager = require("resurrected_modpack.manager")
local mod = TR_Manager:RegisterMod("Touhou Hitbox", 1)

-- ============================================
-- CONFIG DEFAULTS
-- ============================================
-- Circular hurtboxes this big (sprite scale units; radius px = value * HURTBOX_SPRITE_RADIUS)
-- switch from the stretched sprite to the dashed-dot ring outline, same style as the
-- rectangular hurtboxes (stretching the 8px sprite on huge bosses is imprecise).
-- Default value; adjustable in MCM Appearance -> "Dashed Circle Size".
local CIRCLE_DASHED_THRESHOLD = 3.0

local DEFAULTS = {
    ActivationMode = 0,
    DetectionRange = 90,
    ActivationRange = 60,
    ToggleMode = true,
    ToggleKey = Keyboard.KEY_TAB,
    EnableGrazingSound = true,
    EnableDeathSound = true,
    EnableEnemyHurtbox = true,
    EnableLaserHurtbox = true,
    HideInvisibleHurtboxes = true,
    HurtboxOpacity = 70,
    HurtboxScale = 100,
    HurtboxColorR = 1.25,
    HurtboxColorG = 1,
    HurtboxColorB = 1,
    HurtboxDynamicHue = true,
    HurtboxGlow = false,
    HurtboxSolid = false,
    HurtboxFade = true,
    CircleDashedThreshold = CIRCLE_DASHED_THRESHOLD,
    EnableHazardDetection = false,
    BossRoomHazardMode = 0,
    Skin = 0,
    BossCircleVariant = 3,
    GrazingVolume = 80,
    DeathVolume = 80,
    HitboxColorR = 100,
    HitboxColorG = 100,
    HitboxColorB = 100,
    HitboxColorA = 55,
    HitboxScale = 100,
    GrazeZoneScale = 60,
    ShowGrazeZone = true,
    GrazeZoneOpacity = 60,
    ShowGrazeCounter = true,
    GrazeCounterAlwaysVisible = false,
    GrazeCounterScale = 100,
}

local cfg = {}
for k, v in pairs(DEFAULTS) do cfg[k] = v end

-- ============================================
-- CONSTANTS
-- ============================================
local MOD_NAME = "Touhou Hitbox"
-- Version shown on the MCM "Info" page. The <version> tag in metadata.xml is bumped
-- automatically by the workshop upload tool, so this is the string edited by hand.
local MOD_VERSION = "1.7"

-- Mod Config Menu compatibility: Impure MCM v2+ exposes global `MCM`, while the
-- Chinese MCM fork and Pure MCM expose only `ModConfigMenu`. Prefer `MCM` if set.
if not MCM then
    MCM = ModConfigMenu
end

-- Sprite assets (paths are relative to resources/)
local SPRITE_HITBOX = "gfx/spidermod_hitbox/hitbox.anm2"
local SPRITE_HITBOX_PNG = "gfx/spidermod_hitbox/hitbox.png"
--local SPRITE_GRAZE_ZONE = "gfx/spidermod_hitbox/graze_zone.anm2"
--local SPRITE_GRAZE_ZONE_PNG = "gfx/spidermod_hitbox/graze_zone.png"
local SPRITE_HURTBOX = "gfx/spidermod_hitbox/hurtbox.anm2"
local SPRITE_HURTBOX_PNG = "gfx/spidermod_hitbox/hurtbox.png"
--local SPRITE_GRAZE_PARTICLE = "gfx/spidermod_hitbox/graze_points.png"

-- Activation modes (cfg.ActivationMode); mode 1 (Always) needs no branch
local ACTIVATION_IN_RANGE = 0
local ACTIVATION_PROXIMITY = 2
local ACTIVATION_BUTTON = 3

-- Skins (cfg.Skin): 0 Default, 1 Double, 2 Boss Circle, 3 Deltarune SOUL
-- NOTE: Lua limits the main chunk of a script to 200 locals ("too many local variables
-- (limit is 200)" = the whole mod fails to load and NOTHING renders). Keep single-use
-- constants INSIDE their function instead of declaring them here.
local SKIN_DELTARUNE_SOUL = 3

-- Hardcoded fallback for the "Hide Invisible" setting: entity types whose hurtbox is never
-- drawn while cfg.HideInvisibleHurtboxes is ON, whatever their render alpha says. Empty on
-- purpose - the fade-aware IsEntityInvisible() check is preferred. If the in-game test shows
-- that Nulls' fade cannot be read through Color/Visible, add [EntityType.ENTITY_NULLS or 252]
-- = true here (see bugfixes.txt).
local HARD_HIDDEN_INVISIBLE_TYPES = {}

-- Tainted Lazarus's two forms: the controlled one and the invincible Birthright clone.
local LAZ_PLAYER_TYPES = {
    [PlayerType.PLAYER_LAZARUS_B or 29] = true,
    [PlayerType.PLAYER_LAZARUS2_B or 38] = true,
}

-- Defensive wrapper: some save formats (and some MCM forks) can leave cfg.ToggleKey
-- as nil even after LoadConfig. Passing nil to Input.IsButtonPressed crashes certain
-- mods that wrap it (e.g. eid_bagofcrafting_search). Treat nil as "not pressed".
-- Also try alternative player indices because some keys are only registered against
-- specific players; falling back to -1 (any player) catches the case where the local
-- player index does not match the polled index.
local function IsToggleKeyPressed(keyCode)
    if keyCode == nil then return false end
    local result = Input.IsButtonPressed(keyCode, 0)
    if result then return true end
    local any = Input.IsButtonPressed(keyCode, -1)
    if any then return true end
    return false
end

-- Update throttling (frames)
local DETECTION_THROTTLE = 2
local GRAZE_COOLDOWN = 15

-- Sprite dimensions (px)
local HITBOX_SPRITE_SIZE = 10
local GRAZE_ZONE_SIZE = 64
local HURTBOX_SPRITE_RADIUS = 8

-- Canonical sprite sizes (px). Each skin's source PNG is normalized to one of these
-- at load time via Sprite.Scale, so the downstream render math keeps using these values
-- as if the sprite were authored at this size. HITBOX = player hitbox, GRAZE = graze zone.
local SPRITE_CANONICAL_HITBOX = HITBOX_SPRITE_SIZE
local SPRITE_CANONICAL_GRAZE = GRAZE_ZONE_SIZE

-- Hitbox / graze zone visual tuning
local HITBOX_BASE_SCALE = 1.5
local GRAZE_SIZE_POWER = 0.7
local HITBOX_ROT_SPEED = 2
local GRAZE_ROT_SPEED = 1.5

-- Hurtbox geometry and color
local HURTBOX_SIZE_DIVISOR = 12
local MIN_HURTBOX_SIZE = 0.15
local DEFAULT_ENTITY_SIZE = 20
local DEFAULT_EFFECT_RADIUS = 20
-- Creep hurtboxes use the real damage radius (MaxRadius) but the puddle sprite is
-- drawn slightly larger than its actual collision area, so scale it down a bit.
local CREEP_HURTBOX_SCALE = 0.9
local MIN_COLLISION_HALF = 5
local HURTBOX_NONUNIFORM_THRESHOLD = 0.05
local HURTBOX_FADE_IN_SPEED = 0.15
local HURTBOX_FADE_OUT_SPEED = 0.1
local OPACITY_FADE_SPEED = 0.06
local OPACITY_EPSILON = 0.01
local LENGTH_EPSILON_SQ = 0.001
local GLOW_COLOR_MULT = 1.8
local GLOW_ALPHA_MULT = 1.5
local SOLID_COLOR_BOOST = 1.4
local HURTBOX_SHADOW_ALPHA = 0.5
local HURTBOX_FILL_ALPHA = 0.6
local HURTBOX_SHADOW_SCALE = 1.15
local HURTBOX_SOLID_SCALE = 1.05
-- Hurtbox hue (only used by GetHurtboxColors; the per-enemy HUE_* factors live inside
-- GetEnemyHue - the main chunk of this file is close to Lua's 200-locals-per-function
-- limit, so function-private constants stay inside their function).
local HUE_SATURATION = 0.3
local HUE_LIGHTNESS = 0.85

-- Laser / Brimstone hurtbox geometry
-- NOTE: the BRIM_* values below were tuned visually and should not be changed.
local LASER_DETECT_FALLBACK_LENGTH = 200
local LASER_RENDER_FALLBACK_LENGTH = 500
local MIN_LASER_BEAM_LENGTH = 5
local MIN_LASER_HURT_RADIUS = 2
local DOT_SPACING_BRIM = 8
local DOT_SPACING_LASER = 10
local MIN_DOT_SIZE = 0.15
local MAX_DOT_SIZE = 0.5
local DOT_WIDTH_RATIO = 0.4
local BRIM_RADIUS_DIVISOR = 8
local BRIM_RADIUS_MULT = 1.3
local BRIM_RADIUS_FACTOR = 0.6
local BRIM_PERSPECTIVE_FACTOR = 1.65  -- Y-offset factor for horizontal brimstone (perspective correction)
local BRIM_ANGLE_BREAK_DEGREES = 179

-- Dogma phase 2 variant
local DOGMA_PHASE2_VARIANT = 2

-- HUD
-- Screen positions are relative to the game's render resolution (Isaac.GetScreenWidth /
-- GetScreenHeight), which can be 480x270 at base or any custom/extended window size. That
-- keeps the graze counter below the HUD timer and the MCM preview on the right regardless
-- of the resolution instead of hardcoding for 480x270.
local GRAZE_COUNTER_Y_RATIO = 50 / 270      -- below the top-center HUD timer (~50px @ 270)
local GRAZE_COUNTER_ALPHA = 0.7
local MCM_PREVIEW_TOP_RATIO = 120 / 270     -- ~120px @ 270
local MCM_PREVIEW_RIGHT_MARGIN = 80         -- px from the right edge
local MCM_PREVIEW_TEXT_GAP = 18             -- px above the preview center
local MCM_PREVIEW_HURTBOX_GAP = 30         -- px below the player-hitbox preview

-- Grid search
local GRID_CELL_SIZE = 40

-- Grid hazard hurtbox radius (world units / 12, same scale as entity hurtboxes).
-- Per type so each hazard matches its real hitbox (red poop / spikes cover the tile).
local GRID_HURTBOX_SIZE = {
    [GridEntityType.GRID_SPIKES] = 1.15,
    [GridEntityType.GRID_SPIKES_ONOFF] = 1.15,
    [GridEntityType.GRID_ROCK_SPIKED] = 1.05,
    [GridEntityType.GRID_POOP] = 1.7,
    [GridEntityType.GRID_TNT] = 0.9,
    [GridEntityType.GRID_ROCK_BOMB] = 0.9,
}

-- Grid hazards all render with this fixed neutral hue.
local GRID_HUE = 0.5

-- Fires moving faster than this are enemy cast (they always show as attacks)
local FIRE_SPEED_EPSILON = 1.5

-- ============================================
-- STATE
-- ============================================
local grazeCounter = 0
local buttonPressed = false
local hitboxActive = true
local isGameStarted = false
local mcmLoaded = false

local hitboxAngle = 0
local grazeAngle = 0
local playerOpacities = {}
local hurtboxOpacities = {}
local grazeCooldowns = {}
local hurtboxPositions = {}
local prevToggleKey = false

-- Deltarune SOUL graze-box flash: [playerIndex] = frame of that player's last graze, so the
-- box only renders while GRAZE_FLASH_FRAMES (declared in RenderPlayerGrazeZone) have not
-- elapsed. One table instead of two locals: chunk local budget, see the CONSTANTS note.
local grazeFlash = {}

-- Cached dangerous-entity detection, refreshed every DETECTION_THROTTLE frames.
-- dangerCache[i] = array of { entity = <Entity>, dist = <number> } for player i.
local dangerCache = {}
local dangerCacheFrame = -999
-- Hazardous grid hazards within DetectionRange, computed together with dangerCache so the
-- render/opacity passes never rescan the grid per frame (only when Hazard Detect is ON).
-- hazardGridCache[i] = array of { Grid = <GridEntity>, Dist = <number> } for player i.
local hazardGridCache = {}

local dogmaPhase2Frame = -1
local dogmaPhase2Active = false

--local sndGrazing = Isaac.GetSoundIdByName("TouhouGrazing")
--local sndDeath = Isaac.GetSoundIdByName("TouhouDeath")

local cachedHitboxSprite
--local cachedGrazeSprite
local cachedHurtboxSprite

-- Per-skin sprite caches. Hitbox is keyed by skin (4 entries). Graze is keyed by
-- (skin * 10 + subKey) because the Boss Circle skin has 5 visual variants. Sprites are
-- created on demand in GetHitboxSpriteForSkin / GetGrazeSpriteForSkin and reused.
local cachedHitboxSkins = {}
--local cachedGrazeSkins = {}

-- Per-skin asset table. Each entry has the .anm2/.png path and the PNG's native size
-- (used to pre-scale the sprite to the canonical size so the rest of the render math
-- does not need to know the original dimensions).
--   Skin 0 (Default): uses the base SPRITE_HITBOX / SPRITE_GRAZE_ZONE; no entry needed.
--   Skin 1 (Double):  reuses the Default graze sprite twice; no entry needed.
--   Skin 2 (Boss Circle): graze has 5 sub-variants (0..4) keyed by cfg.BossCircleVariant.
--   Skin 3 (Deltarune SOUL): hitbox + graze, both static (no rotation).
local SKIN_SPRITES = {
    [2] = {
        graze = {
            [0] = { anm2 = "gfx/spidermod_hitbox/graze_boss_circle.anm2", png = "gfx/spidermod_hitbox/graze_boss_circle.png",
                    nativeW = 73, nativeH = 73 },
            [1] = { anm2 = "gfx/spidermod_hitbox/graze_boss_circle_variant_blueish.anm2",
                    png = "gfx/spidermod_hitbox/graze_boss_circle_variant_blueish.png", nativeW = 71, nativeH = 71 },
            [2] = { anm2 = "gfx/spidermod_hitbox/graze_boss_circle_variant_chain.anm2",
                    png = "gfx/spidermod_hitbox/graze_boss_circle_variant_chain.png", nativeW = 69, nativeH = 69 },
            [3] = { anm2 = "gfx/spidermod_hitbox/graze_boss_circle_variant_ghost.anm2",
                    png = "gfx/spidermod_hitbox/graze_boss_circle_variant_ghost.png", nativeW = 71, nativeH = 71 },
            [4] = { anm2 = "gfx/spidermod_hitbox/graze_boss_circle_variant_red.anm2",
                    png = "gfx/spidermod_hitbox/graze_boss_circle_variant_red.png", nativeW = 73, nativeH = 73 },
        },
    },
    [3] = {
        hitbox = { anm2 = "gfx/spidermod_hitbox/hitbox_soul.anm2", png = "gfx/spidermod_hitbox/hitbox_soul.png", nativeW = 20, nativeH = 20 },
        graze = { anm2 = "gfx/spidermod_hitbox/graze_soul.anm2", png = "gfx/spidermod_hitbox/graze_soul.png", nativeW = 50, nativeH = 50 },
    },
}

-- Fireplaces once cast by an enemy keep their hurtbox even after the spawner dies or
-- the fire stops moving (Flaming Fatty, Fire Worm). keyed by GetEntityKey().
local enemyCastFireKeys = {}
-- Measured movement direction of attack waves (crackwaves/shockwaves) whose Velocity
-- field is cleared by the game; used to draw their swept line. keyed by GetEntityKey().
local waveMotionCache = {}
-- Real crack-wave lifetime measurement. The C++ hardcodes the tremor's travel time,
-- so it is measured per instance: spawn frame -> death frame, kept as a rolling average
-- in `waveLifeFrames` so the drawn crack grows at the true speed.
local waveSeenFrame = {}
local waveLifespans = {}

-- Rock-wave (crackwave/tremor) tuning. The API exposes no length/speed field (all of
-- them log 0; the growth is C++-hardcoded), so geometry and timing come from real data:
-- the crack always runs to the room wall along Rotation, timing = measured per-instance
-- lifetime.
local WAVE_ROCK_HALF_WIDTH = 4
-- Fallback for the crack travel time used BEFORE the first measurement.
local WAVE_ROCK_TRAVEL_FRAMES = 18
-- Safety cap so a lingering floor-crack decal can never inflate the measured duration.
local WAVE_ROCK_LIFETIME_MAX = 90
-- Minimum length the crack always travels, even if Isaac stands right at the boss.
local WAVE_ROCK_MIN_TRAVEL = 60
local waveLifeFrames = WAVE_ROCK_TRAVEL_FRAMES

-- ============================================
-- SAVE / LOAD
-- ============================================
--[[local function SaveConfig()
    local data = ""
    for k, v in pairs(cfg) do
        if type(v) == "boolean" then
            data = data .. k .. "=" .. (v and "1" or "0") .. ";"
        elseif type(v) == "number" then
            data = data .. k .. "=" .. tostring(v) .. ";"
        end
    end
    data = data .. "GRAZE=" .. tostring(grazeCounter) .. ";"
    mod:SaveData(data)
end

local function LoadConfig()
    if mod:HasData() then
        local raw = mod:LoadData()
        if raw and raw ~= "" then
            for key, value in string.gmatch(raw, "([%w_]+)=([^;]+);") do
                if key == "GRAZE" then
                    grazeCounter = tonumber(value) or 0
                elseif cfg[key] ~= nil then
                    if type(cfg[key]) == "boolean" then
                        cfg[key] = (value == "1")
                    elseif type(cfg[key]) == "number" then
                        cfg[key] = tonumber(value) or cfg[key]
                    end
                end
            end
        end
    end
    -- Defensive: if a corrupted save or MCM fork leaves ToggleKey as nil, restore
    -- the default so Input.IsButtonPressed never receives a nil argument.
    if cfg.ToggleKey == nil then
        cfg.ToggleKey = DEFAULTS.ToggleKey
    end
end]]--

-- ============================================
-- SPRITES
-- ============================================
local function CreateSprite(anm2, png)
    local sprite = Sprite()
    sprite:Load(anm2, true)
    sprite:ReplaceSpritesheet(0, png)
    sprite:LoadGraphics()
    sprite:Play("idle", true)
    return sprite
end

-- Load a sprite from a per-skin spec and pre-scale it so it renders at the canonical
-- size regardless of the source PNG dimensions. Returns nil if the assets are missing
-- or the load fails (caller must handle the fallback).
local function LoadNormalizedSprite(spec, canonSize)
    local sprite = Sprite()
    local ok = pcall(function()
        sprite:Load(spec.anm2, true)
        sprite:ReplaceSpritesheet(0, spec.png)
        sprite:LoadGraphics()
        sprite:Play("idle", true)
    end)
    if not ok or spec.nativeW <= 0 or spec.nativeH <= 0 then return nil end
    sprite.Scale = Vector(canonSize / spec.nativeW, canonSize / spec.nativeH)
    return sprite
end

local function GetHitboxSprite()
    if cachedHitboxSprite == nil then
        cachedHitboxSprite = CreateSprite(SPRITE_HITBOX, SPRITE_HITBOX_PNG)
    end
    return cachedHitboxSprite
end

--[[local function GetGrazeSprite()
    if cachedGrazeSprite == nil then
        cachedGrazeSprite = CreateSprite(SPRITE_GRAZE_ZONE, SPRITE_GRAZE_ZONE_PNG)
    end
    return cachedGrazeSprite
end]]--

-- Per-skin hitbox. Returns a normalized entry { sprite, normX, normY } so the renderer
-- can compensate for the source PNG's native size (the render math still works in
-- canonical coordinates). Falls back to the Default skin if the asset is missing.
--   normX/Y = canonSize / nativeSize. Multiplying the visual scale by these factors
--   makes the sprite render at the same physical size regardless of native dimensions.
local function GetHitboxSpriteForSkin(skin)
    if cachedHitboxSkins[skin] ~= nil then return cachedHitboxSkins[skin] end
    local entry
    if skin == 3 then
        local spec = SKIN_SPRITES[3].hitbox
        local sprite = LoadNormalizedSprite(spec, SPRITE_CANONICAL_HITBOX)
        if sprite then
            entry = {
                sprite = sprite,
                normX = SPRITE_CANONICAL_HITBOX / spec.nativeW,
                normY = SPRITE_CANONICAL_HITBOX / spec.nativeH,
            }
        end
    end
    if entry == nil then
        local fallback = GetHitboxSprite()
        entry = { sprite = fallback, normX = 1, normY = 1 }
    end
    cachedHitboxSkins[skin] = entry
    return entry
end

-- Per-skin graze. skin 1 (Double) reuses Default. skin 2 (Boss Circle) uses the
-- sub-variant selected by cfg.BossCircleVariant. All entries are normalized to
-- SPRITE_CANONICAL_GRAZE at load time.
--[[local function GetGrazeSpriteForSkin(skin)
    local subKey = 0
    if skin == 2 then subKey = cfg.BossCircleVariant end
    local cacheKey = skin * 10 + subKey
    if cachedGrazeSkins[cacheKey] ~= nil then return cachedGrazeSkins[cacheKey] end
    local entry
    if skin == 2 then
        local spec = SKIN_SPRITES[2].graze[subKey]
        if spec then
            local sprite = LoadNormalizedSprite(spec, SPRITE_CANONICAL_GRAZE)
            if sprite then
                entry = {
                    sprite = sprite,
                    normX = SPRITE_CANONICAL_GRAZE / spec.nativeW,
                    normY = SPRITE_CANONICAL_GRAZE / spec.nativeH,
                }
            end
        end
    elseif skin == 3 then
        local spec = SKIN_SPRITES[3].graze
        if spec then
            local sprite = LoadNormalizedSprite(spec, SPRITE_CANONICAL_GRAZE)
            if sprite then
                entry = {
                    sprite = sprite,
                    normX = SPRITE_CANONICAL_GRAZE / spec.nativeW,
                    normY = SPRITE_CANONICAL_GRAZE / spec.nativeH,
                }
            end
        end
    end
    if entry == nil then
        local fallback = GetGrazeSprite()
        entry = { sprite = fallback, normX = 1, normY = 1 }
    end
    cachedGrazeSkins[cacheKey] = entry
    return entry
end]]--

local function GetHurtboxSprite()
    if cachedHurtboxSprite == nil then
        cachedHurtboxSprite = CreateSprite(SPRITE_HURTBOX, SPRITE_HURTBOX_PNG)
    end
    return cachedHurtboxSprite
end

local function RenderSpriteAt(sprite, position, scale, color, rotation)
    sprite.Scale = scale
    sprite.Color = color
    sprite.Rotation = rotation
    sprite:Render(position, Vector.Zero, Vector.Zero)
end

-- ============================================
-- ENTITY DETECTION
-- ============================================
local function IsDogmaPhase2Active()
    local frame = Game():GetFrameCount()
    if frame ~= dogmaPhase2Frame then
        dogmaPhase2Frame = frame
        dogmaPhase2Active = false
        for _, entity in ipairs(Isaac.GetRoomEntities()) do
            if entity.Type == EntityType.ENTITY_DOGMA and entity.Variant == DOGMA_PHASE2_VARIANT then
                dogmaPhase2Active = true
                break
            end
        end
    end
    return dogmaPhase2Active
end

local function IsDangerousEntity(entity, dogmaPhase2)
    local eType = entity.Type
    if eType == EntityType.ENTITY_MOTHERS_SHADOW then
        return true
    end
    -- Dark Esau / Darker Esau (Tainted Jacob's ally, 866.0): entities2.xml gives both
    -- collisionDamage=1, but they never showed a hurtbox because the friendly / non-active
    -- filters below drop them. Force them in BEFORE those filters, same as Mother's Shadow.
    -- Variant 1 is "Dark Esau's Pit" (collisionDamage=0), it stays hidden.
    -- Declared here instead of the CONSTANTS block because of the 200-locals chunk limit.
    local ENTITY_DARK_ESAU = EntityType.ENTITY_DARK_ESAU or 866
    if eType == ENTITY_DARK_ESAU then
        return entity.Variant == 0 and not entity:IsDead()
    end
    if entity:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) then return false end
    if entity:HasEntityFlags(EntityFlag.FLAG_BOSSDEATH_TRIGGERED) then return false end
    if eType == EntityType.ENTITY_PROJECTILE then
        -- Bullets that cannot damage the player (CANT_HIT_PLAYER) include every friendly
        -- shot the player creates (e.g. the green floating gas cloud). They must not show
        -- a hurtbox: a projectile is only a hazard if it can actually hit the player.
        -- (This matches the intended logic in Isaac_Hitbox_Reference.md / DetectProjectileHurtbox.)
        local projectile = entity:ToProjectile()
        if projectile and projectile:HasProjectileFlags(ProjectileFlags.CANT_HIT_PLAYER) then
            return false
        end
        return true
    end
    if eType == EntityType.ENTITY_BOMB then
        local spawner = entity.SpawnerEntity
        if spawner and (spawner:ToPlayer() or spawner:ToFamiliar()) then return false end
        return true
    end
    --[[if eType == EntityType.ENTITY_LASER then
        local laser = entity:ToLaser()
        if laser then
            if laser:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) then return false end
            local spawner = laser.SpawnerEntity
            if spawner and (spawner:ToPlayer() or spawner:ToFamiliar()) then return false end
        end
        return true
    end]]--
    if eType == EntityType.ENTITY_DOGMA then
        local variant = entity.Variant
        if variant == DOGMA_PHASE2_VARIANT then return true end
        if variant <= 1 then return not dogmaPhase2 end
        return false
    end
    if entity:IsDead() then return false end
    if entity.EntityCollisionClass == EntityCollisionClass.ENTCOLL_NONE then return false end
    if not entity:IsActiveEnemy(true) then return false end
    return entity.CollisionDamage > 0
end

-- True when the entity is not rendered right now (render alpha ~0 or visibility flag off).
-- Read at render time so it tracks the game's own fade instead of a static entity property;
-- this is what keeps a hurtbox from revealing an enemy that is invisible at the moment
-- (Nulls 252.0 fading in and out in curse rooms - their anm2 has no alpha animation, so the
-- fade is done by the engine and only readable through Color / Visible).
-- Used only behind cfg.HideInvisibleHurtboxes, see RenderEnemyHurtboxes.
local function IsEntityInvisible(entity)
    -- "Not rendered right now" threshold. Declared here because of the 200-locals chunk
    -- limit (see the CONSTANTS note); used only by this function.
    local INVISIBLE_ALPHA = 0.1

    -- entity.Visible is the flag other mods use to tell a rendered enemy from a hidden one
    -- (e.g. "off-screen indicators" gates bosses on entity.Visible == true), so it is the
    -- reliable half of this check.
    if entity.Visible == false then return true end
    local color = entity.Color
    if color and color.A <= INVISIBLE_ALPHA then return true end
    local sprite = entity:GetSprite()
    if sprite then
        local spriteColor = sprite.Color
        if spriteColor and spriteColor.A <= INVISIBLE_ALPHA then return true end
    end
    return false
end

local HAZARD_GRID_TYPES = {
    [GridEntityType.GRID_ROCK_BOMB] = true,
    [GridEntityType.GRID_SPIKES] = true,
    [GridEntityType.GRID_SPIKES_ONOFF] = true,
    [GridEntityType.GRID_TNT] = true,
    [GridEntityType.GRID_ROCK_SPIKED] = true,
    [GridEntityType.GRID_POOP] = true, -- only the red poop variant is kept (see IsGridHazard)
}

local function IsGridDestroyed(grid)
    -- A grid past its life (state >= 1000: "grown out" / burnt out placeholder) or still
    -- playing its destruction animation is no longer a hazard.
    if grid.State and grid.State >= 1000 then return true end
    local spr = grid:GetSprite()
    if not spr then return false end
    local anim = spr:GetAnimation() or ""
    return anim:find("opped", 1, true)
        or anim:find("Poof", 1, true)
        or anim:find("Death", 1, true)
        or anim:find("Dead", 1, true)
        or anim:find("Crush", 1, true)
        or anim:find("Explode", 1, true)
        or anim:find("Destroy", 1, true)
        or anim:find("Burn", 1, true)
        or anim:find("Burnt", 1, true)
        or anim:find("Blown", 1, true)
        or anim:find("Gone", 1, true)
        or anim:find("sappear", 1, true)
end

local function IsGridHazard(grid)
    local gridType = grid:GetType()
    if not HAZARD_GRID_TYPES[gridType] then return false end
    if gridType == GridEntityType.GRID_POOP then
        -- Only the red poop variant hurts; normal poop does not. Destroyed/regrowing red
        -- poop stops damaging the moment it is gone.
        if grid:GetVariant() ~= 1 then return false end
        return not IsGridDestroyed(grid)
    end
    if gridType == GridEntityType.GRID_TNT then
        -- An exploded TNT remains as a charred barrel that no longer damages.
        -- Observed in Repentance+: destroyed TNT keeps state 4 (< 1000, so the generic
        -- state check misses it) with anim "Blown".
        if grid.State and grid.State >= 4 then return false end
        return not IsGridDestroyed(grid)
    end
    if gridType == GridEntityType.GRID_SPIKES_ONOFF then
        -- State 0 = spikes up (dangerous); once stepped they retract (State != 0)
        -- and stop hurting until the room resets.
        return grid.State == 0
    end
    return true
end

-- Enemy ranged attacks implemented as EntityEffect that behave like projectiles/lasers:
-- fire waves and shockwaves travel across the room, so they are ALWAYS shown, just like
-- lasers, regardless of the "Hazard Detect" toggle.
local WAVE_ATTACK_VARIANTS = {
    [EffectVariant.FIRE_JET] = true,
    [EffectVariant.FIRE_WAVE] = true,
    [EffectVariant.SHOCKWAVE] = true,
    [EffectVariant.SHOCKWAVE_DIRECTIONAL] = true,
    [EffectVariant.SHOCKWAVE_RANDOM] = true,
    [EffectVariant.CRACKWAVE] = true,
    [EffectVariant.BIG_CRACKWAVE] = true,
    [EffectVariant.MOTHER_SHOCKWAVE] = true,
}

-- Subset of the wave attacks that are ground "rock waves" (shock/crack). The game can
-- clear the Velocity of these once they are launched, so a direction remembered while
-- they were still moving is used to draw the swept line. Fire waves/jets keep the
-- classic dot instead (their hurtboxes were already correct).
local ROCK_WAVE_VARIANTS = {
    [EffectVariant.SHOCKWAVE] = true,
    [EffectVariant.SHOCKWAVE_DIRECTIONAL] = true,
    [EffectVariant.SHOCKWAVE_RANDOM] = true,
    [EffectVariant.CRACKWAVE] = true,
    [EffectVariant.BIG_CRACKWAVE] = true,
    [EffectVariant.MOTHER_SHOCKWAVE] = true,
}

-- Environmental hazards that damage while walked through (gated by the Hazard Detect
-- toggle): damaging creep plus lingering poison gas (SMOKE_CLOUD reports cd=3.5 in
-- entities2.xml). Damaging creep can report CollisionDamage 0 (green), so being in this
-- table is what matters, not cd. Black/white creep only slow the player (no damage), so
-- they are NOT in this list and never show.
--[[local CREEP_HAZARD_VARIANTS = {
    [EffectVariant.CREEP_RED] = true,
    [EffectVariant.CREEP_GREEN] = true,
    [EffectVariant.CREEP_YELLOW] = true,
    [EffectVariant.CREEP_STATIC] = true,
    [EffectVariant.CREEP_LIQUID_POOP] = true,
    [EffectVariant.SMOKE_CLOUD] = true, -- poison gas
}]]--

-- Routing super-set: EVERY floor creep / lingering gas (enemy, player and non-damaging
-- variants) is an environmental hazard, never a "plain attack". The boss-room catch-all in
-- IsAttackEffectEntity force-shows ANY collision-damaging effect, so without this gate the
-- player's own creep pools (PLAYER_CREEP_*, cd>0 per entities2.xml) and enemy gas would
-- leak hurtboxes into boss rooms with Hazard Detect OFF. Channel them here FIRST so they
-- can only ever render through IsHazardousEntity (which excludes player/friendly ones).
--[[local CREEP_OR_GAS_VARIANTS = {}
for variant in pairs(CREEP_HAZARD_VARIANTS) do
    CREEP_OR_GAS_VARIANTS[variant] = true
end
for _, variant in ipairs({
    EffectVariant.CREEP_WHITE,
    EffectVariant.CREEP_BLACK,
    EffectVariant.CREEP_BROWN,
    EffectVariant.CREEP_SLIPPERY_BROWN,
    EffectVariant.CREEP_SLIPPERY_BROWN_GROWING,
    EffectVariant.BROWN_CLOUD,
    EffectVariant.PLAYER_CREEP_LEMON_MISHAP,
    EffectVariant.PLAYER_CREEP_HOLYWATER,
    EffectVariant.PLAYER_CREEP_WHITE,
    EffectVariant.PLAYER_CREEP_BLACK,
    EffectVariant.PLAYER_CREEP_RED,
    EffectVariant.PLAYER_CREEP_GREEN,
    EffectVariant.PLAYER_CREEP_HOLYWATER_TRAIL,
    EffectVariant.PLAYER_CREEP_LEMON_PARTY,
    EffectVariant.PLAYER_CREEP_PUDDLE_MILK,
    EffectVariant.PLAYER_CREEP_BLACKPOWDER,
    EffectVariant.PLAYER_CREEP_YELLOW,
}) do
    CREEP_OR_GAS_VARIANTS[variant] = true
end]]--

-- A burning fire keeps playing its animation; an extinguished fire has stopped and
-- sits on a "NoFire*" animation (played once on room entry, which caused the 1-frame
-- "shadow" flicker) or a "Disappear"/"Dissapear" fade-out. Those never deal damage.
local function IsFireplaceLit(fire)
    local sprite = fire:GetSprite()
    if not sprite then
        return fire.CollisionDamage > 0
    end
    local anim = sprite:GetAnimation() or ""
    if anim:find("NoFire", 1, true) == 1 then return false end
    if anim:find("sappear", 1, true) or anim:find("ssapear", 1, true) then return false end
    return sprite:IsPlaying(anim)
end

-- Fires thrown/cast by enemies (still moving, or with a living NPC spawner) are attacks
-- and are always shown, just like fire waves and shockwaves. SpawnerEntity is an
-- EntityRef, so check :ToNPC() on its .Entity (there is no EntityType.ENTITY_NPC constant).
local function IsEnemyCastFire(fire)
    if fire:IsDead() then return false end
    local spawner = fire.SpawnerEntity
    if spawner then
        local spawnEntity = spawner.Entity
        if spawnEntity and spawnEntity:ToNPC() then return true end
    end
    local vel = fire.Velocity
    if vel and vel:LengthSquared() > FIRE_SPEED_EPSILON * FIRE_SPEED_EPSILON then return true end
    return false
end

-- Boss fights can spawn attacks through arbitrary effect variants (Repentance+ may
-- reuse vanilla variants for its custom tremors). Used to force-show any effect that
-- really deals collision damage and to dense-log the fight.
local function IsBossRoom()
    local room = Game():GetRoom()
    if not room then return false end
    local t = room:GetType()
    return t == RoomType.ROOM_BOSS or t == RoomType.ROOM_MINIBOSS or t == RoomType.ROOM_MEGA_SATAN
end

-- Static environmental hazards behind the "Hazard Detect" toggle: a campfire only keeps
-- its hurtbox while it is still burning (enemy-cast fires are attacks instead).
-- Creep that came from the player or a familiar (e.g. friendly green gas) can reuse
-- the ENEMY creep variants, so the static IsPlayerCreep() check alone does not catch
-- it. Such creep never damages the player, so it must not show a hurtbox.
-- True when an effect/entity belongs to the player or a friendly source, so it can never
-- damage the player. Used to hide hurtboxes for friendly effects (e.g. the green fart gas
-- the player releases with Black Bean / beans) even when a heuristic would otherwise flag
-- them (the boss-room catch-all for any collision-damaging effect).
local function IsFriendlySourced(entity)
    if entity:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) then return true end
    local spawner = entity.SpawnerEntity
    if spawner then
        local spawnEntity = spawner.Entity
        if spawnEntity and (spawnEntity:ToPlayer() or spawnEntity:ToFamiliar()) then return true end
    end
    local eff = entity:ToEffect()
    return eff ~= nil and eff.DamageSource == EntityType.ENTITY_PLAYER
end

local function IsFriendlyCreep(entity, variant)
    if EntityEffect.IsPlayerCreep(variant) then return true end
    return IsFriendlySourced(entity)
end

local function IsHazardousEntity(entity)
    if entity:IsDead() then return false end
    if entity.Type == EntityType.ENTITY_FIREPLACE then
        return not IsEnemyCastFire(entity) and IsFireplaceLit(entity)
    end
    if entity.Type == EntityType.ENTITY_EFFECT then
        local variant = entity.Variant
        if CREEP_HAZARD_VARIANTS[variant] then
            return not IsFriendlyCreep(entity, variant)
        end
    end
    return false
end

-- Enemy ranged attacks (fire waves, shockwaves) always show a hurtbox.
local function IsAttackEffectEntity(entity)
    if entity.Type ~= EntityType.ENTITY_EFFECT then return false end
    if entity:IsDead() then return false end
    -- Friendly effects (the player's own gas, a charmed enemy's waves) can never damage
    -- the player, so they never get a hurtbox even through the boss-room catch-all below.
    if IsFriendlySourced(entity) then return false end
    if WAVE_ATTACK_VARIANTS[entity.Variant] then
        -- Ground rock waves (Hard Host tremor/crack, shockwaves) read as environmental
        -- floor hazards: they only show while "Hazard Detect" is ON. Fire waves/jets keep
        -- the classic always-on behavior.
        if ROCK_WAVE_VARIANTS[entity.Variant] then
            return cfg.EnableHazardDetection
        end
        return true
    end
    -- Legacy catch-all: in Permissive mode, any collision-damaging effect in boss room
    -- is treated as an attack (covers custom/modded "rock wave" tremors that reuse an
    -- unknown variant). Whitelist mode (default) restricts to WAVE/CREEP tables above,
    -- so harmless player hazards don't leak hurtboxes in boss rooms.
    if cfg.BossRoomHazardMode == 1 then
        return entity.CollisionDamage > 0 and IsBossRoom()
    end
    return false
end

local function GetHazardousGridEntities(position, radius)
    local result = {}
    local room = Game():GetRoom()
    local gridIdx = room:GetGridIndex(position)
    local spread = math.ceil(radius / GRID_CELL_SIZE)
    for dx = -spread, spread do
        for dy = -spread, spread do
            local idx = gridIdx + dx + dy * room:GetGridWidth()
            local grid = room:GetGridEntity(idx)
            if grid and IsGridHazard(grid) then
                local dist = position:Distance(grid.Position)
                if dist <= radius then
                    table.insert(result, { Grid = grid, Dist = dist })
                end
            end
        end
    end
    return result
end

local function DistanceToRectangle(px, py, rx, ry, halfW, halfH)
    local dx = math.abs(px - rx)
    local dy = math.abs(py - ry)
    if dx <= halfW and dy <= halfH then
        return -math.min(halfW - dx, halfH - dy)
    end
    local cx = math.max(0, dx - halfW)
    local cy = math.max(0, dy - halfH)
    return math.sqrt(cx * cx + cy * cy)
end

local function GetEntityNearestPoint(entity, playerPos)
    if entity.Type ~= EntityType.ENTITY_LASER then return entity.Position end

    local laser = entity:ToLaser()
    if not laser then return entity.Position end

    local samples = laser:GetSamples()
    if samples and #samples > 1 then
        local bestDist = 999999
        local bestPoint = samples:Get(0)
        for i = 0, #samples - 2 do
            local segStart = samples:Get(i)
            local segEnd = samples:Get(i + 1)
            local dx = segEnd.X - segStart.X
            local dy = segEnd.Y - segStart.Y
            local lenSq = dx * dx + dy * dy
            if lenSq > LENGTH_EPSILON_SQ then
                local t = math.max(0,
                    math.min(1, ((playerPos.X - segStart.X) * dx + (playerPos.Y - segStart.Y) * dy) / lenSq))
                local closestX = segStart.X + t * dx
                local closestY = segStart.Y + t * dy
                local d = playerPos:Distance(Vector(closestX, closestY))
                if d < bestDist then
                    bestDist = d
                    bestPoint = Vector(closestX, closestY)
                end
            end
        end
        return bestPoint
    end

    local startPos = laser.Position
    local endPos = laser.EndPoint
    if not (endPos and endPos:Length() > 0) then
        local rad = math.rad(laser.Angle)
        local ldist = laser.LaserLength or laser.MaxDistance or LASER_DETECT_FALLBACK_LENGTH
        if ldist <= 0 then ldist = LASER_DETECT_FALLBACK_LENGTH end
        endPos = startPos + Vector(math.cos(rad), math.sin(rad)) * ldist
    end

    local dx = endPos.X - startPos.X
    local dy = endPos.Y - startPos.Y
    local lenSq = dx * dx + dy * dy
    if lenSq > LENGTH_EPSILON_SQ then
        local t = math.max(0, math.min(1, ((playerPos.X - startPos.X) * dx + (playerPos.Y - startPos.Y) * dy) / lenSq))
        return startPos + Vector(dx, dy) * t
    end
    return startPos
end

-- Stable per-entity key for the hurtbox opacity/cache tables (InitSeed is unique per
-- entity instance in a room, so each laser/wave/fire keeps its own fade animation).
local function GetEntityKey(entity)
    return "e_" .. entity.Type .. "_" .. entity.Variant .. "_" .. entity.InitSeed
end

local function GetEntityDistanceTo(entity, position)
    local eType = entity.Type
    if eType == EntityType.ENTITY_LASER then
        return position:Distance(GetEntityNearestPoint(entity, position))
    end
    local sm = entity.SizeMulti or Vector(1, 1)
    local halfW = math.max(MIN_COLLISION_HALF, entity.Size * sm.X)
    local halfH = math.max(MIN_COLLISION_HALF, entity.Size * sm.Y)
    return DistanceToRectangle(position.X, position.Y, entity.Position.X, entity.Position.Y, halfW, halfH)
end

local function GetDangerousEntitiesInRadius(position, radius)
    local allEntities = Isaac.GetRoomEntities()
    local candidates = {}
    local needsDogmaCheck = false

    for _, entity in ipairs(allEntities) do
        if entity and entity.Position then
            if entity.Type == EntityType.ENTITY_FIREPLACE then
                -- Remember enemy-cast fires for the WHOLE room (even if currently out of
                -- detection range) so they keep their hurtbox after the spawning enemy dies
                -- or the fire stops moving (Flaming Fatty, Fire Worm).
                if IsEnemyCastFire(entity) then
                    enemyCastFireKeys[GetEntityKey(entity)] = true
                end
            end
            local dist = GetEntityDistanceTo(entity, position)
            -- Attack waves (fire waves, crackwaves...) are room-wide warnings: they are
            -- tracked even far away so a Hard Host crack never goes unseen on the far
            -- side of the room (the crackwave's source stays at the boss). This does not
            -- affect the player fade, since CalcOpacity returns 0 beyond DetectionRange.
            local inRange = dist <= radius or IsAttackEffectEntity(entity)
            if inRange then
                local eType = entity.Type
                if eType == EntityType.ENTITY_DOGMA and entity.Variant <= 1 then
                    needsDogmaCheck = true
                end
                candidates[#candidates + 1] = { entity = entity, dist = dist }
            end
        end
    end

    if #candidates == 0 then return candidates end

    local dogmaPhase2 = false
    if needsDogmaCheck then
        dogmaPhase2 = IsDogmaPhase2Active()
    end

    local result = {}
    for _, entry in ipairs(candidates) do
        local entity = entry.entity
        -- Creep and gas are environmental hazards, never plain attacks: they must only show
        -- behind the Hazard Detect toggle. Some damaging creep/gas reports CollisionDamage
        -- > 0, so channel ALL creep/gas variants here FIRST to keep them from leaking
        -- through IsDangerousEntity or IsAttackEffectEntity (whose boss-room catch-all
        -- would otherwise show them with hazards OFF, including the player's own friendly
        -- creep pools, which report cd>0 in the XML).
        --local isCreep = entity.Type == EntityType.ENTITY_EFFECT
        --    and CREEP_OR_GAS_VARIANTS[entity.Variant] == true
        --[[if isCreep then
            if cfg.EnableHazardDetection and IsHazardousEntity(entity) then
                result[#result + 1] = entry
            end]]--
        if IsDangerousEntity(entity, dogmaPhase2) then
            result[#result + 1] = entry
        elseif IsAttackEffectEntity(entity) then
            result[#result + 1] = entry
        elseif entity.Type == EntityType.ENTITY_FIREPLACE then
            -- A fire cast/thrown by an enemy (moving, or with a living NPC spawner) is an
            -- attack whose hurtbox is ALWAYS shown, just like fire waves and shockwaves.
            -- A plain stationary fireplace (brazier/campfire) sits behind the Hazard Detect
            -- toggle instead.
            local key = GetEntityKey(entity)
            local enemyCast = IsEnemyCastFire(entity) or enemyCastFireKeys[key]
            if enemyCast and IsFireplaceLit(entity) then
                enemyCastFireKeys[key] = true
                result[#result + 1] = entry
            elseif cfg.EnableHazardDetection and IsHazardousEntity(entity) then
                result[#result + 1] = entry
            end
        elseif cfg.EnableHazardDetection and IsHazardousEntity(entity) then
            result[#result + 1] = entry
        end
    end
    return result
end

-- Tainted Lazarus keeps the OTHER form as a second EntityPlayer, and Birthright makes that
-- clone walk around as an invincible ally. Because it shows up in Game():GetNumPlayers()
-- like a second Jacob & Esau style character, it was getting a full player hitbox (plus a
-- graze zone and its own graze points) even though it can never be hurt - it must show NO
-- box at all.
-- Returns { [playerIndex] = true } for the clone slots: when TWO Tainted Lazarus forms are
-- in the player list, every form after the first is the clone (the run's controlled
-- character is always the earlier slot). A solo T.Laz (normal runs, and any other
-- character) gets an empty table, so nothing changes there.
-- The "touhou hitbox player diag" mod prints both slots (index/type/sub/invincible) to
-- confirm this ordering in-game; if the clone ever turns out to be the EARLIER slot, this
-- is the one line to flip (see bugfixes.txt).
local function GetIgnoredPlayerIndexes()
    local numPlayers = Game():GetNumPlayers()
    local firstLazIndex = nil
    local lazCount = 0
    for i = 0, numPlayers - 1 do
        local player = Isaac.GetPlayer(i)
        if player and LAZ_PLAYER_TYPES[player:GetPlayerType()] then
            lazCount = lazCount + 1
            if firstLazIndex == nil then firstLazIndex = i end
        end
    end
    local ignored = {}
    if lazCount < 2 then return ignored end
    for i = firstLazIndex + 1, numPlayers - 1 do
        local player = Isaac.GetPlayer(i)
        if player and LAZ_PLAYER_TYPES[player:GetPlayerType()] then
            ignored[i] = true
        end
    end
    return ignored
end

local function RefreshDangerCache()
    local frame = Game():GetFrameCount()
    if frame - dangerCacheFrame < DETECTION_THROTTLE then return end
    dangerCacheFrame = frame
    local numPlayers = Game():GetNumPlayers()
    -- The Birthright clone gets no detection pass either: it is not a hazard source, so it
    -- must not trigger In-Range/Proximity activation from its own position.
    local ignored = GetIgnoredPlayerIndexes()
    for i = 0, numPlayers - 1 do
        if ignored[i] then
            dangerCache[i] = nil
            hazardGridCache[i] = nil
        else
            local player = Isaac.GetPlayer(i)
            dangerCache[i] = GetDangerousEntitiesInRadius(player.Position, cfg.DetectionRange)
            if cfg.EnableHazardDetection then
                hazardGridCache[i] = GetHazardousGridEntities(player.Position, cfg.DetectionRange)
            else
                hazardGridCache[i] = nil
            end
        end
    end
end

-- Measures the REAL lifetime of every rock-wave effect (spawn frame -> death frame) and
-- keeps a rolling average in waveLifeFrames, so the drawn crack grows at the true speed
-- the game uses (which no API field exposes). Called every update frame.
local function UpdateWaveLifespanMeasure()
    local frame = Game():GetFrameCount()
    local seen = {}
    for _, e in ipairs(Isaac.GetRoomEntities()) do
        if e.Type == EntityType.ENTITY_EFFECT and ROCK_WAVE_VARIANTS[e.Variant]
            and not e:IsDead() then
            local key = GetEntityKey(e)
            seen[key] = true
            if not waveSeenFrame[key] then waveSeenFrame[key] = frame end
        end
    end
    for key, spawnFrame in pairs(waveSeenFrame) do
        if not seen[key] then
            local lifespan = math.min(WAVE_ROCK_LIFETIME_MAX, frame - spawnFrame)
            if lifespan >= 5 then
                waveLifespans[#waveLifespans + 1] = lifespan
                if #waveLifespans > 8 then table.remove(waveLifespans, 1) end
                local total = 0
                for _, v in ipairs(waveLifespans) do total = total + v end
                waveLifeFrames = math.floor(total / #waveLifespans + 0.5)
            end
            waveSeenFrame[key] = nil
        end
    end
end

-- ============================================
-- GRAZING
-- ============================================
local screenPerWorldCache = -1
local screenPerWorldFrame = -1

local function GetScreenPerWorld()
    local frame = Game():GetFrameCount()
    if frame ~= screenPerWorldFrame then
        screenPerWorldFrame = frame
        local c1 = Isaac.WorldToScreen(Vector(0, 0))
        local c2 = Isaac.WorldToScreen(Vector(1, 0))
        screenPerWorldCache = math.abs(c2.X - c1.X)
        if screenPerWorldCache < 0.01 then screenPerWorldCache = 1 end
    end
    return screenPerWorldCache
end

local function GetGrazeRadius(player)
    local sizeMultiplier = (player.Size / HITBOX_SPRITE_SIZE) ^ GRAZE_SIZE_POWER
    local visualRadius = (GRAZE_ZONE_SIZE / 2) * cfg.GrazeZoneScale / 100 * sizeMultiplier
    local screenPerWorld = GetScreenPerWorld()
    return visualRadius / screenPerWorld
end

-- In the mirror dimension the game renders the room as a horizontal flip of the whole
-- camera view, so mirroring a screen position around the SCREEN CENTER gives where a
-- world point will appear. WorldToScreen maps into the game's internal render resolution,
-- which spans 0..Isaac.GetScreenWidth(), so the screen center is simply half of that.
-- This adapts by itself to any (even custom/odd) window resolution and needs no division
-- by GetScreenPointScale(): measuring in-game at 502x286 ps=2.0 showed the real center is
-- GetScreenWidth()/2 = 251, while the old "/pointScale" formula gave 125.5 (wrong flip
-- axis -> offset). When a 1x1 room is loaded the camera is locked to the room center, so
-- its WorldToScreen X is the exact screen center and is used as ground truth.
local function GetMirrorCenterX()
    local room = Game():GetRoom()
    if room:GetRoomShape() == RoomShape.ROOMSHAPE_1x1 then
        return Isaac.WorldToScreen(room:GetCenterPos()).X
    end
    return Isaac.GetScreenWidth() / 2
end

local function WorldToScreenMirrored(worldPos)
    local room = Game():GetRoom()
    if room:IsMirrorWorld() then
        local screenPos = Isaac.WorldToScreen(worldPos)
        return Vector(2 * GetMirrorCenterX() - screenPos.X, screenPos.Y)
    end
    return Isaac.WorldToScreen(worldPos)
end

-- Graze particle tuning. Declared inside the function on purpose: the main chunk of this
-- file is close to Lua's 200-locals-per-function limit (see the CONSTANTS note) and these
-- values are used nowhere else.
--[[local function SpawnGrazeParticle(playerPos)
    local GRAZE_PARTICLE_MIN = 2
    local GRAZE_PARTICLE_EXTRA = 3
    local GRAZE_PARTICLE_MIN_SPEED = 3
    local GRAZE_PARTICLE_SPEED_RANGE = 7
    local GRAZE_PARTICLE_MIN_OFFSET = 5
    local GRAZE_PARTICLE_OFFSET_RANGE = 15
    local GRAZE_PARTICLE_MIN_SCALE = 0.5
    local GRAZE_PARTICLE_SCALE_RANGE = 1.0
    local GRAZE_PARTICLE_TINT_CHANCE = 0.8
    local GRAZE_PARTICLE_TINT_VALUE = 0.9
    local GRAZE_PARTICLE_Z = 2000
    local GRAZE_PARTICLE_ALPHA = 0.7

    local count = GRAZE_PARTICLE_MIN + math.random(GRAZE_PARTICLE_EXTRA)
    for _ = 1, count do
        local angle = math.random() * 2 * math.pi
        local speed = GRAZE_PARTICLE_MIN_SPEED + math.random() * GRAZE_PARTICLE_SPEED_RANGE
        local velocity = Vector(math.cos(angle) * speed, math.sin(angle) * speed)
        local offset = Vector(
            math.cos(angle) * (GRAZE_PARTICLE_MIN_OFFSET + math.random(GRAZE_PARTICLE_OFFSET_RANGE)),
            math.sin(angle) * (GRAZE_PARTICLE_MIN_OFFSET + math.random(GRAZE_PARTICLE_OFFSET_RANGE))
        )

        local effect = Isaac.Spawn(
            EntityType.ENTITY_EFFECT,
            EffectVariant.DARK_BALL_SMOKE_PARTICLE,
            0,
            playerPos + offset,
            velocity,
            nil
        ):ToEffect()

        if effect then
            effect:GetSprite():ReplaceSpritesheet(0, SPRITE_GRAZE_PARTICLE)
            effect:GetSprite():LoadGraphics()
            local scale = GRAZE_PARTICLE_MIN_SCALE + math.random() * GRAZE_PARTICLE_SCALE_RANGE
            effect.SpriteScale = Vector(scale, scale)
            effect.RenderZOffset = GRAZE_PARTICLE_Z
            local brightness = 0.7 + math.random() * 0.3
            local tint = math.random() > GRAZE_PARTICLE_TINT_CHANCE and GRAZE_PARTICLE_TINT_VALUE or 1
            effect:GetSprite().Color = Color(brightness, brightness, tint, GRAZE_PARTICLE_ALPHA)
        end
    end
end]]--

--[[local function ProcessGrazing(player, nearbyEntities, playerIndex)
    if not cfg.ShowGrazeZone then return end

    local frame = Game():GetFrameCount()
    local grazeRadius = GetGrazeRadius(player)

    for _, entry in ipairs(nearbyEntities) do
        local absDist = math.abs(entry.dist)
        if absDist < grazeRadius and absDist > player.Size then
            local entity = entry.entity
            local seed = entity.InitSeed
            local lastGraze = grazeCooldowns[seed] or 0
            if frame - lastGraze >= GRAZE_COOLDOWN then
                grazeCooldowns[seed] = frame
                grazeCounter = grazeCounter + 1

                if cfg.EnableGrazingSound then
                    SFXManager():Play(sndGrazing, cfg.GrazingVolume / 100)
                end

                if cfg.Skin == SKIN_DELTARUNE_SOUL then
                    -- Deltarune SOUL: the graze box flashing (RenderPlayerGrazeZone) IS the
                    -- graze feedback, so the Touhou particle burst is replaced by it.
                    grazeFlash[playerIndex] = frame
                else
                    SpawnGrazeParticle(player.Position)
                end
            end
        end
    end
end]]--

-- ============================================
-- OPACITY
-- ============================================
local function CalcOpacity(dist)
    if dist <= cfg.ActivationRange then return 1.0 end
    if dist >= cfg.DetectionRange then return 0.0 end
    local fadeRange = cfg.DetectionRange - cfg.ActivationRange
    return 1.0 - ((dist - cfg.ActivationRange) / fadeRange)
end

local function LerpValue(current, target, speed)
    local result = current + (target - current) * speed
    if math.abs(result - target) < OPACITY_EPSILON then return target end
    return result
end

local function LerpOpacity(playerIndex, targetOpacity)
    local current = playerOpacities[playerIndex] or 0
    current = LerpValue(current, targetOpacity, OPACITY_FADE_SPEED)
    playerOpacities[playerIndex] = current
    return current
end

local function LerpHurtbox(seed, targetOpacity)
    local current = hurtboxOpacities[seed] or 0
    if cfg.HurtboxFade then
        current = LerpValue(current, targetOpacity, HURTBOX_FADE_IN_SPEED)
    else
        current = targetOpacity
    end
    hurtboxOpacities[seed] = current
    return current
end

-- ============================================
-- COLORS
-- ============================================
local function HUE(p, q, t)
    if t < 0 then t = t + 1 end
    if t > 1 then t = t - 1 end
    if t < 1 / 6 then return p + (q - p) * 6 * t end
    if t < 1 / 2 then return q end
    if t < 2 / 3 then return p + (q - p) * (2 / 3 - t) * 6 end
    return p
end

local function HSLToRGB(h, s, l)
    local r, g, b
    if s == 0 then
        r, g, b = l, l, l
    else
        local q = l < 0.5 and l * (1 + s) or l + s - l * s
        local p = 2 * l - q
        r = HUE(p, q, h + 1 / 3)
        g = HUE(p, q, h)
        b = HUE(p, q, h - 1 / 3)
    end
    return r, g, b
end

local function GetEnemyHue(entity)
    -- Per-enemy hue factors live here (not in the CONSTANTS block) because of the
    -- 200-locals-per-chunk limit; they are used nowhere else.
    local HUE_HP_FACTOR = 0.3
    local HUE_SPEED_FACTOR = 0.1
    local HUE_SEED_FACTOR = 0.01
    local HUE_SEED_MOD = 17

    local seed = entity.InitSeed
    local npc = entity:ToNPC()
    if npc then
        local hp = npc.HitPoints / math.max(npc.MaxHitPoints, 1)
        local speed = npc.MoveSpeed or 0
        return ((hp * HUE_HP_FACTOR + speed * HUE_SPEED_FACTOR + seed % HUE_SEED_MOD * HUE_SEED_FACTOR) % 1.0)
    end
    return (seed % 100) / 100.0
end

local function GetHurtboxColors(hue)
    local r, g, b, a
    --if cfg.HurtboxDynamicHue then
    --    r, g, b = HSLToRGB(hue, HUE_SATURATION, HUE_LIGHTNESS)
    --else
        r = cfg.HurtboxColorR --/ 100
        g = cfg.HurtboxColorG --/ 100
        b = cfg.HurtboxColorB --/ 100
        a = 55
    --end
    --[[if cfg.HurtboxSolid then
        r = math.min(1, r * SOLID_COLOR_BOOST)
        g = math.min(1, g * SOLID_COLOR_BOOST)
        b = math.min(1, b * SOLID_COLOR_BOOST)
    else
        local glowMul = cfg.HurtboxGlow and GLOW_COLOR_MULT or 1.0
        r = math.min(1, r * glowMul)
        g = math.min(1, g * glowMul)
        b = math.min(1, b * glowMul)
    end]]--
    return r, g, b, a
end

-- ============================================
-- PLAYER RENDERING
-- ============================================
local function GetPlayerHitboxColor(opacity)
    return Color(
        cfg.HitboxColorR / 100,
        cfg.HitboxColorG / 100,
        cfg.HitboxColorB / 100,
        (cfg.HitboxColorA / 100) * opacity
    )
end

local function RenderPlayerHitbox(player, opacity)
    local skin = cfg.Skin
    local angle = (skin == 3) and 0 or hitboxAngle
    local entry = GetHitboxSpriteForSkin(skin)
    local screenPos = WorldToScreenMirrored(player.Position)
    local sizeMultiplier = player.Size / HITBOX_SPRITE_SIZE
    local scale = cfg.HitboxScale / 100 * HITBOX_BASE_SCALE * sizeMultiplier
    local finalScale = Vector(scale * entry.normX, scale * entry.normY)
    local color = GetPlayerHitboxColor(opacity)
    RenderSpriteAt(entry.sprite, screenPos, finalScale, color, angle)
end

--[[local function RenderPlayerGrazeZone(player, opacity, playerIndex)
    if not cfg.ShowGrazeZone then return end

    local skin = cfg.Skin
    local entry = GetGrazeSpriteForSkin(skin)
    local screenPos = WorldToScreenMirrored(player.Position)
    local sizeMultiplier = (player.Size / HITBOX_SPRITE_SIZE) ^ GRAZE_SIZE_POWER
    local scale = cfg.GrazeZoneScale / 100 * sizeMultiplier
    local alpha = (cfg.GrazeZoneOpacity / 100) * opacity

    if skin == SKIN_DELTARUNE_SOUL then
        -- Deltarune SOUL: the graze box is not shown persistently. It only appears when
        -- something grazes it, fading out over GRAZE_FLASH_FRAMES - selecting this skin IS
        -- the option (no separate setting), and the flash replaces the Touhou graze
        -- particles, which ProcessGrazing skips for this skin.
        -- Declared here instead of the CONSTANTS block because of the 200-locals limit.
        -- 15 frames (~0.25s @ 60fps): fast enough to read as a graze flash, slow enough
        -- to see the box light up. Raise it for a longer fade.
        local GRAZE_FLASH_FRAMES = 15
        local lastGraze = grazeFlash[playerIndex]
        if not lastGraze then return end
        local age = Game():GetFrameCount() - lastGraze
        if age < 0 or age >= GRAZE_FLASH_FRAMES then return end
        local flashAlpha = alpha * (1 - age / GRAZE_FLASH_FRAMES)
        local flashScale = Vector(scale * entry.normX, scale * entry.normY)
        RenderSpriteAt(entry.sprite, screenPos, flashScale, Color(1, 1, 1, flashAlpha), 0)
        return
    end

    if skin == 1 then
        -- Double: same ring rendered twice. The first instance rotates counter-clockwise
        -- (grazeAngle is decremented each frame in OnRender); the second rotates
        -- clockwise via -grazeAngle. Both start at the same phase (no offset) and use
        -- the full alpha so the ring with asymmetric glyph ornaments is clearly visible
        -- at the same brightness as the single-sprite Default skin.
        local fullAlpha = Color(1, 1, 1, alpha)
        local finalScale = Vector(scale * entry.normX, scale * entry.normY)
        RenderSpriteAt(entry.sprite, screenPos, finalScale, fullAlpha, grazeAngle)
        RenderSpriteAt(entry.sprite, screenPos, finalScale, fullAlpha, -grazeAngle)
    else
        local angle = (skin == 3) and 0 or grazeAngle
        local finalScale = Vector(scale * entry.normX, scale * entry.normY)
        local color = Color(1, 1, 1, alpha)
        RenderSpriteAt(entry.sprite, screenPos, finalScale, color, angle)
    end
end]]--

-- ============================================
-- ENEMY HURTBOXES
-- ============================================
local function GetHurtboxSizeXY(entity)
    if entity.Type == EntityType.ENTITY_EFFECT then
        local eff = entity:ToEffect()
        local radius = eff.MaxRadius
        if not radius or radius <= 0 then
            radius = entity.Size > 0 and entity.Size or DEFAULT_EFFECT_RADIUS
        end
        -- Non-creep effects keep the old generic divisor (/12). Creep puddles are
        -- handled below: they expose their real damage radius (MaxRadius) in world
        -- units, so the sprite is scaled close to 1:1 to cover the puddle.
        if CREEP_HAZARD_VARIANTS[entity.Variant] then
            -- Creep puddles expose their real damage radius (MaxRadius) in world
            -- units, so the hurtbox sprite (radius HURTBOX_SPRITE_RADIUS px) must be
            -- scaled close to 1:1 to cover the puddle; the generic divisor (/12)
            -- rendered it ~2/3 of its true size. The puddle sprite draws a bit larger
            -- than the actual collision area, so CREEP_HURTBOX_SCALE trims it 10%.
            local size = math.max(MIN_HURTBOX_SIZE,
                (radius / HURTBOX_SPRITE_RADIUS) * CREEP_HURTBOX_SCALE)
            return size, size
        end
        local size = math.max(MIN_HURTBOX_SIZE, radius / HURTBOX_SIZE_DIVISOR)
        return size, size
    end
    local baseSize = entity.Size
    if baseSize <= 0 then baseSize = DEFAULT_ENTITY_SIZE end
    local sm = entity.SizeMulti or Vector(1, 1)
    return math.max(MIN_HURTBOX_SIZE, (baseSize * sm.X) / HURTBOX_SIZE_DIVISOR),
        math.max(MIN_HURTBOX_SIZE, (baseSize * sm.Y) / HURTBOX_SIZE_DIVISOR)
end

local function RenderBrimstoneEdges(startScreen, endScreen, halfWidth, color)
    local dx = endScreen.X - startScreen.X
    local dy = endScreen.Y - startScreen.Y
    local length = math.sqrt(dx * dx + dy * dy)
    if length < 1 then return end

    local sprite = GetHurtboxSprite()
    local nx = -dy / length
    local ny = dx / length
    local dotsPerEdge = math.max(2, math.ceil(length / DOT_SPACING_BRIM))
    local dotSize = math.max(MIN_DOT_SIZE, math.min(halfWidth * DOT_WIDTH_RATIO, MAX_DOT_SIZE))

    for side = -1, 1, 2 do
        local ox = nx * halfWidth * side
        local oy = ny * halfWidth * side
        local eStartX = startScreen.X + ox
        local eStartY = startScreen.Y + oy
        local eEndX = endScreen.X + ox
        local eEndY = endScreen.Y + oy
        for i = 0, dotsPerEdge - 2 do
            local t = i / dotsPerEdge
            RenderSpriteAt(sprite,
                Vector(eStartX + (eEndX - eStartX) * t, eStartY + (eEndY - eStartY) * t),
                Vector(dotSize, dotSize), color, 0)
        end
    end
end

local function RenderLaserHurtbox(startScreen, endScreen, halfWidth, color)
    local dx = endScreen.X - startScreen.X
    local dy = endScreen.Y - startScreen.Y
    local length = math.sqrt(dx * dx + dy * dy)
    if length < 1 then return end

    local sprite = GetHurtboxSprite()
    local nx = -dy / length
    local ny = dx / length
    local perim = 2 * length + 2 * math.pi * halfWidth
    local dotCount = math.max(8, math.ceil(perim / DOT_SPACING_LASER))
    local dotSize = math.max(MIN_DOT_SIZE, halfWidth * DOT_WIDTH_RATIO)
    local hw = halfWidth

    local segTop = length
    local segCornerTR = segTop + math.pi * hw / 2
    local segBottom = segCornerTR + length

    for i = 0, dotCount - 1 do
        local d = (i / dotCount) * perim
        local px, py
        if d < segTop then
            local t = d / length
            px = startScreen.X + dx * t + nx * hw
            py = startScreen.Y + dy * t + ny * hw
        elseif d < segCornerTR then
            local a = -(math.pi / 2) + ((d - segTop) / (math.pi * hw / 2)) * (math.pi / 2)
            local cx = startScreen.X + dx + nx * hw
            local cy = startScreen.Y + dy + ny * hw
            px = cx + hw * math.cos(a)
            py = cy + hw * math.sin(a)
        elseif d < segBottom then
            local t = (d - segCornerTR) / length
            px = endScreen.X - dx * t - nx * hw
            py = endScreen.Y - dy * t - ny * hw
        else
            local a = (math.pi / 2) + ((d - segBottom) / (math.pi * hw / 2)) * (math.pi / 2)
            local cx = startScreen.X - nx * hw
            local cy = startScreen.Y - ny * hw
            px = cx + hw * math.cos(a)
            py = cy + hw * math.sin(a)
        end
        RenderSpriteAt(sprite, Vector(px, py), Vector(dotSize, dotSize), color, 0)
    end
end

local function RenderRoundedRectHurtbox(screenPos, sizeX, sizeY, color)
    -- Tuned dotted outline geometry (corner radius, margins, dot size).
    local hw = sizeX * HURTBOX_SPRITE_RADIUS
    local hh = sizeY * HURTBOX_SPRITE_RADIUS
    local r = math.min(hw, hh)
    local dotSize = math.max(MIN_DOT_SIZE, math.min(MAX_DOT_SIZE, math.min(sizeX, sizeY) * 0.15))
    local spriteRadius = HURTBOX_SPRITE_RADIUS * dotSize
    local insetMul = 0.3
    local sizeRatio = math.max(0.3, math.min(1, 0.3 + (r - HURTBOX_SPRITE_RADIUS) / 22 * 0.7))
    local margin = math.min(2, r * 0.3) + spriteRadius * sizeRatio * insetMul
    local ihw = hw - margin
    local ihh = hh - margin
    local ir = math.min(ihw, ihh)
    if ir < 0.5 then ir = 0.5 end
    local straightX = math.max(0, ihw - ir)
    local straightY = math.max(0, ihh - ir)
    local cornerArc = math.pi * ir / 2
    local perim = 4 * straightX + 4 * straightY + 4 * cornerArc
    local dotSpacing = math.max(8, math.sqrt(perim) * 0.6)
    local dotCount = math.max(12, math.ceil(perim / dotSpacing))
    local sprite = GetHurtboxSprite()

    for i = 0, dotCount - 1 do
        local d = (i / dotCount) * perim
        local px, py
        local lenTop = 2 * straightX
        local lenRight = 2 * straightY
        local lenBottom = 2 * straightX
        local lenLeft = 2 * straightY
        local segTop = lenTop
        local segCornerTR = segTop + cornerArc
        local segRight = segCornerTR + lenRight
        local segCornerBR = segRight + cornerArc
        local segBottom = segCornerBR + lenBottom
        local segCornerBL = segBottom + cornerArc
        local segLeft = segCornerBL + lenLeft
        if d < segTop then
            px = -straightX + d
            py = -ihh
        elseif d < segCornerTR then
            local a = -(math.pi / 2) + ((d - segTop) / cornerArc) * (math.pi / 2)
            px = straightX + ir * math.cos(a)
            py = -straightY + ir * math.sin(a)
        elseif d < segRight then
            px = ihw
            py = -straightY + (d - segCornerTR)
        elseif d < segCornerBR then
            local a = ((d - segRight) / cornerArc) * (math.pi / 2)
            px = straightX + ir * math.cos(a)
            py = straightY + ir * math.sin(a)
        elseif d < segBottom then
            px = straightX - (d - segCornerBR)
            py = ihh
        elseif d < segCornerBL then
            local a = (math.pi / 2) + ((d - segBottom) / cornerArc) * (math.pi / 2)
            px = -straightX + ir * math.cos(a)
            py = straightY + ir * math.sin(a)
        elseif d < segLeft then
            px = -ihw
            py = straightY - (d - segCornerBL)
        else
            local a = math.pi + ((d - segLeft) / cornerArc) * (math.pi / 2)
            px = -straightX + ir * math.cos(a)
            py = -straightY + ir * math.sin(a)
        end
        RenderSpriteAt(sprite, Vector(screenPos.X + px, screenPos.Y + py), Vector(dotSize, dotSize), color, 0)
    end
end

-- Dashed-dot ring for large circular hurtboxes (Hush, Mom, Mega Satan...). Mirror of the
-- rectangular style: a single layer of colored dots on the circumference, with the same
-- dot size / spacing tuning as RenderRoundedRectHurtbox so both read as the same outline.
local function RenderCircleDashedHurtbox(screenPos, screenRadius, color)
    if screenRadius < 1 then return end
    local perim = 2 * math.pi * screenRadius
    local dotSpacing = math.max(8, math.sqrt(perim) * 0.6)
    local dotCount = math.max(12, math.ceil(perim / dotSpacing))
    local dotSize = math.max(MIN_DOT_SIZE,
        math.min(MAX_DOT_SIZE, (screenRadius / HURTBOX_SPRITE_RADIUS) * 0.15))
    local sprite = GetHurtboxSprite()
    for i = 0, dotCount - 1 do
        local a = (i / dotCount) * 2 * math.pi
        RenderSpriteAt(sprite,
            Vector(screenPos.X + screenRadius * math.cos(a), screenPos.Y + screenRadius * math.sin(a)),
            Vector(dotSize, dotSize), color, 0)
    end
end

local function RenderEnemyHurtboxShape(info, hurtScale, alpha, glowAlphaMul)
    local r, g, b, a = GetHurtboxColors(info.hue)
    local sizeX = info.sizeX * hurtScale
    local sizeY = info.sizeY * hurtScale
    if math.abs(sizeX - sizeY) > HURTBOX_NONUNIFORM_THRESHOLD then
        RenderRoundedRectHurtbox(info.pos, sizeX, sizeY, Color(r, g, b, alpha * glowAlphaMul))
    elseif sizeX >= cfg.CircleDashedThreshold then
        RenderCircleDashedHurtbox(info.pos, sizeX * HURTBOX_SPRITE_RADIUS, Color(r, g, b, alpha * glowAlphaMul))
    elseif cfg.HurtboxSolid then
        local col = Color(r, g, b, a * glowAlphaMul)
        RenderSpriteAt(GetHurtboxSprite(), info.pos,
            Vector(sizeX * HURTBOX_SOLID_SCALE, sizeY * HURTBOX_SOLID_SCALE), col, 0)
        RenderSpriteAt(GetHurtboxSprite(), info.pos, Vector(sizeX, sizeY), col, 0)
    else
        RenderSpriteAt(GetHurtboxSprite(), info.pos,
            Vector(sizeX * HURTBOX_SHADOW_SCALE, sizeY * HURTBOX_SHADOW_SCALE),
            Color(0, 0, 0, alpha * HURTBOX_SHADOW_ALPHA * glowAlphaMul), 0)
        RenderSpriteAt(GetHurtboxSprite(), info.pos, Vector(sizeX, sizeY),
            Color(r, g, b, alpha * HURTBOX_FILL_ALPHA * glowAlphaMul), 0)
    end
end

local BRIMSTONE_VARIANTS = {
    [LaserVariant.THICK_RED] = true,
    [LaserVariant.LIGHT_BEAM] = true,
    [LaserVariant.GIANT_RED] = true,
    [LaserVariant.THICKER_RED] = true,
    [LaserVariant.BEAST] = true,
}

local function RenderLaserHurtboxFor(key, entity, hurtScale, hurtAlpha, glowAlphaMul)
    local laser = entity:ToLaser()
    if not laser or not laser.Position then return end

    local variant = laser.Variant
    local isBrim = BRIMSTONE_VARIANTS[variant] == true
    local isHoming = variant == LaserVariant.LIGHT_BEAM
    local dying = laser:IsDead() or laser.Timeout <= 0

    local screenStart = WorldToScreenMirrored(laser.Position)
    local samples = laser:GetSamples()
    local useSamples = samples
    if isBrim then
        local nonOptSamples = laser:GetNonOptimizedSamples()
        if nonOptSamples and #nonOptSamples > 1 then
            useSamples = nonOptSamples
        end
    end

    local screenEnd
    local hasBeam = false
    if useSamples and #useSamples > 1 then
        screenEnd = WorldToScreenMirrored(useSamples:Get(#useSamples - 1))
        hasBeam = true
    end

    if hasBeam and screenEnd then
        if not isBrim and laser.EndPoint and laser.EndPoint:Length() > 0 then
            local epScreen = WorldToScreenMirrored(laser.EndPoint)
            if epScreen:Distance(screenStart) > screenEnd:Distance(screenStart) then
                screenEnd = epScreen
            end
        end
    elseif laser.EndPoint and laser.EndPoint:Length() > 0 then
        screenEnd = WorldToScreenMirrored(laser.EndPoint)
        hasBeam = true
    else
        local rad = math.rad(laser.Angle)
        local dist = laser.LaserLength or laser.MaxDistance or LASER_RENDER_FALLBACK_LENGTH
        if dist <= 0 then dist = LASER_RENDER_FALLBACK_LENGTH end
        local endWorld = laser.Position + Vector(math.cos(rad), math.sin(rad)) * dist
        if laser.Position:Distance(endWorld) > MIN_LASER_BEAM_LENGTH then
            screenEnd = WorldToScreenMirrored(endWorld)
            hasBeam = true
        end
    end

    if not (hasBeam and screenEnd and not dying) then return end

    local hurtRadius = 1.0
    if isBrim then
        hurtRadius = math.max(MIN_LASER_HURT_RADIUS,
            (laser.Radius / BRIM_RADIUS_DIVISOR) * BRIM_RADIUS_MULT * BRIM_RADIUS_FACTOR)
    end

    -- Apply perspective correction offset for brimstone lasers (non-homing)
    -- The offset compensates for perspective rendering: horizontal brimstones appear
    -- higher than their actual collision hitbox due to the game's perspective angle
    if isBrim and not isHoming then
        local angleDeg = laser.Angle
        local angleRad = math.rad(angleDeg)
        -- offset factor: 1.0 for horizontal (0/180 deg), 0.0 for vertical (90/270 deg)
        local offsetFactor = math.abs(math.cos(angleRad))
        screenEnd = Vector(screenEnd.X, screenEnd.Y + hurtRadius * hurtScale * BRIM_PERSPECTIVE_FACTOR * offsetFactor)
    end

    local r, g, b, a = GetHurtboxColors(GetEnemyHue(entity))
    --local a = LerpHurtbox(key, hurtAlpha)
    if a <= OPACITY_EPSILON then return end

    local col = Color(r, g, b, a * glowAlphaMul)
    local beamHalfWidth = hurtRadius * hurtScale

    if isBrim then
        if useSamples and #useSamples > 2 then
            local prevAngle
            local stoppedEarly = false
            local thresholdRad = math.rad(BRIM_ANGLE_BREAK_DEGREES)
            for i = 0, #useSamples - 2 do
                local s1 = WorldToScreenMirrored(useSamples:Get(i))
                local s2 = WorldToScreenMirrored(useSamples:Get(i + 1))
                local segDx = s2.X - s1.X
                local segDy = s2.Y - s1.Y
                local segLen = math.sqrt(segDx * segDx + segDy * segDy)
                if segLen > 1 then
                    local segAngle = math.atan(segDy, segDx)
                    if prevAngle then
                        local diff = math.abs(segAngle - prevAngle)
                        if diff > math.pi then diff = 2 * math.pi - diff end
                        if diff > thresholdRad then
                            stoppedEarly = true
                            break
                        end
                    end
                    prevAngle = segAngle
                end
                RenderBrimstoneEdges(s1, s2, beamHalfWidth, col)
            end
            if not stoppedEarly and not isHoming then
                local lastSample = WorldToScreenMirrored(useSamples:Get(#useSamples - 1))
                if lastSample:Distance(screenEnd) > 10 then
                    RenderBrimstoneEdges(lastSample, screenEnd, beamHalfWidth, col)
                end
            end
        else
            RenderBrimstoneEdges(screenStart, screenEnd, beamHalfWidth, col)
        end
    elseif samples and #samples > 2 then
        for i = 0, #samples - 2 do
            local s1 = WorldToScreenMirrored(samples:Get(i))
            local s2 = WorldToScreenMirrored(samples:Get(i + 1))
            RenderLaserHurtbox(s1, s2, beamHalfWidth, col)
        end
        local lastSample = WorldToScreenMirrored(samples:Get(#samples - 1))
        if lastSample:Distance(screenEnd) > 2 then
            RenderLaserHurtbox(lastSample, screenEnd, beamHalfWidth, col)
        end
    else
        RenderLaserHurtbox(screenStart, screenEnd, beamHalfWidth, col)
    end
end

local WAVE_RENDER_MAX_LEN = 900

-- Minimum per-frame movement squared considered "real" travel for a wave, and the
-- accumulated distance squared before a travel direction is committed. Hard Host's
-- crackwave never reports a Velocity, so its direction is measured from its position.
local WAVE_POS_EPSILON_SQ = 0.5 * 0.5
local WAVE_DIR_COMMIT_SQ = 12 * 12

-- Renders a moving attack effect (fire wave / shockwave) as a laser-like dashed line
-- running from its current position along its travel direction, up to the room wall
-- (or a caller-provided anchor `startPos`, used by rock waves to draw the growing tip).
-- Returns true when a line was actually drawn, so callers can fall back to a dot.
local function RenderWaveLineFor(key, entity, dir, hurtScale, hurtAlpha, glowAlphaMul, maxLen, startPos)
    local eff = entity:ToEffect()
    local radius = DEFAULT_EFFECT_RADIUS
    -- Rock waves expose the CRACK LENGTH in MaxRadius, NOT the beam width: using it as
    -- thickness made Hard Host's crack render as a screen-wide fat beam. Fire waves and
    -- other moving effects keep the larger radius.
    if eff and eff.MaxRadius and eff.MaxRadius > 0 and not ROCK_WAVE_VARIANTS[entity.Variant] then
        radius = eff.MaxRadius
    end
    local halfWidth = math.max(MIN_LASER_HURT_RADIUS, radius * 0.5)
    if ROCK_WAVE_VARIANTS[entity.Variant] then
        halfWidth = math.max(MIN_LASER_HURT_RADIUS, WAVE_ROCK_HALF_WIDTH)
    end

    local start = startPos or entity.Position
    local room = Game():GetRoom()
    local topLeft = room:GetTopLeftPos()
    local bottomRight = room:GetBottomRightPos()
    local distance = WAVE_RENDER_MAX_LEN
    if maxLen and maxLen > 0 then
        distance = math.min(distance, maxLen)
    elseif ROCK_WAVE_VARIANTS[entity.Variant] then
        distance = math.min(distance, WAVE_ROCK_MIN_TRAVEL)
    end
    if dir.X > 0 then
        distance = math.min(distance, (bottomRight.X - start.X) / dir.X)
    elseif dir.X < 0 then
        distance = math.min(distance, (topLeft.X - start.X) / dir.X)
    end
    if dir.Y > 0 then
        distance = math.min(distance, (bottomRight.Y - start.Y) / dir.Y)
    elseif dir.Y < 0 then
        distance = math.min(distance, (topLeft.Y - start.Y) / dir.Y)
    end
    if distance < MIN_LASER_BEAM_LENGTH then return false end

    local screenStart = WorldToScreenMirrored(start)
    local screenEnd = WorldToScreenMirrored(start + dir * distance)
    if screenStart:Distance(screenEnd) < 1 then return false end

    local r, g, b, a = GetHurtboxColors(GetEnemyHue(entity))
    --local a = LerpHurtbox(key, hurtAlpha)
    if a <= OPACITY_EPSILON then return false end
    local col = Color(r, g, b, a * glowAlphaMul)
    RenderLaserHurtbox(screenStart, screenEnd, halfWidth * hurtScale, col)
    return true
end

-- The tremor's crack wave is its own moving front; direction normally comes from the
-- effect's Rotation (see RenderWaveHurtboxFor). Nearest player is only the last resort
-- when neither Rotation nor committed movement is available.
local function GetNearestPlayerPosition(position)
    local best
    local bestDist = 1e9
    local numPlayers = Game():GetNumPlayers()
    for i = 0, numPlayers - 1 do
        local p = Isaac.GetPlayer(i)
        if p and p.Position then
            local d = p.Position:Distance(position)
            if d < bestDist then
                bestDist = d
                best = p.Position
            end
        end
    end
    return best
end

local function RenderWaveHurtboxFor(key, entity, hurtScale, hurtAlpha, glowAlphaMul)
    -- Track the wave's real position each frame: the game may never set a Velocity on
    -- rock waves, so their travel direction has to be measured from movement.
    local posNow = entity.Position
    local entry = waveMotionCache[key]
    if entry then
        local oldPos = entry.pos
        if oldPos then
            local dx = posNow.X - oldPos.X
            local dy = posNow.Y - oldPos.Y
            if dx * dx + dy * dy > WAVE_POS_EPSILON_SQ then
                local acc = entry.acc
                if not acc then acc = Vector(0, 0) end
                acc.X = acc.X + dx
                acc.Y = acc.Y + dy
                entry.acc = acc
                if acc:LengthSquared() > WAVE_DIR_COMMIT_SQ then
                    acc:Normalized()
                    entry.dir = acc
                    entry.dirSq = 1
                    entry.acc = nil
                end
            else
                entry.acc = nil
            end
        end
        entry.pos = posNow
    else
        entry = { pos = posNow }
        waveMotionCache[key] = entry
    end

    local vel = entity.Velocity
    if vel and vel:LengthSquared() > LENGTH_EPSILON_SQ then
        local dir = vel:Normalized()
        waveMotionCache[key] = { pos = posNow, dir = dir, dirSq = 1 }
        RenderWaveLineFor(key, entity, dir, hurtScale, hurtAlpha, glowAlphaMul)
        return
    end

    if ROCK_WAVE_VARIANTS[entity.Variant] then
        -- Behavior (docs + XML + logs): CRACKWAVE is ANCHORED at the boss (size=0, cd=0,
        -- maxR=0, vel=0,0; Rotation = attack angle). The crack grows in a straight line
        -- from the anchor to the ROOM WALL over the measured real lifetime (the player
        -- only sets the direction, never the length). The API exposes no length or speed
        -- (all fields 0), so both come from real data, see UpdateWaveLifespanMeasure.
        local dir
        local eff = entity.Type == EntityType.ENTITY_EFFECT and entity:ToEffect() or nil
        if eff and eff.Rotation then
            local rad = math.rad(eff.Rotation)
            dir = Vector(math.cos(rad), math.sin(rad))
        end
        if not (dir and dir:LengthSquared() > LENGTH_EPSILON_SQ) then
            dir = entry.dir
        end
        if not (dir and dir:LengthSquared() > LENGTH_EPSILON_SQ) then
            local target = GetNearestPlayerPosition(posNow)
            if target then
                local dvec = target - posNow
                if dvec and dvec:LengthSquared() > LENGTH_EPSILON_SQ then
                    dvec:Normalized()
                    entry.dir = dvec
                    entry.dirSq = 1
                    dir = dvec
                end
            end
        end
        if dir and dir:LengthSquared() > LENGTH_EPSILON_SQ then
            entry.dir = dir
            entry.dirSq = 1
            local anchor = entry.anchor or posNow
            entry.anchor = anchor
            if not entry.spawnFrame then entry.spawnFrame = Game():GetFrameCount() end
            if not entry.targetDist then
                -- The crack ALWAYS travels to the room edge (hard floor tremor): the
                -- player's position only sets the direction via Rotation, never the
                -- length (a dodging player up close must still see it cross the room).
                local room = Game():GetRoom()
                local topLeft = room:GetTopLeftPos()
                local bottomRight = room:GetBottomRightPos()
                local wallLen = WAVE_ROCK_MIN_TRAVEL
                if dir.X > 0 then
                    wallLen = math.max(wallLen, (bottomRight.X - anchor.X) / dir.X)
                elseif dir.X < 0 then
                    wallLen = math.max(wallLen, (topLeft.X - anchor.X) / dir.X)
                end
                if dir.Y > 0 then
                    wallLen = math.max(wallLen, (bottomRight.Y - anchor.Y) / dir.Y)
                elseif dir.Y < 0 then
                    wallLen = math.max(wallLen, (topLeft.Y - anchor.Y) / dir.Y)
                end
                entry.targetDist = wallLen
            end
            local ratio = (Game():GetFrameCount() - entry.spawnFrame) / waveLifeFrames
            ratio = math.max(0, math.min(1, ratio))
            if ratio < 1 then
                local currentLen = math.max(12, entry.targetDist * ratio)
                if RenderWaveLineFor(key, entity, dir, hurtScale, hurtAlpha, glowAlphaMul, currentLen, anchor) then
                    return
                end
            end
        end
    end

    -- No known direction yet: fall back to a plain dot hurtbox.
    local a = LerpHurtbox(key, hurtAlpha)
    if a <= OPACITY_EPSILON then return end
    local sizeX, sizeY = GetHurtboxSizeXY(entity)
    RenderEnemyHurtboxShape({
        pos = WorldToScreenMirrored(entity.Position),
        sizeX = sizeX,
        sizeY = sizeY,
        hue = GetEnemyHue(entity),
    }, hurtScale, a, glowAlphaMul)
end

local function RenderEnemyHurtboxes()
    if not cfg.EnableEnemyHurtbox then return end

    local numPlayers = Game():GetNumPlayers()
    local allDangerous = {}

    if hitboxActive then
        for i = 0, numPlayers - 1 do
            local entries = dangerCache[i]
            if entries then
                for _, entry in ipairs(entries) do
                    local entity = entry.entity
                    local key = GetEntityKey(entity)
                    local skip = false
                    --[[if entity.Type == EntityType.ENTITY_LASER then
                        -- Laser/brimstone indicators are by far the most expensive (dozens
                        -- of dots per beam), so they get their own toggle. Rendering only:
                        -- lasers stay in dangerCache, grazing and activation are unchanged.
                        skip = not cfg.EnableLaserHurtbox
                    end]]--
                    if not skip and cfg.HideInvisibleHurtboxes and entity:ToNPC() ~= nil then
                        -- Enemies that are invisible right now (Nulls fading in/out) must
                        -- not leak their position through a hurtbox. NPCs only: lasers,
                        -- effects and bombs keep their hurtbox whatever their alpha says.
                        skip = IsEntityInvisible(entity)
                            or HARD_HIDDEN_INVISIBLE_TYPES[entity.Type] == true
                    end
                    if skip then
                        -- Drop any stored fade state immediately so no stray/half-faded
                        -- shape is left behind (same treatment as grid hazards below).
                        hurtboxOpacities[key] = nil
                        hurtboxPositions[key] = nil
                    else
                        allDangerous[key] = entity
                        local sizeX, sizeY = GetHurtboxSizeXY(entity)
                        hurtboxPositions[key] = {
                            pos = WorldToScreenMirrored(entity.Position),
                            sizeX = sizeX,
                            sizeY = sizeY,
                            hue = GetEnemyHue(entity),
                        }
                    end
                end
            end
            if cfg.EnableHazardDetection then
                for _, g in ipairs(hazardGridCache[i] or {}) do
                    local key = "g_" .. g.Grid:GetGridIndex()
                    allDangerous[key] = g.Grid
                    local sz = GRID_HURTBOX_SIZE[g.Grid:GetType()] or 1.0
                    hurtboxPositions[key] = {
                        pos = WorldToScreenMirrored(g.Grid.Position),
                        sizeX = sz,
                        sizeY = sz,
                        hue = GRID_HUE,
                    }
                end
            end
        end
    end

    local hurtAlpha = cfg.HurtboxOpacity / 100
    local hurtScale = cfg.HurtboxScale / 100
    local glowAlphaMul = cfg.HurtboxGlow and GLOW_ALPHA_MULT or 1.0

    for key, entity in pairs(allDangerous) do
        if entity:IsBoss() then return end
        if entity.Type == EntityType.ENTITY_LASER then
            RenderLaserHurtboxFor(key, entity, hurtScale, hurtAlpha, glowAlphaMul)
        elseif entity.Type == EntityType.ENTITY_EFFECT and WAVE_ATTACK_VARIANTS[entity.Variant] then
            RenderWaveHurtboxFor(key, entity, hurtScale, hurtAlpha, glowAlphaMul)
        else
            local a = LerpHurtbox(key, hurtAlpha)
            local info = hurtboxPositions[key]
            if a > OPACITY_EPSILON and info then
                RenderEnemyHurtboxShape(info, hurtScale, a, glowAlphaMul)
            end
        end
    end

    for seed, currentOpacity in pairs(hurtboxOpacities) do
        if not allDangerous[seed] then
            -- Grid hazards (red poop, spikes) disappear the moment they are destroyed /
            -- retracted: no lingering fade, so a hazard never "stays visible" after it is gone.
            if seed:sub(1, 2) == "g_" then
                hurtboxOpacities[seed] = nil
                hurtboxPositions[seed] = nil
            else
                local nextOpacity = 0
                if cfg.HurtboxFade then
                    nextOpacity = LerpValue(currentOpacity, 0, HURTBOX_FADE_OUT_SPEED)
                end
                hurtboxOpacities[seed] = nextOpacity
                local info = hurtboxPositions[seed]
                if nextOpacity > OPACITY_EPSILON and info then
                    RenderEnemyHurtboxShape(info, hurtScale, nextOpacity, glowAlphaMul)
                end
                if nextOpacity <= OPACITY_EPSILON then
                    hurtboxOpacities[seed] = nil
                    hurtboxPositions[seed] = nil
                end
            end
        end
    end
end

-- ============================================
-- HUD
-- ============================================
--[[local function RenderGrazeCounter()
    if not cfg.ShowGrazeCounter then return end

    local shouldShow = cfg.GrazeCounterAlwaysVisible
        or Input.IsButtonPressed(Keyboard.KEY_TAB, 0)
    if not shouldShow then return end

    local hud = Game():GetHUD()
    if not hud or not hud:IsVisible() then return end

    local text = "GRAZE: " .. grazeCounter
    local scale = cfg.GrazeCounterScale / 100
    local textWidth = Isaac.GetTextWidth(text) * scale
    local x = (Isaac.GetScreenWidth() - textWidth) / 2
    local y = Isaac.GetScreenHeight() * GRAZE_COUNTER_Y_RATIO
    Isaac.RenderScaledText(text, x, y, scale, scale, 1.0, 1.0, 1.0, GRAZE_COUNTER_ALPHA)
end ]]--

-- ============================================
-- MCM PREVIEW
-- ============================================
local function IsOnOurSettingsPage()
    if not MCM or not MCM.IsVisible then return false end
    if MCM.CurrentCategory then
        return MCM.CurrentCategory.Name == MOD_NAME
    end
    return true
end

local function RenderMCMPreview()
    if not IsOnOurSettingsPage() then return end

    local previewPos = Vector(
        Isaac.GetScreenWidth() - MCM_PREVIEW_RIGHT_MARGIN,
        Isaac.GetScreenHeight() * MCM_PREVIEW_TOP_RATIO
    )
    local hitScale = cfg.HitboxScale / 100 * HITBOX_BASE_SCALE
    local hbEntry = GetHitboxSpriteForSkin(cfg.Skin)
    local hbFinal = Vector(hitScale * hbEntry.normX, hitScale * hbEntry.normY)
    local hbAngle = (cfg.Skin == 3) and 0 or hitboxAngle
    RenderSpriteAt(hbEntry.sprite, previewPos, hbFinal, GetPlayerHitboxColor(1.0), hbAngle)

    if cfg.ShowGrazeZone then
        local gs = cfg.GrazeZoneScale / 100
        local ga = cfg.GrazeZoneOpacity / 100
        local gzEntry = GetGrazeSpriteForSkin(cfg.Skin)
        if cfg.Skin == 1 then
            local full = Color(1, 1, 1, ga)
            local sc = Vector(gs * gzEntry.normX, gs * gzEntry.normY)
            RenderSpriteAt(gzEntry.sprite, previewPos, sc, full, grazeAngle)
            RenderSpriteAt(gzEntry.sprite, previewPos, sc, full, -grazeAngle)
        else
            local angle = (cfg.Skin == 3) and 0 or grazeAngle
            local sc = Vector(gs * gzEntry.normX, gs * gzEntry.normY)
            local color = Color(1, 1, 1, ga)
            RenderSpriteAt(gzEntry.sprite, previewPos, sc, color, angle)
        end
    end

    local hr, hg, hb, ha = GetHurtboxColors(0.0)
    local hurtScale = cfg.HurtboxScale / 100
    local size = hurtScale * 0.8
    --local alpha = cfg.HurtboxOpacity / 100
    local glowAlphaMul = cfg.HurtboxGlow and GLOW_ALPHA_MULT or 1.0
    local hurtPreviewPos = Vector(previewPos.X, previewPos.Y + MCM_PREVIEW_HURTBOX_GAP)
    if cfg.HurtboxSolid then
        RenderSpriteAt(GetHurtboxSprite(), hurtPreviewPos,
            Vector(size * HURTBOX_SOLID_SCALE, size * HURTBOX_SOLID_SCALE), Color(hr, hg, hb, alpha), 0)
        RenderSpriteAt(GetHurtboxSprite(), hurtPreviewPos, Vector(size, size), Color(hr, hg, hb, alpha), 0)
    else
        RenderSpriteAt(GetHurtboxSprite(), hurtPreviewPos,
            Vector(size * HURTBOX_SHADOW_SCALE, size * HURTBOX_SHADOW_SCALE),
            Color(0, 0, 0, alpha * HURTBOX_SHADOW_ALPHA * glowAlphaMul), 0)
        RenderSpriteAt(GetHurtboxSprite(), hurtPreviewPos, Vector(size, size),
            Color(hr, hg, hb, alpha * HURTBOX_FILL_ALPHA * glowAlphaMul), 0)
    end

    local label = "Preview"
    local labelScale = 0.8
    local labelWidth = Isaac.GetTextWidth(label) * labelScale
    Isaac.RenderScaledText(label, previewPos.X - labelWidth / 2,
        previewPos.Y - MCM_PREVIEW_TEXT_GAP, labelScale, labelScale, 1, 1, 1, 0.8)
end

-- ============================================
-- MOD CONFIG MENU
-- ============================================
--[[local function SetupMCM()
    if not MCM then
        MCM = ModConfigMenu
    end
    if not MCM or mcmLoaded then return end
    local BOOLEAN = MCM.OptionType.BOOLEAN
    local NUMBER = MCM.OptionType.NUMBER
    if not BOOLEAN or not NUMBER then return end

    local function AddNumberSetting(category, key, label, min, max, step, info)
        MCM.AddSetting(MOD_NAME, category, {
            Type = NUMBER,
            Default = DEFAULTS[key],
            Minimum = min,
            Maximum = max,
            ModifyBy = step,
            CurrentSetting = function() return cfg[key] end,
            Display = function() return label .. ": " .. cfg[key] end,
            OnChange = function(v) cfg[key] = v end,
            Info = info,
        })
    end

    local function AddPercentSetting(category, key, label, min, max, step, info)
        MCM.AddSetting(MOD_NAME, category, {
            Type = NUMBER,
            Default = DEFAULTS[key],
            Minimum = min,
            Maximum = max,
            ModifyBy = step,
            CurrentSetting = function() return cfg[key] end,
            Display = function() return label .. ": " .. cfg[key] .. "%" end,
            OnChange = function(v) cfg[key] = v end,
            Info = info,
        })
    end

    local function AddBooleanSetting(category, key, label, info)
        MCM.AddSetting(MOD_NAME, category, {
            Type = BOOLEAN,
            Default = DEFAULTS[key],
            CurrentSetting = function() return cfg[key] end,
            Display = function() return label .. ": " .. (cfg[key] and "ON" or "OFF") end,
            OnChange = function(b) cfg[key] = b end,
            Info = info,
        })
    end

    MCM.AddSpace(MOD_NAME, "Activation")
    MCM.AddText(MOD_NAME, "Activation", "--- Activation Mode ---")
    MCM.AddSetting(MOD_NAME, "Activation", {
        Type = NUMBER,
        Default = DEFAULTS.ActivationMode,
        Minimum = ACTIVATION_IN_RANGE,
        Maximum = ACTIVATION_BUTTON,
        ModifyBy = 1,
        CurrentSetting = function() return cfg.ActivationMode end,
        Display = function()
            local names = { "In-Range", "Always", "Proximity", "Button" }
            return "Mode: " .. names[cfg.ActivationMode + 1]
        end,
        OnChange = function(v) cfg.ActivationMode = v end,
        Info = {
            "In-Range: Fade-in from Detect to Activation range",
            "Always: Hitbox always visible",
            "Proximity: ON if enemy within Activation range",
            "Button: Key toggle/hold to show hitbox"
        },
    })
    AddNumberSetting("Activation", "DetectionRange", "Detect Range", 50, 500, 10, {
        "Outer range: hurtboxes appear, grazing enabled",
        "In-Range: hitbox starts fading in at this distance"
    })
    AddNumberSetting("Activation", "ActivationRange", "Activation Range", 10, 300, 5, {
        "Inner range: hitbox fully visible",
        "Proximity: enemy must be within this to show hitbox"
    })
    MCM.AddSetting(MOD_NAME, "Activation", {
        Type = BOOLEAN,
        Default = DEFAULTS.ToggleMode,
        CurrentSetting = function() return cfg.ToggleMode end,
        Display = function() return "Button: " .. (cfg.ToggleMode and "Toggle" or "Hold") end,
        OnChange = function(b) cfg.ToggleMode = b end,
        Info = { "Button mode: Toggle = press once, Hold = hold key" },
    })

    MCM.AddSpace(MOD_NAME, "Activation")
    AddBooleanSetting("Activation", "EnableHazardDetection", "Hazard Detect", { "Show spikes, fire, creep hazards" })
    MCM.AddSetting(MOD_NAME, "Activation", {
        Type = MCM.OptionType.NUMBER,
        Default = DEFAULTS.BossRoomHazardMode,
        Minimum = 0, Maximum = 1, ModifyBy = 1,
        CurrentSetting = function() return cfg.BossRoomHazardMode end,
        Display = function()
            local names = { "Whitelist", "Permissive" }
            return "Boss Room: " .. names[cfg.BossRoomHazardMode + 1]
        end,
        OnChange = function(v) cfg.BossRoomHazardMode = v end,
        Info = {
            "Whitelist: only known creep/wave variants show in boss room",
            "Permissive: any collision-damaging effect in boss room (legacy)",
        },
    })

    MCM.AddSpace(MOD_NAME, "Activation")
    MCM.AddText(MOD_NAME, "Activation", "--- Toggle Key ---")
    MCM.AddSetting(MOD_NAME, "Activation", {
        Type = MCM.OptionType.KEYBIND_KEYBOARD,
        Default = DEFAULTS.ToggleKey,
        CurrentSetting = function() return cfg.ToggleKey end,
        Display = function()
            if cfg.ToggleKey and InputHelper and InputHelper.KeyboardToString[cfg.ToggleKey] then
                return "Key: " .. InputHelper.KeyboardToString[cfg.ToggleKey]
            end
            return "Key: None"
        end,
        OnChange = function(v)
            if v == nil then
                cfg.ToggleKey = DEFAULTS.ToggleKey
            else
                cfg.ToggleKey = v
            end
        end,
        PopupGfx = MCM.PopupGfx.WIDE_SMALL,
        PopupWidth = 280,
        Popup = function()
            return "Press a keyboard key to bind."
        end,
        Info = { "Key to toggle hitbox (Button mode)" },
    })

    MCM.AddSpace(MOD_NAME, "Sound")
    MCM.AddText(MOD_NAME, "Sound", "Sound")
    AddBooleanSetting("Sound", "EnableGrazingSound", "Grazing", { "Grazing sound" })
    AddBooleanSetting("Sound", "EnableDeathSound", "Death", { "Player death sound" })
    AddPercentSetting("Sound", "GrazingVolume", "Graz Vol", 0, 100, 5, { "Grazing volume" })
    AddPercentSetting("Sound", "DeathVolume", "Death Vol", 0, 100, 5, { "Death volume" })

    MCM.AddSpace(MOD_NAME, "Appearance")
    MCM.AddText(MOD_NAME, "Appearance", "--- Hitbox ---")
    AddPercentSetting("Appearance", "HitboxColorR", "R", 0, 100, 5, { "Red" })
    AddPercentSetting("Appearance", "HitboxColorG", "G", 0, 100, 5, { "Green" })
    AddPercentSetting("Appearance", "HitboxColorB", "B", 0, 100, 5, { "Blue" })
    AddPercentSetting("Appearance", "HitboxColorA", "Opacity", 0, 100, 5, { "Opacity" })
    AddPercentSetting("Appearance", "HitboxScale", "Hitbox Scale", 50, 500, 10, { "Hitbox scale (100 = 1.5x)" })
    AddPercentSetting("Appearance", "GrazeZoneScale", "Zone Scale", 50, 500, 10, { "Graze zone scale" })
    AddBooleanSetting("Appearance", "ShowGrazeZone", "Graze Zone", { "Show graze zone" })
    AddPercentSetting("Appearance", "GrazeZoneOpacity", "Zone Opacity", 0, 100, 5, { "Zone opacity" })

    MCM.AddSpace(MOD_NAME, "Appearance")
    MCM.AddText(MOD_NAME, "Appearance", "--- Skin ---")
    MCM.AddSetting(MOD_NAME, "Appearance", {
        Type = MCM.OptionType.NUMBER,
        Default = DEFAULTS.Skin,
        Minimum = 0, Maximum = 3, ModifyBy = 1,
        CurrentSetting = function() return cfg.Skin end,
        Display = function()
            local names = { "Default", "Double", "Boss Circle", "Deltarune SOUL" }
            return "Skin: " .. names[cfg.Skin + 1]
        end,
        OnChange = function(v)
            cfg.Skin = v
            cachedHitboxSkins = {}
            cachedGrazeSkins = {}
        end,
        Info = {
            "Default: original single graze ring (Touhou 8)",
            "Double: same ring rendered twice, 180 deg phase apart (Touhou 7+)",
            "Boss Circle: rectangular sprite, circular alpha (Touhou boss fight)",
            "Deltarune SOUL: heart hitbox + static graze box",
        },
    })
    MCM.AddSetting(MOD_NAME, "Appearance", {
        Type = MCM.OptionType.NUMBER,
        Default = DEFAULTS.BossCircleVariant,
        Minimum = 0, Maximum = 4, ModifyBy = 1,
        CurrentSetting = function() return cfg.BossCircleVariant end,
        Display = function()
            local names = { "Dark Blue", "Blueish", "Chain", "Ghost", "Red" }
            return "Boss Circle: " .. names[cfg.BossCircleVariant + 1]
        end,
        OnChange = function(v)
            cfg.BossCircleVariant = v
            cachedGrazeSkins = {}
        end,
        Hidden = function() return cfg.Skin ~= 2 end,
        Info = { "Variant for Boss Circle skin (visible only when Skin = Boss Circle)" },
    })

    MCM.AddSpace(MOD_NAME, "Appearance")
    MCM.AddText(MOD_NAME, "Appearance", "--- Enemy Hurtboxes ---")
    AddBooleanSetting("Appearance", "EnableEnemyHurtbox", "Hurtbox", { "Show enemy hurtboxes" })
    AddBooleanSetting("Appearance", "EnableLaserHurtbox", "Laser Hurtboxes", {
        "Indicator dots for lasers and brimstone beams",
        "OFF = much better performance when beams are on screen",
        "(grazing and activation still count lasers)",
    })
    AddBooleanSetting("Appearance", "HideInvisibleHurtboxes", "Hide Invisible", {
        "Hide the hurtbox of enemies that are invisible right now",
        "so a hurtbox never reveals them (Nulls in curse rooms)",
    })
    AddPercentSetting("Appearance", "HurtboxOpacity", "Hurtbox Opacity", 5, 100, 5, { "Hurtbox transparency" })
    AddPercentSetting("Appearance", "HurtboxScale", "Hurtbox Scale", 30, 300, 10, { "Hurtbox size multiplier" })
    AddNumberSetting("Appearance", "CircleDashedThreshold", "Dashed Circle Size", 1, 8, 0.5, {
        "Circular hurtboxes bigger than this (radius px = value x 8)",
        "render as a dashed dot ring instead of the stretched sprite",
        "(Hush, Mom, Mega Satan...) - tune visually"
    })
    AddBooleanSetting("Appearance", "HurtboxDynamicHue", "Dynamic Hue",
        { "Color varies by enemy type. OFF = use manual RGB" })
    AddBooleanSetting("Appearance", "HurtboxGlow", "Glow", { "Extra bright and opaque hurtboxes for max visibility" })
    AddBooleanSetting("Appearance", "HurtboxSolid", "Solid", { "Intense solid hurtbox, uses custom color" })
    AddBooleanSetting("Appearance", "HurtboxFade", "Hurtbox Fade",
        { "Fade hurtboxes in/out on range change", "OFF = instant appear/disappear" })
    AddPercentSetting("Appearance", "HurtboxColorR", "Hurt R", 0, 100, 5, { "Red (when Dynamic Hue OFF)" })
    AddPercentSetting("Appearance", "HurtboxColorG", "Hurt G", 0, 100, 5, { "Green (when Dynamic Hue OFF)" })
    AddPercentSetting("Appearance", "HurtboxColorB", "Hurt B", 0, 100, 5, { "Blue (when Dynamic Hue OFF)" })

    MCM.AddSpace(MOD_NAME, "HUD")
    MCM.AddText(MOD_NAME, "HUD", "--- Graze Counter ---")
    AddBooleanSetting("HUD", "ShowGrazeCounter", "Counter", { "Show graze counter" })
    AddBooleanSetting("HUD", "GrazeCounterAlwaysVisible", "Counter Always", { "Always show or only with map" })
    AddPercentSetting("HUD", "GrazeCounterScale", "Counter Scale", 50, 200, 10, { "Counter scale" })

    MCM.AddSpace(MOD_NAME, "Info")
    MCM.AddText(MOD_NAME, "Info", "Touhou Hitbox v" .. MOD_VERSION)
    MCM.AddSetting(MOD_NAME, "Info", {
        Type = BOOLEAN,
        Default = false,
        CurrentSetting = function() return false end,
        Display = function() return ">> RESET DEFAULTS <<" end,
        OnChange = function(b)
            if b then
                for k, v in pairs(DEFAULTS) do cfg[k] = v end
            end
        end,
        Info = { "Reset all settings" },
    })

    mcmLoaded = true
end]]--

-- ============================================
-- CALLBACKS
-- ============================================
function mod.OnGameStart(_, continued)

    if not PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_SPIDER_MOD, true) then return end
    --LoadConfig()
    isGameStarted = true
    --if not continued then
    --    grazeCounter = 0
    --end
    playerOpacities = {}
    hurtboxOpacities = {}
    hurtboxPositions = {}
    --grazeCooldowns = {}
    dangerCache = {}
    hazardGridCache = {}
    dangerCacheFrame = -999
    dogmaPhase2Frame = -1
    dogmaPhase2Active = false
    enemyCastFireKeys = {}
    waveMotionCache = {}
    hitboxAngle = 0
    grazeAngle = 0
    --grazeFlash = {}
    --SetupMCM()

    mod:AddCallback(ModCallbacks.MC_POST_UPDATE, mod.OnUpdate)
    mod:AddCallback(ModCallbacks.MC_POST_RENDER, mod.OnRender)
    mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, mod.OnNewRoom)
    mod:AddCallback(ModCallbacks.MC_PRE_GAME_EXIT, mod.OnGameExit)

end

mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, mod.OnGameStart, CollectibleType.COLLECTIBLE_SPIDER_MOD)
mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, mod.OnGameStart)

function mod.OnGameExit(_)
    --SaveConfig()
    isGameStarted = false
    cachedHitboxSprite = nil
    --cachedGrazeSprite = nil
    cachedHurtboxSprite = nil
    cachedHitboxSkins = {}
    --cachedGrazeSkins = {}
end


function mod.OnItemRemoval(_)
    if PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_SPIDER_MOD, true) then return end
    --SaveConfig()
    isGameStarted = false
    cachedHitboxSprite = nil
    --cachedGrazeSprite = nil
    cachedHurtboxSprite = nil
    cachedHitboxSkins = {}
    --cachedGrazeSkins = {}
    mod:RemoveCallback(ModCallbacks.MC_POST_UPDATE, mod.OnUpdate)
    mod:RemoveCallback(ModCallbacks.MC_POST_RENDER, mod.OnRender)
    mod:RemoveCallback(ModCallbacks.MC_POST_NEW_ROOM, mod.OnNewRoom)
    mod:RemoveCallback(ModCallbacks.MC_PRE_GAME_EXIT, mod.OnGameExit)

end

mod:AddCallback(ModCallbacks.MC_POST_TRIGGER_COLLECTIBLE_REMOVED, mod.OnItemRemoval, CollectibleType.COLLECTIBLE_SPIDER_MOD)

function mod.OnUpdate(_)
    if not isGameStarted then return end

    UpdateWaveLifespanMeasure()

    if Game():GetFrameCount() % DETECTION_THROTTLE ~= 0 then return end

    RefreshDangerCache()

    local numPlayers = Game():GetNumPlayers()
    -- The Tainted Lazarus Birthright clone never grazes: it has no hitbox of its own, so it
    -- must not earn graze points either.
    local ignored = GetIgnoredPlayerIndexes()
    --[[for i = 0, numPlayers - 1 do
        if not ignored[i] then
            ProcessGrazing(Isaac.GetPlayer(i), dangerCache[i] or {}, i)
        end
    end]]--
end


function mod.OnRender(_)
    if not isGameStarted then return end

    RefreshDangerCache()

    hitboxAngle = hitboxAngle + HITBOX_ROT_SPEED
    grazeAngle = grazeAngle - GRAZE_ROT_SPEED

    RenderMCMPreview()

    if MCM and MCM.IsVisible then return end
    if Game():IsPaused() then return end

    if cfg.ActivationMode == ACTIVATION_BUTTON then
        local keyPressed = IsToggleKeyPressed(cfg.ToggleKey)
        if cfg.ToggleMode then
            if keyPressed and not prevToggleKey then
                buttonPressed = not buttonPressed
            end
        else
            buttonPressed = keyPressed
        end
        prevToggleKey = keyPressed
    end
    hitboxActive = not (cfg.ActivationMode == ACTIVATION_BUTTON and not buttonPressed)

    local numPlayers = Game():GetNumPlayers()
    -- Set up front so the clone slots never render (no hitbox / graze zone for the
    -- invincible Tainted Lazarus Birthright clone, see GetIgnoredPlayerIndexes).
    local ignored = GetIgnoredPlayerIndexes()
    for i = 0, numPlayers - 1 do
        local player = Isaac.GetPlayer(i)
        local entries = dangerCache[i]
        local targetOpacity = 1.0

        if cfg.ActivationMode == ACTIVATION_BUTTON then
            -- Button mode: visibility is gated entirely by the toggle/hold key.
            -- The opacity fade goes through LerpOpacity so the hitbox does not pop.
            targetOpacity = buttonPressed and 1.0 or 0.0
        elseif cfg.ActivationMode == ACTIVATION_IN_RANGE then
            local closest = cfg.DetectionRange
            if entries then
                for _, entry in ipairs(entries) do
                    if entry.dist < closest then closest = entry.dist end
                end
            end
            -- Grid hazards (spikes, red poop) also fade the player hitbox in.
            if cfg.EnableHazardDetection then
                for _, grid in ipairs(hazardGridCache[i] or {}) do
                    if grid.Dist < closest then closest = grid.Dist end
                end
            end
            targetOpacity = CalcOpacity(closest)
        elseif cfg.ActivationMode == ACTIVATION_PROXIMITY then
            targetOpacity = 0.0
            if entries then
                for _, entry in ipairs(entries) do
                    if entry.dist <= cfg.ActivationRange then
                        targetOpacity = 1.0
                        break
                    end
                end
            end
            if targetOpacity == 0.0 and cfg.EnableHazardDetection then
                for _, grid in ipairs(hazardGridCache[i] or {}) do
                    if grid.Dist <= cfg.ActivationRange then
                        targetOpacity = 1.0
                        break
                    end
                end
            end
        end

        local opacity = LerpOpacity(i, targetOpacity)
        -- The invincible Tainted Lazarus Birthright clone renders nothing at all: no player
        -- hitbox and no graze zone (it is not a hurt player, it just follows you around).
        if not ignored[i] and opacity > OPACITY_EPSILON then
            --RenderPlayerGrazeZone(player, opacity, i)
            RenderPlayerHitbox(player, opacity)
        end
    end

    if hitboxActive then
        RenderEnemyHurtboxes()
    end
    --RenderGrazeCounter()
end


--[[function mod.OnPlayerDeath(_, _entity)
    if cfg.EnableDeathSound then
        SFXManager():Play(sndDeath, cfg.DeathVolume / 100)
    end
end

mod:AddCallback(ModCallbacks.MC_POST_ENTITY_KILL, mod.OnPlayerDeath, EntityType.ENTITY_PLAYER)]]--

function mod.OnNewRoom(_)
    hurtboxPositions = {}
    hurtboxOpacities = {}
--    grazeCooldowns = {}
    dangerCache = {}
    hazardGridCache = {}
    dangerCacheFrame = -999
    enemyCastFireKeys = {}
    waveMotionCache = {}
    waveSeenFrame = {}
end
mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, mod.OnNewRoom, CollectibleType.COLLECTIBLE_SPIDER_MOD)

return mod
