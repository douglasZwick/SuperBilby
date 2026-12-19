---Axis-aligned bounding box collider
---@class AabbCollider : Collider
AabbCollider = {}
AabbCollider.__index = AabbCollider
setmetatable(AabbCollider, Collider)

---Constructs a new AabbCollider component
---@param owner Cog
---@return AabbCollider
function AabbCollider.New(owner)
  local base = Collider.New("AabbCollider", owner)
  ---@class AabbCollider
  local inst = setmetatable(base, AabbCollider)

  inst.Padding = { R = 0, T = 0, L = 0, B = 0 }
  
  return inst
end


function AabbCollider:GetWorldR() return self.Owner:GetWorldR() + self.Offset.x + self.Padding.R end
function AabbCollider:GetWorldT() return self.Owner:GetWorldT() + self.Offset.y + self.Padding.T end
function AabbCollider:GetWorldL() return self.Owner:GetWorldL() + self.Offset.x - self.Padding.L end
function AabbCollider:GetWorldB() return self.Owner:GetWorldB() + self.Offset.y - self.Padding.B end
