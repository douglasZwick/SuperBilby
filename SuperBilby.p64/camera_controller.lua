--[[pod_format="raw",created="2026-12-07 18:44:41",modified="2026-12-08 07:32:52",revision=13]]
once "component.lua"
once "const.lua"
once "camera.lua"
once "log.lua"
once "utils.lua"


---@class CameraController : Component
---@field Focus { X: number, Y: number }
---@field FullFocus { X: number, Y: number }
---@field Tightness number
--- Dependencies
---@field Body Body
---@field Mover Mover
--- Aliases
---@field Pos { X: number, Y: number }
CameraController = {}
CameraController.__index = CameraController
setmetatable(CameraController, Component)

---Constructs a new CameraController component
---@param owner Hero
---@param body Body
---@param mover Mover
---@return CameraController
function CameraController.New(owner, body, mover)
	local inst = Component.New("CameraController", owner)
	inst = setmetatable(inst, CameraController)	--[[@as CameraController]]
	
	inst.Focus = { X = 0, Y = 0 }
	inst.FullFocus = { X = 6 * Const.TILE_SIZE, y = 0 }
	inst.Tightness = 0.25

	inst.Body = body
	inst.Mover = mover

	inst.Pos = owner.Pos

	return inst
end


function CameraController:PostUpdate()
	-- local vel_x = 
	Cam:SetBounded(self.Pos)
end


function CameraController:TrackX()
	Cam:SetXBounded(self.Pos.X)
end


function CameraController:TrackY()
	Cam:SetYBounded(self.Pos.Y)
end
