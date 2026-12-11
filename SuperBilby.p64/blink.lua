--[[pod_format="raw",created="2026-12-02 17:43:32",modified="2026-12-04 20:39:18",revision=12]]
once "component.lua"


---@class Blink : Component
---@field Blinking boolean
---@field Timer integer
---@field Delay integer
---@field DelayMin integer
---@field DelayMax integer
---@field Duration integer
Blink = {}
Blink.__index = Blink
setmetatable(Blink, Component)

---Constructs a new Blink component
---@param owner Hero
---@return Blink
function Blink.New(owner)
	local inst = Component.New("Blink", owner)
	inst = setmetatable(inst, Blink)	--[[@as Blink]]
	
	inst.Blinking = false
	inst.Timer = 0				-- 60 Hz frames
	inst.Delay = 0				-- frames
	inst.DelayMin = 120		-- frames
	inst.DelayMax = 300		-- frames
	inst.Duration = 5			-- frames
	
	return inst
end


function Blink:Init()
	self.Delay = self:GetDelay()
end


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
