---@class Mover : Component
Mover = { Name = "Mover" }
Mover.__index = setmetatable(Mover, Component)

---Constructs a new Mover component
---@param owner Cog
---@return Mover
function Mover.New(owner)
	local base = Component.New(owner)
	---@class Mover
	---@field Body Body
	---@field TilemapCollider TilemapCollider
	local inst = setmetatable(base, Mover)

	inst.Dependencies = {
		"Body",
		"TilemapCollider",
	}

	inst.SpeedMax = 3
	inst.Accel = 2.0 / 16.0
	inst.Decel = 2.0 / 16.0
	inst.MinJumpSpeed = 2.5 -- jump speed while standing still
	inst.MaxJumpSpeed = 4	-- jump speed at full running start
	inst.RisingSpeed = 0
	inst.InitialRisingSpeed = 12.0 / 16.0
	inst.RisingDecel = 1.0 / 16.0
	inst.Grounded = false
	inst.PrevGrounded = false
	inst.Rising = false
	inst.CoyoteDuration = 4 -- time in frames
	inst.CoyoteTimer = 0
	inst.LastGroundedY = 1/0	-- Most recent world Y coordinate at which this character was grounded
	inst.AirJumpNumberAllowed = 1
	inst.AirJumpNumberUsed = 0
	---@private
	inst.InitialGroundCheckHeight = 2
	
	return inst
end


function Mover:Init()
	local y = self.Owner.Pos.y
	self.Owner.Pos.y = y - self.InitialGroundCheckHeight
	self.TilemapCollider:CheckTB()
	self.Grounded = self:GroundCheck()
	self.PrevGrounded = self.Grounded
	self.Owner.Pos.y = y

	local cameraTarget = self.Owner.CameraTarget
	if not cameraTarget then return end
	cameraTarget:Set(self.Owner.Pos)
end


---Intended to be called every frame by a controller of some stripe.
---Since it's called every frame, update-ish stuff can go in here, such as
---  timer incrementation and the like
---@param inputX number
---@param jumpRequested boolean
---@param jumpHeld boolean
function Mover:Move(inputX, jumpRequested, jumpHeld)
	self:HandleGrounding()
	self:HandleMovement(inputX)
	self:HandleJumping(jumpRequested)
	self:HandleRising(jumpHeld)
	self:UpdateTracking()
	self:UpdateCoyoteTimer()
end


---Checks whether either of the TilemapCollider's bottom hotspots is triggered
---@return boolean
function Mover:GroundCheck()
	local bl, br = self.TilemapCollider:GetBottomHotspots()
	return bl.Triggered or br.Triggered
end


---Updates the grounded state based on the TilemapCollider's bottom hotspots
function Mover:HandleGrounding()
	self.Grounded = self:GroundCheck()

	if self.Grounded and not self.PrevGrounded then
		self:Land()
	elseif not self.Grounded and self.PrevGrounded then
		self:LeaveGround()
	end

	self.PrevGrounded = self.Grounded
end


---Whatever happens when we land goes in here
function Mover:Land()
	-- Reset the air jump counter
	self.AirJumpNumberUsed = 0
	self:PlayLandSfx()
end


---Whatever happens when we become airborne goes in here
function Mover:LeaveGround()
	-- Start the coyote timer
	self:StartCoyoteTimer()
end


---Processes any controller input for movement (not jumping, handled separately)
---@param inputX number
function Mover:HandleMovement(inputX)
	local velX = self.Body:GetX()

	-- Decay x velocity toward 0 if there's no controller input
	if inputX == 0 then
		-- Use max and min appropriately to clamp x velocity at 0
		if velX >= 0 then
			velX = max(0, velX - self.Decel)
		else -- velX < 0
			velX = min(0, velX + self.Decel)
		end
	-- Otherwise, use the 1D dot product to check input alignment with velocity
	elseif inputX * velX < 0 then
		-- Should NOT clamp, since the controller is actively trying to turn around
		if velX >= 0 then
			velX -= self.Decel
		else -- velX < 0
			velX += self.Decel
		end
	end

	-- Integrate acceleration onto x velocity...
	velX += inputX * self.Accel
	-- ...then clamp x velocity to be -speed_max <= vel_x <= speed_max
	local hi = self.SpeedMax
	local lo = -hi
	velX = mid(lo, velX, hi)

	-- Finally, apply x velocity to the body
	self.Body:SetX(velX)
