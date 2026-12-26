extends SceneTree

## Headless entry point:
## godot --headless --path . --script res://tests/run_tests.gd


func _initialize() -> void:
	var t := TestAssert.new()
	TestShipStatsCalculator.run(t)
	TestFlightMath.run(t)
	TestTurnMath.run(t)
	TestClassHandling.run(t)
	TestAsteroidPlacement.run(t)
	await TestSpaceFlightScene.run(t, self)

	print("Project Alpha headless tests: %d checks" % t.checks)
	if t.failures.is_empty():
		print("PASS")
		quit(0)
		return

	print("FAIL (%d)" % t.failures.size())
	for failure in t.failures:
		print(" - %s" % failure)
	quit(1)
