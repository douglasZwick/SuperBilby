printh("\27[2J\27[3J\27[H")

include "once.lua"
exclude "once.lua"
exclude "main.lua"
DEBUG = true

-- General utilities
once "ansi.lua"
once "const.lua"
once "log.lua"
once "utils.lua"

-- Clockwork Engine itself
once "engine.lua"

-- Engine infrastructure
once "engine/system.lua"
once "engine/counted_object.lua"
once "engine/cog.lua"
once "engine/component.lua"
once "engine/camera.lua"
once "engine/maps.lua"
once "engine/tiles.lua"
once "engine/resources.lua"

-- Systems
once "engine/systems/input.lua"
once "engine/systems/graphics.lua"
once "engine/systems/audio.lua"
once "engine/systems/physics.lua"
once "engine/systems/space.lua"

-- Base components
once "engine/components/body.lua"
once "engine/components/tilemap_collider.lua"
once "engine/components/mover.lua"
once "engine/components/player_controller.lua"
once "engine/components/camera_controller.lua"
once "engine/components/camera_target.lua"
once "engine/components/graphical.lua"
once "engine/components/collider.lua"
once "engine/components/facer.lua"
once "engine/components/health.lua"
once "engine/components/collector.lua"
once "engine/components/collectable.lua"
once "engine/components/coin_collector.lua"
once "engine/components/coin.lua"
once "engine/components/four_way_mover.lua"
once "engine/components/four_way_controller.lua"

-- Graphicals
once "engine/components/graphicals/sprite.lua"
once "engine/components/graphicals/eyes.lua"
once "engine/components/graphicals/point_graphic.lua"
once "engine/components/graphicals/aabb_graphic.lua"
once "engine/components/graphicals/circle_graphic.lua"

-- Colliders
once "engine/components/colliders/point_collider.lua"
once "engine/components/colliders/aabb_collider.lua"
once "engine/components/colliders/circle_collider.lua"

RegisterResourceType("Prefabs", "prefab")
RegisterResourceType("Scenes", "scene")
RegisterResourceType("Fonts", "font")
-- Prefabs (load these LAST)
-- Prefabs = {}
-- once "resources/prefabs/platformer_hero.prefab.lua"
-- once "resources/prefabs/star.prefab.lua"

FinalizeManifest()
-- if DEBUG then
-- 	ValidateManifest()
-- end


function _init()
	Engine.Init()
end


function _update()
	Engine.Update()
end


function _draw()
	Engine.Draw()
end
