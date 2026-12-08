local Component = require "class.Component"
local myComponent = class("actReact.react.door", Component)

function myComponent:initialize(actor, args)
    Component.initialize(self, actor, args)
    self.originalMask = self.actor.collisionMask
end

function myComponent:on()
	self.actor.collisionMask = 0
	self.actor.alpha = 0
	playSound("testchamber_door_open", 0.25)
end

function myComponent:off()
    self.actor.collisionMask = self.originalMask
	self.actor.alpha = 1
	playSound("testchamber_door_close", 0.25)
end

return myComponent