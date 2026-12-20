local Component = require "class.Component"
local laser = class("debug.laser", Component)
local pi = math.pi
local cos = math.cos
local sin = math.sin
local atan2 = math.atan2

function laser:initialize(actor, args)
    Component.initialize(self, actor, args)
    self.actor.angle = 23*math.pi/60
end

local function reflection(ix, iy, nx, ny)
    local dot = ix * nx + iy * ny
    return ix - 2 * dot * nx,
           iy - 2 * dot * ny
end

function laser:update(dt)
	self.actor.angle = self.actor.angle + pi/(360*2)

    local iterations = 0
	local maxIterations = 16
	local originX = self.actor.x + self.actor.width/2
	local originY = self.actor.y + self.actor.height/2
	local angle = self.actor.angle
	
	self.points = {{}}
	
	::recurse::
    iterations = iterations + 1
	if iterations < maxIterations then
		prof.push("Raycast")
		local layer, tileX, tileY, worldX, worldY, blockSide = self.actor.world:rayCast(
			originX/self.actor.world.tileSize,
			originY/self.actor.world.tileSize,
			angle
		)
		prof.pop()
		if not worldX then return end
		
		worldX, worldY = self.actor.world:coordinateToWorld(worldX, worldY)
		for _, p in ipairs(self.actor.world.portals) do
			if p.open then
				local iX, iY = linesIntersect(originX, originY, worldX+cos(angle)*16, worldY+sin(angle)*16, p.x1, p.y1, p.x2, p.y2)
				if iX or iY and sideOfLine(worldX, worldY, p.x1, p.y1, p.x2, p.y2) < 0 then
					local points = self.points[#self.points]
					table.insert(points, originX)
					table.insert(points, originY)
					table.insert(points, worldX)
					table.insert(points, worldY)
					local newX, newY, newAngle = self.actor.world:doPortal(p, worldX, worldY, angle)
					angle = newAngle
					originX = newX+cos(angle)*2
					originY = newY+sin(angle)*2
					table.insert(self.points, {})
					goto recurse
				end
			end
		end
		if layer then
			local points = self.points[#self.points]
			table.insert(points, originX)
			table.insert(points, originY)
			table.insert(points, worldX)
			table.insert(points, worldY)
			local tile = layer:getTile(tileX, tileY)
			if tile and tile.props and tile.props.reflective then
				local ix = cos(angle)
				local iy = sin(angle)
				local tangent = tile:getSideAngle(blockSide)
				local nx = sin(tangent)
				local ny = -cos(tangent)
				local rx, ry = reflection(ix, iy, nx, ny)

				angle = atan2(ry, rx)
				originX = worldX + rx
				originY = worldY + ry
				goto recurse
			end
		end
	end
end

function laser:draw()
	love.graphics.push()
	love.graphics.setColor(1, 0, 0)
	for _, points in ipairs(self.points) do
		if #points >= 4 then
			love.graphics.line(points)
		end
	end
	love.graphics.pop()
end

return laser
