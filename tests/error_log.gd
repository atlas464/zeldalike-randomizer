extends Logger
## Captures engine and script errors while a test is running.
## Warnings are ignored so dummy-audio and leak-at-exit noise stay quiet.

var errors: PackedStringArray = PackedStringArray()
var capturing: bool = false


func start() -> void:
	errors = PackedStringArray()
	capturing = true


func stop() -> PackedStringArray:
	capturing = false
	return errors.duplicate()


func _log_error(
	function: String,
	file: String,
	line: int,
	code: String,
	rationale: String,
	_editor_notify: bool,
	error_type: int,
	_script_backtraces: Array[ScriptBacktrace]
) -> void:
	if not capturing:
		return
	# 1 is ERROR_TYPE_WARNING.
	if error_type == 1:
		return
	var detail := rationale if rationale != "" else code
	errors.append("%s (%s:%d) %s" % [function, file, line, detail])
