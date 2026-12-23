-- Werekracken's Stone Warden Race Unlock
-- Lifts the Dwarf-only lock on Stone Warden, and lets Adventurers and
-- Wanderers draw talent trees from every class, without replacing any of the
-- game's own files.

local class = require "engine.class"
local Birther = require "engine.Birther"

-- Adventurers and Wanderers skip every subclass flagged not_on_random_boss
-- (Stone Warden, unless the character is a Dwarf, and many addon classes).
-- The same flag also keeps those classes off randomly generated bosses, so it
-- is cleared only while the tree lists are being built, then put back.
--
-- An addon class can build its own tree list from every unflagged class, as
-- Adventurer does. It relies on its own flag to leave itself out, so with the
-- flags cleared it would call itself forever. Such functions therefore run
-- with the flags back in place, and don't clear them again (is_lifted).
local is_lifted = false
local tree_fields = {"talents_types", "unlockable_talents_types"}

local function liftRandomBossFlags()
	if is_lifted then return function() end end
	is_lifted = true

	local lifted, replaced = {}, {}
	local function setFlags(value)
		for _, sd in ipairs(lifted) do sd.not_on_random_boss = value end
	end

	for _, sd in ipairs(Birther.birth_descriptor_def.subclass or {}) do
		if sd.not_on_random_boss then
			lifted[#lifted + 1] = sd
			for _, field in ipairs(tree_fields) do
				local base = sd[field]
				if type(base) == "function" then
					replaced[#replaced + 1] = {sd = sd, field = field, base = base}
					sd[field] = function(...)
						if sd.not_on_random_boss then return base(...) end
						setFlags(true)
						local res = base(...)
						setFlags(nil)
						return res
					end
				end
			end
		end
	end
	setFlags(nil)

	return function()
		setFlags(true)
		for _, r in ipairs(replaced) do r.sd[r.field] = r.base end
		lifted, replaced = {}, {}
		is_lifted = false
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
