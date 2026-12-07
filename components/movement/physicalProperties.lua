local Component = require("class.Component")
local physicalProperties = class("movement.physicalProperties", Component)
local gradToRad = math.pi/2

physicalProperties.argList = {
    {"friction", "number", 0},
	{"bounciness", "number", 0}
}

function physicalProperties:initialize(actor, args)
    Component.initialize(self, actor, args)
    self.dt = 0
end

function physicalProperties:bottomCollision(dt, actorEvent, obj2)
    self:resolve(actorEvent, 1, obj2)
end
function physicalProperties:leftCollision(dt, actorEvent, obj2)
    self:resolve(actorEvent, 2, obj2)
end
function physicalProperties:topCollision(dt, actorEvent, obj2)
    self:resolve(actorEvent, 3, obj2)
end
function physicalProperties:rightCollision(dt, actorEvent, obj2)
    self:resolve(actorEvent, 4, obj2)
end

local function bounceFormula(vx, vy, nx, ny, e)
	local normalSpeed = vx * nx + vy * ny
	return vx - (1 + e) * normalSpeed * nx,
		vy - (1 + e) * normalSpeed * ny
end

function physicalProperties:resolve(actorEvent, dir, obj2)
	if self.bounciness == 0 or math.abs(self.actor.cache.speed[2]) < 4 then
		actorEvent.returns = false
	else
		local angle
		if obj2.tile then
			angle = obj2.tile:getSideAngle(dir)
		else
			angle = (dir-1)*gradToRad
		end
		self.nx = math.sin(angle)
		self.ny = -math.cos(angle)
		self.actor.speed[1], self.actor.speed[2] = bounceFormula(
			self.actor.speed[1],
			self.actor.speed[2],
			self.nx,
			self.ny,
			self.bounciness
		)
		actorEvent.returns = true
	end
	if self.friction ~= 0 and math.abs(self.actor.cache.speed[1]) >= 1 and dir == 1 then
		self.actor:friction(self.dt, self.friction)
	end
end

function physicalProperties:update(dt)
	self.dt = dt
end

return physicalProperties
