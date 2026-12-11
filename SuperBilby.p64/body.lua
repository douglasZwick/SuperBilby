--[[pod_format="raw",created="2026-12-03 17:40:06",modified="2026-12-06 02:25:28",revision=25]]
once "component.lua"


---@class Body : Component
---@field Vel { X: number, Y: number }
---@field Gravity number
---@field TerminalVel number
--- Pos is an alias of Owner.Pos. It's not a copy
---@field Pos { X: number, Y: number }
Body = {}
Body.__index = Body
setmetatable(Body, Component)

---Constructs a new Body component
---@param owner Hero
---@return Body
function Body.New(owner)
	local inst = Component.New("Body", owner)
	inst = setmetatable(inst, Body)	--[[@as Body]]
	
	inst.Vel = { X = 0, Y = 0 }	-- pixels per 60 Hz frame
	inst.Gravity = -6.0 / 16.0	-- pixels per frame per frame
	inst.TerminalVel = -7.5			-- pixels per frame

	-- Intentionally an alias of the owner's position, NOT a copy!
	inst.Pos = owner.Pos

	return inst
end


function Body:GetVel() return self.Vel end
function Body:GetX() return self.Vel.X end
function Body:GetY() return self.Vel.Y end
---@param vel { X: number, Y: number }
function Body:SetVel(vel)
	self.Vel.X = vel.X
	self.Vel.Y = vel.Y
end
---@param vel { X: number, Y: number }
function Body:AddVel(vel)
	self.Vel.X += vel.X
	self.Vel.Y += vel.Y
end
---@param x number
function Body:SetX(x)
	self.Vel.X = x
end
---@param y number
function Body:SetY(y)
	self.Vel.Y = y
end
---@param x number
function Body:AddX(x)
	self.Vel.X += x
end
---@param y number
function Body:AddY(y)
	self.Vel.Y += y
end


function Body:BodyXUpdate()
	self:IntegrateX()
end


function Body:BodyYUpdate()
	self:HandleGravity()
	self:IntegrateY()
end


function Body:HandleGravity()
	self.Vel.Y = max(self.Vel.Y + self.Gravity, self.TerminalVel)
end


function Body:IntegrateX()
	self.Pos.X += self.Vel.X
end


function Body:IntegrateY()
	self.Pos.Y += self.Vel.Y
end
