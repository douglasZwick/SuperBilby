---@class PlayerController : Component
PlayerController = {}
PlayerController.__index = PlayerController
setmetatable(PlayerController, Component)

---Constructs a new PlayerController component
---@param owner Cog
---@param mover Mover
---@return PlayerController
function PlayerController.New(owner, mover)
	local base = Component.New("PlayerController", owner)
	---@class PlayerController
	local inst = setmetatable(base, PlayerController)
	-- Dependencies

	inst.Mover = mover

	inst.RightButton = 1
	inst.LeftButton = 0
	inst.JumpButton = 4

	return inst
end


function PlayerController:Update()
	local inputX = 0
	local jumpRequested = btnp(self.JumpButton)	--[[@as boolean]]
	local jumpHeld = btn(self.JumpButton)				--[[@as boolean]]
	
	if btn(self.RightButton) then
		inputX += 1
		self:FaceRight()
	end
	if btn(self.LeftButton) then
		inputX -= 1
		self:FaceLeft()
	end
	
	self.Mover:Move(inputX, jumpRequested, jumpHeld)
end


function PlayerController:FaceRight()
	-- TODO:
	--   Somehow tell the owner that we faced right
end


function PlayerController:FaceLeft()
	-- TODO:
	--   Somehow tell the owner that we faced left
end
