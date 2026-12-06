--A custom-made API by me (Jaemspio) for the purpose of changing waves on the "Catherdal"
--And adapted into Rep+ (with the power of Repentogon) by Xxlucia07xX


local mod = gcath
local game = Game()
local waveCount = 0
local layouts = {}
local bossLayouts = {}
local l = {}
local doneLayouts = {}
local doneBossLayouts = {}

local function reset()
  waveCount = 0
end
mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, reset)
mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, reset)


function l:createLayout(name, weight) --Weight does nothing currently, but I'll add it some day
  if not name then error("[LayoutAPI] No specified name for wave!", 2) end
  if type(name) ~= "string" then error("[LayoutAPI] String expected, got: "..type(str), 2) end
  for i=1, #layouts do
	if layouts[i].Name == name then
	  error("[LayoutAPI] Layout name "..name.." is already taken!", 2)
	  return
	end
  end
  table.insert(layouts, {Name = name, Enemies = {}, Weight = weight or 1})
end

function l:addToLayout(lName, grid, typ, var, subT)
  if not typ then error("[LayoutAPI] No specified type! Cannot add to layout!", 2) end
  for i=1, #layouts do
	if layouts[i].Name == lName then
	  table.insert(layouts[i].Enemies, {Grid = grid, Type = typ, Var = var or 0, SubT = subT or 0})
	  return
	end
  end
  error("[LayoutAPI] No layout named "..lName.."!", 2)
end

function l:createBossLayout(name, nightmare, weight)
  if not name then error("[LayoutAPI] No specified name for boss wave!", 2) end
  if type(name) ~= "string" then error("[LayoutAPI] String expected, got: "..type(str), 2) end
  for i=1, #bossLayouts do
	if bossLayouts[i].Name == bossLayouts then
	  error("[LayoutAPI] Boss layout name "..name.." is already taken!", 2)
	  return
	end
  end
  table.insert(bossLayouts, {Name = name, Enemies = {}, Weight = weight or 1, Nightmare = nightmare or false})
end

function l:addToBossLayout(lName, grid, typ, var, subT)
  if not typ then error("[LayoutAPI] No specified type! Cannot add to boss layout!", 2) end
  for i=1, #bossLayouts do
	if bossLayouts[i].Name == lName then
	  table.insert(bossLayouts[i].Enemies, {Grid = grid, Type = typ, Var = var or 0, SubT = subT or 0})
	  return
	end
  end
  error("[LayoutAPI] No boss layout named "..lName.."!", 2)
end

function l:getLayoutsNum()
  return #layouts
end

function l:getBossLayoutsNum()
  return #bossLayouts
end

local deadman = Isaac.GetEntityTypeByName("Deadman Danny From Deadlock")
local deadvan = Isaac.GetEntityVariantByName("Deadman Danny From Deadlock")

local function spawnNewWave()
  local room = Game():GetRoom()
  local rng = RNG()
  rng:SetSeed(room:GetSpawnSeed(), 35)
  if #layouts > 0 then
	::start::
	local rand = layouts[rng:RandomInt(#layouts) + 1]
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
	  local data = eff:GetData()
	  data.dontRemove = true
	  data.enemy = {enemy.Type, enemy.Var, enemy.SubT, room:GetGridPosition(enemy.Grid)}
	end
  end
end

local function spawnBossWave(nightmare)
  local room = Game():GetRoom()
  local rng = RNG()
  rng:SetSeed(room:GetSpawnSeed(), 35)
  if #bossLayouts > 0 then
	::start2::
	local rand = bossLayouts[rng:RandomInt(#bossLayouts) + 1]
	for _, lay in ipairs(doneBossLayouts) do
	  if lay == rand.Name then
		goto start2
	  end
	end
	table.insert(doneBossLayouts, rand.Name)
	if rand.Nightmare and not nightmare then goto start2 end
	if not rand.Nightmare and nightmare then goto start2 end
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
	  spawnBossWave(waveCount == Game():GetGreedWavesNum())
	elseif did then
	  preventDoorOpen()
	  spawnNewWave()
	end
  end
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