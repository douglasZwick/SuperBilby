---@class Component : CountedObject
---@field Name string
---@field Owner Cog
Component = { Name = "Component" }
Component.__index = Component
setmetatable(Component, CountedObject)

---Constructs a new Component. (Don't use this except in inheritance.)
---@param owner Cog
---@return Component
function Component.New(owner)
  local base = CountedObject.New()
  ---@class Component
  local inst = setmetatable(base, Component)
  
  inst.Owner = assert(owner)
  inst.Dependencies = {}  ---@type Component[]
  inst.InitPriority = 0
  inst.UpdatePriority = 0
  inst.Initialized = false
  inst.DebugDrawEnabled = false
  -- ** DO NOT SET DIRECTLY. ** Use Enable() or Disable() instead.
  inst.Enabled = true

  return inst
end


function Component:Enable()
  if self.Enabled then return end
  self.Enabled = true
  self:OnEnabled()
end


function Component:Disable()
  if not self.Enabled then return end
  self.Enabled = false
  self:OnDisabled()
end


function Component:ResolveDependencies()
  for _, componentName in ipairs(self.Dependencies) do
    self[componentName] = assert(self.Owner[componentName],
      "Missing Dependency: " .. self.Name .. " requires " .. componentName)
  end
end


function Component:Attached() end
function Component:OnEnabled() end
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
function Component:OnDisabled() end
function Component:Detached() end


function Component:__tostring()
  return ("[%s.%s|%d]"):format(self.Owner.Name, self.Name, self.Id)
end


function Component.__concat(a, b)
  return tostring(a) .. tostring(b)
end
