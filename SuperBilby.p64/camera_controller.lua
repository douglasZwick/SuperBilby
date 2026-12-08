--[[pod_format="raw",created="2026-12-07 18:44:41",modified="2026-12-08 07:32:52",revision=13]]
once "const.lua"
once "camera.lua"
once "log.lua"
once "utils.lua"


camera_controller = {
	name = "camera_controller",
}
camera_controller.__index = camera_controller
function camera_controller.new()
	local inst = {
		focus = { x = 0, y = 0 },
		full_focus = { x = 6 * const.tile_size, y = 0 },
		tightness = 0.25,
	}
	return setmetatable(inst, camera_controller)
end


function camera_controller:init()
	self.pos = self.owner.pos
end


function camera_controller:post_update()
	cam:set_bounded(self.pos)
end


function camera_controller:track_x()
	cam:set_x_bounded(self.pos.x)
end


function camera_controller:track_y()
	cam:set_y_bounded(self.pos.y)
end
