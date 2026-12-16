return {
	tileMaps = {"smb3-general"},
	lookups = {{1,1}},
	layers = {
        {
            y = 0,
            x = 0,
            map = {{0}}
		}
	},
	entities = {
		{type="spawn", x=1, y=1},
		{type="goomba", x=1, y=1},
		{type="goomba", x=2, y=1, components = {["movement.truffleShuffle"] = {maxSpeed = 80}}},
		{type="goomba", x=3, y=1, components = {["movement.truffleShuffle"] = {maxSpeed = 20}}},
	}
}