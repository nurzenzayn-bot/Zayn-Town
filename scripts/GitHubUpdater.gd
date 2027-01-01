extends Node
class_name GitHubUpdater

## In-app updater untuk Zayn Town berbasis commit terbaru dari GitHub.
## Mengecek endpoint commits API GitHub, mengunduh arsip ZIP commit terbaru,
## mengekstraknya ke user://updates/latest/, dan mendukung muat ulang kota secara langsung.

signal check_started()
signal check_completed(has_update: bool, info: Dictionary)
signal check_failed(error_message: String)
signal download_started()
signal download_progress(downloaded_bytes: int, total_bytes: int)
signal download_completed(zip_path: String, extract_dir: String, info: Dictionary)
signal download_failed(error_message: String)
signal status_changed(message: String)

const DEFAULT_OWNER: String = "nurzenzayn-bot"
const DEFAULT_REPO: String = "Zayn-Town"
const DEFAULT_BRANCH: String = "main"
const USER_AGENT: String = "ZaynTown-Godot4-Updater/1.0"
const VERSION_FILE: String = "res://version.json"
const STATE_FILE: String = "user://update_state.cfg"
const UPDATES_DIR: String = "user://updates"
const EXTRACTED_DIR: String = "user://updates/latest"

enum RequestMode { NONE, CHECK_COMMIT, DOWNLOAD_ZIP }

@export var github_owner: String = DEFAULT_OWNER
@export var github_repo: String = DEFAULT_REPO
@export var github_branch: String = DEFAULT_BRANCH
@export var auto_check_on_start: bool = true

var _http: HTTPRequest = null
var _mode: RequestMode = RequestMode.NONE
var _silent_check: bool = false
var _last_commit_info: Dictionary = {}
var _current_zip_path: String = ""
var _last_reported_bytes: int = -1
var _app_version: String = "1.0.0"

func _ready() -> void:
	_load_version_metadata()
	_http = HTTPRequest.new()
	_http.name = "GitHubHTTPRequest"
	_http.max_redirects = 8
	_http.timeout = 30.0
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)

	if auto_check_on_start:
		call_deferred("check_for_updates", true)

