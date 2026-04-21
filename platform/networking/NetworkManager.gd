extends Node

signal connected_to_server()
signal disconnected_from_server()
signal player_connected(player_id: int)
signal player_disconnected(player_id: int)
signal network_error(error: String)

var peer: ENetMultiplayerPeer = null
var is_host: bool = false
var server_address: String = ""
var server_port: int = 0
var max_players: int = 100

enum ConnectionState { DISCONNECTED, CONNECTING, CONNECTED, HOSTING }
var connection_state: ConnectionState = ConnectionState.DISCONNECTED

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func create_client(address: String, port: int) -> bool:
	if connection_state != ConnectionState.DISCONNECTED:
		disconnect_from_server()
	
	server_address = address
	server_port = port
	
	peer = ENetMultiplayerPeer.new()
	var result = peer.create_client(address, port)
	
	if result != OK:
		network_error.emit("Failed to create client: " + str(result))
		return false
	
	multiplayer.multiplayer_peer = peer
	connection_state = ConnectionState.CONNECTING
	
	return true

func create_server(port: int, max_players_count: int = 100) -> bool:
	if connection_state != ConnectionState.DISCONNECTED:
		disconnect_from_server()
	
	server_port = port
	max_players = max_players_count
	
	peer = ENetMultiplayerPeer.new()
	var result = peer.create_server(port, max_players)
	
	if result != OK:
		network_error.emit("Failed to create server: " + str(result))
		return false
	
	multiplayer.multiplayer_peer = peer
	connection_state = ConnectionState.HOSTING
	is_host = true
	
	connected_to_server.emit()
	return true

func disconnect_from_server() -> void:
	if peer:
		peer.close_connection_gracefully()
		peer = null
	
	connection_state = ConnectionState.DISCONNECTED
	is_host = false
	disconnected_from_server.emit()

func get_peer_id() -> int:
	return multiplayer.get_unique_id()

func get_connected_peers() -> Array:
	return multiplayer.get_connected_peers()

func is_network_active() -> bool:
	return connection_state == ConnectionState.CONNECTED or connection_state == ConnectionState.HOSTING

func is_server_running() -> bool:
	return is_host

func _on_peer_connected(id: int) -> void:
	player_connected.emit(id)

func _on_peer_disconnected(id: int) -> void:
	player_disconnected.emit(id)

func _on_connection_failed() -> void:
	connection_state = ConnectionState.DISCONNECTED
	network_error.emit("Connection failed")

func _on_server_disconnected() -> void:
	connection_state = ConnectionState.DISCONNECTED
	disconnected_from_server.emit()