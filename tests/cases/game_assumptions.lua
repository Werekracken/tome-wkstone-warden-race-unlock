-- What the addon takes for granted about ToME and class_behavior.lua doesn't cover. Runs in the
-- integration suite only, and fails where the game isn't installed. Run it after every ToME update.

local lu = require "vendor.luaunit"
local gamecode = require "support.gamecode"

local tests = {}

function tests.test_classes_are_defined_before_the_addon_changes_them()
	gamecode.need()
	local load = gamecode.tome("mod/load.lua")
	local classes = load:find('Birther:loadDefinition("/data/birth/descriptors.lua")', 1, true)
	local hook = load:find('class:triggerHook{"ToME:load"}', 1, true)
	lu.assertNotNil(classes)
	lu.assertNotNil(hook)
	lu.assertTrue(classes < hook)
end

function tests.test_random_bosses_still_skip_flagged_classes()
	gamecode.need()
	local state = gamecode.tome("mod/class/GameState.lua")
	for _, name in ipairs{"applyRandomClass", "applyRandomClassNew"} do
		lu.assertStrContains(gamecode.source(state, name), "if not cdata.not_on_random_boss and")
	end
end

return tests
