---@class Body : Component
Body = { Name = "Body" }
Body.__index = setmetatable(Body, Component)

---Constructs a new Body component
---@param owner Cog
---@return Body
function Body.New(owner)
	local base = Component.New(owner)
	---@class Body
	local inst = setmetatable(base, Body)
	
	inst.Vel = vec(0, 0)	      -- pixels per 60 Hz frame
	inst.TerminalVel = -7.5			-- pixels per frame
	inst.GravityScale = 1

	return inst
end


function Body:GetVel() return self.Vel end
function Body:GetX() return self.Vel.x end
function Body:GetY() return self.Vel.y end
function Body:GetXY() return self.Vel.x, self.Vel.y end
---@param vel Userdata
function Body:SetVel(vel)
	self.Vel.x = vel.x
	self.Vel.y = vel.y
end
function Body:SetXY(velX, velY)
	self.Vel.x = velX
	self.Vel.y = velY
end
---@param vel Userdata
function Body:AddVel(vel)
	self.Vel.x += vel.x
	self.Vel.y += vel.y
end
---@param x number
function Body:SetX(x)
	self.Vel.x = x
end
---@param y number
function Body:SetY(y)
	self.Vel.y = y
end
---@param x number
function Body:AddX(x)
	self.Vel.x += x
end
---@param y number
function Body:AddY(y)
	self.Vel.y += y
end


function Body:Attached()
	Physics:AddBody(self)
end


function Body:Detached()
	Physics:RemoveBody(self)
end


---@class Cog
---@field Body? Body
