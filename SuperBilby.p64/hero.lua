--[[pod_format="raw",created="2026-12-02 06:46:57",modified="2026-12-08 07:35:28",revision=143]]
once "const.lua"
once "maps.lua"
once "log.lua"

once "component.lua"
once "body.lua"
once "tilemap_collider.lua"
once "mover.lua"
once "player_controller.lua"
once "blink.lua"
once "camera_controller.lua"


---@class Hero
---@field Name string
---@field Pos { X: number, Y: number, }
---@field GfxOffset { X: number, Y: number, }
---@field FacingL boolean
---@field BodySpr integer
---@field BlinkSpr integer
---@field DeadEyeSpr integer
---@field EyeX number
---@field EyeY number
---@field EyeShiftL number
---@field Dead boolean
---@field Components Component[]
---@field [string] Component
Hero = {
	Name = "Hero",
	Pos = { X = 0, Y = 0 },
	GfxOffset = { X = -Const.TILE_HALF, Y = Const.TILE_SIZE },

	FacingL = false,
	BodySpr = 1,
	EyeSpr = 2,
	BlinkSpr = 3,
	DeadEyeSpr = 4,
	EyeX = 3,
	EyeY = 0,
	EyeShiftL = -6,
	Dead = false,

	Components = {}
}


---Adds the given component
---@param component Component
---@return Component
function Hero:Add(component)
	component.Owner = self
	self[component.Name] = component
	add(self.Components, component)

	return component
end


---Initializes the hero by adding every component it should have,
---and then calling all of their Init methods
---@param x number
---@param y number
function Hero:Init(x, y)
	self.Pos.X = x or 0
	self.Pos.Y = y or 0

	local body = self:Add(Body.New(self))  --[[@as Body]]
	local tilemapCollider = self:Add(TilemapCollider.New(self))	 --[[@as TilemapCollider]]
	local mover = self:Add(Mover.New(self, body, tilemapCollider))	--[[@as Mover]]
	self:Add(PlayerController.New(self, mover))
	self:Add(Blink.New(self))
	self:Add(CameraController.New(self, body, mover))

	for _, component in ipairs(self.Components) do
		component:Init()
	end
end


---Updates all the hero's components
function Hero:Update()
	for _, component in ipairs(self.Components) do
		component:Update()
	end

	for _, component in ipairs(self.Components) do
		component:BodyXUpdate()
	end

	for _, component in ipairs(self.Components) do
		component:CollisionXUpdate()
	end

	for _, component in ipairs(self.Components) do
		component:BodyYUpdate()
	end

	for _, component in ipairs(self.Components) do
		component:CollisionYUpdate()
	end

	for _, component in ipairs(self.Components) do
		component:PostUpdate()
	end

	for _, component in ipairs(self.Components) do
		component:Cleanup()
	end
end


---Draws the hero and any visual components it may have
---@param x number?
---@param y number?
function Hero:Draw(x, y)
	x = self.Pos.X + self.GfxOffset.X + (x or 0)
	y = self.Pos.Y + self.GfxOffset.Y + (y or 0)

	local bodySpr = self.BodySpr

	local eyeX = self.EyeX
	local eyeY = self.EyeY
	local eyeSpr = self.DeadEyeSpr

	if not self.Dead then
		eyeSpr = self.EyeSpr

		if self.Blink.blinking then
			eyeSpr = self.BlinkSpr
		end
	end

	if self.FacingL then
		eyeX += self.EyeShiftL
	end

	y = Maps.Current.Height - y

	spr(bodySpr, x, y)
	spr(eyeSpr, x + eyeX, y + eyeY)

	for _, component in pairs(self.Components) do
		component:Draw()
	end
end


---Makes the hero face to the left
function Hero:FaceLeft()
	self.FacingL = true
end


---Makes the hero face to the right
function Hero:FaceRight()
	self.FacingL = false
end
