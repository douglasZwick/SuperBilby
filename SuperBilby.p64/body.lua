--[[pod_format="raw",created="2026-12-03 17:40:06",modified="2026-12-06 02:25:28",revision=25]]
body = {
	name = "body",
}
body.__index = body
function body.new()
	local inst = {
		vel = { x = 0, y = 0},
		gravity = -6.0 / 16.0,
		terminal_vel = -7.5,
	}
	return setmetatable(inst, body)
end


function body:get_vel() return self.vel end
function body:get_x() return self.vel.x end
function body:get_y() return self.vel.y end
function body:set_vel(vel)
	self.vel.x = vel.x
	self.vel.y = vel.y
end
function body:add_vel(vel)
	self.vel.x += vel.x
	self.vel.y += vel.y
end
function body:set_x(x)
	self.vel.x = x
end
function body:set_y(y)
	self.vel.y = y
end
function body:add_x(x)
	self.vel.x += x
end
function body:add_y(y)
	self.vel.y += y
end


function body:init()
	-- Intentionally an alias of the owner's position, NOT a copy!
	self.pos = self.owner.pos
end


function body:x_body_update()
	self:x_integrate()
end


function body:y_body_update()
	self:handle_gravity()
	self:y_integrate()
end


function body:handle_gravity()
	self.vel.y = max(self.vel.y + self.gravity, self.terminal_vel)
end


function body:x_integrate()
	self.pos.x += self.vel.x
end


function body:y_integrate()
	self.pos.y += self.vel.y
end
