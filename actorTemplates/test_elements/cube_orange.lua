local base = extend("test_elements/cube.lua")

base.img = "img/actors/test_elements/cube_orange.png"

base.components["movement.physicalProperties"].friction = 40 * 9.8 * 16 * 0.01

return base