func _load_version_metadata() -> void:
	if not FileAccess.file_exists(VERSION_FILE):
		return
	var file := FileAccess.open(VERSION_FILE, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var meta: Dictionary = parsed as Dictionary
	_app_version = str(meta.get("version", _app_version))
	var repo_slug: String = str(meta.get("repository", ""))
	if repo_slug.contains("/"):
		var parts: PackedStringArray = repo_slug.split("/")
		if parts.size() >= 2 and not parts[0].is_empty() and not parts[1].is_empty():
			github_owner = parts[0]
			github_repo = parts[1]
	var branch_name: String = str(meta.get("branch", ""))
	if not branch_name.is_empty():
		github_branch = branch_name

func _process(_delta: float) -> void:
	if _mode == RequestMode.DOWNLOAD_ZIP and _http != null:
		var downloaded: int = _http.get_downloaded_bytes()
		if downloaded != _last_reported_bytes:
			_last_reported_bytes = downloaded
			var total: int = _http.get_body_size()
			download_progress.emit(downloaded, total)

func get_app_version() -> String:
	return _app_version

func get_repo_slug() -> String:
	return "%s/%s" % [github_owner, github_repo]

func get_commit_api_url() -> String:
	return "https://api.github.com/repos/%s/%s/commits/%s" % [github_owner, github_repo, github_branch]

func get_archive_zip_url() -> String:
	return "https://github.com/%s/%s/archive/refs/heads/%s.zip" % [github_owner, github_repo, github_branch]

func get_repo_web_url() -> String:
	return "https://github.com/%s/%s" % [github_owner, github_repo]

func get_last_commit_info() -> Dictionary:
	return _last_commit_info

func is_busy() -> bool:
	return _mode != RequestMode.NONE

func get_local_commit_sha() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(STATE_FILE) == OK:
		return str(cfg.get_value("update", "commit_sha", ""))
	return ""

func get_local_commit_message() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(STATE_FILE) == OK:
		return str(cfg.get_value("update", "commit_message", ""))
	return ""

func get_local_updated_at() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(STATE_FILE) == OK:
		return str(cfg.get_value("update", "updated_at", ""))
	return ""

func get_short_sha(sha: String) -> String:
	if sha.length() <= 7:
		return sha
	return sha.substr(0, 7)

func get_updates_folder_path() -> String:
	return ProjectSettings.globalize_path(UPDATES_DIR)

func get_extracted_dir_path() -> String:
	return ProjectSettings.globalize_path(EXTRACTED_DIR)

func get_extracted_file_path(relative_path: String) -> String:
	var cleaned: String = relative_path.lstrip("/")
	var candidate: String = EXTRACTED_DIR.path_join(cleaned)
	if FileAccess.file_exists(candidate):
		return candidate
	return ""

func check_for_updates(silent: bool = false) -> void:
	if is_busy():
		return
	_silent_check = silent
	_mode = RequestMode.CHECK_COMMIT
	_http.download_file = ""

	var headers := PackedStringArray([
		"User-Agent: " + USER_AGENT,
		"Accept: application/vnd.github+json"
	])

	check_started.emit()
	status_changed.emit("Mengecek commit terbaru di GitHub...")

	var err: Error = _http.request(get_commit_api_url(), headers, HTTPClient.METHOD_GET)
	if err != OK:
		_mode = RequestMode.NONE
		var msg: String = "Gagal memulai pengecekan update (kode: %d)." % err
		status_changed.emit(msg)
		if not _silent_check:
			check_failed.emit(msg)

func download_latest_commit() -> void:
	if is_busy():
		return
	var abs_updates_dir: String = get_updates_folder_path()
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(abs_updates_dir)
	if mk_err != OK and mk_err != ERR_ALREADY_EXISTS:
		var err_msg: String = "Gagal membuat folder update (kode: %d)." % mk_err
		status_changed.emit(err_msg)
		download_failed.emit(err_msg)
		return

	var sha: String = str(_last_commit_info.get("sha", "latest"))
	var short_sha: String = get_short_sha(sha)
	_current_zip_path = UPDATES_DIR.path_join("zayn-town-%s.zip" % short_sha)
	_last_reported_bytes = -1
	_mode = RequestMode.DOWNLOAD_ZIP
	_http.download_file = _current_zip_path

	var headers := PackedStringArray([
		"User-Agent: " + USER_AGENT,
		"Accept: application/zip"
	])

	download_started.emit()
	status_changed.emit("Mengunduh commit %s dari GitHub..." % short_sha)

	var err: Error = _http.request(get_archive_zip_url(), headers, HTTPClient.METHOD_GET)
	if err != OK:
		_mode = RequestMode.NONE
		_http.download_file = ""
		var msg: String = "Gagal memulai unduhan (kode: %d)." % err
		status_changed.emit(msg)
		download_failed.emit(msg)

func cancel_download() -> void:
	if _http != null and _mode != RequestMode.NONE:
		_http.cancel_request()
		_http.download_file = ""
		_mode = RequestMode.NONE
		status_changed.emit("Proses update dibatalkan.")

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var finished_mode: RequestMode = _mode
	_mode = RequestMode.NONE
	_http.download_file = ""

	if finished_mode == RequestMode.CHECK_COMMIT:
		_handle_check_response(result, response_code, body)
	elif finished_mode == RequestMode.DOWNLOAD_ZIP:
		_handle_download_response(result, response_code)

func _handle_check_response(result: int, response_code: int, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		var net_msg: String = "Tidak dapat terhubung ke GitHub (result: %d)." % result
		status_changed.emit(net_msg)
		if not _silent_check:
			check_failed.emit(net_msg)
		return

	if response_code != 200:
		var http_msg: String = "GitHub API mengembalikan status HTTP %d." % response_code
		if response_code == 403:
			http_msg = "Batas request GitHub API tercapai (HTTP 403). Coba lagi nanti."
		elif response_code == 404:
			http_msg = "Repo atau branch '%s' tidak ditemukan (HTTP 404)." % github_branch
		status_changed.emit(http_msg)
		if not _silent_check:
			check_failed.emit(http_msg)
		return

	var json_text: String = body.get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(json_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		var parse_msg: String = "Respons GitHub API tidak valid."
		status_changed.emit(parse_msg)
		if not _silent_check:
			check_failed.emit(parse_msg)
		return

	var payload: Dictionary = parsed as Dictionary
	var sha: String = str(payload.get("sha", ""))
	if sha.is_empty():
		var empty_msg: String = "SHA commit tidak ditemukan di respons GitHub."
		status_changed.emit(empty_msg)
		if not _silent_check:
			check_failed.emit(empty_msg)
		return

	var commit_dict: Dictionary = {}
	if typeof(payload.get("commit", null)) == TYPE_DICTIONARY:
		commit_dict = payload.get("commit") as Dictionary

	var author_dict: Dictionary = {}
	if typeof(commit_dict.get("author", null)) == TYPE_DICTIONARY:
		author_dict = commit_dict.get("author") as Dictionary

	var full_message: String = str(commit_dict.get("message", "Update tanpa pesan")).strip_edges()
	var first_line: String = full_message.split("\n")[0] if not full_message.is_empty() else "Update tanpa pesan"
	var commit_date: String = str(author_dict.get("date", ""))
	var author_name: String = str(author_dict.get("name", github_owner))
	var html_url: String = str(payload.get("html_url", get_repo_web_url()))

	var local_sha: String = get_local_commit_sha()
	var has_update: bool = local_sha.is_empty() or (local_sha != sha)

	_last_commit_info = {
		"sha": sha,
		"short_sha": get_short_sha(sha),
		"local_sha": local_sha,
		"local_short_sha": get_short_sha(local_sha),
		"message": first_line,
		"full_message": full_message,
		"author": author_name,
		"date": commit_date,
		"html_url": html_url,
		"zip_url": get_archive_zip_url(),
		"has_update": has_update
	}

	if has_update:
		if local_sha.is_empty():
			status_changed.emit("Commit terbaru ditemukan: %s" % get_short_sha(sha))
		else:
			status_changed.emit("Update baru tersedia: %s" % get_short_sha(sha))
	else:
		status_changed.emit("Sudah versi terbaru (%s)." % get_short_sha(sha))

	check_completed.emit(has_update, _last_commit_info)

func _handle_download_response(result: int, response_code: int) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		var msg: String = "Unduhan gagal (result: %d, HTTP: %d)." % [result, response_code]
		status_changed.emit(msg)
		download_failed.emit(msg)
		return

	if not FileAccess.file_exists(_current_zip_path):
		var missing_msg: String = "File ZIP hasil unduhan tidak ditemukan."
		status_changed.emit(missing_msg)
		download_failed.emit(missing_msg)
		return

	status_changed.emit("Mengekstrak paket update...")
	var abs_extract_dir: String = get_extracted_dir_path()
	_clear_directory(abs_extract_dir)
	var extracted_count: int = _extract_zip(_current_zip_path, abs_extract_dir)
	if extracted_count <= 0:
		var extract_err: String = "Gagal mengekstrak file ZIP update."
		status_changed.emit(extract_err)
		download_failed.emit(extract_err)
		return

	_save_local_state(_last_commit_info)
	_last_commit_info["local_sha"] = str(_last_commit_info.get("sha", ""))
	_last_commit_info["local_short_sha"] = str(_last_commit_info.get("short_sha", ""))
	_last_commit_info["has_update"] = false
	_last_commit_info["extracted_files"] = extracted_count

	status_changed.emit("Update %s siap (%d file diekstrak)." % [str(_last_commit_info.get("short_sha", "")), extracted_count])
	download_completed.emit(_current_zip_path, EXTRACTED_DIR, _last_commit_info)

func _save_local_state(info: Dictionary) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("update", "commit_sha", str(info.get("sha", "")))
	cfg.set_value("update", "commit_message", str(info.get("message", "")))
	cfg.set_value("update", "commit_date", str(info.get("date", "")))
	cfg.set_value("update", "updated_at", Time.get_datetime_string_from_system(true))
	cfg.set_value("update", "zip_path", _current_zip_path)
	cfg.save(STATE_FILE)

func _extract_zip(zip_path: String, dest_dir: String) -> int:
	var reader := ZIPReader.new()
	var open_err: Error = reader.open(zip_path)
	if open_err != OK:
		return -1

	DirAccess.make_dir_recursive_absolute(dest_dir)
	var entries: PackedStringArray = reader.get_files()
	var count: int = 0

	for entry in entries:
		if entry.ends_with("/"):
			continue
		var rel_path: String = entry
		var slash_idx: int = entry.find("/")
		if slash_idx != -1:
			rel_path = entry.substr(slash_idx + 1)
		if rel_path.is_empty():
			continue
		# Cegah path traversal
		if rel_path.contains("..") or rel_path.begins_with("/") or rel_path.contains(":"):
			continue

		var target_path: String = dest_dir.path_join(rel_path)
		var parent_dir: String = target_path.get_base_dir()
		DirAccess.make_dir_recursive_absolute(parent_dir)

		var bytes: PackedByteArray = reader.read_file(entry)
		var out_file := FileAccess.open(target_path, FileAccess.WRITE)
		if out_file != null:
			out_file.store_buffer(bytes)
			out_file.close()
			count += 1

	reader.close()
	return count

func _clear_directory(abs_dir: String) -> void:
	var dir := DirAccess.open(abs_dir)
	if dir == null:
		return
	dir.list_dir_begin()
	var item: String = dir.get_next()
	while not item.is_empty():
		if item != "." and item != "..":
			var full_path: String = abs_dir.path_join(item)
			if dir.current_is_dir():
				_clear_directory(full_path)
				DirAccess.remove_absolute(full_path)
			else:
				DirAccess.remove_absolute(full_path)
		item = dir.get_next()
	dir.list_dir_end()

func can_apply_to_project() -> bool:
	return OS.has_feature("editor")

func apply_to_project() -> int:
	if not can_apply_to_project():
		return -1
	var src_root: String = get_extracted_dir_path()
	var dst_root: String = ProjectSettings.globalize_path("res://")
	if not DirAccess.dir_exists_absolute(src_root):
		return -1
	return _copy_directory_recursive(src_root, dst_root)

func _copy_directory_recursive(src_dir: String, dst_dir: String) -> int:
	var dir := DirAccess.open(src_dir)
	if dir == null:
		return 0
	DirAccess.make_dir_recursive_absolute(dst_dir)
	var copied: int = 0
	dir.list_dir_begin()
	var item: String = dir.get_next()
	while not item.is_empty():
		if item != "." and item != ".." and item != ".git" and item != ".godot":
			var src_path: String = src_dir.path_join(item)
			var dst_path: String = dst_dir.path_join(item)
			if dir.current_is_dir():
				copied += _copy_directory_recursive(src_path, dst_path)
			else:
				if DirAccess.copy_absolute(src_path, dst_path) == OK:
					copied += 1
		item = dir.get_next()
	dir.list_dir_end()
	return copied

func open_updates_folder() -> void:
	var abs_path: String = get_updates_folder_path()
	DirAccess.make_dir_recursive_absolute(abs_path)
	OS.shell_open(abs_path)

func open_github_commit_url() -> void:
	var url: String = str(_last_commit_info.get("html_url", get_repo_web_url()))
	if url.begins_with("https://") or url.begins_with("http://"):
		OS.shell_open(url)
