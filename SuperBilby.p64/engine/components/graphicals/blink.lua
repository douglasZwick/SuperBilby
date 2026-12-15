---@class Blink : Graphical
Blink = {}
Blink.__index = Blink
setmetatable(Blink, Graphical)

---Constructs a new Blink component
---@param owner Cog
---@return Blink
function Blink.New(owner)
	local base = Component.New("Blink", owner)
	---@class Blink
	inst = setmetatable(base, Blink)
	
	inst.Blinking = false
	inst.Timer = 0				-- 60 Hz frames
	inst.Delay = 0				-- frames
	inst.DelayMin = 120		-- frames
	inst.DelayMax = 300		-- frames
	inst.Duration = 5			-- frames
	
	return inst
end


-- function Blink:Init()
-- 	self.Delay = self:GetDelay()
-- end


function Blink:GetDelay()
	local hi = self.DelayMin
	local lo = self.DelayMax
	return (hi - lo) * rnd() + lo
end


function Blink:Update()
	self.Timer += 1
	
	if self.Blinking then
		if self.Timer >= self.Duration then
			self:EndBlinking()
		end
	else
		if self.Timer >= self.Delay then
			self:BeginBlinking()
		end
	end
end


function Blink:BeginBlinking()
	self.Timer = 0
	self.Blinking = true
end


function Blink:EndBlinking()
	self.Timer = 0
	self.Blinking = false
	self:Init()
end
