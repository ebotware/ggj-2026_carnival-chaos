extends CanvasLayer
class_name UIScene

@export var btn:Button

var pauseButton:Button
var pauseOverlay:Panel
var countLabel:Label
var countPanel:Panel

var silenceTextureRect:TextureRect

signal next_action_pressed();
signal game_paused();

var col_blue:Color = Color.from_string("09637E", Color.BLUE)
var col_truth:Color = Color.from_string("66cf84", Color.LIME_GREEN)
var col_lie:Color = Color.from_string("cf6565", Color.ORANGE_RED)

func setTimerVisible(visibile:bool):
	countPanel.visible = visibile
	pauseButton.visible = visibile

func setTimer(seconds:int):
	var s:int = seconds%60
	var secString = ""
	if s<10:
		secString = "0"+str(s)
	else: secString = str(s)
	countLabel.text = str(int(seconds/60))+":"+ secString

func setMessageText(text:String):
	btn.text = text;

func setMessage(text:String, messageType:int):
	var style := StyleBoxFlat.new()
	style.bg_color = col_blue
	silenceTextureRect.visible = false
	if(messageType==0):
		style.bg_color = col_truth;
	if(messageType==1):
		silenceTextureRect.visible = true
		style.bg_color = col_lie;
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_stylebox_override("hover", style)

	setMessageText(text)
	
func on_game_paused():
	game_paused.emit()
func set_in_pause(paused:bool):
	pauseOverlay.visible = paused
	if paused: pauseButton.text = "Continua"
	else: pauseButton.text = "Pausa"
func button_pressed():
	next_action_pressed.emit()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	btn.pressed.connect(button_pressed)
	countLabel = $TimerPanel/Label
	countPanel = $TimerPanel
	pauseButton = $HBoxContainer/Button
	pauseButton.pressed.connect(on_game_paused)
	pauseOverlay = $PauseOverlay
	silenceTextureRect = $MessagePanel/Button/SilenceTextureRect
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
