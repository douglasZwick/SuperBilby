	---@class CameraController : Component
CameraController = {}
CameraController.__index = CameraController
setmetatable(CameraController, Component)

---Constructs a new CameraController component
---@param owner Cog
---@param body Body
---@param mover Mover
---@param facer Facer
---@return CameraController
function CameraController.New(owner, body, mover, facer)
	local base = Component.New("CameraController", owner)
	---@class CameraController
	local inst = setmetatable(base, CameraController)
	-- Dependencies

	inst.Body = body
	inst.Mover = mover
	inst.Facer = facer
	
	local facingLeft = facer.FacingLeft
	inst.FocusDistance = 6 * Const.TILE_SIZE
	inst.Focus = vec(inst.FocusDistance, 0)
	if facingLeft then inst.Focus.x = -inst.FocusDistance end
	-- inst.FullFocus = { X = 6 * Const.TILE_SIZE, y = 0 }
	inst.PrevCameraPos = vec(0, 0)
	inst.Tightness = 0.1
	inst.FocusMoveDuration = 2 * 60	-- 60 Hz frames
	inst.FocusMoveTimer = 0
	inst.FocusMoveFrom = 0
	inst.FocusMoveTo = 0
	inst.PrevFacingLeft = facingLeft

	return inst
end


function CameraController:Init()
	local focusWorldX = self.Focus.x + self.Mover.TrackingTargetPos.x
	local focusWorldY = self.Focus.y + self.Mover.TrackingTargetPos.y
	self.PrevCameraPos.x = focusWorldX
	self.PrevCameraPos.y = focusWorldY
	Cam:SetBounded(focusWorldX, focusWorldY)
end


function CameraController:PostUpdate()
	local facingL = self.Facer.FacingLeft
	if facingL != self.PrevFacingLeft then
		self:BeginFocusMove(facingL)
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
	self.PrevFacingLeft = facingL
end


function CameraController:TrackX()
	-- local velX = self.Body:GetX()
	-- local maxVelX = self.Mover.SpeedMax
	-- local normalizedVelX = velX / maxVelX
	-- self.Focus.X = self.FullFocus.X * normalizedVelX

	local prevX = self.PrevCameraPos.x
	local focusWorldX = self.Focus.x + self.Mover.TrackingTargetPos.x
	local camX = Lerp(prevX, focusWorldX, self.Tightness)
	Cam:SetXBounded(camX)
end


function CameraController:TrackY()
	local prevY = self.PrevCameraPos.y
	local focusWorldY = self.Focus.y + self.Mover.TrackingTargetPos.y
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
