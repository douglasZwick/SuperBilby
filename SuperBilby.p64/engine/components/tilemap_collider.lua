---@class TilemapCollider : Component
TilemapCollider = { Name = "TilemapCollider" }
TilemapCollider.__index = setmetatable(TilemapCollider, Component)

---Constructs a new TilemapCollider component
---@param owner Cog
---@return TilemapCollider
function TilemapCollider.New(owner)
	local base = Component.New(owner)
	---@class TilemapCollider
	local inst = setmetatable(base, TilemapCollider)

	inst.CornerSize = 4
	---@type HotspotOctet
	inst.Hotspots = {	-- px relative to the owner's origin
		RB = { X = 0, Y = 0, Triggered = false },
		RT = { X = 0, Y = 0, Triggered = false },
		TR = { X = 0, Y = 0, Triggered = false },
		TL = { X = 0, Y = 0, Triggered = false },
		LT = { X = 0, Y = 0, Triggered = false },
		LB = { X = 0, Y = 0, Triggered = false },
		BL = { X = 0, Y = 0, Triggered = false },
		BR = { X = 0, Y = 0, Triggered = false },
	}
	inst.CancelUpwardVelocityOnSnapDown = true

	inst.InitPriority = 100

	return inst
end

---@class Hotspot
---@field X number
---@field Y number
---@field Triggered boolean

---@class HotspotOctet
---@field RB Hotspot
---@field RT Hotspot
---@field TR Hotspot
---@field TL Hotspot
---@field LT Hotspot
---@field LB Hotspot
---@field BL Hotspot
---@field BR Hotspot


function TilemapCollider:Attached()
	Physics:AddTilemapCollider(self)
end


function TilemapCollider:Detached()
	Physics:RemoveTilemapCollider(self)
end


function TilemapCollider:Init()
	self:SetUpAllHotspots()
end


function TilemapCollider:SetUpAllHotspots()
	local r = self.Owner.Aabb.R
	local t = self.Owner.Aabb.T
	local l = self.Owner.Aabb.L
	local b = self.Owner.Aabb.B
	local c = self.CornerSize
	self:SetUpHotspot(self.Hotspots.RB, r, b,  0,  c)
	self:SetUpHotspot(self.Hotspots.RT, r, t,  0, -c)
	self:SetUpHotspot(self.Hotspots.TR, r, t, -c,  0)
	self:SetUpHotspot(self.Hotspots.TL, l, t,  c,  0)
	self:SetUpHotspot(self.Hotspots.LT, l, t,  0, -c)
	self:SetUpHotspot(self.Hotspots.LB, l, b,  0,  c)
	self:SetUpHotspot(self.Hotspots.BL, l, b,  c,  0)
	self:SetUpHotspot(self.Hotspots.BR, r, b, -c,  0)
end


---@param hs Hotspot
function TilemapCollider:SetUpHotspot(hs, refX, refY, offsetX, offsetY)
	hs.X = refX + offsetX
	hs.Y = refY + offsetY
end


---@param cornerSize number
function TilemapCollider:SetCornerSize(cornerSize)
	self.CornerSize = cornerSize
	self:SetUpAllHotspots()
end


---Gets the world X coord of this object's L side
---@return number
function TilemapCollider:GetWorldL()
	return self:GetHotspotWorldX(self.Hotspots.LB)
end
---Gets the world X coord of this object's R side
---@return number
function TilemapCollider:GetWorldR()
	return self:GetHotspotWorldX(self.Hotspots.RB)
end
---Gets the world Y coord of this object's B side
---@return number
function TilemapCollider:GetWorldB()
	return self:GetHotspotWorldY(self.Hotspots.BL)
end
---Gets the world Y coord of this object's T side
---@return number
function TilemapCollider:GetWorldT()
	return self:GetHotspotWorldY(self.Hotspots.TL)
end


---Gets the two R-side hotspots
---@return Hotspot
---@return Hotspot
function TilemapCollider:GetRightHotspots()
	return self.Hotspots.RB, self.Hotspots.RT
end
---Gets the two T-side hotspots
---@return Hotspot
---@return Hotspot
function TilemapCollider:GetTopHotspots()
	return self.Hotspots.TR, self.Hotspots.TL
end
---Gets the two L-side hotspots
---@return Hotspot
---@return Hotspot
function TilemapCollider:GetLeftHotspots()
	return self.Hotspots.LT, self.Hotspots.LB
end
---Gets the two B-side hotspots
---@return Hotspot
---@return Hotspot
function TilemapCollider:GetBottomHotspots()
	return self.Hotspots.BL, self.Hotspots.BR
end


function TilemapCollider:CollisionXUpdate()
	self:CheckRL()
end


function TilemapCollider:CollisionYUpdate()
	self:CheckTB()
end


---Gets the world X coord of the given hotspot
---@param hs Hotspot
---@return number
function TilemapCollider:GetHotspotWorldX(hs)
	return self.Owner.Pos.x + hs.X
end


---Gets the world Y coord of the given hotspot
---@param hs Hotspot
---@return number
function TilemapCollider:GetHotspotWorldY(hs)
	return self.Owner.Pos.y + hs.Y
end


---Gets the world XY coords of the given hotspot
---@param hs Hotspot
---@return number
---@return number
function TilemapCollider:GetHotspotWorldXY(hs)
	return self.Owner.Pos.x + hs.X, self.Owner.Pos.y + hs.Y
end


