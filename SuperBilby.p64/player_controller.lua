--[[pod_format="raw",created="2026-12-02 19:49:29",modified="2026-12-08 07:39:07",revision=33]]
once "component.lua"


---@class PlayerController : Component
---@field RightButton integer
---@field LeftButton integer
---@field JumpButton integer
--- Dependencies
---@field Mover Mover
PlayerController = {}
PlayerController.__index = PlayerController
setmetatable(PlayerController, Component)

---Constructs a new PlayerController component
---@param owner Hero
---@param mover Mover
---@return PlayerController
function PlayerController.New(owner, mover)
	local inst = Component.New("PlayerController", owner)
	inst = setmetatable(inst, PlayerController)	--[[@as PlayerController]]
	inst.RightButton = 1
	inst.LeftButton = 0
	inst.JumpButton = 4

	inst.Mover = mover

	return inst
end


function PlayerController:Update()
	local inputX = 0
	local jumpRequested = btnp(self.JumpButton)	--[[@as boolean]]
	local jumpHeld = btn(self.JumpButton)				--[[@as boolean]]
	
	if btn(self.RightButton) then
		inputX += 1
		self.Owner:FaceRight()
	end
	if btn(self.LeftButton) then
		inputX -= 1
		self.Owner:FaceLeft()
	end
	
	self.Mover:Move(inputX, jumpRequested, jumpHeld)
end
