---@class Space : System
Space = {
  List = {}, ---@type Cog[]
  Initialized = false,
  DebugDrawEnabled = false,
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


---Initializes the space after loading, including object creation from the map and from the scene
function Space:Init()
  self:CreateObjectsFromMap()

  local startPos = GetWorldStartPos("PlatformerHero")

  local textTest = self:Create("TextTest", startPos.x - 200, startPos.y)
  local textRenderer = textTest:Add(TextRenderer.New(textTest))
  textRenderer.Typewriter = false
  textRenderer.CharSpacing = 0
  textRenderer.Text = "<color=12>Hw&aelig;t!</> We <color=8>Gar-Dena</> in gear-dagum, "
    .. "<color=10>&thorn;eod-cyninga &thorn;rym gefrunon</>, hu &eth;a &aelig;&thorn;elingas ellen fremedon."
  -- textRenderer.Text = "Pack my <color=10>box</> with five dozen liquor jugs, please. "
  --   .. "We have a long journey ahead of us, and we're gonna need all the booze we can get. "
  --   .. "I'll drive."
  -- textRenderer.Text = ""
  -- for i = 128, 255 do
  --   textRenderer.Text ..= utf8.char(i)
  -- end
  
  for _, cog in ipairs(self.List) do
    cog:Init()
  end

  Cam:SetBounded(startPos)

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
        local prefab = Resources.Prefabs[tileName]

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
  local placementOffsetX = (prefab.PlacementOffset and prefab.PlacementOffset.x) or 0
  local placementOffsetY = (prefab.PlacementOffset and prefab.PlacementOffset.y) or 0
  worldX = placementOffsetX + worldX or (prefab.Pos and prefab.Pos.x) or 0
  worldY = placementOffsetY + worldY or (prefab.Pos and prefab.Pos.y) or 0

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
