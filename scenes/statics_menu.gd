extends Control

signal back_pressed

@onready var stats_label: Label = %StatsLabel
@onready var buddy_analysis_label: RichTextLabel = %BuddyAnalysisLabel
@onready var back_button: Button = %BackButton
@onready var title: Label = %TitleLabel
@onready var title_buddy: Label = %BuddyTitleLabel


func _ready() -> void:

	SaveGame.load_game()

	back_button.pressed.connect(_on_back_pressed)

	_update_stats()

	_update_analysis()
	
	title.text = tr("buttons.stadistics")
	title_buddy.text = tr("stadistics.buddy")
	back_button.text = tr("buttons.back")

func _update_stats() -> void:
	stats_label.text = (
		tr("stats.best_score") % SaveGame.best_score + "\n\n" +
		tr("stats.best_streak") % SaveGame.best_streak + "\n\n" +
		tr("stats.games_played") % SaveGame.games_played
	)


func _update_analysis() -> void:
	var lines: Array[String] = []

	for key in SaveGame.last_buddy_analysis_keys:
		lines.append(tr(key))

	buddy_analysis_label.text = "\n\n".join(lines)
	
func _on_back_pressed() -> void:
	back_pressed.emit()
