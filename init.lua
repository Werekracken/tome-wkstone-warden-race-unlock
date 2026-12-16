long_name = "Werekracken's Stone Warden Race Unlock Fork"
short_name = "wkstone-warden-race-unlock"
for_module = "tome"
version = {1,7,6}
addon_version = {1,1,0}
weight = 101
author = { "Werekracken" }
homepage = "https://te4.org/user/102798/addons"
description = [[
This is a fork of Bnnuy's Stone Warden Race Unlock addon which removes the race lock from stone warden that prevents creation of non-dwarf stone wardens.
This fork also makes stone warden talents available on adventurers and wanderers.

As a side effect, if you play with multiple addons you should now see all of the talents from those available on adventurers and wanderers too.
(This addon makes talents with the not_on_random_boss available to adventurers and wanderers. Use them at your own risk.)

This addon does not replace any of the game's files. A load hook removes the dwarf check from stone warden and lets adventurers and wanderers pick trees from every class. It may still clash with other addons that change how adventurers or wanderers pick their trees.

https://github.com/Werekracken/tome-wkstone-warden-race-unlock
----
Changelog
- v1.1.0 Updated for ToME 1.7.6. Uses a load hook instead of copies of the game's adventurer, wilder and wanderer dialog files. Adventurers and wanderers keep 1.7.6's Shoot talent and Wanderer:learntCategory hook, summoners no longer get an extra Combat Training tree, and wanderers can now start with stone warden and other locked trees instead of only getting them on level up.
- v1.0.1 Fixed an issue that was causing the talents screen to come up twice on character creation on all wanderers and causing the character to get double the trees at creation if you playing as a 3-in-1 wanderer using that addon.
- v1.0.0 Initial release
]]
tags = {'Stone', 'stone', 'Warden', 'warden', 'Unlock', 'unlock'}

overload = false
superload = false
hooks = true
data = false
