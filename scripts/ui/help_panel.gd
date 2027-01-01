class_name HelpPanel
extends PanelContainer

# ==============================================================================
# HELP PANEL (main menu)
# ==============================================================================
# Modal guide opened from the main menu. The static section labels carry a
# `locale_key`, so `GameSettings.localize_tree()` localizes and refreshes them
# on every language switch. Back or Esc closes the panel and emits `closed`, so
# the menu can restore the focus to the Help button.

## Emitted when the panel closes itself (Back button or Esc).
signal closed

@onready var _back_button: Button = $Margin/Content/Back


func _ready() -> void:
	_back_button.pressed.connect(_on_back)
	GameSettings.get_instance().localize_tree(self)
	hide()


func open() -> void:
	show()
	_back_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		_on_back()
		get_viewport().set_input_as_handled()


func _on_back() -> void:
	Sfx.play("ui_back")
	hide()
	closed.emit()
