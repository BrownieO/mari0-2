local Component = require "class.Component"
local laserNode = class("actReact.react.laserNode", Component)

laserNode.argList = {
    {"outTable", "table", function() return {} end},
}

function laserNode:initialize(actor, args)
    Component.initialize(self, actor, args)
	self.actor.quad = self.actor.quads[1]
    self.lastDt = 0
	self.activationDt = 0
	self.wasOn = false
	self.on = false
end

function laserNode:addOutput(dt, actorEvent, obj)
	table.insert(self.outTable, obj)
end

function laserNode:lased(dt, actorEvent)
	self.activationDt = dt
end

function laserNode:update()
	if self.activationDt ~= self.lastDt then
		self.lastDt = self.activationDt
		self.on = true
	else
		self.on = false
	end
	if self.wasOn ~= self.on then
		self.wasOn = self.on
		if self.on == true then
			self.actor.quad = self.actor.quads[2]
			for _, obj in ipairs(self.outTable) do
				obj:event("on", dt, self.actor)
			end
		else
			self.actor.quad = self.actor.quads[1]
			for _, obj in ipairs(self.outTable) do
				obj:event("off", dt, self.actor)			
			end
		end
	end
end

return laserNode