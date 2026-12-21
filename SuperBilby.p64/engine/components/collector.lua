---Allows a cog to "collect" Collectables
---@class Collector : Component
Collector = {}
Collector.__index = Collector
setmetatable(Collector, Component)

---Constructs a new Collector component
---@param owner Cog
---@return Collector
function Collector.New(owner)
  local base = Component.New("Collector", owner)
  ---@class Collector
  local inst = setmetatable(base, Collector)


  
  return inst
end


---@class Cog
---@field Collector? Collector
