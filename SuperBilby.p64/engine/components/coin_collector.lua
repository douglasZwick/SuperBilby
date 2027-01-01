---Manages a stash of coins that it's collected
---@class CoinCollector : Component
CoinCollector = { Name = "CoinCollector" }
CoinCollector.__index = setmetatable(CoinCollector, Component)

---Constructs a new CoinCollector component
---@param owner Cog
---@return CoinCollector
function CoinCollector.New(owner)
  local base = Component.New(owner)
  ---@class CoinCollector
  ---@field Collector Collector
  local inst = setmetatable(base, CoinCollector)

  inst.Dependencies = {
    "Collector"
  }

  inst.Total = 0

  return inst
end


---@param coin Coin
function CoinCollector:Collect(coin)
  self.Total += coin.Value
  color = coin.Value == 1 and Ansi.Yellow or (coin.Value == 2 and Ansi.Red or Ansi.Blue)
  Debug.Log(Ansi.B .. Ansi.White .. "Coin Total   "
    .. color .. ("%3d"):format(self.Total) .. Ansi.Reset)
  
  local textRenderer = self.Owner.TextRenderer
  if textRenderer then
    textRenderer:SetText(tostring(self.Total))
  end
end


---@class Cog
---@field CoinCollector? CoinCollector
