local Actor = require("class.Actor")
local Level = class("Level", Physics3.World)
local BlockBounce = require("class.BlockBounce")
local Viewport = require("class.Viewport")

function Level:initialize(path, players)
    self.players = players or (game and game.players) or {}
	self.path = path
    
    local mapCode = love.filesystem.read(path)
    local data = sandbox.run(mapCode)
	self.currentLevel = data

    self:loadLevel(data)
end

function Level:loadLevel(data)
    self.data = data
	self.currentLevel = data

    Physics3.World.initialize(self)
    Physics3.World.loadLevel(self, self.data)

    self.backgroundColor = {
        (self.data.backgroundColor and self.data.backgroundColor[1] or 181)/255,
        (self.data.backgroundColor and self.data.backgroundColor[2] or 235)/255,
        (self.data.backgroundColor and self.data.backgroundColor[3] or 242)/255
    }

    love.graphics.setBackgroundColor(self.backgroundColor)
	self.timeLeft = self.data.time or 0
	self.levelCode = self.data.levelCode or ""
	self.background = self.data.background or nil
	self.wrapX = self.data.wrapX or false	
	self.wrapY = self.data.wrapY or false	
	self.hideUI = self.data.hideUI or false
	self.music = self.data.music or nil
	self.links = self.data.links or {}
	love.audio.stop()
	playMusic(self.music)
	love.mouse.setCursor(love.mouse.getSystemCursor("arrow"))

    self.spawnLine = 0
    self.spawnI = 1

    self.portalProjectiles = {} -- Portal projectiles, duh.

    self.spawnList = {}
	self.exitList = {}
	self.entitiesInBlocks = {}
	self.linkList = {}
    -- Parse entities
    for _, entity in ipairs(self.data.entities) do
        local actorTemplate = actorTemplates[entity.type]

        if entity.type == "spawn" then
            self.spawnX = entity.x
            self.spawnY = entity.y
		elseif entity.type == "pipe_exit" then
			if entity.exitId then
				self.exitList[entity.exitId] = entity
			end
        elseif actorTemplate and not VAR("debug").noEnemies then -- is entity
			local spawnOffsetX = actorTemplate.spawnOffsetX or 0
			local spawnOffsetY = actorTemplate.spawnOffsetY or 0

			local tileOverlap = self:getTile(entity.x, entity.y)
			
			if tileOverlap and (tileOverlap.props.holdsItems or tileOverlap.props.breakable) then
				self.entitiesInBlocks[entity.x] = self.entitiesInBlocks[entity.x] or {}
				self.entitiesInBlocks[entity.x][entity.y] = self.entitiesInBlocks[entity.x][entity.y] or {}
				table.insert(self.entitiesInBlocks[entity.x][entity.y], {
					template = entity.type,
					customProperties = entity.components,
				})
			else
				table.insert(self.spawnList, {
					actorTemplate = actorTemplate,
					x = entity.x + spawnOffsetX,
					y = entity.y + spawnOffsetY,
					customProperties = entity.components,
					name = entity.name
				})
			end
        end
    end

    table.sort(self.spawnList, function(a, b) return a.x<b.x end)

    self.actors = {}
	
	if not self.spawnX or not self.spawnY then
		self.spawnX = 2
		self.spawnY = 12
	end
	
    local x, y = self:coordinateToWorld(self.spawnX-.5, self.spawnY)

    for i = 1, #self.players do
        local player = self.players[i]
		local mario
		
		if player.exitId and self.exitList[player.exitId] then
			local exitX, exitY = self:coordinateToWorld(self.exitList[player.exitId].x, self.exitList[player.exitId].y)
			mario = Actor:new(self, exitX, exitY, actorTemplates["smb3_" .. player.powerUp])
		else
			mario = Actor:new(self, x, y, actorTemplates["smb3_" .. player.powerUp])
		end
		player.exitId = 0

        mario.player = player
        player.actor = mario
		mario:event("playerAssigned")

        -- apply settings like character palette and portal colors
        if player.palette then
            mario.palette = player.palette
        end

        table.insert(self.actors, mario)
    end

    self.viewports = {}
    if #self.players > 0 then
        table.insert(self.viewports, Viewport:new(self, 0, 0, CAMERAWIDTH, CAMERAHEIGHT, self.players[1].actor))
    else
        table.insert(self.viewports, Viewport:new(self, 0, 0, CAMERAWIDTH, CAMERAHEIGHT, nil))
    end

    self.camera = self.viewports[1].camera

    self:spawnActors(self.viewports[1].camera.x/self.tileSize+self.camera.w/16+VAR("enemiesSpawnAhead"))
