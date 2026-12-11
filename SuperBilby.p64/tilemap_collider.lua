--[[pod_format="raw",created="2026-12-03 00:55:37",modified="2026-12-07 19:05:22",revision=97]]
once "component.lua"
once "const.lua"
once "maps.lua"


local tile = Const.TILE_SIZE
local half = Const.TILE_HALF
local e = 1e-3	-- small epsilon, applied to keep hotspots inside this object
local corner = 4

---@class Hotspot
---@field X number
---@field Y number
---@field Triggered boolean

---@class TilemapCollider : Component
---@field Hotspots { RB: Hotspot, RT: Hotspot, TR: Hotspot, TL: Hotspot, LT: Hotspot, LB: Hotspot, BL: Hotspot, BR: Hotspot }
---@field CancelUpwardVelocityOnSnapDown boolean
---@field DebugDrawHotspots boolean
--- Aliases
---@field Pos { X: number, Y: number }
--- Loose Dependencies
---@field Body Body?
TilemapCollider = {}
TilemapCollider.__index = TilemapCollider
setmetatable(TilemapCollider, Component)

---Constructs a new TilemapCollider component
---@param owner Hero
---@return TilemapCollider
function TilemapCollider.New(owner)
	local inst = Component.New("TilemapCollider", owner)
	inst = setmetatable(inst, TilemapCollider)	--[[@as TilemapCollider]]
	inst.Hotspots = {	-- px relative to the owner's origin
		RB = { X = half - e, Y = corner, Triggered = false },
		RT = { X = half - e, Y = tile - corner, Triggered = false },
		TR = { X = half - corner, Y = tile - e, Triggered = false },
		TL = { X = corner - half, Y = tile - e, Triggered = false },
		LT = { X = e - half, Y = tile - corner, Triggered = false },
		LB = { X = e - half, Y = corner, Triggered = false },
		BL = { X = corner - half, Y = e, Triggered = false },
		BR = { X = half - corner, Y = e, Triggered = false },
	}
	inst.CancelUpwardVelocityOnSnapDown = true
	inst.DebugDrawHotspots = false

	inst.Pos = owner.Pos

	inst.Body = owner.Body	--[[@as Body]]

	return inst
end


---Gets the world X coord of this object's L side
---@return number
function TilemapCollider:GetWorldL()
	return self.Pos.X - Const.TILE_HALF
end
---Gets the world X coord of this object's R side
---@return number
function TilemapCollider:GetWorldR()
	return self.Pos.X + Const.TILE_HALF
end
---Gets the world Y coord of this object's B side
---@return number
function TilemapCollider:GetWorldB()
	return self.Pos.Y
end
---Gets the world Y coord of this object's T side
---@return number
function TilemapCollider:GetWorldT()
	return self.Pos.Y + Const.TILE_SIZE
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
	return self.Pos.X + hs.X
end


---Gets the world Y coord of the given hotspot
---@param hs Hotspot
---@return number
function TilemapCollider:GetHotspotWorldY(hs)
	return self.Pos.Y + hs.Y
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
	self.Pos.X += snapDistance

	if self.Body then
		self.Body:SetX(min(0, self.Body:GetX())) end
end
---Snaps this object to the right and cancels X velocity.
---Called in CheckRL when our L side hits something
---@param tileR number
function TilemapCollider:SnapR(tileR)
	local snapDistance = tileR - self:GetWorldL()
	self.Pos.X += snapDistance

	if self.Body then
		self.Body:SetX(max(0, self.Body:GetX())) end
end
---Snaps this object to the down and maybe cancels Y velocity.
---Called in CheckTB when our head hits something
---@param tileB number
function TilemapCollider:SnapD(tileB)
	local snapDistance = tileB - self:GetWorldT()
	self.Pos.Y += snapDistance

	if not self.CancelUpwardVelocityOnSnapDown then return end

	if self.Body then
		self.Body:SetY(min(0, self.Body:GetY())) end
end
---Snaps this object to the up and cancels Y velocity.
---Called in CheckTB when our feet hit something
---@param tileT number
function TilemapCollider:SnapU(tileT)
	local snapDistance = tileT - self:GetWorldB()
	self.Pos.Y += snapDistance

	if self.Body then
		self.Body:SetY(max(0, self.Body:GetY())) end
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


---Draws the given hotspot. Called from Draw only if the relevant debug draw flag is set
---@param pos { X: number, Y: number }
---@param hs Hotspot
local function DrawHotspot(pos, hs)
	local x = pos.X + hs.X
	local y = pos.Y + hs.Y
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
		DrawHotspot(self.Pos, hs)
	end
end


function TilemapCollider:Draw()
	if self.DebugDrawHotspots then
		self:DrawHotspots()
	end
end
