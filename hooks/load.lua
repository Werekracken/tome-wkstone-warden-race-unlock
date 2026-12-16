-- Werekracken's Stone Warden Race Unlock Fork
-- Lifts the Dwarf-only lock on Stone Warden, and lets Adventurers and
-- Wanderers draw talent trees from every class, without replacing any of the
-- game's own files.

local class = require "engine.class"
local Birther = require "engine.Birther"

-- Adventurers and Wanderers skip every subclass flagged not_on_random_boss
-- (Stone Warden, unless the character is a Dwarf, and many addon classes).
-- The same flag also keeps those classes off randomly generated bosses, so it
-- is cleared only while the tree lists are being built, then put back.
local function liftRandomBossFlags()
	local lifted = {}
	for _, sd in ipairs(Birther.birth_descriptor_def.subclass or {}) do
		if sd.not_on_random_boss then
			lifted[#lifted + 1] = sd
			sd.not_on_random_boss = nil
		end
	end
	return function()
		for _, sd in ipairs(lifted) do sd.not_on_random_boss = true end
		lifted = {}
	end
end

class:bindHook("ToME:load", function()
	local subclasses = Birther.birth_descriptor_def.subclass or {}

	-- Stone Warden checks that the race is Dwarf; drop that check so any race
	-- can pick it.
	local stone_warden = subclasses["Stone Warden"]
	if stone_warden then stone_warden.special_check = nil end

	-- Adventurer builds its tree list in talents_types.
	local adventurer = subclasses["Adventurer"]
	if adventurer and type(adventurer.talents_types) == "function" then
		local base_talents_types = adventurer.talents_types
		adventurer.talents_types = function(birth, ...)
			local restore = liftRandomBossFlags()
			local res = base_talents_types(birth, ...)
			restore()
			return res
		end
	end

	-- Wanderer builds its tree lists, learns its starting trees and then calls
	-- finish() to start the game. Put the flags back before finish() runs, so
	-- nothing generated as the game starts sees them lifted.
	local WandererSeed = require "mod.dialogs.WandererSeed"
	local base_makeWanderer = WandererSeed.makeWanderer
	function WandererSeed:makeWanderer(...)
		local restore = liftRandomBossFlags()
		local finish = self.finish
		self.finish = function(...)
			restore()
			self.finish = finish
			return finish(...)
		end
		local res = base_makeWanderer(self, ...)
		restore()
		self.finish = finish
		return res
	end
end)
