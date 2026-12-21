---Defines a facing direction for a cog
---@class Facer : Component
Facer = {}
Facer.__index = Facer
setmetatable(Facer, Component)

---Constructs a new Facer component
---@param owner Cog
---@return Facer
function Facer.New(owner)
  local base = Component.New("Facer", owner)
  ---@class Facer
  local inst = setmetatable(base, Facer)

  inst.FacingLeft = false
  
  return inst
end


function Facer:FaceLeft()
  self.FacingLeft = true
end


function Facer:FaceRight()
  self.FacingLeft = false
end


---@class Cog
---@field Facer? Facer
