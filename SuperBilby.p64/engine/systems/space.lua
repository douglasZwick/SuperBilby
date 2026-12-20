---@class Space : System
Space = {
  List = {}, ---@type Cog[]
  DebugDrawEnabled = true
}
setmetatable(Space, System)


local mainMapPath = "map/0.map"
local mainMapName = "Main"
---Does any necessary fetching and loading, particularly for maps. For now, it will load a
---hard-coded map, but I will probably develop a data-driven approach to this in the future
function Space:Load()
  --#region Hard-coded stuff
  -- Load the hard-coded main map
  local mainMap = Maps.New(mainMapPath, mainMapName)
  Maps.Load(mainMap)
  --#endregion Hard-coded stuff
end


---Initializes the space after loading. For now, it will create a hard-coded hero
---object, but I will probably develop a data-driven approach to this in the future
function Space:Init()
  --#region Hard-coded stuff
  -- Create the hard-coded hero cog
  local hero = self:Create("Hero")
  hero.Aabb.L = 0 - Const.TILE_HALF
  hero.Aabb.B = 0 - Const.TILE_HALF
  hero.Aabb.R = Const.TILE_HALF - 0
  hero.Aabb.T = Const.TILE_HALF - 0
  
  --[[
  -- Create and add the hero's components
  local body = hero:Add(Body.New(hero))
  local tilemapCollider = hero:Add(TilemapCollider.New(hero, body))
  local mover = hero:Add(Mover.New(hero, body, tilemapCollider))
  local health = hero:Add(Health.New(hero))
  local facer = hero:Add(Facer.New(hero))
  hero:Add(PlayerController.New(hero, mover, facer))
  hero:Add(CameraController.New(hero, body, mover, facer))
  local sprite = hero:Add(Sprite.New(hero))
  sprite.Offset = vec(-Const.TILE_HALF, Const.TILE_SIZE)
  sprite.TileIndex = 1
  local eyes = hero:Add(Eyes.New(hero, facer, health))
  eyes.Offset.x, eyes.Offset.y = sprite.Offset.x, sprite.Offset.y
  ]]

  local body = hero:Add(Body.New(hero))
  body.GravityScale = 0
  hero:Add(TilemapCollider.New(hero, body))
  local cameraTarget = hero:Add(CameraTarget.New(hero))
  local fourWayMover = hero:Add(FourWayMover.New(hero, body))
  hero:Add(FourWayController.New(hero, fourWayMover))
  hero:Add(CameraController.New(hero, cameraTarget))
  -- local sprite = hero:Add(Sprite.New(hero))
  -- sprite.TileIndex = 62
  -- sprite.Offset.x = -Const.TILE_HALF
  -- sprite.Offset.y = Const.TILE_HALF
  local circleCollider = hero:Add(CircleCollider.New(hero))
  circleCollider.Radius = Const.TILE_HALF
  local circleGraphic = hero:Add(CircleGraphic.New(hero))
  circleGraphic.Radius = Const.TILE_HALF
  circleGraphic.ColorIndex = 10

  local heroPos = GetWorldStartPos()
  hero.Pos = heroPos
  --#endregion Hard-coded stuff

  for _, cog in ipairs(self.List) do
    cog:Init()
  end

  Cam:SetBounded(hero.Pos)
end


---Creates a new cog and adds it to this space
---@param name string
---@return Cog
function Space:Create(name)
  local cog = Cog.New(self)
  cog.Name = name
  add(self.List, cog)

  return cog
end


---Destroys every cog in this space
function Space:Clear()
  for _, cog in ipairs(self.List) do
    if not cog.Persistent then
      cog:Destroy()
    end
  end
  self:Prune()
end


---Finds the cog that has the given Id number
---@param id integer
---@return Cog | nil
function Space:Get(id)
  for _, cog in ipairs(self.List) do
    if cog.Id == id then
      return cog
    end
  end

  return nil
end


---Finds the first cog that has the given name
---@param name string
---@return Cog | nil
function Space:Find(name)
  for _, cog in ipairs(self.List) do
    if cog.Name == name then
      return cog
    end
  end

  return nil
end


function Space:Update()
  for _, cog in ipairs(self.List) do
    cog:Update()
  end
end


function Space:PostUpdate()
  for _, cog in ipairs(self.List) do
    cog:PostUpdate()
  end
end


function Space:DebugDraw()
  if not self.DebugDrawEnabled then return end
  
  for _, cog in ipairs(self.List) do
    cog:DebugDraw()
  end
end


function Space:Prune()
  local notDestroyedList = {}

  for _, cog in ipairs(self.List) do
    if cog.Marked then
      cog:Pruned()
    else
      add(notDestroyedList, cog)
    end
  end

  self.List = notDestroyedList
end


---Utility function to check if a cog exists and has not been destroyed
---@param cog Cog | nil
---@return boolean
function CogIs(cog)
  return cog != nil and not cog.Marked
end
