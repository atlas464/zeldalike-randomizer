extends RefCounted
## Tiny assertion helper used by every suite. Failures are collected so one
## bad check does not hide the rest of the file.

var tree: SceneTree
var suite_name: String = ""
var failures: PackedStringArray = PackedStringArray()
var checks: int = 0


func fail(message: String) -> void:
	failures.append(message)
	printerr("    FAIL  %s" % message)


func assert_true(value: bool, message: String = "expected true") -> void:
	checks += 1
	if not value:
		fail(message)


func assert_false(value: bool, message: String = "expected false") -> void:
	checks += 1
	if value:
		fail(message)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	checks += 1
	if actual != expected:
		var prefix := message + ": " if message != "" else ""
		fail("%sgot %s, expected %s" % [prefix, str(actual), str(expected)])


func assert_ne(actual: Variant, expected: Variant, message: String = "") -> void:
	checks += 1
	if actual == expected:
		var prefix := message + ": " if message != "" else ""
		fail("%sboth values were %s" % [prefix, str(actual)])


func assert_not_null(value: Variant, message: String = "expected a value") -> void:
	checks += 1
	if value == null:
		fail(message)
