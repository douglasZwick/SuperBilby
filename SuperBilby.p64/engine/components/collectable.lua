---Can be "collected" by a Collector
---@class Collectable : Component
Collectable = { Name = "Collectable" }
Collectable.__index = setmetatable(Collectable, Component)

---Constructs a new Collectable component
---@param owner Cog
---@return Collectable
function Collectable.New(owner)
  local base = Component.New(owner)
  ---@class Collectable
  local inst = setmetatable(base, Collectable)

  inst.DestroyOnCollected = true

  return inst
end


---@param collector Collector
function Collectable:Collected(collector)
  -- Hard-coded stuff for now, will hopefully use event dispatching soon
  local coin = self.Owner.Coin
  if coin then
    coin:OnCollected(collector)
  end

  if not self.DestroyOnCollected then return end

  self.Owner:Destroy()
end


---@class Cog
---@field Collectable? Collectable
