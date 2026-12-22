---@class Eyes : Graphical
Eyes = { Name = "Eyes" }
Eyes.__index = setmetatable(Eyes, Graphical)

---Constructs a new Eyes component
---@param owner Cog
---@return Eyes
function Eyes.New(owner)
	local base = Graphical.New(owner)
	---@class Eyes
	---@field Facer Facer
	---@field Health Health
	inst = setmetatable(base, Eyes)

	inst.Dependencies = {
		"Facer",
		"Health",
	}
	
	inst.DefaultFrameIndex = 2
	inst.BlinkingFrameIndex = 3
	inst.DeadFrameIndex = 4
	inst.FacingLShift = -6
	inst.DefaultXOffset = 3
	inst.Blinking = false
	inst.Timer = 0				-- 60 Hz frames
	inst.Delay = 0				-- frames
	inst.DelayMin = 120		-- frames
	inst.DelayMax = 300		-- frames
	inst.Duration = 5			-- frames

	inst.Priority = 10
	
	return inst
end


function Eyes:Init()
	self.Delay = self:GetDelay()
end


function Eyes:GetDelay()
	local hi = self.DelayMin
	local lo = self.DelayMax
	return (hi - lo) * rnd() + lo
end


function Eyes:Update()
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


function Eyes:BeginBlinking()
	self.Timer = 0
	self.Blinking = true
end


function Eyes:EndBlinking()
	self.Timer = 0
	self.Blinking = false
	self:Init()
end


function Eyes:Draw()
	local x = self.Owner.Pos.x + self.Offset.x + self.DefaultXOffset
	local y = self.Owner.Pos.y + self.Offset.y
	local frameIndex = self.DeadFrameIndex

	if not self.Health.Dead then
		frameIndex = self.DefaultFrameIndex

		if self.Blinking then
			frameIndex = self.BlinkingFrameIndex
		end
	end

	if self.Facer.FacingLeft then
		x += self.FacingLShift
	end

	Graphics:DrawSprite(frameIndex, x, y)
end


---@class Cog
---@field Eyes? Eyes
