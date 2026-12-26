local layoutAPI = gcath.GetLayoutAPI()

local waves = {}

function waves:LoadWaves()
if not gcath.sd then gcath.sd = {}
if gcath.sd.toggleWaves == nil then gcath.sd.toggleWaves = 1 end end
if gcath.sd.toggleWaves == 1 then return end

--Regular Layouts
layoutAPI:createLayout("Angel Baby (old)", 1)
layoutAPI:addToLayout("Angel Baby (old)", 49, 38, 1, 0)
layoutAPI:addToLayout("Angel Baby (old)", 55, 38, 1, 0)
layoutAPI:addToLayout("Angel Baby (old)", 169, 38, 1, 0)
layoutAPI:addToLayout("Angel Baby (old)", 175, 38, 1, 0)

layoutAPI:createLayout("Angel Baby 2 (old)", 2)
layoutAPI:addToLayout("Angel Baby 2 (old)", 49, 38, 1, 0)
layoutAPI:addToLayout("Angel Baby 2 (old)", 55, 38, 1, 0)
layoutAPI:addToLayout("Angel Baby 2 (old)", 157, 253, 0, 0)

layoutAPI:createLayout("Holy Eye (old)", 2)
layoutAPI:addToLayout("Holy Eye (old)", 34, 55, 2, 0)
layoutAPI:addToLayout("Holy Eye (old)", 40, 55, 2, 0)
layoutAPI:addToLayout("Holy Eye (old)", 109, 60, 2, 0)
layoutAPI:addToLayout("Holy Eye (old)", 115, 60, 2, 0)

layoutAPI:createLayout("Candler (old)", 1)
layoutAPI:addToLayout("Candler (old)", 35, 833, 0, 0)
layoutAPI:addToLayout("Candler (old)", 39, 833, 0, 0)
layoutAPI:addToLayout("Candler (old)", 187, 833, 0, 0)

layoutAPI:createLayout("Holy Bony (old)", 2)
layoutAPI:addToLayout("Holy Bony (old)", 52, 227, 1, 0)

layoutAPI:createLayout("Holy Leech (old)", 2)
layoutAPI:addToLayout("Holy Leech (old)", 34, 55, 2, 0)
layoutAPI:addToLayout("Holy Leech (old)", 37, 55, 2, 0)
layoutAPI:addToLayout("Holy Leech (old)", 40, 55, 2, 0)
layoutAPI:addToLayout("Holy Leech (old)", 187, 55, 2, 0)

layoutAPI:createLayout("Gluttony (old)", 3)
layoutAPI:addToLayout("Gluttony (old)", 157, 49, 0, 0)

layoutAPI:createLayout("Wazoob (old)", 1)
layoutAPI:addToLayout("Wazoob (old)", 49, 219, 0, 0)
layoutAPI:addToLayout("Wazoob (old)", 52, 219, 0, 0)
layoutAPI:addToLayout("Wazoob (old)", 55, 219, 0, 0)
layoutAPI:addToLayout("Wazoob (old)", 155, 219, 0, 0)
layoutAPI:addToLayout("Wazoob (old)", 159, 219, 0, 0)

layoutAPI:createLayout("Bomber Man (old)", 2)
layoutAPI:addToLayout("Bomber Man (old)", 49, 48, 0, 0)
layoutAPI:addToLayout("Bomber Man (old)", 55, 48, 0, 0)

layoutAPI:createLayout("Candler 2 (old)", 2)
layoutAPI:addToLayout("Candler 2 (old)", 97, 833, 0, 0)
layoutAPI:addToLayout("Candler 2 (old)", 111, 833, 0, 0)
layoutAPI:addToLayout("Candler 2 (old)", 113, 833, 0, 0)
layoutAPI:addToLayout("Candler 2 (old)", 127, 833, 0, 0)

layoutAPI:createLayout("Holy Leech 2 (old)", 3)
layoutAPI:addToLayout("Holy Leech 2 (old)", 49, 219, 0, 0)
layoutAPI:addToLayout("Holy Leech 2 (old)", 52, 55, 2, 0)
layoutAPI:addToLayout("Holy Leech 2 (old)", 55, 219, 0, 0)
layoutAPI:addToLayout("Holy Leech 2 (old)", 187, 55, 2, 0)

