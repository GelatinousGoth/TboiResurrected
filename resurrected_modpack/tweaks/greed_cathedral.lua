local TR_Manager = require("resurrected_modpack.manager")


local mod = TR_Manager:RegisterMod("Greed Cathedral", 1)
gcath = mod
local this = {}
local game = Game()
local music = MusicManager()
local layoutAPI = include('resurrected_modpack.tweaks.greed_cathedral.layout_override_api')

this.cath = false

function mod.GetLayoutAPI()
  return layoutAPI
end

function mod.isGoingToCath()
  return this.cath
end

include("resurrected_modpack.tweaks.greed_cathedral.waves")
include("resurrected_modpack.tweaks.greed_cathedral.fiend waves")

local function isRock(gridEntity)
  return gridEntity:GetType() == 2 or gridEntity:GetType() == 4 or gridEntity:GetType() == 5 or gridEntity:GetType() == 6 or gridEntity:GetType() == 22 or gridEntity:GetType() >= 24
end

local function clearRoom(room) --Clears the room
  for i = 0, room:GetGridSize() do
	local gridEntity = room:GetGridEntity(i)
	if gridEntity and gridEntity:GetType() ~= GridEntityType.GRID_DOOR and gridEntity:GetType() ~= GridEntityType.GRID_WALL then
	  room:RemoveGridEntity(i, 0, true)
	end
  end
  for _, entity in pairs(Isaac.GetRoomEntities()) do
	if entity.Type >= 10 or entity.Type == 5 or entity.Type == 4 then
	  entity:Remove()
	end
  end
  room:Update()
end

local function replaceDecor(room)
  for i = 0, room:GetGridSize() do
	local gridEntity = room:GetGridEntity(i)
	if gridEntity and gridEntity:GetType() == GridEntityType.GRID_DECORATION then --Props
	  local sprite = gridEntity:GetSprite()
	  sprite:ReplaceSpritesheet(0, "gfx/grid/props_10_cathedral.png")
	  sprite:LoadGraphics()
	elseif gridEntity and isRock(gridEntity) then --Rocks
	  local sprite = gridEntity:GetSprite()
	  sprite:ReplaceSpritesheet(0, "gfx/grid/rocks_cathedral.png")
	  sprite:LoadGraphics()
	end
  end
end

function this:onNewRoom()
  local room = game:GetRoom()
  local level = game:GetLevel()
  if not game:IsGreedMode() then return nil end
  if room:GetType() == RoomType.ROOM_GREED_EXIT and level:GetStage() == LevelStage.STAGE4_GREED and level:GetStageType() <= 2 then --Gives you a choice
	clearRoom(room)
	if not room:IsClear() then room:SetClear(true) end
	Isaac.GridSpawn(17, 0, room:GetGridPosition(65))
	Isaac.Spawn(1000, 39, 0, room:GetGridPosition(69), Vector(0, 0), nil)
  end
  if not (level:GetStage() == 5 and level:GetStageType() == 1) then return end
  if room:GetBackdropType() == BackdropType.SHEOL and room:GetType() ~= RoomType.ROOM_CURSE and room:GetType() ~= RoomType.ROOM_DEVIL then
	--Game():ShowHallucination(0, BackdropType.CATHEDRAL) --I don't know what you're talking about, this is definatly the Cathedral and not just an illusion
	Isaac.SetCurrentFloorBackdrop(BackdropType.CATHEDRAL) --I know what I'm talking about.
	Isaac.SetCurrentFloorName("Cathedral")
	SFXManager():Stop(SoundEffect.SOUND_DEATH_CARD)
	replaceDecor(room)
  end
  if room:GetType() == RoomType.ROOM_GREED_EXIT then
	for i = 0, 8 do
	  local door = room:GetDoor(i)
	  if door and door.TargetRoomType ~= RoomType.ROOM_SUPERSECRET then
		local doorSprite = room:GetDoor(i):GetSprite()
		for i = 0, doorSprite:GetLayerCount() do
		  doorSprite:ReplaceSpritesheet(i, "gfx/grid/door_22_cathedraldoor.png")
		end
		doorSprite:LoadGraphics()
	  end
	end
  end
end
mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, this.onNewRoom)


