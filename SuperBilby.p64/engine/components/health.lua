---Manages living/dead state
---@class Health : Component
Health = {}
Health.__index = Health
setmetatable(Health, Component)

---Constructs a new Health component
---@param owner Cog
---@return Health
function Health.New(owner)
  local base = Component.New("Health", owner)
  ---@class Health
  local inst = setmetatable(base, Health)

  inst.Dead = false

  return inst
end


---@class Cog
---@field Health? Health
