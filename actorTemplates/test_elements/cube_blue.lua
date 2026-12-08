local base = extend("test_elements/cube.lua")

base.img = "img/actors/test_elements/cube_painted.png"

base.components["movement.physicalProperties"].bounciness = 1

return base
