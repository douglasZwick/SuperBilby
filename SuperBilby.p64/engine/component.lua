---@class Component : CountedObject
---@field Name string
---@field Owner Cog
Component = {}
Component.__index = Component
setmetatable(Component, CountedObject)

---Constructs a new Component. (Don't use this except in inheritance.)
---@param name string
---@param owner Cog
---@return Component
function Component.New(name, owner)
  local base = CountedObject.New()
  ---@class Component
  local inst = setmetatable(base, Component)
  
  inst.Name = name
  inst.Owner = assert(owner)
  inst.DebugDrawEnabled = false

  return inst
end

function Component:Attached() end
function Component:Init() end
function Component:Update() end
---@param collider Collider
function Component:CollisionStarted(collider) end
---@param collider Collider
function Component:CollisionPersisted(collider) end
---@param collider Collider
---@param terminated boolean
function Component:CollisionEnded(collider, terminated) end
function Component:PostUpdate() end
function Component:FinalUpdate() end
function Component:DebugDraw() end
function Component:Destroyed() end
function Component:Detached() end


function Component:__tostring()
  return ("[%s.%s|%d]"):format(self.Owner.Name, self.Name, self.Id)
end


function Component.__concat(a, b)
  return tostring(a) .. tostring(b)
end
