-- What the addon does for players: any race can be a Stone Warden, and Adventurers and Wanderers get trees
-- from every class, without random bosses getting those classes. Runs in both suites: unit on an
-- imitation of ToME's code, integration on ToME's own (see support/worlds.lua).

local lu = require "vendor.luaunit"

-- One tree each from an ordinary class, from Stone Warden, and from another addon's class.
local TREES = {"wild-gift/summon-melee", "spell/eldritch-shield", "addon/Human"}

return function(newWorld)
	local tests = {}

	function tests.test_any_race_can_be_a_stone_warden()
		local world = newWorld()
		for _, race in ipairs{"Human", "Dwarf"} do
			local count = world.classScreen(race)
			lu.assertEquals(count["Stone Warden"], 1, race)
			lu.assertEquals(count.Summoner, 1, race)
		end
	end

	function tests.test_adventurers_get_trees_from_every_class_and_random_bosses_do_not()
		local world = newWorld()
		local trees = world.adventurerTrees("Human")
		for _, tree in ipairs(TREES) do lu.assertEquals(trees[tree], {false, 0}, tree) end
		lu.assertEquals(trees["technique/combat-training"], {true, 0})
		lu.assertEquals(world.bossClasses(), world.boss_classes_without_addon)
	end

	function tests.test_wanderers_get_trees_from_every_class_and_random_bosses_do_not()
		local world = newWorld()
		local finished = 0
		local actor = world.makeWanderer("Human", function()
			finished = finished + 1
			-- The game starts here, and can make random bosses at once.
			lu.assertEquals(world.bossClasses(), world.boss_classes_without_addon)
		end)
		-- v1.0.0 finished twice and gave the starting trees twice.
		lu.assertEquals(finished, 1)
		lu.assertEquals(#actor.learnt, 4)
		lu.assertEquals(world.bossClasses(), world.boss_classes_without_addon)

		-- What it didn't start with, it learns as it levels up.
		while #actor.randventurer_class_trees > 0 do actor:randventurerLearn("class", true) end
		for _, tree in ipairs(TREES) do lu.assertTrue(actor.learnt[tree], tree) end
	end

	function tests.test_a_missing_class_breaks_nothing()
		lu.assertNotNil(newWorld{without = "Stone Warden"}.adventurerTrees("Human")["addon/Human"])
		lu.assertEquals(newWorld{without = "Adventurer"}.classScreen("Human")["Stone Warden"], 1)
	end

	return tests
end
