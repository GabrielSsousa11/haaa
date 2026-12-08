class_name AtomicFile
extends RefCounted
## Text files written to a temporary file and renamed into place, so that an
## interrupted write (app killed, battery) never leaves a half-written file.


static func write_text(path: String, text: String) -> Error:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(text)
	var err := f.get_error()
	f.close()
	if err != OK:
		DirAccess.remove_absolute(tmp)
		return err
	return DirAccess.rename_absolute(tmp, path)
