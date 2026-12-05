local Component = require("class.Component")
local physicalProperties = class("actReact.act.physicalProperties", Component)

function physicalProperties:update(dt)
	if self.actor.cache.speed[2] == 0 then
		self.actor:friction(dt, 512)
	end
end

return physicalProperties
