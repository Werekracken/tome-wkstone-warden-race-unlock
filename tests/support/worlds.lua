-- Character creation with a few classes and the addon loaded, in two versions:
--   simple(options)          a short imitation of ToME's class screen, Adventurer and Wanderer, for the
--                            unit tests
--   real(gamecode, options)  ToME's own versions of those, with its Wilder classes, for the
--                            integration tests
-- Both run the same scenarios (cases/class_behavior.lua), so the imitation can't drift from the game
-- without a test failing. Options:
--   without       the name of a class to leave out
--   copy_trees    "before" or "after" the addon loads, another addon adds a class that uses Adventurer's
--                 own talents_types

local engine = require "support.engine"

local M = {}

local function noop() end

--- Make a world from ToME's Birther and WandererSeed classes, with the birth descriptors loaded.
local function newWorld(Birther, WandererSeed, options)
	Birther.__index = Birther
	local def = Birther.birth_descriptor_def

	-- A class from another addon that is kept off random bosses. Its trees are a function, as ToME allows.
	Birther:newBirthDescriptor{
		type = "class", name = "Addon", desc = "", descriptor_choices = {subclass = {["Addon Class"] = "allow"}},
	}
	Birther:newBirthDescriptor{
		type = "subclass", name = "Addon Class", desc = "", not_on_random_boss = true,
		talents_types = function(birth) return {["addon/"..birth.descriptors_by_type.race] = {true, 0}} end,
	}

	local without = options and options.without
	if without then
		for i, d in ipairs(def.subclass) do
			if d.name == without then table.remove(def.subclass, i) break end
		end
		assert(def.subclass[without], "no class to leave out")
		def.subclass[without] = nil
	end

	local world = {}

	--- The classes that random bosses can get.
	function world.bossClasses()
		local names = {}
		for _, d in ipairs(def.subclass) do
			if not d.not_on_random_boss then names[#names+1] = d.name end
		end
		return names
	end

	local function addCopycat()
		Birther:newBirthDescriptor{
			type = "subclass", name = "Copycat", desc = "", not_on_random_boss = true,
			talents_types = def.subclass.Adventurer.talents_types,
		}
		def.class.Addon.descriptor_choices.subclass.Copycat = "allow"
	end
	local copy_trees = options and options.copy_trees

	if copy_trees == "before" then addCopycat() end
	world.boss_classes_without_addon = world.bossClasses()
	engine.loadAddon(Birther, WandererSeed)
	if copy_trees == "after" then addCopycat() end

	--- Character creation, up to the class screen, for a character of this race.
	local function newBirth(race)
		local actor = {learnt = {}}
		function actor:getTalentTypeFrom(t) -- luacheck: ignore 212
			return {type = t, generic = t == "wild-gift/call" or t == "technique/combat-training", source = "@vanilla@"}
		end
		function actor:knowTalentType(t) return self.learnt[t] end
		function actor:learnTalentType(t)
			self.learnt[t] = true
			self.learnt[#self.learnt+1] = t
		end
		function actor:triggerHook() end -- luacheck: ignore 212
		local birth = setmetatable({actor = actor, descriptors = {}, descriptors_by_type = {race = race}}, Birther)
		birth:generateClasses()
		return birth
	end

	--- How often each class is on the class screen, by name.
	function world.classScreen(race)
		local count = {}
		for _, class in ipairs(newBirth(race).all_classes) do
			for _, subclass in ipairs(class.nodes) do count[subclass.id] = (count[subclass.id] or 0) + 1 end
		end
		return count
	end

	--- The trees a new Adventurer gets.
	function world.adventurerTrees(race)
		return def.subclass.Adventurer.talents_types(newBirth(race))
	end

	--- Make a Wanderer, calling finish when the game would start. Returns the actor.
	function world.makeWanderer(race, finish)
		local birth = newBirth(race)
		local copy = def.subclass.Wanderer.copy
		birth.actor.randventurerLearn = copy.randventurerLearn
		copy.custom_birthend(birth.actor, birth, finish)
		return birth.actor
	end

	return world
end

function M.simple(options)
	local Birther, WandererSeed = {birth_descriptor_def = {class = {}, subclass = {}}}, {}

	function Birther:newBirthDescriptor(d)
		local defs = self.birth_descriptor_def[d.type]
		defs[#defs+1], defs[d.name] = d, d
	end
	function Birther:generateClasses()
		self.all_classes = {}
		for _, class in ipairs(self.birth_descriptor_def.class) do
			local nodes = {}
			for _, d in ipairs(self.birth_descriptor_def.subclass) do
				if class.descriptor_choices.subclass[d.name] and (not d.special_check or d.special_check(self)) then
					nodes[#nodes+1] = {id = d.name, def = d}
				end
			end
			table.insert(self.all_classes, {id = class.name, nodes = nodes})
		end
	end

	local function availableTrees(birth)
		local trees = {}
		for _, class in ipairs(birth.all_classes) do
			for _, node in ipairs(class.nodes) do
				local d = node.def
				if class.id ~= "Adventurer" and (not d.not_on_random_boss
					or (d.name == "Stone Warden" and birth.descriptors_by_type.race == "Dwarf")) then
					local tt = d.talents_types
					for t in pairs(type(tt) == "function" and tt(birth) or tt) do trees[#trees+1] = t end
				end
			end
		end
		return trees
	end

	function WandererSeed:makeWanderer()
		local actor = self.actor
		actor.randventurer_class_trees, actor.randventurer_generic_trees = {}, {}
		for _, t in ipairs(availableTrees(self.birth)) do
			local generic = actor:getTalentTypeFrom(t).generic
			table.insert(generic and actor.randventurer_generic_trees or actor.randventurer_class_trees, t)
		end
		for _, what in ipairs{"class", "class", "class", "generic"} do actor:randventurerLearn(what, true) end
		self.finish()
	end

	local function add(name, subclasses)
		local choices = {}
		for _, d in ipairs(subclasses) do
			d.type, choices[d.name] = "subclass", "allow"
			Birther:newBirthDescriptor(d)
		end
		Birther:newBirthDescriptor{type = "class", name = name, descriptor_choices = {subclass = choices}}
	end
	add("Wilder", {
		{name = "Summoner", talents_types = {["wild-gift/call"] = {true, 0.2}, ["wild-gift/summon-melee"] = {true, 0.3}}},
		{
			name = "Stone Warden", not_on_random_boss = true,
			special_check = function(birth) return birth.descriptors_by_type.race == "Dwarf" end,
			talents_types = {["wild-gift/call"] = {true, 0.3}, ["spell/eldritch-shield"] = {true, 0.3}},
		},
	})
	add("Adventurer", {
		{
			name = "Adventurer", not_on_random_boss = true,
			talents_types = function(birth)
				local trees = {}
				for _, t in ipairs(availableTrees(birth)) do trees[t] = {false, 0} end
				trees["technique/combat-training"] = {true, 0}
				return trees
			end,
		},
		{
			name = "Wanderer", not_on_random_boss = true, talents_types = {},
			copy = {
				custom_birthend = function(actor, birth, finish)
					setmetatable({actor = actor, birth = birth, finish = finish}, {__index = WandererSeed}):makeWanderer()
				end,
				randventurerLearn = function(self, what)
					local t = table.remove(self["randventurer_"..what.."_trees"], 1)
					if not t then return end
					if self:knowTalentType(t) then return self:randventurerLearn(what) end
					self:learnTalentType(t)
				end,
			},
		},
	})

	return newWorld(Birther, WandererSeed, options)
end

--- gamecode is support/gamecode.lua.
function M.real(gamecode, options)
	local WandererSeed = {}
	WandererSeed.__index = WandererSeed
	function WandererSeed.new(...)
		local dialog = setmetatable({}, WandererSeed)
		dialog:init(...)
		return dialog
	end

	-- The Wanderer dialog's widgets do nothing, except that its button remembers what it does.
	local widget = {new = function() return {} end}
	for _, name in ipairs{"loadUI", "setupUI"} do WandererSeed[name] = noop end
	local env = engine.env{
		table = setmetatable({shuffle = noop, serialize = noop}, {__index = table}),
		util = {getval = function(value, ...)
			if type(value) == "function" then return value(...) end
			return value
		end},
		tstring = function(t) return t end,
		rng = {range = function(min) return min end, seed = noop},
		profile = {mod = {allow_build = setmetatable({}, {__index = function() return true end})}}, -- all unlocked
		mime = {b64 = function(s) return s end}, __module_extra_info = {},
		Dialog = {init = function(self) self.iw = 800 end},
		Textzone = widget, Separator = widget, Checkbox = widget, Textbox = widget,
		Button = {new = function(button) WandererSeed.press_play = button.fct end},
		resolvers = setmetatable({}, {__index = function() return noop end}),
		ActorTalents = setmetatable({}, {__index = function(_, id) return id end}),
		require = engine.requirer{
			["engine.Particles"] = {}, md5 = {sum = function(s) return s end},
			["mod.dialogs.WandererSeed"] = WandererSeed,
		},
	}
	env.game = {
		__mod_info = {version_string = "tome"},
		unregisterDialog = noop,
		-- Press the dialog's only button, Play!, as soon as it opens.
		registerDialog = function(_, dialog) dialog.press_play() end,
	}

	for name, f in pairs(gamecode.functions(
		gamecode.tome("mod/dialogs/WandererSeed.lua"), {"init", "setSeed", "makeWanderer"}, env)) do
		WandererSeed[name] = f
	end

	local Birther = gamecode.functions(gamecode.engine("engine/Birther.lua"), {"newBirthDescriptor"}, env)
	for name, f in pairs(gamecode.functions(
		gamecode.tome("mod/dialogs/Birther.lua"), {"generateClasses", "getLock", "isDescriptorAllowed"}, env)) do
		Birther[name] = f
	end
	Birther.birth_descriptor_def = {}
	Birther.updateDescriptors = noop -- collects what the chosen world and race allow

	env.newBirthDescriptor = function(d) Birther:newBirthDescriptor(d) end
	for _, file in ipairs{"wilder", "adventurer"} do
		setfenv(assert(loadstring(gamecode.tome("data/birth/classes/"..file..".lua"), "="..file)), env)()
	end

	return newWorld(Birther, WandererSeed, options)
end

return M