end

function Level:update(dt)
    self.timeLeft = math.max(0, self.timeLeft-(60/42)*dt) -- that's 42.86% more second, per second!

    prof.push("Portal Projectiles")
    updateGroup(self.portalProjectiles, dt)
    prof.pop()

    prof.push("Actor Cleanup")
    for i = #self.actors, 1, -1 do
		if self.actors[i].y > self:getYEnd()*self.tileSize+.5 then
			self.actors[i]:destroy()
		end
        if self.actors[i].destroyed or self.actors[i].deleteMe then
            table.remove(self.actors, i)
        end
    end
    prof.pop()
    
    prof.push("World")
    Physics3.World.update(self, dt)
    prof.pop()

    updateGroup(self.viewports, dt)

    prof.push("Post Update")
    for _, obj in ipairs(self.objects) do
        if obj.postUpdate then
            obj:postUpdate(dt)
        end
    end
    prof.pop()

	--Level boundary/border wrap-around
    if #self.players > 0 and self.players[1].actor.y > self:getYEnd()*self.tileSize+.5 then
		if self.wrapY then
			self.players[1].actor.y = -1
		else
			self.players[1].actor:event("getKilled")
			self.players[1].actor:event("getHurt")
		end
    end
	
    if self.wrapX and #self.players > 0 then
		if self.players[1].actor.x > self:getXEnd()*self.tileSize - 8 then
			self.players[1].actor.x = -8
		elseif self.players[1].actor.x < -8 then
			self.players[1].actor.x = self:getXEnd()*self.tileSize - 8
		end
    end

    local newSpawnLine = self.camera.x/self.tileSize+self.camera.w/16+VAR("enemiesSpawnAhead")
    if newSpawnLine > self.spawnLine then
        self:spawnActors(newSpawnLine)
    end
end

function Level:draw()
    for _, viewport in ipairs(self.viewports) do
        viewport.camera:attach()

        Physics3.World.draw(self)

        viewport.camera:detach()
    end
end

function Level:drawBehindObjects()
    for _, portalProjectile in ipairs(self.portalProjectiles) do
        portalProjectile:draw()
    end
end

function Level:cmdpressed(cmds)
    if #self.players == 0 then return end
    
    if cmds["jump"] then
        self.players[1].actor:event("jump")
    end

    if cmds["run"] then
        self.players[1].actor:event("action")
    end

    if cmds["closePortals"] then
        self.players[1].actor:event("closePortals")
    end
	
    if cmds["use"] then
        self.players[1].actor:event("use")
    end

    if cmds["debug.star"] then -- debug
        self.players[1].actor:event("getStar")
    end
end

function Level:mousepressed(x, y, button)
    for _, obj in ipairs(self.objects) do
        obj:event("click", 0, button)
    end
end

