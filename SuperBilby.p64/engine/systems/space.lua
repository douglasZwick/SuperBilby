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

  -- local textTest = self:Create("TextTest", 16, Maps.Current.Height - 16)
  -- local index = 0
  -- local function addText(text)
  --   local renderer = textTest:Add(TextRenderer.New(textTest))
  --   renderer.Offset.y = -index * renderer.Font.BlockHeight
  --   renderer:SetPriority(100)
  --   renderer.Text = text
  --   renderer.Typewriter = false
  --   index += 1
  -- end

  --[[
  addText("à côté de la forêt, près du château | À CÔTÉ DE LA FORÊT, PRÈS DU CHÂTEAU")
  addText("le père, la mère, le bébé et le café | LE PÈRE, LA MÈRE, LE BÉBÉ ET LE CAFÉ")
  addText("noël, canoë, maïs, naïf, île, boîte | NOËL, CANOË, MAÏS, NAÏF, ÎLE, BOÎTE")
  addText("un fruit mûr, un goût sûr | UN FRUIT MÛR, UN GOÛT SÛR")
  addText("aÿ et l'haÿ-les-roses | AŸ ET L'HAŸ-LES-ROSES")
  addText("à tarde, a minha irmã come pão | À TARDE, A MINHA IRMÃ COME PÃO")
  addText("o avô pôs açúcar no chá | O AVÔ PÔS AÇÚCAR NO CHÁ")
  addText("uma lâmpada de âmbar | UMA LÂMPADA DE ÂMBAR")
  addText("limões, melões, água e coração | LIMÕES, MELÕES, ÁGUA E CORAÇÃO")
  addText("sì, è proprio così | SÌ, È PROPRIO COSÌ")
  addText("però ci andrò più tardi | PERÒ CI ANDRÒ PIÙ TARDI")
  addText("vieni giù da lì | VIENI GIÙ DA LÌ")
  addText("el niño canta mañana | EL NIÑO CANTA MAÑANA")
  addText("tú escuchas música en mi país | TÚ ESCUCHAS MÚSICA EN MI PAÍS")
  addText("der bär frisst käse | DER BÄR FRISST KÄSE")
  addText("ich möchte schöne musik hören | ICH MÖCHTE SCHÖNE MUSIK HÖREN")
  addText("die tür führt über die brücke | DIE TÜR FÜHRT ÜBER DIE BRÜCKE")
  addText("två små blå båtar på en å | TVÅ SMÅ BLÅ BÅTAR PÅ EN Å")
  addText("tę łąkę i ten dąb | TĘ ŁĄKĘ I TEN DĄB")
  addText("mały król, wielki stół | MAŁY KRÓL, WIELKI STÓŁ")
  addText("o fată caută o casă | O FATĂ CAUTĂ O CASĂ")
  addText("o mână caldă | O MÂNĂ CALDĂ")
  addText("māja, dārzs, mēness, sēne | MĀJA, DĀRZS, MĒNESS, SĒNE")
  addText("rīts, brīdis, jūra, pūce | RĪTS, BRĪDIS, JŪRA, PŪCE")
  addText("namų ir sodų | NAMŲ IR SODŲ")
  addText("ċikku u ġanni | ĊIKKU U ĠANNI")
  addText("iċ-ċavetta u l-ġnien | IĊ-ĊAVETTA U L-ĠNIEN")
  addText("az erdőben nő a fű | AZ ERDŐBEN NŐ A FŰ")
  addText("a tűz mellett ül ő | A TŰZ MELLETT ÜL Ő")
  addText("šest žlutých švestek | ŠEST ŽLUTÝCH ŠVESTEK")
  addText("žlutý šátek a šedý župan | ŽLUTÝ ŠÁTEK A ŠEDÝ ŽUPAN")
  addText("nýtt ár, nýtt líf | NÝTT ÁR, NÝTT LÍF")
  addText("ankaŭ mi volas manĝi aŭ dormi | ANKAŬ MI VOLAS MANĜI AŬ DORMI")
  addText("tōkyō, ōsaka, kyōto, kōbe | TŌKYŌ, ŌSAKA, KYŌTO, KŌBE")
  addText("bĕnĕ lĕgĭt | BĔNĔ LĔGĬT")
  addText("nŏvă rŏsă, pĭlă, mĭnŏr | NŎVĂ RŎSĂ, PĬLĂ, MĬNŎR")
  addText("aḅa eḅe iḅi oḅo uḅu | AḄA EḄE IḄI OḄO UḄU")
  addText("À l'aube d'une belle journée d'été, Éléonore quitta le château où elle avait passé toute son enfance.")
  addText("Elle était vêtue d'un manteau léger et portait à l'épaule une vieille boîte en bois que sa grand-mère lui avait offerte à Noël.")
  addText("À l'intérieur de cette boîte se trouvaient une clé rouillée, quelques pièces d'or et une lettre écrite à la main.")
  addText("Depuis plusieurs années, Éléonore rêvait de découvrir l'île mystérieuse dont son père lui avait si souvent parlé.")
  addText("D'après lui, cette île était située au-delà des montagnes, près d'une côte rocheuse où les pêcheurs n'osaient guère s'aventurer.")
  addText("On racontait qu'une forêt enchantée recouvrait presque entièrement ses terres et qu'un ancien royaume y avait été oublié.")
  addText("Éléonore n'était pas assez naïve pour croire à toutes ces légendes, mais sa curiosité était plus forte que sa crainte du danger.")
  addText("Elle descendit donc jusqu'au village, où elle acheta du pain frais, du fromage, des pommes mûres et quelques grains de maïs.")
  addText("Le boulanger, un vieil homme à la barbe grise, lui souhaita bonne chance et lui conseilla d'éviter les chemins trop étroits.")
  addText("Bientôt, elle atteignit la rivière qui séparait le village de la forêt et aperçut un canoë attaché à un grand chêne.")
  addText("Grâce à ce canoë, elle put traverser sans difficulté, malgré le courant qui devenait de plus en plus rapide.")
  addText("De l'autre côté, l'air était frais et parfumé, et le chant des oiseaux résonnait jusque dans les vallées les plus éloignées.")
  addText("Elle suivit un sentier couvert de feuilles sèches, s'arrêtant de temps à autre pour admirer les fleurs et écouter les bruits de la forêt.")
  addText("Après plusieurs heures de marche, elle découvrit une petite cabane bâtie au pied d'une falaise, à moitié cachée derrière les arbres.")
  addText("Une femme âgée l'accueillit avec un sourire et lui offrit une tasse de thé brûlant, accompagnée d'un gâteau aux noix.")
  addText("Éléonore lui expliqua le but de son voyage, puis lui montra la lettre qu'elle avait emportée dans sa boîte.")
  addText("À peine eut-elle aperçu l'écriture que la vieille femme se leva et alla chercher une carte dans un tiroir poussiéreux.")
  addText("Cette carte représentait la région telle qu'elle était autrefois, avec ses rivières, ses forêts, ses villages et ses anciennes forteresses.")
  addText("Au milieu de l'océan figurait une île entourée de récifs, sur laquelle était dessiné un étrange symbole en forme d'étoile.")
  addText("Éléonore reconnut immédiatement ce symbole, car il était également gravé sur la clé que sa grand-mère lui avait donnée.")
  addText("La femme lui révéla alors que cette clé ouvrait une porte située au cœur d'un temple oublié depuis des siècles.")
  addText("Derrière cette porte, disait-elle, se cachait un trésor dont la véritable valeur dépassait celle de l'or et des pierres précieuses.")
  addText("Personne ne savait exactement ce qu'il contenait, mais chacun s'accordait à dire qu'il pouvait changer le destin de celui qui le découvrirait.")
  addText("Éléonore remercia chaleureusement son hôtesse, rangea soigneusement la carte et reprit sa route avant la tombée de la nuit.")
  addText("Elle ignorait encore quelles épreuves l'attendaient, mais elle était sûre d'une chose : son aventure ne faisait que commencer.")
  ]]
  local textTest = self:Create("TextTest", startPos.x - 200, startPos.y - 8)
  local textRenderer = textTest:Add(TextRenderer.New(textTest))
  textRenderer.Typewriter = true
  -- textRenderer.ColorIndex = 28
  textRenderer.Text = "<color=12>Hwæt!</> We <color=8>Gar-Dena</> in gear-dagum, "
    .. "<color=10>þeod-cyninga þrym gefrunon</>, hu ða æþelingas ellen fremedon."
  -- textRenderer.Text = "Pack my <color=10>box</> with five dozen liquor jugs, please. "
  --   .. "We have a long journey ahead of us, and we're gonna need all the booze we can get. "
  --   .. "I'll drive."
  textTest:Add(TextSprite.New(textTest))

  -- local hudTest = self:Create("HudTest")
  -- local hudTextRenderer = hudTest:Add(TextRenderer.New(hudTest))
  -- hudTextRenderer.Text = "0"
  -- local hudText = hudTest:Add(HudText.New(hudTest))
  -- hudText:SetOffsetXY(32, Cam.Size.y - 13)
  -- hudText:SetPriority(10)
  -- local hudSprite = hudTest:Add(HudSprite.New(hudTest))
  -- hudSprite.TileIndex = 14
  -- hudSprite:SetOffsetXY(16, Cam.Size.y - 12)

  Cam:SetBounded(startPos)
  
  for _, cog in ipairs(self.List) do
    cog:Init()
  end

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
