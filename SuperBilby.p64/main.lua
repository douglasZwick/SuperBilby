--[[pod_format="raw",created="2026-12-02 07:19:48",modified="2026-12-07 22:09:06",revision=116]]
include "once.lua"

once "log.lua"
once "maps.lua"
once "camera.lua"
once "hero.lua"

main = {
	frame = 0
}

local paused = false
local shouldStep = false
local pauseBtn = 12
local stepBtn = 13


local function Pause()
	paused = true
end


local function Unpause()
	paused = false
end


local function TogglePause()
	if paused then
		Unpause()
	else
		Pause()
	end
end


local function Step()
	shouldStep = true
	Pause()
end


function _init()
	window()
	Debug.Log("Starting up")
	
	local mainMap = Maps.New("map/0.map", "Main")

	Maps.Load(mainMap)
	
	Cam:Init()
	
	local heroX, heroY = GetWorldStartPos()
	Hero:Init(heroX, heroY)
	Cam:Set(Cam.Half.X, Cam.Half.Y)
end


function _update()
	if btnp(pauseBtn) then
		TogglePause()
	end
	if btnp(stepBtn) then
		Step()
	end
	if paused and not shouldStep then
		return
	end
	
	cls(3)
	
	Hero:Update()
	
	main.frame += 1
end


function _draw()
	if paused and not shouldStep then
		return
	end
	
	Cam:PreDraw()
	
	Maps.Draw()
	Hero:Draw()
	
	shouldStep = false
end
