local base = extend("smb3/smb3_big.lua")

base.width = 16
base.height = 16
base.img = "characters/smb3_mario/balloon.png"
base.quadWidth = 32
base.quadHeight = 32
base.centerX = 16
base.centerY = 16

base.components["smb3.animation"] = nil
base.components["smb3.movement"] = nil
base.components["smb3.jumping"] = nil
base.components["smb3.swimming"] = nil
base.components["smb3.ducking"] = nil
base.components["smb3.eightWay"] = {}

return base
