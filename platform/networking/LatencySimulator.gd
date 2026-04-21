extends Node

var min_ping_ms: int = 0
var max_ping_ms: int = 0
var packet_loss_percent: float = 0.0

func set_latency(min_ms: int, max_ms: int) -> void:
	min_ping_ms = min_ms
	max_ping_ms = max_ms

func set_packet_loss(loss_percent: float) -> void:
	packet_loss_percent = clampf(loss_percent, 0.0, 100.0)

func reset() -> void:
	min_ping_ms = 0
	max_ping_ms = 0
	packet_loss_percent = 0.0