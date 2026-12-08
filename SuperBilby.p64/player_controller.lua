--[[pod_format="raw",created="2026-12-02 19:49:29",modified="2026-12-08 07:39:07",revision=33]]
player_controller = {
	name = "player_controller",
}
player_controller.__index = player_controller
function player_controller.new()
	local inst = {}
	return setmetatable(inst, player_controller)
end


function player_controller:init()
	-- explicit dependency on mover
	self.mover = self.owner.mover
end


function player_controller:update()
	local input_x = 0
	local jump_requested = btnp(4)
	local jump_held = btn(4)
	
	if btn(1) then
		input_x += 1
		self.owner:face_right()
	end
	if btn(0) then
		input_x -= 1
		self.owner:face_left()
	end
	
	self.mover:move(input_x, jump_requested, jump_held)
end