function Level:spawnActors(untilX)
    while self.spawnI <= #self.spawnList and untilX > self.spawnList[self.spawnI].x do -- Spawn next enemy
        toSpawn = self.spawnList[self.spawnI]
        local x, y = self:coordinateToWorld(toSpawn.x-.5, toSpawn.y)
        local actor = Actor:new(self, x, y, toSpawn.actorTemplate, toSpawn.customProperties)

        table.insert(self.actors, actor)
		if toSpawn.name then
			self.linkList[toSpawn.name] = actor
		end
		
		for _, link in ipairs(self.links) do
			if not link[3] and self.linkList[link[1]] and self.linkList[link[2]] then
				self.linkList[link[1]]:event("addOutput", dt, self.linkList[link[2]])
				link[3] = true
			end
		end

        self.spawnI = self.spawnI + 1

        -- Update untilX so enemies spawn in groups
        --untilX = untilX + 2
    end

    self.spawnLine = untilX
end

function Level:bumpBlock(cell, actor, dontBreak)
    local tile = cell.tile

    if tile.props.breakable or tile.props.holdsItems or tile.props.noteblock then
		-- Collect coins above
		if cell.layer.map[cell.x][cell.y - 1].tile then
			if cell.layer.map[cell.x][cell.y - 1].tile.props.coin then
				self:collectCoin(actor, cell.layer, cell.x, cell.y - 1)
			end
		end

        -- Check what's inside
        local item = tile.props.defaultItem
		local entityInBlock = false
		local entityProperties
		local blockEntities = self.entitiesInBlocks[cell.x] and self.entitiesInBlocks[cell.x][cell.y]
		if blockEntities and #blockEntities > 0 then
			local entity = blockEntities[1]
			item = entity.template or entity
			entityProperties = entity.customProperties
			entityInBlock = true
		end
		
		if item then
			-- Give the item
			if item == "coin" then
				self:collectCoin(actor)
			else
				local sprout = Actor:new(self, cell.x*16-8, (cell.y-1)*16, actorTemplates[item], entityProperties)
				table.insert(self.actors, sprout)
				playSound("mushroom_appear")
			end
			-- Turn it into another tile
			if tile.props.turnsInto then
				local turnIntoTile = tile.tileMap.tiles[tile.props.turnsInto]

				cell.layer:setCoordinate(cell.x, cell.y, turnIntoTile)
			end
			if entityInBlock then
				self.entitiesInBlocks[cell.x][cell.y] = nil
			end
		else
			-- Break it
			if tile.props.breakable and not dontBreak then
				cell.layer:setCoordinate(cell.x, cell.y, nil)
				cell.layer.map[cell.x][cell.y].tile = nil
				playSound("block_break")
				return
			else
				playSound("block")
			end
		end

        -- Make it bounce
        cell.layer:bounceCell(cell.x, cell.y)
	else
		playSound("block")
    end
end

function Level:bounceOnBlock(cell, actor)
    local tile = cell.tile
	if tile.props.noteblock then
		-- Make it bounce
		cell.layer:bounceCell(cell.x, cell.y, "down")

		-- Turn it into another tile
        if tile.props.turnsInto then
            local turnIntoTile = tile.tileMap.tiles[tile.props.turnsInto]

            cell.layer:setCoordinate(cell.x, cell.y, turnIntoTile)
        end
		
        -- Check what's inside
        local item = tile.props.defaultItem
        if item == "coin" then
            self:collectCoin(actor)
		elseif item then
			local sprout = Actor:new(self, cell.x*16-8, (cell.y+1)*16, actorTemplates[item])
			table.insert(self.actors, sprout)
			playSound("mushroom_appear")
        end
	end
end

function Level:collectCoin(actor, layer, x, y)
    if layer then
		layer:setCoordinate(x, y, nil)
        layer.map[x][y].tile = nil
    end
	playSound("coin")
    actor.player.coins = actor.player.coins + 1
end

function Level:objVisible(x, y, w, h)
    local lx, ty = self.camera:worldCoords(0, 0)
    local rx, by = self.camera:worldCoords(self.camera.w, self.camera.h)

    return x+w > lx and x < rx and
        y+h > ty and y < by
end

function Level:resize(w, h)
    self.camera.w = w
    self.camera.h = CAMERAHEIGHT
end

return Level
