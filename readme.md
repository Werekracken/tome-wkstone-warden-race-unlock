# Werekracken's Stone Warden Race Unlock Fork

- [Werekracken's Stone Warden Race Unlock Fork](#werekrackens-stone-warden-race-unlock-fork)
  - [Description](#description)
  - [Changelog](#changelog)

---

## Description

This is a fork of Bnnuy's Stone Warden Race Unlock addon which removes the race lock from stone warden that prevents creation of non-dwarf stone wardens.
This fork also makes stone warden talents available on adventurers and wanderers.

As a side effect, if you play with multiple addons you should now see all of the talents from those available on adventurers and wanderers too.
(This addon makes talents with the not_on_random_boss available to adventurers and wanderers. Use them at your own risk.)

This addon does not replace any of the game's files. A load hook removes the Dwarf check from Stone Warden and lets Adventurers and Wanderers pick trees from every class. It may still clash with other addons that change how Adventurers or Wanderers pick their trees.

[Download](https://te4.org/games/addons/tome/wkstone-warden-race-unlock)

[Forum](https://forums.te4.org/viewtopic.php?f=50&t=53298)

## Changelog

- v1.1.0 Updated for ToME 1.7.6. Uses a load hook instead of copies of the game's adventurer, wilder and Wanderer dialog files. Adventurers and Wanderers keep 1.7.6's Shoot talent and `Wanderer:learntCategory` hook, Summoners no longer get an extra Combat Training tree, and Wanderers can now start with Stone Warden and other locked trees instead of only getting them on level up.
- v1.0.1 Fixed an issue that was causing the talents screen to come up twice on character creation on all Wanderers and causing the character to get double the trees at creation if you playing as a 3-in-1 Wanderer.
- v1.0.0 Initial release
