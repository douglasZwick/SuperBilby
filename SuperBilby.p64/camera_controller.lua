--[[pod_format="raw",created="2026-12-07 18:44:41",modified="2026-12-08 07:32:52",revision=13]]
once "component.lua"
once "const.lua"
once "camera.lua"
once "log.lua"
once "utils.lua"


	---@class CameraController : Component
CameraController = {}
CameraController.__index = CameraController
setmetatable(CameraController, Component)

---Constructs a new CameraController component
---@param owner Hero
---@param body Body
---@param mover Mover
---@return CameraController
function CameraController.New(owner, body, mover)
	local base = Component.New("CameraController", owner)
	---@class CameraController
	local inst = setmetatable(base, CameraController)
	
	local facingL = owner.FacingL
	inst.FocusDistance = 6 * Const.TILE_SIZE
	inst.Focus = { X = inst.FocusDistance, Y = 0 }
	if facingL then inst.Focus.X = -inst.Focus.X end
	-- inst.FullFocus = { X = 6 * Const.TILE_SIZE, y = 0 }
	inst.PrevCameraPos = { X = 0, Y = 0 }
	inst.Tightness = 0.1
	inst.FocusMoveDuration = 2 * 60	-- 60 Hz frames
	inst.FocusMoveTimer = 0
	inst.FocusMoveFrom = 0
	inst.FocusMoveTo = 0
	inst.PrevFacingL = facingL

	inst.Body = body
	inst.Mover = mover

	inst.TrackingTargetPos = mover.TrackingTargetPos

	return inst
end


function CameraController:Init()
	local focusWorldX = self.Focus.X + self.TrackingTargetPos.X
	local focusWorldY = self.Focus.Y + self.TrackingTargetPos.Y
	self.PrevCameraPos.X = focusWorldX
	self.PrevCameraPos.Y = focusWorldY
	Cam:SetBounded(focusWorldX, focusWorldY)
end


function CameraController:PostUpdate()
	local facingL = self.Owner.FacingL
	if facingL != self.PrevFacingL then
		self:BeginFocusMove(facingL)
	end

	if self.FocusMoveTimer < self.FocusMoveDuration then
		local t = self.FocusMoveTimer / self.FocusMoveDuration
		self.Focus.X = Smoothstep(self.FocusMoveFrom, self.FocusMoveTo, t)
		
		self.FocusMoveTimer += 1
		if self.FocusMoveTimer >= self.FocusMoveDuration then
			self:EndFocusMove()
		end
	end

	self:TrackX()
	self:TrackY()
	
	self.PrevCameraPos.X, self.PrevCameraPos.Y = Cam:GetXY()
	self.PrevFacingL = facingL
end


function CameraController:TrackX()
	-- local velX = self.Body:GetX()
	-- local maxVelX = self.Mover.SpeedMax
	-- local normalizedVelX = velX / maxVelX
	-- self.Focus.X = self.FullFocus.X * normalizedVelX

	local prevX = self.PrevCameraPos.X
	local focusWorldX = self.Focus.X + self.TrackingTargetPos.X
	local camX = Lerp(prevX, focusWorldX, self.Tightness)
	Cam:SetXBounded(camX)
end


function CameraController:TrackY()
	local prevY = self.PrevCameraPos.Y
	local focusWorldY = self.Focus.Y + self.TrackingTargetPos.Y
	local camY = Lerp(prevY, focusWorldY, self.Tightness)
	Cam:SetYBounded(camY)
end


function CameraController:BeginFocusMove(facingL)
	self.FocusMoveFrom = self.Focus.X
	self.FocusMoveTo = facingL and -self.FocusDistance or self.FocusDistance
	self.FocusMoveTimer = 0
end


function CameraController:EndFocusMove()
	self.Focus.X = self.FocusMoveTo
end