--thx pixelplz, sorry for magic numbers
function this:PreventFFReplacementBG(type, var, subt, pos, vel, spawner, seed)
	if FiendFolio and type == 150 and var == 1000 then
		return {EntityType.ENTITY_EFFECT, StageAPI.E.DeleteMeEffect.V, 0, seed}
	end
end

function this:PreventFFPoops(pos)
	Isaac.GridSpawn(GridEntityType.GRID_POOP, GridPoopVariant.HOLY, game:GetRoom():GetGridPosition(pos), true)
end

function this:PreventFFReplacementCursedPoop(type, var, subt, pos, vel, spawner, seed)
	if FiendFolio and type == FiendFolio.FFID.Grid and var == 1026 then
		this:PreventFFPoops(pos)
		return {EntityType.ENTITY_EFFECT, StageAPI.E.DeleteMeEffect.V, 0, seed}
	end
end

function this:PreventFFReplacementEvilPoop(type, var, subt, pos, vel, spawner, seed)
	if FiendFolio and type == FiendFolio.FFID.Poop and var == 1037 then
		this:PreventFFPoops(pos)
		return {EntityType.ENTITY_EFFECT, StageAPI.E.DeleteMeEffect.V, 0, seed}
	end
end


function this:onNewLevel()
  if not game:IsGreedMode() then return nil end
  if this.cath == true then
	this.cath = false
	if gplan then gplan.SkipNextFloor() end
	Isaac.ExecuteCommand("stage 5a")
  end
end
mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, this.onNewLevel)

function this:onPlayerUpdate(player)
  local room = game:GetRoom()
  local level = game:GetLevel()
  if not game:IsGreedMode() then return nil end
  if room:GetType() == RoomType.ROOM_GREED_EXIT and player:GetSprite():IsPlaying("LightTravel") then
	this.cath = true
  end
  --lord help me
  if music:GetCurrentMusicID() == Music.MUSIC_SHEOL and level:GetStage() == 5 and level:GetStageType() == 1 then
	music:Play(Music.MUSIC_CATHEDRAL, 0)
	music:UpdateVolume()
  end
  if RoomConfig.GetStage(StbType.SHEOL):GetMusic() == Music.MUSIC_SHEOL and level:GetStage() == 5 and level:GetStageType() == 1 then
	RoomConfig.GetStage(StbType.SHEOL):SetMusic(Music.MUSIC_CATHEDRAL)
  else
	RoomConfig.GetStage(StbType.SHEOL):SetMusic(Music.MUSIC_SHEOL)
  end
end
mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, this.onPlayerUpdate)

function this:ReplaceNightmare()
	local pathprogress = "gfx/ui/stage/progress"
	local pathground = "gfx/ui/boss/bossspot_10_cathedral.png"
	--gracias jsg, xd
	if this.cath == true then
		NightmareScene.GetProgressBarSprite():ReplaceSpritesheet(0, pathprogress.. "_cath.png", true)
		NightmareScene.GetBackgroundSprite():ReplaceSpritesheet(3, pathground, true)
		mod:AddPriorityCallback(ModCallbacks.MC_PRE_ROOM_ENTITY_SPAWN, -math.huge, this.PreventFFReplacementBG)
		mod:AddPriorityCallback(ModCallbacks.MC_PRE_ROOM_ENTITY_SPAWN, -math.huge, this.PreventFFReplacementCursedPoop)
		mod:AddPriorityCallback(ModCallbacks.MC_PRE_ROOM_ENTITY_SPAWN, -math.huge, this.PreventFFReplacementEvilPoop)

	else
		NightmareScene.GetProgressBarSprite():ReplaceSpritesheet(0, pathprogress.. ".png", true)
		mod:RemoveCallback(ModCallbacks.MC_PRE_ROOM_ENTITY_SPAWN, this.PreventFFReplacementBG)
		mod:RemoveCallback(ModCallbacks.MC_PRE_ROOM_ENTITY_SPAWN, this.PreventFFReplacementCursedPoop)
		mod:RemoveCallback(ModCallbacks.MC_PRE_ROOM_ENTITY_SPAWN, this.PreventFFReplacementEvilPoop)
	end
end
mod:AddCallback(ModCallbacks.MC_POST_NIGHTMARE_SCENE_SHOW, this.ReplaceNightmare)
