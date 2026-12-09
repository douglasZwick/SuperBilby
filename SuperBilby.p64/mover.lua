--[[pod_format="raw",created="2026-12-02 19:37:41",modified="2026-12-08 08:21:20",revision=164]]
once "utils.lua"


mover = {
	name = "mover",
}
mover.__index = mover
function mover.new()
	local inst = {
		speed_max = 3,
		accel = 2.0 / 16.0,
		decel = 2.0 / 16.0,
		min_jump_speed = 2.5, -- jump speed while standing still
		max_jump_speed = 4,	-- jump speed at full running start
		rising_speed = 0,
		initial_rising_speed = 12.0 / 16.0,
		rising_decel = 1.0 / 16.0,
		grounded = false,
		prev_grounded = false,
		rising = false,
		coyote_duration = 4, -- time in frames
		coyote_timer = 0,
	}
	return setmetatable(inst, mover)
end


function mover:init()
	-- explicit dependencies on body, tilemap_collider
	self.body = self.owner.body
	self.tilemap_collider = self.owner.tilemap_collider
end


-- Intended to be called every frame by a controller of some stripe
-- Since it's called every frame, update-ish stuff can go in here, such as
--   timer incrementation and the like
function mover:move(input_x, jump_requested, jump_held)
	self:ground_check()
	self:handle_movement(input_x)
	self:handle_jumping(jump_requested)
	self:handle_rising(jump_held)
	self:update_coyote_timer()
end


function mover:ground_check()
	local bl, br = self.tilemap_collider:get_bottom_hotspots()
	self.grounded = bl.triggered or br.triggered
	
	if self.grounded and not self.prev_grounded then
		self:land()
	elseif not self.grounded and self.prev_grounded then
		self:leave_ground()
	end
	
	self.prev_grounded = self.grounded
end


function mover:land()
	-- Probably not much to do here right now, but this is where SFX would go
end


function mover:leave_ground()
	-- Start the coyote timer
	self:start_coyote_timer()
end


function mover:handle_movement(input_x)
	local vel_x = self.body:get_x()
	
	-- Decay x velocity toward 0 if there's no controller input
	if input_x == 0 then
		-- Use max and min appropriately to clamp x velocity at 0
		if vel_x >= 0 then
			vel_x = max(0, vel_x - self.decel)
		else -- self.vel.x < 0
			vel_x = min(0, vel_x + self.decel)
		end
	-- Otherwise, use the 1D dot product to check input alignment with velocity
	elseif input_x * vel_x < 0 then
		-- Should NOT clamp, since the controller is actively trying to turn around
		if vel_x >= 0 then
			vel_x -= self.decel
		else -- self.vel.x < 0
			vel_x += self.decel
		end
	end
	
	-- Integrate acceleration onto x velocity...
	vel_x += input_x * self.accel
	-- ...then clamp x velocity to be -speed_max <= vel_x <= speed_max
	local hi = self.speed_max
	local lo = -hi
	vel_x = mid(lo, vel_x, hi)
	
	-- Finally, apply x velocity to the body
	self.body:set_x(vel_x)
end


function mover:handle_jumping(jump_requested)
	if (jump_requested) self:attempt_jump()
end


function mover:attempt_jump()
	if (not self:can_jump()) return
	
	self:jump()
end


function mover:can_jump()
	return self.grounded or self.coyote_timer < self.coyote_duration
end


function mover:jump()
	local x_speed = abs(self.body:get_x())
	local speed_frac = x_speed / self.speed_max
	local lo = self.min_jump_speed
	local hi = self.max_jump_speed
	local jump_speed = lerp(lo, hi, speed_frac)
	self.body:set_y(jump_speed)
	self.grounded = false
	self:begin_rising()
	-- End the coyote timer, just in case it's running, by setting its value to
	--   one more than its duration, just to be safe
	self.coyote_timer = self.coyote_duration + 1
end


function mover:begin_rising()
	self.rising = true
	self.rising_speed = self.initial_rising_speed
end


function mover:handle_rising(jump_held)
	if self.rising then
		if self.body:get_y() <= 0 or not jump_held then
			self:end_rising()
			return
		end
		
		self.body:add_y(self.rising_speed)
		self.rising_speed -= self.rising_decel
		if self.rising_speed <= 0 then
			self:end_rising()
		end
	end
end


function mover:end_rising()
	self.rising = false
end


function mover:update_coyote_timer()
	self.coyote_timer += 1
end


function mover:start_coyote_timer()
	self.coyote_timer = 0
end
