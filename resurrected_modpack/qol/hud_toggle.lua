local TR_Manager = require("resurrected_modpack.manager")

local mod = TR_Manager:RegisterMod("HUD Toggle", 1)

--Set key binding
 local hudToggleButton = Keyboard.KEY_H

 local game = Game()
 local hud = game:GetHUD()
 local hudOn = true
 
 function onUpdate()
     if Input.IsButtonPressed(hudToggleButton, 0) then 
         pressCount = pressCount + 1
     else
         pressCount = 0
     end
     
     if pressCount == 1 then
         if hudOn ~= false then
             hud:SetVisible(false)
             hudOn = false
         else
             hud:SetVisible(true)
             hudOn = true
         end
     end	
 end
 
 mod:AddCallback(ModCallbacks.MC_POST_UPDATE, onUpdate)