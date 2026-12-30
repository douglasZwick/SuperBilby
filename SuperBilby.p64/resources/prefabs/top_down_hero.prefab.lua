Resources.Prefabs.TopDownHero = {
  Name = "TopDownHero",
  Components = {
    {
      Class = Body,
      Properties = {
        GravityScale = 0,
      }
    },
    { Class = TilemapCollider },
    { Class = FourWayMover },
    {
      Class = AabbCollider,
      Properties = {
        Padding = {
          R = -1,
          T = -1,
          L = -1,
          B = -1,
        },
        Dynamic = true,
      }
    },
    { Class = Collector },
    { Class = CoinCollector },
    { Class = FourWayController },
    { Class = CameraTarget },
    { Class = CameraController },
    {
      Class = Sprite,
      Properties = {
        TileIndex = 62,
      }
    },
  },
}
