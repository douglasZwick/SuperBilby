---Responds to checkpoints, what can I say
---@class CheckpointResponder : Component
CheckpointResponder = { Name = "CheckpointResponder" }
CheckpointResponder.__index = setmetatable(CheckpointResponder, Component)

---Constructs a new CheckpointResponder component
---@param owner Cog
---@return CheckpointResponder
function CheckpointResponder.New(owner)
  local base = Component.New(owner)
  ---@class CheckpointResponder
  local inst = setmetatable(base, CheckpointResponder)

  inst.ActiveCheckpointPos = vec(0, 0)
  ---@type Checkpoint | nil
  inst.ActiveCheckpoint = nil

  return inst
end


function CheckpointResponder:Init()
  self:SetXY(self.Owner.Pos.x, self.Owner.Pos.y)
end


function CheckpointResponder:SetXY(x, y)
  self.ActiveCheckpointPos.x, self.ActiveCheckpointPos.y = x, y
end


---@param collider Collider
function CheckpointResponder:CollisionStarted(collider)
  self:AttemptRespond(collider.Owner.Checkpoint)
end


---@param checkpoint Checkpoint?
function CheckpointResponder:AttemptRespond(checkpoint)
  if not checkpoint then return end
  self:Respond(checkpoint)
end


---@param checkpoint Checkpoint
function CheckpointResponder:Respond(checkpoint)
  checkpoint:Bounce()
  if checkpoint == self.ActiveCheckpoint then return end

  if self.ActiveCheckpoint then
    self.ActiveCheckpoint:Deactivate()
  end
  
  self.ActiveCheckpoint = checkpoint
  local x, y = checkpoint:OnResponded(self)
  self:SetXY(x, y)
end


---@class Cog
---@field CheckpointResponder? CheckpointResponder
