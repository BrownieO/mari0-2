local Component = require "class.Component"
local using = class("valve.using", Component)

local USE_RANGE = 18

function using:throw(actorEvent, xcenter, ycenter, power)
	if self.actor.pickup then
		self.actor.pickup.x = xcenter - self.actor.pickup.width/2
		self.actor.pickup.y = ycenter - self.actor.pickup.height/2
		
		self.actor.pickup.speed[1] = self.actor.cache.speed[1] + math.cos(self.actor.aimingAngle) * power
		self.actor.pickup.speed[2] = self.actor.cache.speed[2] + math.sin(self.actor.aimingAngle) * power

		self.actor.pickup.collisionMask = self.actor.pickup:hasComponent("actReact.react.grabbable").originalMask
		
		actorEvent:bind("after", function(actor)
			self.actor.pickup.doesUpdate = true	
			self.actor.pickup = nil
		end)
		return true
	end
end

function using:click(dt, actorEvent, button)
	local xcenter = self.actor.x + self.actor.width/2 + math.cos(self.actor.aimingAngle)*USE_RANGE
	local ycenter = self.actor.y + self.actor.height/2 + math.sin(self.actor.aimingAngle)*USE_RANGE

	if button == 1 then
		self:throw(actorEvent, xcenter, ycenter, 160)
	elseif button == 2 then
		self:throw(actorEvent, xcenter, ycenter, 0)
	end
end

function using:use(dt, actorEvent)
	local xcenter = self.actor.x + self.actor.width/2 + math.cos(self.actor.aimingAngle)*USE_RANGE
	local ycenter = self.actor.y + self.actor.height/2 + math.sin(self.actor.aimingAngle)*USE_RANGE
	
	if self:throw(actorEvent, xcenter, ycenter, 0) then return end --if you're holding something, throw and finish
	
	for _, obj2 in ipairs(self.actor.world.actors) do
		if self.actor ~= obj2 then
			if obj2:hasComponent("actReact.tag.useable") then
				if intersectRectangles(xcenter - USE_RANGE/2, ycenter - USE_RANGE/2, USE_RANGE, USE_RANGE, obj2.x, obj2.y, obj2.width, obj2.height) then
					obj2:event("used", dt, self.actor)
					if obj2:hasComponent("actReact.react.grabbable") and not obj2.launched then
						obj2.collisionMask = 0
						obj2.doesUpdate = false
						self.actor.pickup = obj2
						self.actor:event("grabSuccess")
						return
					end
				end
			end
		end
	end
	self.actor:event("grabFailure")
end

function using:update()
	if self.actor.pickup then
		self.actor.pickup.x = self.actor.x
		self.actor.pickup.y = self.actor.y
	end
end

-- function using:draw()
    -- love.graphics.rectangle("fill", xcenter - USE_RANGE/2, ycenter - USE_RANGE/2, USE_RANGE, USE_RANGE)
-- end

return using
