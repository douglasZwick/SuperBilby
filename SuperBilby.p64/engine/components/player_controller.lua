---@class PlayerController : Component
PlayerController = {}
PlayerController.__index = PlayerController
setmetatable(PlayerController, Component)

---Constructs a new PlayerController component
---@param owner Cog
---@param mover Mover
---@param facer Facer
---@return PlayerController
function PlayerController.New(owner, mover, facer)
	local base = Component.New("PlayerController", owner)
	---@class PlayerController
	local inst = setmetatable(base, PlayerController)
	-- Dependencies

	inst.Mover = mover
	inst.Facer = facer

	---@type Button
	inst.RightButton = 1
	---@type Button
	inst.LeftButton = 0
	---@type Button
	inst.JumpButton = 4

	return inst
end


function PlayerController:Update()
	local inputX = 0
	local jumpRequested = IM.Pr(self.JumpButton)	--[[@as boolean]]
	local jumpHeld = IM.Dn(self.JumpButton)				--[[@as boolean]]
	
	if IM.Dn(self.RightButton) then
		inputX += 1
		self:FaceRight()
	end
	if IM.Dn(self.LeftButton) then
		inputX -= 1
		self:FaceLeft()
	end
	
	self.Mover:Move(inputX, jumpRequested, jumpHeld)
end


function PlayerController:FaceRight()
	self.Facer:FaceRight()
end


function PlayerController:FaceLeft()
	self.Facer:FaceLeft()
end
