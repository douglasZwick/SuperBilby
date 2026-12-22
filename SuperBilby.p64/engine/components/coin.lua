---Basic puppy treat. Centrally tracked.
---@class Coin : Component
Coin = { Name = "Coin" }
Coin.__index = setmetatable(Coin, Component)

---Constructs a new Coin component
---@param owner Cog
---@return Coin
function Coin.New(owner)
  local base = Component.New(owner)
  ---@class Coin
  ---@field Collectable Collectable
  local inst = setmetatable(base, Coin)

  inst.Dependencies = {
    "Collectable",
  }

  inst.Value = 1
  ---@type SfxTable
  inst.CollectedSfx = Audio.Sfx.Star

  return inst
end


function Coin:Attached()
  -- Add this coin to whatever central registry I end up making
end


---@param collector Collector
function Coin:OnCollected(collector)
  Audio:PlaySfx(self.CollectedSfx)
  
  local coinCollector = collector.Owner.CoinCollector
  if not coinCollector then return end
  coinCollector:Collect(self)
end


---@class Cog
---@field Coin? Coin
