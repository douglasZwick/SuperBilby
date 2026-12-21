---Draws a single pixel at this component's world position
---@class PointGraphic : Graphical
PointGraphic = {}
PointGraphic.__index = PointGraphic
setmetatable(PointGraphic, Graphical)

---Constructs a new PointGraphic component
---@param owner Cog
---@return PointGraphic
function PointGraphic.New(owner)
  local base = Graphical.New("PointGraphic", owner)
  ---@class PointGraphic
  local inst = setmetatable(base, PointGraphic)

  inst.ColorIndex = 10
  inst.AltColorIndex = 8
  inst.CurrentColor = inst.ColorIndex
  inst.Priority = 100
  
  return inst
end


function PointGraphic:CollisionStarted(collider)
  self.CurrentColor = self.AltColorIndex
end


function PointGraphic:CollisionEnded(collider)
  self.CurrentColor = self.ColorIndex
end


function PointGraphic:Draw()
  Graphics:DrawPoint(self.Owner.Pos.x, self.Owner.Pos.y, self.CurrentColor)
end


---@class Cog
---@field PointGraphic? PointGraphic
