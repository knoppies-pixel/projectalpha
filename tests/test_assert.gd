class_name TestAssert
extends RefCounted

## Tiny assertion helper so headless suites can run without an addon.

var failures: PackedStringArray = PackedStringArray()
var checks: int = 0


func is_true(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)


func eq(actual: Variant, expected: Variant, message: String) -> void:
	checks += 1
	if actual != expected:
		failures.append("%s (got %s, expected %s)" % [message, str(actual), str(expected)])


func almost_eq(actual: float, expected: float, message: String, epsilon: float = 0.001) -> void:
	checks += 1
	if absf(actual - expected) > epsilon:
		failures.append("%s (got %s, expected %s)" % [message, str(actual), str(expected)])


func greater(actual: float, threshold: float, message: String) -> void:
	checks += 1
	if not (actual > threshold):
		failures.append("%s (got %s, expected > %s)" % [message, str(actual), str(threshold)])


func less(actual: float, threshold: float, message: String) -> void:
	checks += 1
	if not (actual < threshold):
		failures.append("%s (got %s, expected < %s)" % [message, str(actual), str(threshold)])


func less_eq(actual: float, threshold: float, message: String) -> void:
	checks += 1
	if not (actual <= threshold + 0.0001):
		failures.append("%s (got %s, expected <= %s)" % [message, str(actual), str(threshold)])
