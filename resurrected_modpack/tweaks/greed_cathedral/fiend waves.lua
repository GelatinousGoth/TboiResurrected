local layoutAPI = gcath.GetLayoutAPI()

local function deleteMe()
  gcath:RemoveCallback(ModCallbacks.MC_INPUT_ACTION, deleteMe)

  if not gcath.sd then gcath.sd = {}
  if gcath.sd.fiendWaves == nil then gcath.sd.fiendWaves = false end end
  if not gcath.sd.fiendWaves then return end

  if FiendFolio then
    layoutAPI:createLayout("Watcher", 1)
    layoutAPI:addToLayout("Watcher", 50, 108, 111, 0)
    layoutAPI:addToLayout("Watcher", 54, 108, 111, 0)

    layoutAPI:createLayout("Primemind", 1)
    layoutAPI:addToLayout("Primemind", 52, 248, 0, 0)
    layoutAPI:addToLayout("Primemind", 65, 160, 420, 0)
    layoutAPI:addToLayout("Primemind", 69, 160, 420, 0)

    layoutAPI:createLayout("Zealot", 1)
    layoutAPI:addToLayout("Zealot", 52, 805, 0, 0)
    layoutAPI:addToLayout("Zealot", 64, 450, 0, 0)
    layoutAPI:addToLayout("Zealot", 70, 450, 0, 0)

    layoutAPI:createLayout("Effifgy", 1)
    layoutAPI:addToLayout("Effifgy", 65, 160, 521, 0)
    layoutAPI:addToLayout("Effifgy", 67, 160, 420, 0)
    layoutAPI:addToLayout("Effifgy", 69, 160, 521, 0)

    layoutAPI:createLayout("Chorister", 1)
    layoutAPI:addToLayout("Chorister", 65, 666, 30, 0)
    layoutAPI:addToLayout("Chorister", 69, 666, 30, 0)
    layoutAPI:addToLayout("Chorister", 157, 666, 30, 0)

    layoutAPI:createLayout("Gravedigger", 1)
    layoutAPI:addToLayout("Gravedigger", 67, 750, 60, 0)
    layoutAPI:addToLayout("Gravedigger", 111, 5, 10, 3)
    layoutAPI:addToLayout("Gravedigger", 113, 5, 10, 3)

    layoutAPI:createLayout("Crepitus", 1)
    layoutAPI:addToLayout("Crepitus", 52, 833, 0, 0)
    layoutAPI:addToLayout("Crepitus", 65, 227, 666, 0)
    layoutAPI:addToLayout("Crepitus", 69, 227, 666, 0)

    layoutAPI:createLayout("Inner Eyes", 1)
    layoutAPI:addToLayout("Inner Eyes", 51, 160, 901, 1)
    layoutAPI:addToLayout("Inner Eyes", 53, 160, 901, 1)
    layoutAPI:addToLayout("Inner Eyes", 80, 160, 900, 0)
    layoutAPI:addToLayout("Inner Eyes", 82, 160, 900, 0)
    layoutAPI:addToLayout("Inner Eyes", 84, 160, 900, 0)

    layoutAPI:createLayout("Prison Guard", 1)
    layoutAPI:addToLayout("Prison Guard", 52, 60, 2, 0)
    layoutAPI:addToLayout("Prison Guard", 64, 160, 720, 0)
    layoutAPI:addToLayout("Prison Guard", 70, 160, 720, 0)
    layoutAPI:addToLayout("Prison Guard", 82, 60, 2, 0)

    layoutAPI:createLayout("Life Sentence", 1)
    layoutAPI:addToLayout("Life Sentence", 35, 805, 0, 0)
    layoutAPI:addToLayout("Life Sentence", 37, 160, 720, 0)
    layoutAPI:addToLayout("Life Sentence", 39, 805, 0, 0)
    layoutAPI:addToLayout("Life Sentence", 172, 253, 0, 0)

    layoutAPI:createLayout("Have Fun :)", 2)
    layoutAPI:addToLayout("Have Fun :)", 65, 805, 0, 0)
    layoutAPI:addToLayout("Have Fun :)", 67, 450, 37, 0)
    layoutAPI:addToLayout("Have Fun :)", 69, 805, 0, 0)

    layoutAPI:createLayout("Middle School Choir", 2)
    layoutAPI:addToLayout("Middle School Choir", 66, 38, 1, 0)
    layoutAPI:addToLayout("Middle School Choir", 68, 38, 1, 0)
    layoutAPI:addToLayout("Middle School Choir", 80, 666, 30, 0)
    layoutAPI:addToLayout("Middle School Choir", 84, 666, 30, 0)
    layoutAPI:addToLayout("Middle School Choir", 142, 38, 1, 0)

    layoutAPI:createLayout("Prison Riot", 2)
    layoutAPI:addToLayout("Prison Riot", 37, 805, 0, 0)
    layoutAPI:addToLayout("Prison Riot", 67, 160, 720, 0)
    layoutAPI:addToLayout("Prison Riot", 80, 108, 113, 0)
    layoutAPI:addToLayout("Prison Riot", 84, 108, 113, 0)

    layoutAPI:createLayout("Alfil", 2)
    layoutAPI:addToLayout("Alfil", 65, 21, 115, 0)
    layoutAPI:addToLayout("Alfil", 67, 833, 0, 0)
    layoutAPI:addToLayout("Alfil", 69, 21, 115, 0)
    layoutAPI:addToLayout("Alfil", 79, 833, 0, 0)
    layoutAPI:addToLayout("Alfil", 85, 833, 0, 0)

    layoutAPI:createLayout("Become Enlightened", 2)
    layoutAPI:addToLayout("Become Enlightened", 52, 805, 0, 0)
    layoutAPI:addToLayout("Become Enlightened", 79, 160, 901, 1)
    layoutAPI:addToLayout("Become Enlightened", 82, 160, 901, 0)
    layoutAPI:addToLayout("Become Enlightened", 85, 160, 901, 1)
	
    layoutAPI:createLayout("Cherub", 2)
    layoutAPI:addToLayout("Cherub", 50, 450, 3, 0)
    layoutAPI:addToLayout("Cherub", 54, 450, 3, 0)
    layoutAPI:addToLayout("Cherub", 67, 38, 1, 0)

    layoutAPI:createLayout("Cherub 2", 2)
    layoutAPI:addToLayout("Cherub 2", 65, 805, 0, 0)
    layoutAPI:addToLayout("Cherub 2", 67, 450, 3, 0)
    layoutAPI:addToLayout("Cherub 2", 69, 805, 0, 0)

    layoutAPI:createLayout("Sponsored By Cheetos", 2)
    layoutAPI:addToLayout("Sponsored By Cheetos", 50, 114, 48, 0)
    layoutAPI:addToLayout("Sponsored By Cheetos", 54, 114, 48, 0)
    layoutAPI:addToLayout("Sponsored By Cheetos", 67, 114, 48, 0)

    layoutAPI:createLayout("Eternally Grateful", 3)
    layoutAPI:addToLayout("Eternally Grateful", 52, 227, 666, 0)
    layoutAPI:addToLayout("Eternally Grateful", 67, 160, 451, 0)
    layoutAPI:addToLayout("Eternally Grateful", 95, 55, 2, 0)
    layoutAPI:addToLayout("Eternally Grateful", 99, 55, 2, 0)

    layoutAPI:createLayout("Put a ring on it", 3)
    layoutAPI:addToLayout("Put a ring on it", 80, 160, 888, 0)
    layoutAPI:addToLayout("Put a ring on it", 84, 160, 888, 0)
    layoutAPI:addToLayout("Put a ring on it", 142, 805, 0, 0)

    layoutAPI:createLayout("DeadInfinity's Favorite", 3)
    layoutAPI:addToLayout("DeadInfinity's Favorite", 52, 160, 460, 0)
    layoutAPI:addToLayout("DeadInfinity's Favorite", 95, 60, 2, 0)
    layoutAPI:addToLayout("DeadInfinity's Favorite", 99, 60, 2, 0)

    layoutAPI:createLayout("Disc Room", 3)
    layoutAPI:addToLayout("Disc Room", 64, 160, 960, 0)
    layoutAPI:addToLayout("Disc Room", 70, 160, 960, 0)
    layoutAPI:addToLayout("Disc Room", 82, 805, 0, 0)

    layoutAPI:createLayout("Vs Seeker", 3)
    layoutAPI:addToLayout("Vs Seeker", 50, 60, 2, 0)
    layoutAPI:addToLayout("Vs Seeker", 54, 60, 2, 0)
    layoutAPI:addToLayout("Vs Seeker", 67, 160, 960, 0)

    layoutAPI:createLayout("Armored Soldiers", 3)
    layoutAPI:addToLayout("Armored Soldiers", 67, 805, 0, 0)
    layoutAPI:addToLayout("Armored Soldiers", 80, 160, 870, 0)
    layoutAPI:addToLayout("Armored Soldiers", 84, 160, 870, 0)

    layoutAPI:createLayout("Dusty and Crusty", 3)
    layoutAPI:addToLayout("Dusty and Crusty", 50, 114, 48, 0)
    layoutAPI:addToLayout("Dusty and Crusty", 54, 114, 48, 0)
    layoutAPI:addToLayout("Dusty and Crusty", 67, 253, 0, 0)
    layoutAPI:addToLayout("Dusty and Crusty", 157, 55, 2, 0)

    layoutAPI:createLayout("What do you call a group of ghosts?", 3)
    layoutAPI:addToLayout("What do you call a group of ghosts?", 66, 219, 0, 0)
    layoutAPI:addToLayout("What do you call a group of ghosts?", 68, 219, 0, 0)
    layoutAPI:addToLayout("What do you call a group of ghosts?", 97, 108, 113, 0)
    layoutAPI:addToLayout("What do you call a group of ghosts?", 154, 750, 90, 0)
    layoutAPI:addToLayout("What do you call a group of ghosts?", 160, 750, 90, 0)

    layoutAPI:createLayout("A Haunting!", 1)
    layoutAPI:addToLayout("A Haunting!", 52, 709, 0, 2)
    layoutAPI:addToLayout("A Haunting!", 82, 709, 0, 2)
    layoutAPI:addToLayout("A Haunting!", 110, 219, 0, 0)
    layoutAPI:addToLayout("A Haunting!", 114, 219, 0, 0)
    layoutAPI:addToLayout("A Haunting!", 142, 709, 0, 2)
    layoutAPI:addToLayout("A Haunting!", 172, 709, 0, 2)

    layoutAPI:createLayout("Circle of Life", 2)
    layoutAPI:addToLayout("Circle of Life", 52, 14, 0, 0)
    layoutAPI:addToLayout("Circle of Life", 66, 14, 0, 0)
    layoutAPI:addToLayout("Circle of Life", 67, 14, 0, 0)
    layoutAPI:addToLayout("Circle of Life", 68, 14, 0, 0)
    layoutAPI:addToLayout("Circle of Life", 82, 115, 0, 4929)

    layoutAPI:createLayout("Who let the dogs out?", 3)
    layoutAPI:addToLayout("Who let the dogs out?", 52, 114, 16, 0)
    layoutAPI:addToLayout("Who let the dogs out?", 82, 450, 37, 1)
    layoutAPI:addToLayout("Who let the dogs out?", 94, 114, 16, 0)
    layoutAPI:addToLayout("Who let the dogs out?", 100, 114, 16, 0)

    layoutAPI:createLayout("More Bishop Spam", 3)
    layoutAPI:addToLayout("More Bishop Spam", 52, 114, 16, 0)
    layoutAPI:addToLayout("More Bishop Spam", 80, 114, 16, 0)
    layoutAPI:addToLayout("More Bishop Spam", 84, 114, 16, 0)
    layoutAPI:addToLayout("More Bishop Spam", 97, 805, 0, 0)
    layoutAPI:addToLayout("More Bishop Spam", 142, 114, 16, 0)
  end
end
gcath:AddCallback(ModCallbacks.MC_INPUT_ACTION, deleteMe)
