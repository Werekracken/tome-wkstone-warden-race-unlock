-- The few pieces of ToME that the addon's files need in order to load outside the game.
-- Keep it small: if a stub needs ToME's own rules to be useful, test against the real game code
-- instead (see gamecode.lua). A short imitation of those rules is fine when the same tests also run on
-- ToME's own code (see worlds.lua).

local M = {}

--- An environment for addon and game files. Using a global that is neither standard Lua nor in
-- stubs is an error, so a missing stub fails loudly instead of acting as nil.
function M.env(stubs)
	stubs._t = stubs._t or function(s) return s end
	stubs.print = function() end -- ToME prints to the game's log
	return setmetatable(stubs, {__index = function(_, name)
		local value = _G[name]
		if value == nil then error("the tests have no stub for the global '"..tostring(name).."'", 2) end
		return value
	end})
end

--- A stand-in for require that only knows the given modules.
function M.requirer(modules)
	return function(name)
		return modules[name] or error("module '"..name.."' not found (no stub)", 2)
	end
end

--- Load the addon as ToME does: run hooks/load.lua if init.lua asks for it, then its ToME:load hook.
function M.loadAddon(Birther, WandererSeed)
	local init = {}
	setfenv(assert(loadfile("init.lua")), init)()
	assert(init.hooks, "init.lua doesn't turn on hooks, so the addon does nothing")

	local hooks = {}
	setfenv(assert(loadfile("hooks/load.lua")), M.env{require = M.requirer{
		["engine.class"] = {bindHook = function(_, name, f) hooks[name] = f end},
		["engine.Birther"] = Birther,
		["mod.dialogs.WandererSeed"] = WandererSeed,
	}})()
	assert(hooks["ToME:load"], "nothing is hooked to ToME:load")()
end

return M
