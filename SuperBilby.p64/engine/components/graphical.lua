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

  -- **DO NOT SET DIRECTLY.** Call SetPriority instead, so that this graphical can set the graphics system's Dirty flag in response.
  inst.Priority = 0
  inst.Offset = vec(0, 0)

  return inst
end


function Graphical:SetPriority(priority)
  self.Priority = priority
  Graphics.Dirty = true
end


function Graphical:Attached()
  Graphics:Add(self)
end


function Graphical:Detached()
  Graphics:Remove(self)
end


function Graphical:Draw() end
