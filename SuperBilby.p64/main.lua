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
local should_step = false
local pause_btn = 12
local step_btn = 13


local function pause()
	paused = true
end


local function unpause()
	paused = false
end


local function toggle_pause()
	if paused then
		unpause()
	else
		pause()
	end
end


local function step()
	should_step = true
	pause()
end


function _init()
	window()
	dbug.log("Starting up")
	
	local main_map = maps.new("map/0.map", "Main", 2)

	maps.load(main_map)
	
	cam:init()
	
	local hero_x, hero_y = get_world_start_pos()
	hero:init(hero_x, hero_y)
	cam:set(cam.half.x, cam.half.y)
end


function _update()
	if btnp(pause_btn) then
		toggle_pause()
	end
	if btnp(step_btn) then
		step()
	end
	if paused and not should_step then
		return
	end
	
	cls(3)
	
	hero:update()
	
	main.frame += 1
end


function _draw()
	if paused and not should_step then
		return
	end
	
	cam:pre_draw()
	
	maps.draw()
	hero:draw()
	
	should_step = false
end
