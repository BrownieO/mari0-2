local Component = require("class.Component")
local physicalProperties = class("movement.physicalProperties", Component)
local gradToRad = math.pi/2

physicalProperties.argList = {
    {"friction", "number", 0},
	{"bounciness", "number", 0}
}

function physicalProperties:bottomCollision(dt, actorEvent, obj2)
    self:resolve(1, obj2)
end
function physicalProperties:leftCollision(dt, actorEvent, obj2)
    self:resolve(2, obj2)
end
function physicalProperties:topCollision(dt, actorEvent, obj2)
    self:resolve(3, obj2)
end
function physicalProperties:rightCollision(dt, actorEvent, obj2)
    self:resolve(4, obj2)
end

local function bounceFormula(x, nx, e)
	return x - (1 + e) * (x * nx) * nx
end

function physicalProperties:resolve(dir, obj2)
	if self.bounciness == 0 or not dir then return end
	local angle = 0
	if obj2.tile then
		angle = obj2.tile:getSideAngle(dir)
	else
		angle = (dir-1)*gradToRad
	end
	local nx = math.sin(angle)
    local ny = math.cos(angle)
	self.actor.speed[1] = bounceFormula(self.actor.speed[1], nx, self.bounciness)
	self.actor.speed[2] = bounceFormula(self.actor.speed[2], ny, self.bounciness)
end

function physicalProperties:update(dt)
	if self.friction ~= 0 and math.abs(self.actor.cache.speed[2]) <= 2 then
		self.actor:friction(dt, self.friction)
	end
end

return physicalProperties
