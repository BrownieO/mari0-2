local tiles = {}

local templates = VAR("tileTemplates")

tiles[1] = {
	name = "Moon wall medium",
    collision = templates.cube,
}
tiles[2] = {
	name = "Moon wall tall top",
    collision = templates.cube,

}
tiles[3] = {
	name = "Moon wall small checkered",
    collision = templates.cube,
}
tiles[10] = {
	name = "Moon wall small",
    collision = templates.cube,
}
tiles[11] = {
	name = "Moon wall tall bottom",
    collision = templates.cube,
}
tiles[12] = {
	name = "Moon wall mirror",
    collision = templates.cube,
	reflective = true,
}
tiles[19] = {
	name = "Metal wall medium",
    collision = templates.cube,
    nonPortalable = true
}
tiles[20] = {
	name = "Metal wall big top left",
    collision = templates.cube,
    nonPortalable = true
}
tiles[21] = {
	name = "Metal wall big top right",
    collision = templates.cube,
    nonPortalable = true
}
tiles[28] = {
	name = "Metal wall small",
    collision = templates.cube,
    nonPortalable = true
}
tiles[29] = {
	name = "Metal wall big bottom left",
    collision = templates.cube,
    nonPortalable = true
}
tiles[56] = {
	name = "Grate top left",
    collision = templates.cube,
    grate = true
}
tiles[57] = {
	name = "Grate top",
    collision = templates.cube,
    grate = true
}
tiles[58] = {
	name = "Grate left",
    collision = templates.cube,
    grate = true
}
tiles[59] = {
	name = "Grate center",
    collision = templates.cube,
    grate = true
}
tiles[60] = {
	name = "Doorframe top",
    collision = templates.cube,
    nonPortalable = true
}
tiles[61] = {
	name = "Doorframe bottom",
    collision = templates.cube,
    nonPortalable = true
}
tiles[62] = {
	name = "Doorframe left",
    collision = templates.cube,
    nonPortalable = true
}
tiles[63] = {
	name = "Doorframe right",
    collision = templates.cube,
    nonPortalable = true
}

local props = {
    tileSize = 16,
    tileMap = "tiles.png",
    tiles = tiles,
}

return props
