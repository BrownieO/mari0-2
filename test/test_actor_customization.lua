class = require("lib.middleclass")
Physics3 = require("lib.Physics3")
Color3 = require "lib.Color3"
prof = require "lib.jprof.jprof"
sandbox = require("lib.sandbox")
i18n = require "lib.i18n"
i18n.load()
i18n.configure({
  currentLocale = "en"
})
require "actorTemplateLoader"
require "componentLoader"

local Level = require("class.Level")
local level = Level:new("test/sample-level.lua")

function test_actor_customization()
	for _, v in ipairs(level.objects[3].components) do
		if v.class.name == "movement.truffleShuffle" then
			print(v.maxSpeed)
		end
	end
	--lunatest.assert_equal(level.objects[2].components["movement.truffleShuffle"].maxSpeed, 80)
	--lunatest.assert_equal(level.objects[3].components["movement.truffleShuffle"].maxSpeed, 20)
end