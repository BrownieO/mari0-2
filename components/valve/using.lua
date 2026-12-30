local Component = require "class.Component"
local using = class("valve.using", Component)

local USE_RANGE = 18
local twoRoot = math.sqrt(2)

function using:throw(actorEvent, xvec, yvec, power)
	if self.actor.pickup then
		local pickup = self.actor.pickup
		local releaseDistance = math.max(pickup.width, pickup.height) * twoRoot
		local xcenter = self.actor.x + self.actor.width/2 + xvec * releaseDistance
		local ycenter = self.actor.y + self.actor.height/2 + yvec * releaseDistance
		pickup.x = xcenter - pickup.width/2
		pickup.y = ycenter - pickup.height/2
		
		pickup.speed[1] = xvec * power + self.actor.cache.speed[1]
		pickup.speed[2] = yvec * power + self.actor.cache.speed[2]
		
		actorEvent:bind("after", function(actor)
			pickup.doesUpdate = true
			pickup.collisionMask = pickup:hasComponent("actReact.react.grabbable").originalMask
			pickup.heldBy = false
			self.actor.pickup = nil
		end)
		self.actor:event("grabEnd")
		return true
	end
end

function using:click(dt, actorEvent, button)
	local xvec = math.cos(self.actor.aimingAngle)
	local yvec = math.sin(self.actor.aimingAngle)

	if button == 1 then
		self:throw(actorEvent, xvec, yvec, 160)
	elseif button == 2 then
		self:throw(actorEvent, xvec, yvec, 0)
	end
end

function using:use(dt, actorEvent)
	local xvec = math.cos(self.actor.aimingAngle)
	local yvec = math.sin(self.actor.aimingAngle)
	local xcenter = self.actor.x + self.actor.width/2 + xvec * USE_RANGE
	local ycenter = self.actor.y + self.actor.height/2 + yvec * USE_RANGE
	
	if self:throw(actorEvent, xvec, yvec, 0) then return end --if you're holding something, throw and finish
	
	for _, obj2 in ipairs(self.actor.world.actors) do
		if self.actor ~= obj2 then
			if obj2:hasComponent("actReact.tag.useable") then
				if intersectRectangles(xcenter - USE_RANGE/2, ycenter - USE_RANGE/2, USE_RANGE, USE_RANGE, obj2.x, obj2.y, obj2.width, obj2.height) then
					obj2:event("used", dt, self.actor)
					if obj2:hasComponent("actReact.react.grabbable") and not obj2.launched then
						obj2.collisionMask = 0
						obj2.doesUpdate = false
						obj2.heldBy = self.actor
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
		local pickup = self.actor.pickup
		local releaseDistance = math.max(pickup.width, pickup.height) * twoRoot
		local xvec = math.cos(self.actor.aimingAngle)
		local yvec = math.sin(self.actor.aimingAngle)
		local xcenter = self.actor.x + self.actor.width/2 + xvec * releaseDistance
		local ycenter = self.actor.y + self.actor.height/2 + yvec * releaseDistance
		pickup.x = xcenter - pickup.width/2
		pickup.y = ycenter - pickup.height/2
		pickup.anglePrism = self.actor.aimingAngle
	end
end

-- function using:draw()
	-- local size = 12
	-- local range = size*math.sqrt(2)
	-- local xvec = math.cos(self.actor.aimingAngle)
	-- local yvec = math.sin(self.actor.aimingAngle)
	-- local xcenter = self.actor.x + self.actor.width/2 + xvec * range
	-- local ycenter = self.actor.y + self.actor.height/2 + yvec * range
    -- love.graphics.rectangle("line", xcenter - size/2, ycenter - size/2, size, size)
-- end

return using