---Checks the horizontal hotspots
function TilemapCollider:CheckRL()
	local tileA, tileB
	local solidA, solidB
	local hsWorldX
	local solidIndex = Const.SOLID_INDEX

	-- Check the right!
	tileA = self:GetTileIndexAtHotspot(self.Hotspots.RB)
	tileB = self:GetTileIndexAtHotspot(self.Hotspots.RT)

	-- TODO:
	--   Slopes will come into play here
	solidA = fget(tileA, solidIndex)
	solidB = fget(tileB, solidIndex)
	self.Hotspots.RB.Triggered = solidA
	self.Hotspots.RT.Triggered = solidB

	if solidA or solidB then
		hsWorldX = self:GetHotspotWorldX(self.Hotspots.RB)
		local colL = GetColWorldLFromWorldX(hsWorldX)
		self:SnapL(colL)
	end

	-- Check the left!
	tileA = self:GetTileIndexAtHotspot(self.Hotspots.LT)
	tileB = self:GetTileIndexAtHotspot(self.Hotspots.LB)

	solidA = fget(tileA, solidIndex)
	solidB = fget(tileB, solidIndex)
	self.Hotspots.LT.Triggered = solidA
	self.Hotspots.LB.Triggered = solidB

	if solidA or solidB then
		hsWorldX = self:GetHotspotWorldX(self.Hotspots.LT)
		local ColR = GetColWorldRFromWorldX(hsWorldX)
		self:SnapR(ColR)
	end
end


---Checks the vertical hotspots
function TilemapCollider:CheckTB()
	local tileA, tileB
	local solidA, solidB
	local hsWorldY
	local solidIndex = Const.SOLID_INDEX

	-- Check the top!
	tileA = self:GetTileIndexAtHotspot(self.Hotspots.TR)
	tileB = self:GetTileIndexAtHotspot(self.Hotspots.TL)

	solidA = fget(tileA, solidIndex)
	solidB = fget(tileB, solidIndex)
	self.Hotspots.TR.Triggered = solidA
	self.Hotspots.TL.Triggered = solidB

	if solidA or solidB then
		hsWorldY = self:GetHotspotWorldY(self.Hotspots.TR)
		local rowB = GetRowWorldBFromWorldY(hsWorldY)
		self:SnapD(rowB)
	end

	-- Check the bottom!
	tileA = self:GetTileIndexAtHotspot(self.Hotspots.BL)
	tileB = self:GetTileIndexAtHotspot(self.Hotspots.BR)

	solidA = fget(tileA, solidIndex)
	solidB = fget(tileB, solidIndex)
	self.Hotspots.BL.Triggered = solidA
	self.Hotspots.BR.Triggered = solidB

	if solidA or solidB then
		hsWorldY = self:GetHotspotWorldY(self.Hotspots.BL)
		local rowT = GetRowWorldTFromWorldY(hsWorldY)
		self:SnapU(rowT)
	end
end


---Snaps this object to the left and cancels X velocity.
---Called in CheckRL when our R side hits something
---@param tileL number
function TilemapCollider:SnapL(tileL)
	local snapDistance = tileL - self:GetWorldR()
	self.Owner.Pos.x += snapDistance

	if self.Owner.Body then
		self.Owner.Body:SetX(min(0, self.Owner.Body:GetX())) end
end
---Snaps this object to the right and cancels X velocity.
---Called in CheckRL when our L side hits something
---@param tileR number
function TilemapCollider:SnapR(tileR)
	local snapDistance = tileR - self:GetWorldL()
	self.Owner.Pos.x += snapDistance

	if self.Owner.Body then
		self.Owner.Body:SetX(max(0, self.Owner.Body:GetX())) end
end
---Snaps this object to the down and maybe cancels Y velocity.
---Called in CheckTB when our head hits something
---@param tileB number
function TilemapCollider:SnapD(tileB)
	local snapDistance = tileB - self:GetWorldT()
	self.Owner.Pos.y += snapDistance

	if not self.CancelUpwardVelocityOnSnapDown then return end

	if self.Owner.Body then
		self.Owner.Body:SetY(min(0, self.Owner.Body:GetY())) end
end
---Snaps this object to the up and cancels Y velocity.
---Called in CheckTB when our feet hit something
---@param tileT number
function TilemapCollider:SnapU(tileT)
	local snapDistance = tileT - self:GetWorldB()
	self.Owner.Pos.y += snapDistance

	if self.Owner.Body then
		self.Owner.Body:SetY(max(0, self.Owner.Body:GetY())) end
end


---Gets the index of the tile that the given hotspot is touching
---@param hs Hotspot
---@return integer
function TilemapCollider:GetTileIndexAtHotspot(hs)
	-- get the world position of the hotspot by adding its XY offset to its owner's
	--   XY position
	local worldX = self:GetHotspotWorldX(hs)
	local worldY = self:GetHotspotWorldY(hs)
	-- return the tile at that world position
	return WorldMGet(worldX, worldY)
end


---Draws the given hotspot. Called from DebugDraw only if the relevant debug draw flag is set
---@param hs Hotspot
function TilemapCollider:DrawHotspot(hs)
	local x, y = self:GetHotspotWorldXY(hs)
	local circleColor = 2
	local dotColor = 12
	if hs.Triggered then
		circleColor = 8
		dotColor = 10
	end

	-- Invert y for the API call
	y = Maps.Current.Height - y
	circ(x, y, 1, circleColor)
	pset(x, y, dotColor)
end


---Draws all of this object's hotspots
function TilemapCollider:DrawHotspots()
	for _, hs in pairs(self.Hotspots) do
		self:DrawHotspot(hs)
	end
end


function TilemapCollider:DebugDraw()
	self:DrawHotspots()
end


---@class Cog
---@field TilemapCollider? TilemapCollider
