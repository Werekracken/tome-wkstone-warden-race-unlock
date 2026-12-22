-- What the addon takes for granted about ToME and class_behavior.lua doesn't cover. Runs in the
-- integration suite only, and fails where the game isn't installed. Run it after every ToME update.

local lu = require "vendor.luaunit"
local gamecode = require "support.gamecode"

local tests = {}

function tests.test_classes_are_defined_before_the_addon_changes_them()
	gamecode.need()
	local load = gamecode.tome("mod/load.lua")
	local classes, hook = 'Birther:loadDefinition("/data/birth/descriptors.lua")', 'class:triggerHook{"ToME:load"}'
	gamecode.assertHas(load, classes, "load.lua")
	gamecode.assertHas(load, hook, "load.lua")
	lu.assertTrue(load:find(classes, 1, true) < load:find(hook, 1, true), "ToME:load now runs before classes are defined")
end

function tests.test_random_bosses_still_skip_flagged_classes()
	gamecode.need()
	local state = gamecode.tome("mod/class/GameState.lua")
	for _, name in ipairs{"applyRandomClass", "applyRandomClassNew"} do
		gamecode.assertHas(gamecode.source(state, name), "if not cdata.not_on_random_boss and", name)
	end
end

return tests
