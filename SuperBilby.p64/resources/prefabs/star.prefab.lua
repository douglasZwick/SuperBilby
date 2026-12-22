Prefabs.YellowStar = {
  Name = "YellowStar",
  Components = {
    { Class = AabbCollider },
    { Class = Collectable },
    {
      Class = Coin,
      Properties = {
        Value = 1,
      }
    },
    {
      Class = Sprite,
      Properties = {
        Offset = {
          x = -Const.TILE_HALF,
          y = Const.TILE_HALF,
        },
        TileIndex = 14,
      }
    }
  }
}

Prefabs.RedStar = {
  Name = "RedStar",
  Components = {
    { Class = AabbCollider },
    { Class = Collectable },
    {
      Class = Coin,
      Properties = {
        Value = 2,
      }
    },
    {
      Class = Sprite,
      Properties = {
        Offset = {
          x = -Const.TILE_HALF,
          y = Const.TILE_HALF,
        },
        TileIndex = 22,
      }
    }
  }
}

Prefabs.BlueStar = {
  Name = "BlueStar",
  Components = {
    { Class = AabbCollider },
    { Class = Collectable },
    {
      Class = Coin,
      Properties = {
        Value = 5,
      }
    },
    {
      Class = Sprite,
      Properties = {
        Offset = {
          x = -Const.TILE_HALF,
          y = Const.TILE_HALF,
        },
        TileIndex = 30,
      }
    }
  }
}

RegisterTilePrefab("YellowStar", Prefabs.YellowStar)
RegisterTilePrefab("RedStar", Prefabs.RedStar)
RegisterTilePrefab("BlueStar", Prefabs.BlueStar)
