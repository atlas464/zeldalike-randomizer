class_name DebugFlags
extends RefCounted
## Whether debug tools may run. Debug builds are on by default. Release
## exports stay off unless `--debug-tools` or `ZELDALIKE_DEBUG=1` is set.
## Tests can force the flag with set_override().

## Command-line user arg that turns the tools on in a release export.
const FLAG_ARG := "--debug-tools"
## Environment variable that turns the tools on when set to 1, true, or yes.
const FLAG_ENV := "ZELDALIKE_DEBUG"

## null = decide from the build and flag; true/false forces the result.
static var _override: Variant = null


## True when the debug menu, warps, grants, and cheats may run.
static func enabled() -> bool:
	if _override != null:
		return bool(_override)
	if OS.get_cmdline_user_args().has(FLAG_ARG):
		return true
	var env := OS.get_environment(FLAG_ENV).strip_edges().to_lower()
	if env == "1" or env == "true" or env == "yes":
		return true
	return OS.is_debug_build()


## Force the flag on or off. Pass null to restore the normal rule.
static func set_override(value: Variant) -> void:
	_override = value


static func clear_override() -> void:
	_override = null
