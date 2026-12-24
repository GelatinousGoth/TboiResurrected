local function BossRushRestartEnabler()

local BossRushRestart = {}
local mod = IsaacReflourished
local save = mod.SaveManager



function BossRushRestart.WaveStart(isBossAmbush)
    if not isBossAmbush then return end
    if Game():GetRoom():GetType() ~= RoomType.ROOM_BOSSRUSH then return end
    save.GetFloorSave().StartedBossRush = true
end
mod:AddCallback(ModCallbacks.MC_POST_START_AMBUSH_WAVE, BossRushRestart.WaveStart)


function BossRushRestart:EnterRoom()

    if Game():GetRoom():GetType() ~= RoomType.ROOM_BOSSRUSH then return end

    Isaac.CreateTimer(function()
    Isaac.CreateTimer(function()
        local started = save.GetFloorSave().StartedBossRush or false
        if started then
            Ambush.StartChallenge()
        end
    end, 2, 1, false)
    end, 1, 1, false)
end
mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, BossRushRestart.EnterRoom)




end
return BossRushRestartEnabler()