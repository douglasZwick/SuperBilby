---Provides input to control a FourWayMover in all directions
---@class FourWayController : Component
FourWayController = {}
FourWayController.__index = FourWayController
setmetatable(FourWayController, Component)

---Constructs a new FourWayController component
---@param owner Cog
---@return FourWayController
function FourWayController.New(owner)
  local base = Component.New("FourWayController", owner)
  ---@class FourWayController
  ---@field FourWayMover FourWayMover
  local inst = setmetatable(base, FourWayController)

  inst.Dependencies = {
    "FourWayMover",
  }
  
  ---@type Button
  inst.LeftButton = 0
  ---@type Button
  inst.RightButton = 1
  ---@type Button
  inst.UpButton = 2
  ---@type Button
  inst.DownButton = 3
  
  return inst
end


function FourWayController:Update()
  if IM.Dn(5) then
    if IM.Pr(self.RightButton) then
      self:NudgeR()
    end
    if IM.Pr(self.LeftButton) then
      self:NudgeL()
    end
    if IM.Pr(self.UpButton) then
      self:NudgeU()
    end
    if IM.Pr(self.DownButton) then
      self:NudgeD()
    end

    self.FourWayMover:Move(0, 0)
    
    return
  end

  local inputX, inputY = 0, 0
  
  if IM.Dn(self.RightButton) then
    inputX += 1
  end
  if IM.Dn(self.LeftButton) then
    inputX -= 1
  end
  if IM.Dn(self.UpButton) then
    inputY += 1
  end
  if IM.Dn(self.DownButton) then
    inputY -= 1
  end

  self.FourWayMover:Move(inputX, inputY)
end


function FourWayController:NudgeR()
  self.Owner.Pos.x += 1
end
function FourWayController:NudgeU()
  self.Owner.Pos.y += 1
end
function FourWayController:NudgeL()
  self.Owner.Pos.x -= 1
end
function FourWayController:NudgeD()
  self.Owner.Pos.y -= 1
end


---@class Cog
---@field FourWayController? FourWayController
