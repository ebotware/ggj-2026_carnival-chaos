extends Node2D

@export var uiscene:UIScene
@export var sScene:StreetScene
@export var audio:AudioStreamPlayer

var stopwatchEnabled:bool = false;
var stopwatchTime:float = 0.0;
# Strada 	0
# Arancio 	1
# Blu 		2

# 0       1        2
#    6 7     10 11
#    8 9     12 13
# 3       4        5
var numberOfPawns = 0
var gameStarted = false
var gameEnded = false
class Prank:
	var File: String
	var Truth: String
	var Lie: String
	func _init(f: String, tr: String, lie:String):
		File = f
		Truth = tr
		Lie = lie
var pranks = []
func _init_pranks():
	var prank1 = Prank.new("Ruota.mp3","Ruotare il carro", "Non ruotarlo")
	var prank2 = Prank.new("Dx.mp3","Spostare il carro a destra", "Non spostarlo")
	var prank3 = Prank.new("Sx.mp3","Spostare il carro a sinistra", "Non spostarlo")
	var prank4 = Prank.new("CiotolaVerdeXCiotolaArancio.mp3",
		"Invertire la ciotola verde con quella arancio", 
		"Ma vah, non farlo")
	var prank5 = Prank.new("CiotolaRossaXCiotolaArancio.mp3",
		"invertire la ciotola rossa con quella arancio", 
		"Invece non farlo!")
	var prank6 = Prank.new("CiotolaRosaXCiotolaVerde.mp3",
		"invertire la ciotola rosa con quella verde", 
		"Invece non farlo!")
	pranks = [prank1, prank2, prank3, prank4,prank5,prank6]
	
var selectedPositions := {
}
var rng = RandomNumberGenerator.new()
func _get_color():
	var next = rng.randi_range(0, 5)
	return next
func _get_next_position():
	numberOfPawns = numberOfPawns + 1
	print("#pawns: "+str(numberOfPawns))
	var next = rng.randi_range(0, 13)
	while(selectedPositions.has(next)):
		next = (next + 1) % 14
	selectedPositions.set(next, true)
	return next
func _display_message(message:String, type:int):
	uiscene.setMessage(message, type)
func _display_pawn(pawnPosition, pawnColor):
	sScene.display_pawn(pawnPosition,pawnColor)
func _play_audio(pawnPosition,pawnColor):
	
	audio.stream = load("res://audio/"+pawnColor + "-" + str(pawnPosition) + ".mp3")
	audio.play()
	pass;

func _end():
	if gameEnded: return
	audio.stream = load("res://audio/party-horn.mp3")
	audio.play()
	uiscene.setMessage("FINE!", -1)
	gameEnded = true

func _start_stopwatch(start:bool):
	stopwatchEnabled =start;
	stopwatchTime = 0.0
	
func _start_next_action():
	
	if (numberOfPawns>=14): 
		_end()
		stopwatchEnabled = false
		return;
	if gameStarted == false:
		gameStarted = true
		_start_stopwatch(true)
		uiscene.setTimerVisible(true)
	var action = rng.randi_range(1, 5)
	if action<3:
		_do_prank()
	else: _do_pawn_pos()
func _do_prank():
	var nextPrank = rng.randi_range(0, pranks.size()-1)
	var p = pranks[nextPrank]
	var doublePrank = rng.randi_range(0, 1)
	
	var text = p.Truth;
	if doublePrank:
		text = p.Lie
		_display_message(text, 1)
	else: 
		_display_message(text, 0)
	
	audio.stream = load("res://audio/"+p.File)
	audio.play()

func _get_pawn_color_from_i(i:int):
	var color = ""
	match i:
		0: color= "Verde"
		1: color= "Rosso"
		2: color= "Arancio"
		3: color = "Rosa"
		4: color = "Blu"
		5: color = "Marrone" 
	return color
func _get_pawn_position_from_i(i:int):
	var position = "blu"
	if i<6:
		position = "strada"
	elif 5<i && i<10:
		position = "giallo"
	return position
func _do_pawn_pos():
	var nextPosition = _get_next_position()
	var nextColor = _get_color()
	print("Next pos"+str(nextPosition)+ " next color: "+ str(nextColor))
	
	var color:String = _get_pawn_color_from_i(nextColor)
	var position = _get_pawn_position_from_i(nextPosition)
	
	_display_message("Mettere un "+ color +" -> " + position,-1)
	_display_pawn(nextPosition,nextColor)
	
	var audioPrank = rng.randi_range(0, 2)
	if audioPrank<=1:
		_play_audio(position,color)
	else: 
		nextPosition = rng.randi_range(0, 13)
		_play_audio(_get_pawn_position_from_i(nextPosition),color)
	
func toggle_game_pause():
	if gameStarted==false: return
	if stopwatchEnabled==false: 
		stopwatchEnabled = true
		uiscene.set_in_pause(false)
	else: 
		stopwatchEnabled = false
		uiscene.set_in_pause(true)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	stopwatchEnabled = false
	_init_pranks()
	uiscene.game_paused.connect(toggle_game_pause)
	uiscene.next_action_pressed.connect(_start_next_action)

func _process(delta: float) -> void:
	if stopwatchEnabled==true:
		stopwatchTime = stopwatchTime + delta
		uiscene.setTimer(stopwatchTime)
