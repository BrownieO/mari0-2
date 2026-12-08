return {
    width = 12,
    height = 12,

    img = "img/actors/test_elements/cube.png",
    quadWidth = 12,
    quadHeight = 12,
    centerX = 6,
    centerY = 6,

    collisionGroup = VAR("collisionCategories").ALWAYS_COLLIDE,
    collisionMask = VAR("collisionMasks").ALWAYS_COLLIDE,

    components = {
        ["misc.unrotate"] = {},
		["actReact.act.stomps"] = {},
		["actReact.tag.useable"] = {},
		["actReact.react.grabbable"] = {},
		["movement.physicalProperties"] = {friction = 40 * 9.8 * 16 * 0.25, bounciness = 0.2}
	}
}
