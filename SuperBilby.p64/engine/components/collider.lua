---@class Collider : Component
Collider = {}
Collider.__index = Collider
setmetatable(Collider, Component)

---Constructs a new Collider component
---@param name string
---@param owner Cog
---@return Collider
function Collider.New(name, owner)
  local base = Component.New(name, owner)
  ---@class Collider
  local inst = setmetatable(base, Collider)

  inst.Offset = vec(0, 0)
  inst.Dynamic = false

  return inst
end


function Collider:IsDynamic()
  if self.Owner.Body == nil then return false end
  return self.Dynamic
end
