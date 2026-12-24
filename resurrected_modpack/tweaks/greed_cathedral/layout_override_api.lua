--A custom-made API by me (Jaemspio) for the purpose of changing waves on the "Catherdal"
--And adapted into Rep+ (with the power of Repentogon) by Xxlucia07xX


local mod = gcath
local game = Game()
local sfx = SFXManager()
local waveCount = 0
local layouts = {}
local bossLayouts = {}
local l = {}
local doneLayouts = {}
local doneBossLayouts = {}

local function reset(isContinued)
  if isContinued then return end
  waveCount = 0
end
mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, reset)
mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, reset)

mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, function(_, isContinued)
	if isContinued then return end
  doneLayouts = {}
  doneBossLayouts = {}
  layouts = {}
  bossLayouts = {}
	include("resurrected_modpack.tweaks.greed_cathedral.waves")
	include("resurrected_modpack.tweaks.greed_cathedral.fiend waves")
	include("resurrected_modpack.tweaks.greed_cathedral.oldwaves")
end)

local function printWarn(warning)
    Console.PrintWarning("[LayoutAPI] [WARN] " .. warning)
    Isaac.DebugString("[LayoutAPI] [WARN] " .. warning .. "\n")
end

local function printError(err, level)
  error("[LayoutAPI] " .. err, level)
end

function l:createLayout(name, difficulty) --Difficulty (used to be known as Weight) DOES SOMETHING!!! YAHOOOOO!!! (lucia did this)
  if not name then printError("No specified name for wave!", 2) end
  if not difficulty then printWarn("No specified difficulty for wave named ".. name .. "! Setting difficulty to 1."); difficulty = 1 end
  if type(name) ~= "string" then printError("String expected, got: "..type(name), 2) end
  if type(difficulty) ~= "number" then printError("Number expected, got: "..type(difficulty), 2) end
  if difficulty < 1 or difficulty > 3 then printError("Difficulty has to be a number between 1 and 3! Specified number: "..tostring(difficulty), 2) end
  for i=1, #layouts do
	if layouts[i].Name == name then
	  printError("Layout name "..name.." is already taken!", 2)
	  return
	end
  end
  table.insert(layouts, {Name = name, Enemies = {}, Difficulty = difficulty})
end

function l:addToLayout(lName, grid, typ, var, subT)
  if not typ then printError("No specified type! Cannot add to layout!", 2) end
  for i=1, #layouts do
	if layouts[i].Name == lName then
	  table.insert(layouts[i].Enemies, {Grid = grid, Type = typ, Var = var or 0, SubT = subT or 0})
	  return
	end
  end
  printError("No layout named "..lName.."!", 2)
end

function l:createBossLayout(name, nightmare, difficulty)
  if not name then printError("No specified name for wave!", 2) end
  if not difficulty then
    if nightmare then difficulty = 3 else difficulty = 1 end
    printWarn("No specified difficulty for wave named ".. name .. "! Setting difficulty to ".. tostring(difficulty).. ".")
  end
  if type(name) ~= "string" then printError("String expected, got: "..type(name), 2) end
  if type(difficulty) ~= "number" then printError("Number expected, got: "..type(difficulty), 2) end
  if difficulty < 1 or difficulty > 3 then printError("Difficulty has to be a number between 1 and 3! Specified number: "..tostring(difficulty), 2) end

  for i=1, #bossLayouts do
	if bossLayouts[i].Name == bossLayouts then
	  printError("Boss layout name "..name.." is already taken!", 2)
	  return
	end
  end

  if nightmare then difficulty = 3 end

  table.insert(bossLayouts, {Name = name, Enemies = {}, Difficulty = difficulty or 1})
end

function l:addToBossLayout(lName, grid, typ, var, subT)
  if not typ then printError("No specified type! Cannot add to boss layout!", 2) end
  for i=1, #bossLayouts do
	if bossLayouts[i].Name == lName then
	  table.insert(bossLayouts[i].Enemies, {Grid = grid, Type = typ, Var = var or 0, SubT = subT or 0})
	  return
	end
  end
  printError("No boss layout named "..lName.."!", 2)
end

function l:getLayoutsNum()
  return #layouts
end

function l:getBossLayoutsNum()
  return #bossLayouts
end

