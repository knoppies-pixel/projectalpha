extends SceneTree

## Headless entry point:
## godot --headless --path . --script res://tests/run_tests.gd


func _init() -> void:
	var t := TestAssert.new()
	TestShipStatsCalculator.run(t)
	TestFlightMath.run(t)
	TestLookMath.run(t)
	TestAsteroidPlacement.run(t)

	print("Project Alpha headless tests: %d checks" % t.checks)
	if t.failures.is_empty():
		print("PASS")
		quit(0)
		return

	print("FAIL (%d)" % t.failures.size())
	for failure in t.failures:
		print(" - %s" % failure)
	quit(1)
