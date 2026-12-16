---@class Graphical : Component
Graphical = {}
Graphical.__index = Graphical
setmetatable(Graphical, Component)

---Constructs a new Graphical component
---@param name string
---@param owner Cog
---@return Graphical
function Graphical.New(name, owner)
  local base = Component.New(name, owner)
  ---@class Graphical
  local inst = setmetatable(base, Graphical)

  inst.Offset = vec(0, 0)

  return inst
end


function Graphical:Attached()
  GraphicsSystem:Add(self)
end


function Graphical:Detached()
  GraphicsSystem:Remove(self)
end


function Graphical:Draw() end
