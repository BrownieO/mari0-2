local Component = require("class.Component")
local physicalProperties = class("actReact.act.physicalProperties", Component)
local pi = math.pi

physicalProperties.argList = {
    {"friction", "number", 0},
	{"bounciness", "number", 0}
}

function physicalProperties:rightCollision(dt, actorEvent, obj2)
    self:resolve("left", obj2)
end
function physicalProperties:leftCollision(dt, actorEvent, obj2)
    self:resolve("right", obj2)
end
function physicalProperties:topCollision(dt, actorEvent, obj2)
    self:resolve("bottom", obj2)
end
function physicalProperties:bottomCollision(dt, actorEvent, obj2)
    self:resolve("top", obj2)
end

function physicalProperties:resolve(dir, obj2)
	if self.bounciness == 0 then return end
	if dir == "top" then
		self.actor.speed[2] = self.actor.speed[2] * -1 * self.bounciness
	elseif dir == "bottom" then
		self.actor.speed[2] = self.actor.speed[2] * -1 * self.bounciness
	elseif dir == "right" then
		self.actor.speed[1] = self.actor.speed[1] * -1 * self.bounciness
	elseif dir == "left" then
		self.actor.speed[1] = self.actor.speed[1] * -1 * self.bounciness
	end
end

function physicalProperties:update(dt)
	if self.friction ~= 0 and math.abs(self.actor.cache.speed[2]) <= 2 then
		self.actor:friction(dt, self.friction)
	end
end

return physicalProperties
