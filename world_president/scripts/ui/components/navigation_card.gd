class_name NavigationCard
extends TapCard
## Full-width row card: icon, title, description and a chevron.


func setup(icon_name: String, title_text: String, desc: String = "", badge: String = "", badge_sev: String = "info") -> NavigationCard:
	var h := UiKit.hbox(14)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(h)
	var ic := UiIcon.new(icon_name, UiKit.ACCENT, UiTokens.ICON)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var v := UiKit.vbox(2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	var t := UiKit.label(title_text, UiTokens.BODY, UiKit.TEXT, "semibold")
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = 120
	v.add_child(t)
	if desc != "":
		var d := UiKit.muted(desc, UiTokens.SECONDARY)
		v.add_child(d)
	if badge != "":
		var b := StatusBadge.new()
		b.setup(badge, badge_sev)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
	var ch := UiIcon.new("chevron", UiKit.MUTED, 20)
	ch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ch)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size.y = 64
	return self
