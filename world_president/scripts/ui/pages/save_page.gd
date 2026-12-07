class_name SavePage
extends ShellPage
## Saving and loading inside the match (same slots as before).

signal loaded


func build() -> void:
	route = "save"
	var list := SaveList.new().setup("both")
	list.loaded.connect(func() -> void: loaded.emit())
	body.add_child(list)
