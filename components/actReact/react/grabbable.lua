local Component = require("class.Component")
local grabbable = class("actReact.react.grabbable", Component)

function grabbable:initialize(actor, args)
	Component.initialize(self, actor, args)
	self.originalGroup = self.actor.collisionGroup
	self.originalMask = self.actor.collisionMask
	
end

return grabbable
