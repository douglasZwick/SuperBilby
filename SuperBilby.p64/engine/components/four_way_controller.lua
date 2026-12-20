---Provides input to control a FourWayMover in all directions
---@class FourWayController : Component
FourWayController = {}
FourWayController.__index = FourWayController
setmetatable(FourWayController, Component)

---Constructs a new FourWayController component
---@param owner Cog
---@param FourWayMover FourWayMover
---@return FourWayController
function FourWayController.New(owner, FourWayMover)
  local base = Component.New("FourWayController", owner)
  ---@class FourWayController
  local inst = setmetatable(base, FourWayController)

	-- Dependencies

	inst.FourWayMover = FourWayMover
  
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