layoutAPI:createLayout("Psy Tumor (old)", 1)
layoutAPI:addToLayout("Psy Tumor (old)", 67, 253, 0, 0)
layoutAPI:addToLayout("Psy Tumor (old)", 172, 253, 0, 0)

layoutAPI:createLayout("Bishop (old)", 1)
layoutAPI:addToLayout("Bishop (old)", 82, 805, 0, 0)
layoutAPI:addToLayout("Bishop (old)", 110, 219, 0, 0)
layoutAPI:addToLayout("Bishop (old)", 114, 219, 0, 0)
layoutAPI:addToLayout("Bishop (old)", 142, 805, 0, 0)

layoutAPI:createLayout("Bishop 2 (old)", 2)
layoutAPI:addToLayout("Bishop 2 (old)", 16, 805, 0, 0)
layoutAPI:addToLayout("Bishop 2 (old)", 28, 805, 0, 0)
layoutAPI:addToLayout("Bishop 2 (old)", 81, 833, 0, 0)
layoutAPI:addToLayout("Bishop 2 (old)", 83, 833, 0, 0)

layoutAPI:createLayout("Psy Tumor 2 (old)", 2)
layoutAPI:addToLayout("Psy Tumor 2 (old)", 80, 833, 0, 0)
layoutAPI:addToLayout("Psy Tumor 2 (old)", 82, 253, 0, 0)
layoutAPI:addToLayout("Psy Tumor 2 (old)", 84, 833, 0, 0)

layoutAPI:createLayout("Holy Eye 2 (old)", 3)
layoutAPI:addToLayout("Holy Eye 2 (old)", 49, 60, 2, 0)
layoutAPI:addToLayout("Holy Eye 2 (old)", 52, 219, 0, 0)
layoutAPI:addToLayout("Holy Eye 2 (old)", 55, 60, 2, 0)

layoutAPI:createLayout("Boom Fly (old)", 1)
layoutAPI:addToLayout("Boom Fly (old)", 49, 25, 0, 0)
layoutAPI:addToLayout("Boom Fly (old)", 55, 25, 0, 0)
layoutAPI:addToLayout("Boom Fly (old)", 154, 25, 0, 0)
layoutAPI:addToLayout("Boom Fly (old)", 160, 25, 0, 0)

layoutAPI:createLayout("Angel Baby 3 (old)", 3)
layoutAPI:addToLayout("Angel Baby 3 (old)", 52, 55, 2, 0)
layoutAPI:addToLayout("Angel Baby 3 (old)", 65, 38, 1, 0)
layoutAPI:addToLayout("Angel Baby 3 (old)", 69, 38, 1, 0)

layoutAPI:createLayout("Mint (old)", 1)
layoutAPI:addToLayout("Mint (old)", 49, 34, 0, 0)
layoutAPI:addToLayout("Mint (old)", 52, 34, 0, 0)
layoutAPI:addToLayout("Mint (old)", 55, 34, 0, 0)
layoutAPI:addToLayout("Mint (old)", 154, 34, 0, 0)
layoutAPI:addToLayout("Mint (old)", 160, 34, 0, 0)

layoutAPI:createLayout("Up Dog (old)", 1)
layoutAPI:addToLayout("Up Dog (old)", 82, 73, 0, 0)
layoutAPI:addToLayout("Up Dog (old)", 110, 73, 0, 0)
layoutAPI:addToLayout("Up Dog (old)", 114, 73, 0, 0)
layoutAPI:addToLayout("Up Dog (old)", 142, 73, 0, 0)

layoutAPI:createLayout("Swarm (old)", 2)
layoutAPI:addToLayout("Swarm (old)", 49, 91, 0, 0)
layoutAPI:addToLayout("Swarm (old)", 55, 91, 0, 0)

layoutAPI:createLayout("Psy Tumor 3 (old)", 3)
layoutAPI:addToLayout("Psy Tumor 3 (old)", 49, 253, 0, 0)
layoutAPI:addToLayout("Psy Tumor 3 (old)", 55, 253, 0, 0)

