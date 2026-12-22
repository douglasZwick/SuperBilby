---@class Space : System
Space = {
  List = {}, ---@type Cog[]
  Initialized = false,
  DebugDrawEnabled = true,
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


-- local controllables = {}
-- local controllableIndex = 1
---Initializes the space after loading. For now, it will create a hard-coded hero
---object, but I will probably develop a data-driven approach to this in the future
function Space:Init()
  --#region Hard-coded stuff
  --[===[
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
  -- hero:Add(TilemapCollider.New(hero, body))
  local cameraTarget = hero:Add(CameraTarget.New(hero))
  local fourWayMover = hero:Add(FourWayMover.New(hero, body))
  hero:Add(FourWayController.New(hero, fourWayMover))
  hero:Add(CameraController.New(hero, cameraTarget))
  -- local sprite = hero:Add(Sprite.New(hero))
  -- sprite.TileIndex = 62
  -- sprite.Offset.x = -Const.TILE_HALF
  -- sprite.Offset.y = Const.TILE_HALF
  -- local circleCollider = hero:Add(CircleCollider.New(hero))
  -- circleCollider.Radius = Const.TILE_HALF
  -- local circleGraphic = hero:Add(CircleGraphic.New(hero))
  -- circleGraphic.Radius = Const.TILE_HALF
  -- circleGraphic.ColorIndex = 10
  local pointGraphic = hero:Add(PointGraphic.New(hero))
  pointGraphic.ColorIndex = 8
  pointGraphic.AltColorIndex = 25
  pointGraphic.CurrentColor = 8
  pointCollider = hero:Add(PointCollider.New(hero, true))

  local heroPos = GetWorldStartPos()
  hero.Pos = heroPos

  local function CreateCircle(x, y, r)
    local cog = self:Create("Circle" .. tostring(r))
    cog.Pos.x, cog.Pos.y = x, y
    local graphic = cog:Add(CircleGraphic.New(cog))
    graphic.Radius = r
    local collider = cog:Add(CircleCollider.New(cog))
    collider.Radius = r
    return cog
  end

  local function CreateAabb(x, y, r, t, l, b)
    local cog = self:Create("Aabb" .. tostring(r) .. tostring(t) .. tostring(l) .. tostring(b))
    cog.Pos.x, cog.Pos.y = x, y
    cog.Aabb.R = r
    cog.Aabb.T = t
    cog.Aabb.L = l
    cog.Aabb.B = b
    local graphic = cog:Add(AabbGraphic.New(cog))
    graphic.Aabb.R = r
    graphic.Aabb.T = t
    graphic.Aabb.L = l
    graphic.Aabb.B = b
    cog:Add(AabbCollider.New(cog))
    return cog
  end

  CreateCircle(500, 500, 4)
  CreateCircle(520, 500, 8)
  CreateCircle(550, 500, 16)
  CreateCircle(600, 500, 24)
  CreateAabb(500, 400, 4, 3, -4, -3)
  CreateAabb(520, 400, 8, 8, -8, -8)
  CreateAabb(550, 400, 8, 12, -8, -12)
  CreateAabb(600, 400, 24, 16, -24, -16)

  local circleHero = self:Create("CircleHero")
  circleHero.Pos.x, circleHero.Pos.y = heroPos.x + 40, heroPos.y
  local circleBody = circleHero:Add(Body.New(circleHero))
  circleBody.GravityScale = 0
  local circleMover = circleHero:Add(FourWayMover.New(circleHero, circleBody))
  circleHero:Add(FourWayController.New(circleHero, circleMover)):Disable()
  circleHero:Add(CircleCollider.New(circleHero, true))
  local circleHeroGraphic = circleHero:Add(CircleGraphic.New(circleHero))
  circleHeroGraphic.ColorIndex = 8
  circleHeroGraphic.AltColorIndex = 25
  circleHeroGraphic.CurrentColor = 8
  circleHero:Add(CameraTarget.New(circleHero)):Disable()

  local rectHero = self:Create("RectHero")
  rectHero.Pos.x, rectHero.Pos.y = heroPos.x - 40, heroPos.y
  rectHero.Aabb.R = Const.TILE_HALF
  rectHero.Aabb.T = Const.TILE_HALF
  rectHero.Aabb.L = -Const.TILE_HALF
  rectHero.Aabb.B = -Const.TILE_HALF
  local rectBody = rectHero:Add(Body.New(rectHero))
  rectBody.GravityScale = 0
  local rectMover = rectHero:Add(FourWayMover.New(rectHero, rectBody))
  rectHero:Add(FourWayController.New(rectHero, rectMover)):Disable()
  rectHero:Add(AabbCollider.New(rectHero, true))
  local rectHeroGraphic = rectHero:Add(AabbGraphic.New(rectHero))
  rectHeroGraphic.ColorIndex = 8
  rectHeroGraphic.AltColorIndex = 25
  rectHeroGraphic.CurrentColor = 8
  rectHero:Add(CameraTarget.New(rectHero)):Disable()

  add(controllables, hero)
  ]===]

  self:CreateObjectsFromMap()

  local heroPos = GetWorldStartPos()

  self:CreateFromPrefab(Prefabs.PlatformerHero, heroPos.x, heroPos.y)
  --#endregion Hard-coded stuff

  for _, cog in ipairs(self.List) do
    cog:Init()
  end

  Cam:SetBounded(heroPos)

  self.Initialized = true
end


---Iterates through the given map and creates objects for every corresponding tile it finds in each object layer
---@param map? LoadedMap
function Space:CreateObjectsFromMap(map)
  map = map or Maps.Current

  for _, layer in ipairs(map.ObjectLayers) do
    local data = layer.bmp
    local cols, rows = data:width(), data:height()

    for row = 0, rows - 1 do
      for col = 0, cols - 1 do
        local tileId = data:get(col, row) --[[@as integer]]
        local tileName = TileTypes[tileId]
        local prefab = TilePrefabs[tileName]

        if prefab then
          local worldX, worldY = NativeTileIndicesToWorld(col, row,
            Const.TILE_HALF, Const.TILE_HALF)
          self:CreateFromPrefab(prefab, worldX, worldY)
        end
      end
    end
  end
end


---Creates a new cog and adds it to this space
---@param name string
---@param worldX? number
---@param worldY? number
---@return Cog
function Space:Create(name, worldX, worldY)
  local cog = Cog.New(self)
  cog.Name = name
  if worldX and worldY then
    cog.Pos.x, cog.Pos.y = worldX, worldY
  end
  add(self.List, cog)

  if self.Initialized then
    cog:Init()
  end

  return cog
end


local function RecursivePropertyMerge(sourceTable, targetTable)
  for propertyName, value in pairs(sourceTable) do
    if type(value) == "table" then
      RecursivePropertyMerge(value, targetTable[propertyName])
    else
      targetTable[propertyName] = value
    end
  end
end


---Creates a new cog from a given prefab. If world coords are given, the cog is made there.
---@param prefab Prefab
---@param worldX? number
---@param worldY? number
---@return Cog
function Space:CreateFromPrefab(prefab, worldX, worldY)
  worldX = worldX or (prefab.Pos and prefab.Pos.x) or 0
  worldY = worldY or (prefab.Pos and prefab.Pos.y) or 0

  local cog = self:Create(prefab.Name, worldX, worldY)
  if prefab.Aabb then
    RecursivePropertyMerge(prefab.Aabb, cog.Aabb)
  end

  local components = {}

  for _, entry in ipairs(prefab.Components) do
    local component = entry.Class.New(cog)

    if entry.Properties then
      RecursivePropertyMerge(entry.Properties, component)
    end

    add(components, component)
  end

  for _, component in ipairs(components) do
    cog:Add(component)
  end

  if self.Initialized then
    cog:Init()
  end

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
