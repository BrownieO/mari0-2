local Component = require "class.Component"
local trigger = class("actReact.react.trigger", Component)

trigger.argList = {
    {"outTable", "table", function() return {} end},
}

function trigger:initialize(actor, args)
    Component.initialize(self, actor, args)
	self.actor.quad = self.actor.quads[1]
    self.on = false
end

function trigger:addOutput(dt, actorEvent, obj)
	table.insert(self.outTable, obj)
end

function trigger:update()
	local isOn = false
	for _, obj2 in ipairs(self.actor.world.actors) do
		if self.actor ~= obj2 and not obj2.tile then
			if intersectRectangles(self.actor.x, self.actor.y,
			self.actor.width, self.actor.height,
			obj2.x, obj2.y,
			obj2.width, obj2.height) then
				isOn = true
			end
		end
	end
	if isOn ~= self.on then
		self.on = isOn
		if self.on == true then
			self.actor.quad = self.actor.quads[2]
			for _, obj in ipairs(self.outTable) do
				obj:event("on", dt, self.actor)
			end
			playSound("floor_button_down", 0.25)
		else
			self.actor.quad = self.actor.quads[1]
			for _, obj in ipairs(self.outTable) do
				obj:event("off", dt, self.actor)			
			end
			playSound("floor_button_up", 0.25)
		end
	end
end

return trigger