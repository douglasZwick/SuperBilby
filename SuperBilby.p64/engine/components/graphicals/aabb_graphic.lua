---Draws an axis-aligned rectangle at this component's world position
---@class AabbGraphic : Graphical
AabbGraphic = {}
AabbGraphic.__index = AabbGraphic
setmetatable(AabbGraphic, Graphical)

---Constructs a new AabbGraphic component
---@param owner Cog
---@return AabbGraphic
function AabbGraphic.New(owner)
  local base = Graphical.New("AabbGraphic", owner)
  ---@class AabbGraphic
  local inst = setmetatable(base, AabbGraphic)

  ---@type Aabb
  inst.Aabb = {
    R =  Const.TILE_HALF,
    T =  Const.TILE_HALF,
    L = -Const.TILE_HALF,
    B = -Const.TILE_HALF,
  }
  inst.ColorIndex = 10
  inst.AltColorIndex = 12
  inst.CurrentColor = inst.ColorIndex
  inst.Filled = true
  
  return inst
end


function AabbGraphic:Update()
  if IM.Pr(5) then
    self.Filled = not self.Filled
  end
end


function AabbGraphic:CollisionStarted(collider)
  self.CurrentColor = self.AltColorIndex
end


function AabbGraphic:CollisionEnded(collider)
  self.CurrentColor = self.ColorIndex
end


function AabbGraphic:Draw()
  local ownerX, ownerY = self.Owner.Pos.x, self.Owner.Pos.y
  local worldX0, worldY0 = ownerX + self.Aabb.L, ownerY + self.Aabb.T
  local worldX1, worldY1 = ownerX + self.Aabb.R, ownerY + self.Aabb.B
  Graphics:DrawRect(worldX0, worldY0, worldX1, worldY1, self.CurrentColor, self.Filled)
end


---@class Cog
---@field AabbGraphic? AabbGraphic
