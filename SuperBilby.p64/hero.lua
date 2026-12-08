--[[pod_format="raw",created="2026-12-02 06:46:57",modified="2026-12-08 07:35:28",revision=143]]
once "const.lua"
once "maps.lua"
once "log.lua"

once "body.lua"
once "tilemap_collider.lua"
once "mover.lua"
once "player_controller.lua"
once "blink.lua"
once "camera_controller.lua"


hero = {
	name = "hero",
	pos = { x = 0, y = 0 },
	gfx_offset = { x = -const.tile_half, y = const.tile_size },
	
	facing_l = false,
	body_spr = 1,
	eye_spr = 2,
	blink_spr = 3,
	dead_eye_spr = 4,
	eye_x = 3,
	eye_y = 0,
	l_eye_shift = -6,
	dead = false,
	
	components = {}
}


function hero:add(component)
	component.owner = self
	self[component.name] = component
	table.insert(self.components, component)
	
	return component
end


function hero:init(x, y)
	self.pos.x = x or 0
	self.pos.y = y or 0

	self:add(body.new())
	self:add(tilemap_collider.new())
	self:add(mover.new())
	self:add(player_controller.new())
	self:add(blink.new())
	self:add(camera_controller.new())
	
	for _, component in ipairs(self.components) do
		if type(component.init) == "function" then
			component:init()
		end
	end
end


function hero:update()
	for _, component in ipairs(self.components) do
		if type(component.update) == "function" then
			component:update()
		end
	end
	
	for _, component in ipairs(self.components) do
		if type(component.x_body_update) == "function" then
			component:x_body_update()
		end
	end
	
	for _, component in ipairs(self.components) do
		if type(component.x_collision_update) == "function" then
			component:x_collision_update()
		end
	end
	
	for _, component in ipairs(self.components) do
		if type(component.y_body_update) == "function" then
			component:y_body_update()
		end
	end
	
	for _, component in ipairs(self.components) do
		if type(component.y_collision_update) == "function" then
			component:y_collision_update()
		end
	end
	
	for _, component in ipairs(self.components) do
		if type(component.post_update) == "function" then
			component:post_update()
		end
	end
	
	for _, component in ipairs(self.components) do
		if type(component.cleanup) == "function" then
			component:cleanup()
		end
	end
end


function hero:draw(x, y)
	local x = self.pos.x + self.gfx_offset.x + (x or 0)
	local y = self.pos.y + self.gfx_offset.y + (y or 0)
	
	local body_spr = self.body_spr
	
	local eye_x = self.eye_x
	local eye_y = self.eye_y
	local eye_spr = self.dead_eye_spr
	
	if not self.dead then
		eye_spr = self.eye_spr
		
		if self.blink.blinking then
			eye_spr = self.blink_spr
		end
	end
	
	if self.facing_l then
		eye_x += self.l_eye_shift
	end
	
	y = maps.current.height - y
	
	spr(body_spr, x, y)
	spr(eye_spr, x + eye_x, y + eye_y)
	
	for _, component in pairs(self.components) do
		if type(component.draw) == "function" then
			component:draw()
		end
	end
end


function hero:face_left()
	self.facing_l = true
end


function hero:face_right()
	self.facing_l = false
end
