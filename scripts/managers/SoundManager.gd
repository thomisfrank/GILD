extends Node

const SHINE_SQUISH_SOUNDS := [
	preload("res://assets/Sounds/ShineSquish1.mp3"),
	preload("res://assets/Sounds/ShineSquish2.mp3"),
	preload("res://assets/Sounds/ShineSquish3.mp3"),
	preload("res://assets/Sounds/ShineSquish4.mp3")
]
const BUTTON_CLICK_SOUND: AudioStream = preload("res://assets/Sounds/buttonclick.wav")
const TYPING_SOUND: AudioStream = preload("res://assets/Sounds/typing.wav")
const NEW_NOTIF_SOUND: AudioStream = preload("res://assets/Sounds/NewNotif.wav")
const NEW_INBOX_SOUND: AudioStream = preload("res://assets/Sounds/NewInbox.wav")
const QUEST_SUCCEEDED_SOUND: AudioStream = preload("res://assets/Sounds/QuestSucceeded.wav")
const QUEST_FAILED_SOUND: AudioStream = preload("res://assets/Sounds/QuestFailed.mp3")
const REPUTATION_SOUND: AudioStream = preload("res://assets/Sounds/Reputation.wav")
const GOLD_PIECES_SOUND: AudioStream = preload("res://assets/Sounds/GoldPieces.wav")
const HIGHLIGHT_MOVE_SOUND: AudioStream = preload("res://assets/Sounds/Highlightmove.wav")

const DEFAULT_SFX_VOLUME_DB := -7.0
const BUTTON_VOLUME_DB := -6.0
const TYPING_VOLUME_DB := -10.0
const NOTIF_VOLUME_DB := -4.0
const QUEST_VOLUME_DB := -4.0
const REPUTATION_VOLUME_DB := -6.0
const GOLD_VOLUME_DB := -6.0
const HIGHLIGHT_VOLUME_DB := -6.0
const TYPING_COOLDOWN_MS := 40
const SFX_PLAYER_COUNT := 6

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index := 0
var _typing_last_time_ms := -1000
var _typing_player: AudioStreamPlayer


func _ready() -> void:
	for i in range(SFX_PLAYER_COUNT):
		var player = AudioStreamPlayer.new()
		player.bus = "Master"
		player.volume_db = DEFAULT_SFX_VOLUME_DB
		add_child(player)
		_sfx_players.append(player)
	_typing_player = AudioStreamPlayer.new()
	_typing_player.bus = "Master"
	_typing_player.volume_db = TYPING_VOLUME_DB
	add_child(_typing_player)


func play_random_squish() -> void:
	if SHINE_SQUISH_SOUNDS.is_empty():
		return
	var index = randi_range(0, SHINE_SQUISH_SOUNDS.size() - 1)
	_play_stream(SHINE_SQUISH_SOUNDS[index], DEFAULT_SFX_VOLUME_DB)

func play_button_click() -> void:
	_play_stream(BUTTON_CLICK_SOUND, BUTTON_VOLUME_DB)

func play_typing() -> void:
	var now = Time.get_ticks_msec()
	if now - _typing_last_time_ms < TYPING_COOLDOWN_MS:
		return
	_typing_last_time_ms = now
	if _typing_player == null:
		_play_stream(TYPING_SOUND, TYPING_VOLUME_DB)
		return
	_typing_player.stream = TYPING_SOUND
	_typing_player.volume_db = TYPING_VOLUME_DB
	_typing_player.play()

func play_new_notification() -> void:
	_play_stream(NEW_NOTIF_SOUND, NOTIF_VOLUME_DB)

func play_new_inbox() -> void:
	_play_stream(NEW_INBOX_SOUND, NOTIF_VOLUME_DB)

func play_quest_success() -> void:
	_play_stream(QUEST_SUCCEEDED_SOUND, QUEST_VOLUME_DB)

func play_quest_failed() -> void:
	_play_stream(QUEST_FAILED_SOUND, QUEST_VOLUME_DB)

func play_reputation() -> void:
	_play_stream(REPUTATION_SOUND, REPUTATION_VOLUME_DB)

func play_gold_pieces() -> void:
	_play_stream(GOLD_PIECES_SOUND, GOLD_VOLUME_DB)

func play_highlight_move() -> void:
	_play_stream(HIGHLIGHT_MOVE_SOUND, HIGHLIGHT_VOLUME_DB)

func _play_stream(stream: AudioStream, volume_db: float) -> void:
	if stream == null or _sfx_players.is_empty():
		return
	var player = _get_available_player()
	player.stream = stream
	player.volume_db = volume_db
	player.play()

func _get_available_player() -> AudioStreamPlayer:
	for offset in range(_sfx_players.size()):
		var index = (_sfx_index + offset) % _sfx_players.size()
		var player = _sfx_players[index]
		if not player.playing:
			_sfx_index = (index + 1) % _sfx_players.size()
			return player
	var fallback = _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	return fallback
