return {
    width = 8,
    height = 32,

    img = "img/actors/test_elements/testchamber_door.png",
    quadWidth = 8,
    quadHeight = 32,
    centerX = 4,
    centerY = 16,

    collisionGroup = VAR("collisionCategories").ALWAYS_COLLIDE,
    collisionMask = VAR("collisionMasks").ALWAYS_COLLIDE,

    components = {
        ["actReact.react.door"] = {},
	}
}
