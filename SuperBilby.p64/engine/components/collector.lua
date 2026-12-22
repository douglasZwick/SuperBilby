---Allows a cog to "collect" Collectables
---@class Collector : Component
Collector = { Name = "Collector" }
Collector.__index = setmetatable(Collector, Component)

---Constructs a new Collector component
---@param owner Cog
---@return Collector
function Collector.New(owner)
  local base = Component.New(owner)
  ---@class Collector
  local inst = setmetatable(base, Collector)

  return inst
end


---@param collider Collider
function Collector:CollisionStarted(collider)
  self:AttemptCollect(collider)
end


---@param collider Collider
function Collector:AttemptCollect(collider)
  local collectable = collider.Owner.Collectable
  if not collectable then return end
  collectable:Collected(self)
end


---@class Cog
---@field Collector? Collector
