---Used to move a cog in all directions
---@class FourWayMover : Component
FourWayMover = {}
FourWayMover.__index = FourWayMover
setmetatable(FourWayMover, Component)

---Constructs a new FourWayMover component
---@param owner Cog
---@return FourWayMover
function FourWayMover.New(owner)
  local base = Component.New("FourWayMover", owner)
  ---@class FourWayMover
  ---@field Body Body
  local inst = setmetatable(base, FourWayMover)

  inst.Dependencies = {
    "Body",
  }

  inst.SpeedMax = 3
  inst.Accel = 2.0 / 16.0
  inst.Decel = 2.0 / 16.0
  
  return inst
end


function FourWayMover:Move(inputX, inputY)
  local velX, velY = self.Body:GetXY()

  if inputX == 0 then
    if velX >= 0 then
      velX = max(0, velX - self.Decel)
    else -- velX < 0
      velX = min(0, velX + self.Decel)
    end
  elseif inputX * velX < 0 then
    if velX >= 0 then
      velX -= self.Decel
    else -- velX < 0
      velX += self.Decel
    end
  end

  if inputY == 0 then
    if velY >= 0 then
      velY = max(0, velY - self.Decel)
    else
      velY = min(0, velY + self.Decel)
    end
  elseif inputY * velY < 0 then
    if velY >= 0 then
      velY -= self.Decel
    else
      velY += self.Decel
    end
  end

  velX += inputX * self.Accel
  velY += inputY * self.Accel
  local hi = self.SpeedMax
  local lo = -hi
  velX = mid(lo, velX, hi)
  velY = mid(lo, velY, hi)

  self.Body:SetXY(velX, velY)
end


---@class Cog
---@field FourWayMover? FourWayMover
