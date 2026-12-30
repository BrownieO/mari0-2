local Component = require "class.Component"
local laserNode = class("actReact.react.laserNode", Component)

laserNode.argList = {
    {"outTable", "table", function() return {} end},
}

function laserNode:initialize(actor, args)
    Component.initialize(self, actor, args)
	self.actor.quad = self.actor.quads[1]
    self.on = false
	self.wasOn = false
end

function laserNode:addOutput(dt, actorEvent, obj)
	table.insert(self.outTable, obj)
end

function laserNode:lased(dt, actorEvent)
	self.on = true
	if self.wasOn ~= self.on then
		self.wasOn = true
		self.actor.quad = self.actor.quads[2]
		for _, obj in ipairs(self.outTable) do
			obj:event("on", dt, self.actor)
		end
		playSound("floor_button_down", 0.25)
	end
end

return laserNode