layoutAPI:createLayout("Bishop 3 (old)", 2)
layoutAPI:addToLayout("Bishop 3 (old)", 49, 805, 0, 0)
layoutAPI:addToLayout("Bishop 3 (old)", 52, 253, 0, 0)
layoutAPI:addToLayout("Bishop 3 (old)", 55, 805, 0, 0)

layoutAPI:createLayout("Psy Tumor 4 (old)", 3)
layoutAPI:addToLayout("Psy Tumor 4 (old)", 65, 253, 0, 0)
layoutAPI:addToLayout("Psy Tumor 4 (old)", 67, 60, 2, 0)
layoutAPI:addToLayout("Psy Tumor 4 (old)", 69, 253, 0, 0)

layoutAPI:createLayout("Swarm 2 (old)", 2)
layoutAPI:addToLayout("Swarm 2 (old)", 67, 91, 0, 0)
layoutAPI:addToLayout("Swarm 2 (old)", 157, 91, 0, 0)

layoutAPI:createLayout("Lust (old)", 2)
layoutAPI:addToLayout("Lust (old)", 52, 47, 0, 0)

layoutAPI:createLayout("Holy Eye 3 (old)", 3)
layoutAPI:addToLayout("Holy Eye 3 (old)", 67, 60, 2, 0)
layoutAPI:addToLayout("Holy Eye 3 (old)", 109, 60, 2, 0)
layoutAPI:addToLayout("Holy Eye 3 (old)", 115, 60, 2, 0)
layoutAPI:addToLayout("Holy Eye 3 (old)", 157, 60, 2, 0)

layoutAPI:createLayout("Ghostly Alliance (old)", 2)
layoutAPI:addToLayout("Ghostly Alliance (old)", 16, 219, 0, 0)
layoutAPI:addToLayout("Ghostly Alliance (old)", 28, 219, 0, 0)
layoutAPI:addToLayout("Ghostly Alliance (old)", 52, 38, 1, 0)
layoutAPI:addToLayout("Ghostly Alliance (old)", 211, 219, 0, 0)
layoutAPI:addToLayout("Ghostly Alliance (old)", 223, 219, 0, 0)

layoutAPI:createLayout("Baby Squad (old)", 1)
layoutAPI:addToLayout("Baby Squad (old)", 82, 22, 2, 0)
layoutAPI:addToLayout("Baby Squad (old)", 110, 38, 1, 0)
layoutAPI:addToLayout("Baby Squad (old)", 114, 38, 1, 0)

layoutAPI:createLayout("Unlit Fuse (old)", 1)
layoutAPI:addToLayout("Unlit Fuse (old)", 49, 55, 2, 0)
layoutAPI:addToLayout("Unlit Fuse (old)", 55, 55, 2, 0)
layoutAPI:addToLayout("Unlit Fuse (old)", 82, 805, 0, 0)
layoutAPI:addToLayout("Unlit Fuse (old)", 142, 55, 2, 0)

--Boss Layouts
layoutAPI:createBossLayout("Mega Maw (old)", nil, 1)
layoutAPI:addToBossLayout("Mega Maw (old)", 67, 262)
layoutAPI:addToBossLayout("Mega Maw (old)", 48, 33, 3)
layoutAPI:addToBossLayout("Mega Maw (old)", 56, 33, 3)

layoutAPI:createBossLayout("Pin (old)", nil, 1)
layoutAPI:addToBossLayout("Pin (old)", 107, 62)
layoutAPI:addToBossLayout("Pin (old)", 117, 62)

layoutAPI:createBossLayout("Mask of Infamy (old)", nil, 2)
layoutAPI:addToBossLayout("Mask of Infamy (old)", 52, 97)
layoutAPI:addToBossLayout("Mask of Infamy (old)", 49, 93)
layoutAPI:addToBossLayout("Mask of Infamy (old)", 55, 93)

