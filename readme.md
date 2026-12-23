# Werekracken's Stone Warden Race Unlock

- [Werekracken's Stone Warden Race Unlock](#werekrackens-stone-warden-race-unlock)
  - [Description](#description)
  - [Testing](#testing)
  - [AI disclosure](#ai-disclosure)
  - [License](#license)
  - [Changelog](#changelog)

---

## Description

This addon for [Tales of Maj'Eyal](https://te4.org/) lets any race play a Stone Warden, and lets Adventurers and Wanderers get talent trees from every class.

- Stone Warden is no longer limited to Dwarves.
- Adventurers and Wanderers can get trees from classes the game normally leaves out of their pool: Stone Warden for every race, and any addon class marked `not_on_random_boss`. Some of these trees were never meant for Adventurers or Wanderers, so use them at your own risk.
- Random bosses are not affected; they still never get those classes.

This addon does not replace any of the game's files; it changes these rules with a load hook. It may clash with other addons that change how Adventurers or Wanderers pick their trees.

This addon began as a fork of Bnnuy's [Stone Warden Race Unlock](https://te4.org/games/addons/tome/stone-warden-race-unlock), which removed the Dwarf-only limit. It has since been rewritten and no longer contains any of that addon's code.

[Download](https://te4.org/games/addons/tome/wkstone-warden-race-unlock)

[Forum](https://forums.te4.org/viewtopic.php?f=50&t=53298)

## Testing

See [TESTING.md](TESTING.md) for how the addon is tested and how to run the checks.

## AI disclosure

Sometimes AI assistance is used for code and documentation, but not for art or audio.

## License

The code is licensed under the [GNU GPL v3](LICENSE), the same license as ToME's.

## Changelog

- v1.1.1 Fixed a possible crash (stack overflow) when creating an Adventurer or Wanderer alongside another addon whose class builds its talent trees the way Adventurer does.
- v1.1.0 Updated for ToME 1.7.6. Uses a load hook instead of copies of the game's adventurer, wilder and Wanderer dialog files. Adventurers and Wanderers keep 1.7.6's Shoot talent and `Wanderer:learntCategory` hook, Summoners no longer get an extra Combat Training tree, and Wanderers can now start with Stone Warden and other locked trees instead of only getting them on level up. Dropped "Fork" from the name.
- v1.0.1 Fixed an issue that was causing the talents screen to come up twice on character creation on all Wanderers and causing the character to get double the trees at creation if you playing as a 3-in-1 Wanderer.
- v1.0.0 Initial release
