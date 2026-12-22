long_name = "Werekracken's Stone Warden Race Unlock"
short_name = "wkstone-warden-race-unlock"
for_module = "tome"
version = {1,7,6}
addon_version = {1,1,1}
weight = 101
author = { "Werekracken" }
homepage = "https://te4.org/user/102798/addons"
description = [[
Lets any race play a stone warden, and lets adventurers and wanderers get talent trees from every class.

- Stone warden is no longer limited to dwarves.
- Adventurers and wanderers can get trees from classes the game normally leaves out of their pool: stone warden for every race, and any addon class marked not_on_random_boss. Some of these trees were never meant for adventurers or wanderers, so use them at your own risk.
- Random bosses are not affected; they still never get those classes.

This addon does not replace any of the game's files; it changes these rules with a load hook. It may clash with other addons that change how adventurers or wanderers pick their trees.

This addon began as a fork of Bnnuy's Stone Warden Race Unlock, which removed the dwarf-only limit. It has since been rewritten and no longer contains any of that addon's code.

https://github.com/Werekracken/tome-wkstone-warden-race-unlock
----
Changelog
- v1.1.1 Fixed a possible crash (stack overflow) when creating an adventurer or wanderer alongside another addon whose class builds its talent trees the way adventurer does.
- v1.1.0 Updated for ToME 1.7.6. Uses a load hook instead of copies of the game's adventurer, wilder and wanderer dialog files. Adventurers and wanderers keep 1.7.6's Shoot talent and Wanderer:learntCategory hook, summoners no longer get an extra Combat Training tree, and wanderers can now start with stone warden and other locked trees instead of only getting them on level up. Dropped "Fork" from the name.
- v1.0.1 Fixed an issue that was causing the talents screen to come up twice on character creation on all wanderers and causing the character to get double the trees at creation if you playing as a 3-in-1 wanderer using that addon.
- v1.0.0 Initial release
]]
tags = {'Stone', 'stone', 'Warden', 'warden', 'Unlock', 'unlock'}

overload = false
superload = false
hooks = true
data = false
