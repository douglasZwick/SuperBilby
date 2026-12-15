---@class Space : System
Space = {
  List = {}, ---@type Cog[]
  DebugDrawEnabled = false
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
  local body = hero:Add(Body.New(hero))
  local tilemapCollider = hero:Add(TilemapCollider.New(hero, body))
  local mover = hero:Add(Mover.New(hero, body, tilemapCollider))
  hero:Add(PlayerController.New(hero, mover))
  -- hero:Add(Blink.New(hero))
  hero:Add(CameraController.New(hero, body, mover))
  local sprite = hero:Add(Sprite.New(hero))
  sprite.Offset = vec(-Const.TILE_HALF, Const.TILE_SIZE)
  sprite.TileIndex = 1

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
      cog:CleanUp()
    else
      add(notDestroyedList, cog)
    end
  end

  self.List = notDestroyedList
end
