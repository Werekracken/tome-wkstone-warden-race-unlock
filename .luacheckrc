-- ToME runs addons on LuaJIT (Lua 5.1).
std = "luajit"
codes = true
max_line_length = false

exclude_files = {
  ".luarocks",
  ".install",
  "tests/vendor",
}

-- init.lua declares the addon by setting these globals; any other global there
-- (for example a typo such as `hook = true`) is reported.
files["init.lua"] = {
  globals = {
    "long_name", "short_name", "for_module", "version", "addon_version",
    "weight", "author", "tags", "homepage", "description",
    "overload", "superload", "hooks", "data",
  },
}
