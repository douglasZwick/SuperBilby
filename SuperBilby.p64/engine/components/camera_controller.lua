---@class CameraController : Component
CameraController = {}
CameraController.__index = CameraController
setmetatable(CameraController, Component)

---Constructs a new CameraController component
---@param owner Cog
---@return CameraController
function CameraController.New(owner)
	local base = Component.New("CameraController", owner)
	---@class CameraController
	---@field CameraTarget CameraTarget
	local inst = setmetatable(base, CameraController)

	inst.Dependencies = {
		"CameraTarget",
	}
	
	inst.FocusDistance = 6 * Const.TILE_SIZE
	inst.Focus = vec(inst.FocusDistance, 0)
	-- inst.FullFocus = { X = 6 * Const.TILE_SIZE, y = 0 }
	inst.PrevCameraPos = vec(0, 0)
	inst.Tightness = 0.1
	inst.FocusMoveDuration = 2 * 60	-- 60 Hz frames
	inst.FocusMoveTimer = 0
	inst.FocusMoveFrom = 0
	inst.FocusMoveTo = 0
	inst.PrevFacingLeft = false

	return inst
end


function CameraController:Init()
	local focusWorldX = self.Focus.x + self.CameraTarget:GetX()
	local focusWorldY = self.Focus.y + self.CameraTarget:GetY()
	self.PrevCameraPos.x = focusWorldX
	self.PrevCameraPos.y = focusWorldY
	Cam:SetBounded(focusWorldX, focusWorldY)

	local facer = self.Owner.Facer --[[@as Facer]]
	if facer then
		self.Focus.x = self.FocusDistance
		
		if facer.FacingLeft then
			self.Focus.x *= -1
		end

		self.PrevFacingLeft = facer.FacingLeft
	end
end


function CameraController:PostUpdate()
	local facer = self.Owner.Facer --[[@as Facer]]
	if facer then
		local facingL = facer.FacingLeft
		if facingL != self.PrevFacingLeft then
			self:BeginFocusMove(facingL)
		end
		self.PrevFacingLeft = facingL
	end

	if self.FocusMoveTimer < self.FocusMoveDuration then
		local t = self.FocusMoveTimer / self.FocusMoveDuration
		self.Focus.x = Smoothstep(self.FocusMoveFrom, self.FocusMoveTo, t)
		
		self.FocusMoveTimer += 1
		if self.FocusMoveTimer >= self.FocusMoveDuration then
			self:EndFocusMove()
		end
	end

	self:TrackX()
	self:TrackY()
	
	self.PrevCameraPos.x, self.PrevCameraPos.y = Cam:GetXY()
end


function CameraController:TrackX()
	-- local velX = self.Body:GetX()
	-- local maxVelX = self.Mover.SpeedMax
	-- local normalizedVelX = velX / maxVelX
	-- self.Focus.X = self.FullFocus.X * normalizedVelX

	local prevX = self.PrevCameraPos.x
	local focusWorldX = self.Focus.x + self.CameraTarget.TargetWorldPos.x
	local camX = Lerp(prevX, focusWorldX, self.Tightness)
	Cam:SetXBounded(camX)
end


function CameraController:TrackY()
	local prevY = self.PrevCameraPos.y
	local focusWorldY = self.Focus.y + self.CameraTarget.TargetWorldPos.y
	local camY = Lerp(prevY, focusWorldY, self.Tightness)
	Cam:SetYBounded(camY)
end


function CameraController:BeginFocusMove(facingL)
	self.FocusMoveFrom = self.Focus.x
	self.FocusMoveTo = facingL and -self.FocusDistance or self.FocusDistance
	self.FocusMoveTimer = 0
end


function CameraController:EndFocusMove()
	self.Focus.x = self.FocusMoveTo
end


---@class Cog
---@field CameraController? CameraController
