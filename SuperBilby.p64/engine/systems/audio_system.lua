---@class AudioSystem : System
AudioSystem = {
  Sfx = {
    Jump = 0,
    AirJump = 1,
    Land = 2,
  },
}


function AudioSystem:PlaySfx(sfxIndex)
  sfx(sfxIndex)
end
