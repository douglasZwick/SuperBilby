--[[pod_format="raw",created="2026-12-02 17:43:32",modified="2026-12-04 20:39:18",revision=12]]
blink = {
	name = "blink",
}
blink.__index = blink
function blink.new()
	local inst = {
		blinking = false,
		timer = 0, 			-- 60 fps frames
		delay = 0,
		delay_lo = 120,		-- frames
		delay_hi = 300,		-- frames
		duration = 5,		-- frames
	}
	return setmetatable(inst, blink)
end


function blink:init()
	self.delay = self:get_delay()
end


function blink:get_delay()
	local hi = self.delay_hi
	local lo = self.delay_lo
	return (hi - lo) * rnd() + lo
end


function blink:update()
	self.timer += 1
	
	if self.blinking then
		if self.timer >= self.duration then
			self:end_blinking()
		end
	else
		if self.timer >= self.delay then
			self:begin_blinking()
		end
	end
end


function blink:begin_blinking()
	self.timer = 0
	self.blinking = true
end


function blink:end_blinking()
	self.timer = 0
	self.blinking = false
	self:init()
end
