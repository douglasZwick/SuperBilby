---Controls the animation of a Sprite
---@class SpriteAnimator : Component
SpriteAnimator = { Name = "SpriteAnimator" }
SpriteAnimator.__index = setmetatable(SpriteAnimator, Component)

---Constructs a new SpriteAnimator component
---@param owner Cog
---@return SpriteAnimator
function SpriteAnimator.New(owner)
  local base = Component.New(owner)
  ---@class SpriteAnimator
  ---@field Sprite Sprite
  local inst = setmetatable(base, SpriteAnimator)

  inst.Dependencies = {
    "Sprite",
  }

  ---@type AnimationState
  inst.CurrentState = {
    Frames = {},
    DynamicDelay = false,
  }
  inst.FrameIndex = 0
  inst.Timer = 0

  return inst
end


function SpriteAnimator:Update()
  inst.Timer += 1

  if inst.Timer < self.CurrentState.Frames[self.FrameIndex].Delay then return end

  self:NextFrame()
  self.Sprite.TileIndex = self.CurrentState.Frames[self.FrameIndex].Index
end


function SpriteAnimator:NextFrame()
  self.FrameIndex = (self.FrameIndex + 1) % #self.CurrentState.Frames
end


---@class Cog
---@field SpriteAnimator? SpriteAnimator


--------


---@class AnimationState
---@field Frames { Index: integer, Delay: integer }[]
---@field DynamicDelay boolean
