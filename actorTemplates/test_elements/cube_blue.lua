local base = extend("test_elements/cube.lua")

base.img = "img/actors/cube_painted.png"

base.components["movement.physicalProperties"].bounciness = 1

return base
