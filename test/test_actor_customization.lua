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
	lunatest.assert_equal(level.objects[1]:hasComponent("movement.truffleShuffle").maxSpeed, 32)
	lunatest.assert_equal(level.objects[2]:hasComponent("movement.truffleShuffle").maxSpeed, 80)
	lunatest.assert_equal(level.objects[3]:hasComponent("movement.truffleShuffle").maxSpeed, 20)
end