layoutAPI:createBossLayout("The Swarm (old)", nil, 2)
layoutAPI:addToBossLayout("The Swarm (old)", 52, 67)
layoutAPI:addToBossLayout("The Swarm (old)", 172, 67)
for i = 0, 5 do layoutAPI:addToBossLayout("The Swarm (old)", 49, 222) end
for i = 0, 5 do layoutAPI:addToBossLayout("The Swarm (old)", 55, 868) end

layoutAPI:createBossLayout("Baby Plum (old)", nil, 1)
layoutAPI:addToBossLayout("Baby Plum (old)", 49, 908)
layoutAPI:addToBossLayout("Baby Plum (old)", 55, 25, 1)

layoutAPI:createBossLayout("Blighted Ovum (old)", nil, 1)
layoutAPI:addToBossLayout("Blighted Ovum (old)", 49, 79, 2)
layoutAPI:addToBossLayout("Blighted Ovum (old)", 55, 79)

layoutAPI:createBossLayout("Death (old)", nil, 2)
layoutAPI:addToBossLayout("Death (old)", 67, 66)
layoutAPI:addToBossLayout("Death (old)", 49, 212)
layoutAPI:addToBossLayout("Death (old)", 55, 212)
layoutAPI:addToBossLayout("Death (old)", 167, 212)
layoutAPI:addToBossLayout("Death (old)", 177, 212)
layoutAPI:addToBossLayout("Death (old)", 202, 212)

layoutAPI:createBossLayout("Clutch (old)", nil, 2) --Can you tell I'm running out of ideas?
layoutAPI:addToBossLayout("Clutch (old)", 67, 921)
layoutAPI:addToBossLayout("Clutch (old)", 79, 889)
layoutAPI:addToBossLayout("Clutch (old)", 85, 889)
layoutAPI:addToBossLayout("Clutch (old)", 139, 889)
layoutAPI:addToBossLayout("Clutch (old)", 145, 889)

layoutAPI:createBossLayout("Rags upon Rags (old)", nil, 2) --I can have fun with names too, they don't all have to be boring
layoutAPI:addToBossLayout("Rags upon Rags (old)", 82, 409)
layoutAPI:addToBossLayout("Rags upon Rags (old)", 64, 405, 1)
layoutAPI:addToBossLayout("Rags upon Rags (old)", 70, 405, 1)
layoutAPI:addToBossLayout("Rags upon Rags (old)", 80, 246, 1)
layoutAPI:addToBossLayout("Rags upon Rags (old)", 84, 246, 1)

layoutAPI:createBossLayout("Apocalypse (old)", nil, 3)
layoutAPI:addToBossLayout("Apocalypse (old)", 67, 63)
layoutAPI:addToBossLayout("Apocalypse (old)", 153, 64)
layoutAPI:addToBossLayout("Apocalypse (old)", 161, 65)
layoutAPI:addToBossLayout("Apocalypse (old)", 127, 5, 100, 526) --You're gonna need this...

--Nightmare Layouts
layoutAPI:createBossLayout("Uriel (old)", true, 3)
layoutAPI:addToBossLayout("Uriel (old)", 172, 271)

layoutAPI:createBossLayout("Gabriel (old)", true, 3)
layoutAPI:addToBossLayout("Gabriel (old)", 52, 272)

layoutAPI:createBossLayout("Conquest (old)", true, 3)
layoutAPI:addToBossLayout("Conquest (old)", 67, 65, 1)

layoutAPI:createBossLayout("The Matriarch (old)", true, 3)
layoutAPI:addToBossLayout("The Matriarch (old)", 67, 413)
layoutAPI:addToBossLayout("The Matriarch (old)", 64, 308)
layoutAPI:addToBossLayout("The Matriarch (old)", 70, 308)

layoutAPI:createBossLayout("Brownest Poop (old)", true, 3) --This one's hard
layoutAPI:addToBossLayout("Brownest Poop (old)", 157, 261, 1)
layoutAPI:addToBossLayout("Brownest Poop (old)", 52, 402)
layoutAPI:addToBossLayout("Brownest Poop (old)", 108, 237, 2)
layoutAPI:addToBossLayout("Brownest Poop (old)", 116, 237, 2)
end

return waves