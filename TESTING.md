# Testing

How this addon is tested and why. The approach comes from the [Gnomes addon](https://github.com/Werekracken/tome-gnomes/blob/main/TESTING.md), which also explains how to use it in other Tales of Maj'Eyal (ToME) addons.

## Intent

The most coverage and impact from a small number of tests. Cover what the addon is for first, then what could spoil a game. Skip rare cases with little effect, and anything another test already covers.

- **Test behavior:** any race can pick Stone Warden, Adventurers and Wanderers get trees from every class, and random bosses still don't get the classes they shouldn't.
- **Don't test data:** which trees a class has is up to ToME.
- **Leave to playtesting:** the character creation screens themselves, balance, and how well unusual trees work.

## Running the checks

Run them before committing **and after every ToME update**.

| Check | What it catches | Windows | Linux | CI (Linux) |
|---|---|---|---|---|
| Luacheck | Typos in names, unused code | Yes | Yes | Yes |
| Unit tests | Bugs in the addon's own logic | Yes | Yes | Yes |
| Integration tests | ToME changing something the addon relies on | Yes, needs ToME | No | No |

### Windows

Install LuaJIT with `winget install DEVCOM.LuaJIT`, and put [`luacheck.exe`](https://github.com/lunarmodules/luacheck/releases) in a folder on your PATH. Then this runs everything:

```powershell
powershell -ExecutionPolicy Bypass -File ./Tools/Check.ps1
```

The integration tests look for ToME in the default Steam folder. If yours is elsewhere, set `TOME_DIR` to the folder that contains `t-engine.exe`. If ToME isn't found, they fail: a check that quietly didn't run looks the same as one that passed. Without the game, add `-SkipIntegration` to run everything else. No DLCs are needed.

### Linux

Install LuaJIT and Luacheck, for example from your distribution's packages or LuaRocks. Then, from the repo's root folder:

```bash
luacheck .
luajit tests/run.lua unit
```

The integration tests are Windows only: `tests/support/gamecode.lua` uses Windows paths and Windows' own `tar`.

## Approach

**Load the real addon files.** `tests/support/engine.lua` reads `init.lua`, runs `hooks/load.lua` and then its `ToME:load` hook. Using a global or module with no stub is an error, not a silent `nil`.

**Run the same scenarios twice.** The danger with stubs is that ToME changes, they don't, and the tests keep passing. So the scenarios in `tests/cases/class_behavior.lua` are written once and run on two worlds from `tests/support/worlds.lua`:

- `simple` (unit): a short imitation of ToME's class list, Adventurer and Wanderer.
- `real` (integration): ToME's own class list code, Wilder and Adventurer classes, and Wanderer dialog. The dialog's widgets, the character, and the limits set by the chosen world and race are still stubs.

If the imitation goes stale, the two disagree. `tests/cases/game_assumptions.lua` (integration) checks the rest: that ToME defines its classes before the addon's hook runs, and that random bosses still skip classes flagged `not_on_random_boss`.

**Read the game's files, don't start the game.** ToME's archives are zip files. `tests/support/gamecode.lua` reads single files from them with Windows' own `tar`. No game code is copied into this repo.

**Fail quickly, and say what broke.** Checks on ToME's text use `gamecode.assertHas`, which names the missing code. LuaUnit's own text checks, such as `assertStrContains`, put the whole text in the message and can take minutes to report it.

The tests use LuaJIT because ToME does, and [LuaUnit](https://github.com/bluebird75/luaunit) because it is one Lua file, kept in `tests/vendor`. `tests/`, `Tools/` and this file stay out of the released addon: ToME needs only `init.lua` and `hooks`.

## Adding a test

1. Add a scenario to `tests/cases/class_behavior.lua`, and it runs in both suites. For something ToME's files must contain, add to `tests/cases/game_assumptions.lua`, using `gamecode.assertHas`.
2. If it needs a new stub, keep it to a few lines, and use ToME's real function in `real` where practical.
3. **Break the addon on purpose and check that the test fails.** For a bug fix, check that it fails without the fix.

If an integration test fails after a ToME update, a `game_assumptions` failure names what changed. A `class_behavior` failure that the unit suite doesn't have means ToME's code no longer behaves like the imitation, or now uses something the tests don't stub. Fix the addon and its stub together, then playtest that feature.
