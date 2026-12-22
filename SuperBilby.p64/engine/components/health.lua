---Manages living/dead state
---@class Health : Component
Health = { Name = "Health" }
Health.__index = setmetatable(Health, Component)

---Constructs a new Health component
---@param owner Cog
---@return Health
function Health.New(owner)
  local base = Component.New(owner)
  ---@class Health
  local inst = setmetatable(base, Health)

  inst.Dead = false

  return inst
end


---@class Cog
---@field Health? Health
