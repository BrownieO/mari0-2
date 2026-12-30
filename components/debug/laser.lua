local Component = require("class.Component")
local laser = class("debug.laser", Component)
local pi = math.pi
local cos = math.cos
local sin = math.sin
local atan2 = math.atan2
local sqrt = math.sqrt
local maxIterations = 16

function laser:initialize(actor, args)
    Component.initialize(self, actor, args)
    self.actor.angle = 23 * math.pi / 60
end

local function reflection(ix, iy, nx, ny)
    local dot = ix * nx + iy * ny
    return ix - 2 * dot * nx, iy - 2 * dot * ny
end

function laser:update(dt)
    --self.actor.angle = self.actor.angle + pi/(360*2)

    local iterations = 0
    local exitCube = false
    local originX = self.actor.x + self.actor.width / 2
    local originY = self.actor.y + self.actor.height / 2
    local angle = self.actor.angle

    self.points = {{}}

    ::recurse::
    iterations = iterations + 1
    if iterations < maxIterations then
        prof.push("Raycast")
        local layer, tileX, tileY, worldX, worldY, blockSide =
            self.actor.world:rayCast(originX / self.actor.world.tileSize, originY / self.actor.world.tileSize, angle)
        prof.pop()

        if layer then
            worldX, worldY = self.actor.world:coordinateToWorld(worldX, worldY)
            local points = self.points[#self.points]
            table.insert(points, originX)
            table.insert(points, originY)

            --Objects
            local intersects = {}
            local intersectCoords = {}

            for _, obj2 in ipairs(self.actor.world.actors) do
                if
                    self.actor ~= obj2
                    and obj2 ~= exitCube
                    and rectangleOnLine(obj2.x, obj2.y, obj2.width, obj2.height, originX, originY, worldX, worldY)
                    and (obj2.heldBy or obj2.collisionGroup ~= 0 and obj2.collisionMask ~= 0)
                then
                    table.insert(intersects, obj2)
                    table.insert(intersectCoords, {obj2.x + obj2.width / 2, obj2.y + obj2.height / 2})
                end
            end

            local obj2 = intersects[(nearestNeighbor(intersectCoords, {originX, originY}))]

            if obj2 then
                local hitX, hitY =
                    rectangleOnLineWhere(obj2.x, obj2.y, obj2.width, obj2.height, originX, originY, angle)
                table.insert(points, hitX)
                table.insert(points, hitY)

                for _, obj2 in ipairs(self.actor.world.actors) do
                    if
                        self.actor ~= obj2
                        and obj2 ~= exitCube
                        and rectangleOnLine(obj2.x, obj2.y, obj2.width, obj2.height, originX, originY, hitX, hitY)
                    then
                        obj2:event("lased", dt, actorEvent)
                    end
                end

                if obj2:hasComponent("actReact.react.redirect") then
                    local centerX = obj2.x + obj2.width / 2
                    local centerY = obj2.y + obj2.height / 2
                    table.insert(points, centerX)
                    table.insert(points, centerY)

                    angle = obj2.anglePrism
                    originX = centerX
                    originY = centerY
                    exitCube = obj2
                    goto recurse
                else
                    return
                end
            else
                for _, obj2 in ipairs(self.actor.world.actors) do
                    if
                        self.actor ~= obj2
                        and obj2 ~= exitCube
                        and rectangleOnLine(obj2.x, obj2.y, obj2.width, obj2.height, originX, originY, worldX, worldY)
                    then
                        obj2:event("lased", dt, actorEvent)
                    end
                end
            end

            --Portals
            for _, p in ipairs(self.actor.world.portals) do
                if p.open then
                    local rayEndX = worldX + cos(angle) * 16
                    local rayEndY = worldY + sin(angle) * 16
                    local iX, iY = linesIntersect(originX, originY, rayEndX, rayEndY, p.x1, p.y1, p.x2, p.y2)
                    if
                        iX
                        and sideOfLine(originX, originY, p.x1, p.y1, p.x2, p.y2) >= 0
                        and sideOfLine(rayEndX, rayEndY, p.x1, p.y1, p.x2, p.y2) < 0
                    then
                        table.insert(points, iX)
                        table.insert(points, iY)

                        local newX, newY, newAngle = self.actor.world:doPortal(p, iX, iY, angle)
                        angle = newAngle
                        originX = newX + cos(angle) * 2
                        originY = newY + sin(angle) * 2
                        table.insert(self.points, {})
                        goto recurse
                    end
                end
            end

            table.insert(points, worldX)
            table.insert(points, worldY)

            --Reflective tiles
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
	love.graphics.setLineJoin("none")
	love.graphics.setLineStyle("rough")
	love.graphics.setLineWidth(4)
    love.graphics.setColor(181/255, 49/255, 32/255)
    for _, points in ipairs(self.points) do
        if #points >= 4 then
            love.graphics.line(points)
        end
    end
	love.graphics.setLineWidth(2)
	love.graphics.setColor(1, 204/255, 197/255)
    for _, points in ipairs(self.points) do
        if #points >= 4 then
            love.graphics.line(points)
        end
    end
    love.graphics.pop()
end

return laser
