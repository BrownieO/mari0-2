local Component = require("class.Component")
local redirect = class("actReact.react.redirect", Component)

function redirect:initialize(actor, args)
	Component.initialize(self, actor, args)
	self.actor.anglePrism = 0
end

return redirect