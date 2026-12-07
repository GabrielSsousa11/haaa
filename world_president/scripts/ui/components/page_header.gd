class_name PageHeader
extends HBoxContainer
## Page title row: optional back button, title (and subtitle) and an actions
## slot on the right (favourite star, help...).

signal back_pressed

var title_label: Label
var subtitle_label: Label
var actions: HBoxContainer
var _back: Button


func setup(title_text: String, subtitle: String = "", show_back: bool = true) -> PageHeader:
	add_theme_constant_override("separation", 8)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_back = UiKit.icon_button("back", Loc.t("common.back"), func() -> void: back_pressed.emit())
	_back.visible = show_back
	add_child(_back)
	var v := UiKit.vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(v)
	title_label = UiKit.label(title_text, UiTokens.PAGE_TITLE, UiKit.TEXT, "bold")
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.custom_minimum_size.x = 120
	v.add_child(title_label)
	subtitle_label = UiKit.label(subtitle, UiTokens.SECONDARY, UiKit.MUTED)
	subtitle_label.visible = subtitle != ""
	v.add_child(subtitle_label)
	actions = UiKit.hbox(4)
	add_child(actions)
	return self


func set_title(title_text: String, subtitle: String = "") -> void:
	title_label.text = title_text
	subtitle_label.text = subtitle
	subtitle_label.visible = subtitle != ""


func set_back_visible(on: bool) -> void:
	_back.visible = on
