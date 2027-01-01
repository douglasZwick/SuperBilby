---@class Engine
Engine = {
  IdCounter = 0,
  FrameCount = 0,
  Paused = false,
  ShouldStep = false,
}

local pauseBtn = 12
local stepBtn = 13


function Engine.NextId()
  local id = Engine.IdCounter
  Engine.IdCounter += 1
  return id
end


function Engine.Init()
  window()

	Debug.Log("Initializing Clockwork Engine...")

  Physics:Init()
  
  -- This handles all the initial loading and object creation, including the map, the hero, etc.
  Space:Load()
  Cam:Init()
  Space:Init()
  Graphics:Init()
end


function Engine.Update()
  if btnp(pauseBtn) then
    Engine.TogglePause()
  end
  if btnp(stepBtn) then
    Engine.Step()
  end
  if keyp("1") then
    Space.DebugDrawEnabled = not Space.DebugDrawEnabled
  end
  
  Graphics:Cls()

  if Engine.Paused then
    local camInputX = 0
    local camInputY = 0
    
    if btn(9) then
      camInputX += 1
    end
    if btn(8) then
      camInputX -= 1
    end
    if btn(10) then
      camInputY += 1
    end
    if btn(11) then
      camInputY -= 1
    end

    Cam:Add(camInputX, camInputY)
  end

  -- Normally I would return early, but because I can't do that in Engine.Draw, I'm keeping the 
  --   full indented conditional block here for symmetry with that
  if not Engine.Paused or Engine.ShouldStep then
    IM.PreUpdate()
    
    Space:Update()
    Physics:Update()
  end
end


function Engine.Draw()
  if not Engine.Paused or Engine.ShouldStep then
    -- Maybe delete this...?
    Space:PostUpdate()
    
    Graphics:IncrementPausableColorIndex()
    Space:Prune()

    IM.PostUpdate()
    
    Engine.FrameCount += 1
  end

  Graphics:Draw()
  
  Space:DebugDraw()
  Graphics:IncrementCyclingColorIndex()

  Engine.ShouldStep = false
end


function Engine.Pause()
  Engine.Paused = true
end


function Engine.Unpause()
  Engine.Paused = false
end


function Engine.TogglePause()
  if Engine.Paused
  then Engine.Unpause()
  else Engine.Pause() end
end


function Engine.Step()
  Engine.ShouldStep = true
  Engine.Pause()
end