end


---Processes any controller input for beginning a jump (not maintaining, handled separately)
---@param jumpRequested boolean
function Mover:HandleJumping(jumpRequested)
	if jumpRequested then
		self:AttemptJump() end
end


---Jumps if possible
function Mover:AttemptJump()
	if not self:CanJump() then return end

	self:Jump()
end


---Returns whether we can begin a new jump right now.
---@return boolean
function Mover:CanJump()
	return self.Grounded or self.CoyoteTimer < self.CoyoteDuration
	  or self.AirJumpNumberUsed < self.AirJumpNumberAllowed
end


---Begins a new jump
function Mover:Jump()
	local xSpeed = abs(self.Body:GetX())
	local speedFrac = xSpeed / self.SpeedMax
	local lo = self.MinJumpSpeed
	local hi = self.MaxJumpSpeed
	local jumpSpeed = Lerp(lo, hi, speedFrac)
	self.Body:SetY(jumpSpeed)
	
	if not self.Grounded and self.CoyoteTimer >= self.CoyoteDuration then
		self:PlayAirJumpSfx()
		self.AirJumpNumberUsed += 1
	else
		self:PlayJumpSfx()
	end
	
	self.Grounded = false
	self:BeginRising()
	-- End the coyote timer, just in case it's running, by setting its value to
	--   one more than its duration, just to be safe
	self.CoyoteTimer = self.CoyoteDuration + 1

	local cameraTarget = self.Owner.CameraTarget --[[@as CameraTarget]]
	if not cameraTarget then return end
		self:UpdateYTracking(cameraTarget)
end


---Whatever should happen when we enter the Rising state goes in here
function Mover:BeginRising()
	self.Rising = true
	self.RisingSpeed = self.InitialRisingSpeed
end


---Processes any controller input for maintaining a jump that's already started
---@param jumpHeld boolean
function Mover:HandleRising(jumpHeld)
	if self.Rising then
		if self.Body:GetY() <= 0 or not jumpHeld then
			self:EndRising()
			return
		end

		self.Body:AddY(self.RisingSpeed)
		self.RisingSpeed -= self.RisingDecel
		if self.RisingSpeed <= 0 then
			self:EndRising()
		end
	end
end


---Ends the Rising state
function Mover:EndRising()
	self.Rising = false
end


function Mover:UpdateTracking()
	local cameraTarget = self.Owner.CameraTarget --[[@as CameraTarget]]
	if not cameraTarget then return end

	self:UpdateXTracking(cameraTarget)
	
	local posY = self.Owner.Pos.y

	if self.Grounded then
		self.LastGroundedY = posY
		self:UpdateYTracking(cameraTarget)
	else
		if posY < self.LastGroundedY then
			self:UpdateYTracking(cameraTarget)
		end
	end
end


---@param cameraTarget CameraTarget
function Mover:UpdateXTracking(cameraTarget)
	cameraTarget:SetX(self.Owner.Pos.x)
end


---@param cameraTarget CameraTarget
function Mover:UpdateYTracking(cameraTarget)
	cameraTarget:SetY(self.Owner.Pos.y)
end


---Ticks the coyote timer one frame forward
function Mover:UpdateCoyoteTimer()
	self.CoyoteTimer += 1
end


---Starts (or restarts) the coyote timer
function Mover:StartCoyoteTimer()
	self.CoyoteTimer = 0
end


function Mover:PlayJumpSfx()
	Audio:PlaySfx(Audio.Sfx.Jump)
end


function Mover:PlayAirJumpSfx()
	Audio:PlaySfx(Audio.Sfx.AirJump)
end


function Mover:PlayLandSfx()
	Audio:PlaySfx(Audio.Sfx.Land)
end


-- function Mover:PostUpdate()
-- 	local x, y = self.Owner.Pos.x, self.Owner.Pos.y
-- 	local xy = "(" .. x .. ", " .. y .. ")"
-- 	Debug.Log("I am now at " .. xy)
-- end


---@class Cog
---@field Mover? Mover
