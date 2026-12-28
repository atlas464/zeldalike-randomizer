extends SceneTree
## Headless test runner. Extends SceneTree so changing rooms does not free
## the runner. Gameplay helpers are loaded after autoloads exist, because
## --script compiles the entry script before Game is registered.
##
##   godot --headless --path . --script res://tests/run_tests.gd

const TEST_DIR := "res://tests"
const ErrorLogScript := preload("res://tests/error_log.gd")

var _error_log: Logger
var _helpers: GDScript
var _started: bool = false


func _initialize() -> void:
	_error_log = ErrorLogScript.new()
	OS.add_logger(_error_log)
	call_deferred("_run_all")


func _run_all() -> void:
	if _started:
		return
	_started = true
	print("zeldalike headless tests")
	print("Godot %s" % Engine.get_version_info().string)
	_helpers = load("res://tests/helpers.gd") as GDScript
	if _helpers == null:
		printerr("Could not load res://tests/helpers.gd")
		quit(1)
		return
	var suites := _discover_suites()
	if suites.is_empty():
		printerr("No test suites found in %s" % TEST_DIR)
		quit(1)
		return

	var total_checks := 0
	var total_failures := 0
	var total_tests := 0
	for path in suites:
		var script := load(path) as GDScript
		if script == null:
			printerr("Could not load %s" % path)
			total_failures += 1
			continue
		var suite: RefCounted = script.new()
		suite.set("tree", self)
		suite.set("suite_name", path.get_file())
		print("")
		print(path.get_file())
		var methods := _test_methods(suite)
		if methods.is_empty():
			printerr("  (no test_* methods)")
			total_failures += 1
			continue
		for method in methods:
			total_tests += 1
			_helpers.reset_run()
			suite.set("failures", PackedStringArray())
			suite.set("checks", 0)
			_error_log.call("start")
			await Callable(suite, method).call()
			_helpers.dismiss_overlay()
			var captured: PackedStringArray = _error_log.call("stop")
			var failures: PackedStringArray = suite.get("failures")
			var checks: int = int(suite.get("checks"))
			for err in captured:
				failures.append("engine error: %s" % err)
			total_checks += checks
			if failures.is_empty():
				print("  PASS  %s" % method)
			else:
				total_failures += failures.size()
				print("  FAIL  %s" % method)
				for failure in failures:
					printerr("    %s" % failure)

	print("")
	print("%d tests, %d checks, %d failures" % [total_tests, total_checks, total_failures])
	quit(0 if total_failures == 0 else 1)


func _discover_suites() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var dir := DirAccess.open(TEST_DIR)
	if dir == null:
		return found
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not dir.current_is_dir() and name.begins_with("test_") and name.ends_with(".gd"):
			found.append("%s/%s" % [TEST_DIR, name])
		name = dir.get_next()
	dir.list_dir_end()
	found.sort()
	return found


func _test_methods(suite: Object) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for info in suite.get_method_list():
		var method := String(info.name)
		if method.begins_with("test_"):
			names.append(method)
	names.sort()
	return names
