---Draws a circle at this component's world position
---@class CircleGraphic : Graphical
CircleGraphic = {}
CircleGraphic.__index = CircleGraphic
setmetatable(CircleGraphic, Graphical)

---Constructs a new Circle component
---@param owner Cog
---@return CircleGraphic
function CircleGraphic.New(owner)
  local base = Graphical.New("CircleGraphic", owner)
  ---@class CircleGraphic
  local inst = setmetatable(base, CircleGraphic)

  inst.Radius = Const.TILE_HALF
  inst.ColorIndex = 10
  inst.Filled = true
  
  return inst
end


function CircleGraphic:Update()
  if IM.Pr(4) then
    self.Filled = not self.Filled
  end
end


function CircleGraphic:Draw()
  local centerX = self.Owner.Pos.x + self.Offset.x
  local centerY = self.Owner.Pos.y + self.Offset.y
  GraphicsSystem:DrawCircle(centerX, centerY, self.Radius, self.ColorIndex, self.Filled)
end
