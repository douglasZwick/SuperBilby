---Circular collider
---@class CircleCollider : Collider
CircleCollider = {}
CircleCollider.__index = CircleCollider
setmetatable(CircleCollider, Collider)

---Constructs a new CircleCollider component
---@param owner Cog
---@return CircleCollider
function CircleCollider.New(owner)
  local base = Collider.New("CircleCollider", owner)
  ---@class CircleCollider
  local inst = setmetatable(base, CircleCollider)

  inst.Radius = Const.TILE_HALF

  return inst
end


function CircleCollider:GetWorldCenterX() return self.Owner.Pos.x + self.Offset.x end
function CircleCollider:GetWorldCenterY() return self.Owner.Pos.y + self.Offset.y end


-- function CircleCollider:Update()
--   if IM.Pr(4) then
--     self.DebugDrawEnabled = not self.DebugDrawEnabled
--   end
-- end


function CircleCollider:DebugDraw()
  local worldX, worldY = self:GetWorldCenterX(), self:GetWorldCenterY()
  Graphics:DrawCircle(worldX, worldY, self.Radius, Graphics.PausableColorIndex)
end


---@class Cog
---@field CircleCollider? CircleCollider
