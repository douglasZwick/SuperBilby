once "hero.lua"


---@class Component
---@field Name string
---@field Owner Hero
Component = {}
Component.__index = Component

---Constructs a new Component. (Don't use this except in inheritance.)
---@param name string
---@param owner Hero
---@return Component
function Component.New(name, owner)
  ---@type Component
  local inst = {
    Name = name,
    Owner = assert(owner),
  }
  return setmetatable(inst, Component)
end

function Component:Init() end
function Component:Update() end
function Component:BodyXUpdate() end
function Component:CollisionXUpdate() end
function Component:BodyYUpdate() end
function Component:CollisionYUpdate() end
function Component:PostUpdate() end
function Component:Cleanup() end
function Component:Draw() end