local deadman = Isaac.GetEntityTypeByName("Deadman Danny From Deadlock")
local deadvan = Isaac.GetEntityVariantByName("Deadman Danny From Deadlock")

local spawnLayouts = {[1] = {}, [2] = {}, [3] = {}}
local bossSpawnLayouts = {[1] = {}, [2] = {}, [3] = {}}

local function buildDifficultyTables()
  for k, v in pairs(layouts) do
    table.insert(spawnLayouts[v.Difficulty], v)
  end
  for k, v in pairs(bossLayouts) do
    table.insert(bossSpawnLayouts[v.Difficulty], v)
  end
end

--i cant be bothered to do this better its 3 am
local waveDifficulties = {
  [1] = 1,
  [2] = 1,
  [3] = 1,
  [4] = 2,
  [5] = 2,
  [6] = 2,
  [7] = 3,
  [8] = 3,
  [9] = 3,
}

local function getWaveDifficulty(currentWave)
  return waveDifficulties[currentWave]
end

local function getBossWaveDifficulty(gameDifficulty, currentWave)
  local waveDifficulty = 0
  if gameDifficulty then
    waveDifficulty = currentWave - 9
  else
    waveDifficulty = currentWave - 8
  end
  return waveDifficulty
end

local function spawnNewWave(currentWave)
  local room = game:GetRoom()
  local rng = RNG()
  rng:SetSeed(room:GetSpawnSeed(), 35)
  local useLayouts = spawnLayouts[getWaveDifficulty(currentWave)]
  if #useLayouts > 0 then
	::start::
	local rand = useLayouts[rng:RandomInt(#useLayouts) + 1]
	for _, lay in pairs(doneLayouts) do
	  if lay == rand.Name then
		goto start
	  end
	end
	table.insert(doneLayouts, rand.Name)
	for _, enemy in pairs(rand.Enemies) do
	  local gridEntity = room:GetGridEntity(enemy.Grid)
	  if gridEntity then gridEntity:Destroy(true) end
	  local eff = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.TARGET, 0, room:GetGridPosition(enemy.Grid), Vector.Zero, nil)
	  local effs = eff:GetSprite()
	  effs:Load("gfx/1000.203_spawn pentagram.anm2", true)
	  effs:Play("Summon")
	  effs:Update()
    eff.SpriteScale = Vector.One * EntityConfig.GetEntity(enemy.Type):GetCollisionRadius() / 16
    eff.SortingLayer = SortingLayer.SORTING_BACKGROUND
    sfx:Play(SoundEffect.SOUND_SUMMON_PENTA)
	  local data = eff:GetData()
	  data.dontRemove = true
	  data.enemy = {enemy.Type, enemy.Var, enemy.SubT, room:GetGridPosition(enemy.Grid)}
	end
  end
end

local function spawnBossWave(currentWave)
  local room = Game():GetRoom()
  local rng = RNG()
  rng:SetSeed(room:GetSpawnSeed(), 35)
  local useLayouts = bossSpawnLayouts[getBossWaveDifficulty(game:IsHardMode(),currentWave)]
  if #useLayouts > 0 then
	::start2::
	local rand = useLayouts[rng:RandomInt(#useLayouts) + 1]
	for _, lay in ipairs(doneBossLayouts) do
	  if lay == rand.Name then
		goto start2
	  end
	end
	table.insert(doneBossLayouts, rand.Name)
	for _, enemy in ipairs(rand.Enemies) do
	  local gridEntity = room:GetGridEntity(enemy.Grid)
	  if gridEntity then gridEntity:Destroy(true) end
	  local eff = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.TARGET, 0, room:GetGridPosition(enemy.Grid), Vector.Zero, nil)
	  local effs = eff:GetSprite()
	  effs:Load("gfx/1000.203_spawn pentagram.anm2", true)
	  effs:Play("Boss Summon")
	  effs:Update()
	  local data = eff:GetData()
	  data.dontRemove = true
	  data.enemy = {enemy.Type, enemy.Var, enemy.SubT, room:GetGridPosition(enemy.Grid)}
	  data.waveTimer = game:GetRoom():GetGreedWaveTimer()
	end
  end
end
local function isBlacklist(npc)
  return npc.Type == 960 or npc.Type == 33 or npc.Type == deadman --For fireplaces and wardrobes and deadmans
end

--this shouldn't've taken as much time as it did to do 
local function preventDoorOpen()
  local entity = Isaac.Spawn(deadman, deadvan, 0, Vector.Zero, Vector.Zero, nil)
  entity:GetData().dontRemove = true
end

mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, function(_, entity)
  if entity.FrameCount == 32 then
  entity:Remove()
  else
  entity.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
  entity:AddEntityFlags(
    EntityFlag.FLAG_NO_STATUS_EFFECTS |
    EntityFlag.FLAG_NO_TARGET |
    EntityFlag.FLAG_DONT_OVERWRITE |
    EntityFlag.FLAG_NO_REWARD |
    EntityFlag.FLAG_NO_PLAYER_CONTROL |
    EntityFlag.FLAG_NO_QUERY |
    EntityFlag.FLAG_HIDE_HP_BAR
  )
  entity:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
  entity.Visible = false
  end
end, deadman)

mod:AddCallback(ModCallbacks.MC_POST_UPDATE, function()
  local room = game:GetRoom()
  local level = game:GetLevel()
  if game:GetRoom():GetRoomShape() ~= 4 then return end
  if game:IsGreedMode() and waveCount ~= level.GreedModeWave and level:GetStage() == 5 and level:GetStageType() == 1 then
	waveCount = level.GreedModeWave
	local enemyList = {}
	local did = false
	for _, entity in pairs(Isaac.GetRoomEntities()) do
	  if entity:GetData().toRemove then
		entity:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
		entity:Remove()
		did = true
	  end
	end
	if did and waveCount >= Game():GetGreedBossWaveNum() then
	  preventDoorOpen()
	  spawnBossWave(waveCount)
	elseif did then
	  preventDoorOpen()
    spawnNewWave(waveCount)
	end
  end
end)

mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED,  function(_, isContinued)
  if isContinued then return end
  buildDifficultyTables()
end)

mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, function()
  doneLayouts = {}
  doneBossLayouts = {}
end)

mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, function(_, npc)
  if not game:IsGreedMode() then return end
  if isBlacklist(npc) then return end
  local data = npc:GetData()
  if data.toRemove and npc.FrameCount >= 2 then --It's been 2 frames, we're good
	data.toRemove = false
	npc.Visible = true
  end
end)

mod:AddCallback(ModCallbacks.MC_POST_ENTITY_REMOVE, function (_, entity)
  if not game:IsGreedMode() then return end

  local effect = entity:ToEffect()
  if not effect then return end -- fuck you vs code
  if not effect.Variant == EffectVariant.TARGET then return end

  local data = effect:GetData()
  if not data.dontRemove then return end

  local em = Isaac.Spawn(data.enemy[1], data.enemy[2], data.enemy[3], data.enemy[4], Vector.Zero, nil)
  sfx:Play(SoundEffect.SOUND_SUMMON_WAVE)
  em:GetData().dontRemove = true
  em:AddEntityFlags(EntityFlag.FLAG_AMBUSH)

end, EntityType.ENTITY_EFFECT)

mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, function (_, eff)
  local data = eff:GetData()
  if not data.dontRemove then return end
  if eff:GetSprite():IsPlaying() then return end
  eff:Remove()
end, EffectVariant.TARGET)

mod:AddCallback(ModCallbacks.MC_POST_NPC_INIT, function(_, npc) --Here npcs will await approval. If 2 frames go by and a new wave hasn't started, they will spawn like normal. Otherwises, they will be removed
  local level = game:GetLevel()
  if not game:IsGreedMode() or level:GetStage() ~= 5 or level:GetStageType() ~= 1 then return end
  if isBlacklist(npc) then return end
  if game:GetRoom():GetRoomShape() ~= 4 then return end
  local data = npc:GetData()
  if not data.dontRemove then
	data.toRemove = true
	npc.Visible = false
  end
end)

mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, function(_, effect) -- Pentagram effects get removed ON SIGHT.
  local level = game:GetLevel()
  if not game:IsGreedMode() or level:GetStage() ~= 5 or level:GetStageType() ~= 1 then return end
  if game:GetRoom():GetRoomShape() ~= 4 then return end
  local data = effect:GetData()
  if not data.dontRemove then
	data.toRemove = true
	effect.Visible = false
  end
end, EffectVariant.SPAWN_PENTAGRAM)

return l