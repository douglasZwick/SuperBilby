---Tests itself against its transform + offset and that's it
---@class PointCollider : Collider
PointCollider = {}
PointCollider.__index = PointCollider
setmetatable(PointCollider, Collider)

---Constructs a new PointCollider component
---@param owner Cog
---@return PointCollider
function PointCollider.New(owner)
  local base = Collider.New("PointCollider", owner)
  ---@class PointCollider
  local inst = setmetatable(base, PointCollider)

  return inst
end


function PointCollider:GetWorldX() return self.Owner.Pos.x + self.Offset.x end
function PointCollider:GetWorldY() return self.Owner.Pos.y + self.Offset.y end


---@class Cog
---@field PointCollider? PointCollider
