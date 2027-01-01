extends Node
class_name GitHubUpdater

## In-app updater untuk Zayn Town berbasis GitHub Releases (`latest`).
## Mengecek rilis terbaru yang sudah selesai dibangun oleh GitHub Actions,
## lalu mengunduh installer asli sesuai platform:
## - Android : ZaynTown-release.apk
## - Windows : ZaynTown-Windows.zip
## - Linux   : ZaynTown-Linux.zip
## (Fallback ke arsip source ZIP jika asset rilis belum tersedia.)

signal check_started()
signal check_completed(has_update: bool, info: Dictionary)
signal check_failed(error_message: String)
signal download_started()
signal download_progress(downloaded_bytes: int, total_bytes: int)
signal download_completed(file_path: String, extract_dir: String, info: Dictionary)
signal download_failed(error_message: String)
signal status_changed(message: String)

const DEFAULT_OWNER: String = "nurzenzayn-bot"
const DEFAULT_REPO: String = "Zayn-Town"
const DEFAULT_BRANCH: String = "main"
const USER_AGENT: String = "ZaynTown-Godot4-Updater/2.0"
const VERSION_FILE: String = "res://version.json"
const STATE_FILE: String = "user://update_state.cfg"
const UPDATES_DIR: String = "user://updates"

enum RequestMode { NONE, CHECK_RELEASE, DOWNLOAD_ASSET }

@export var github_owner: String = DEFAULT_OWNER
@export var github_repo: String = DEFAULT_REPO
@export var github_branch: String = DEFAULT_BRANCH
@export var auto_check_on_start: bool = true

var _http: HTTPRequest = null
var _mode: RequestMode = RequestMode.NONE
var _silent_check: bool = false
var _last_release_info: Dictionary = {}
var _current_download_path: String = ""
var _last_reported_bytes: int = -1
var _app_version: String = "1.0.0"

func _ready() -> void:
	_load_version_metadata()
	_http = HTTPRequest.new()
	_http.name = "GitHubHTTPRequest"
	_http.max_redirects = 10
	_http.timeout = 60.0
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
	if _mode == RequestMode.DOWNLOAD_ASSET and _http != null:
		var downloaded: int = _http.get_downloaded_bytes()
		if downloaded != _last_reported_bytes:
			_last_reported_bytes = downloaded
			var total: int = _http.get_body_size()
			if total <= 0:
				total = int(_last_release_info.get("asset_size", 0))
			download_progress.emit(downloaded, total)

func get_app_version() -> String:
	return _app_version

func get_repo_slug() -> String:
	return "%s/%s" % [github_owner, github_repo]

func get_release_api_url() -> String:
	return "https://api.github.com/repos/%s/%s/releases/latest" % [github_owner, github_repo]

func get_releases_web_url() -> String:
	return "https://github.com/%s/%s/releases/latest" % [github_owner, github_repo]

func get_last_commit_info() -> Dictionary:
	return _last_release_info

func get_last_download_path() -> String:
	return _current_download_path

func get_last_download_url() -> String:
	return str(_last_release_info.get("download_url", get_releases_web_url()))

func is_busy() -> bool:
	return _mode != RequestMode.NONE

func get_local_release_id() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(STATE_FILE) == OK:
		return str(cfg.get_value("update", "release_id", ""))
	return ""

func get_local_release_name() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(STATE_FILE) == OK:
		return str(cfg.get_value("update", "release_name", ""))
	return ""

func get_updates_folder_path() -> String:
	if not _current_download_path.is_empty():
		return ProjectSettings.globalize_path(_current_download_path.get_base_dir())
	if OS.has_feature("android"):
		var dl_dir: String = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		if not dl_dir.is_empty():
			return dl_dir
	return ProjectSettings.globalize_path(UPDATES_DIR)

func get_extracted_file_path(_relative_path: String) -> String:
	return ""

func _choose_download_target_path(file_name: String) -> String:
	if OS.has_feature("android") and file_name.to_lower().ends_with(".apk"):
		var dl_dir: String = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		if not dl_dir.is_empty():
			var mk_err: Error = DirAccess.make_dir_recursive_absolute(dl_dir)
			if mk_err == OK or mk_err == ERR_ALREADY_EXISTS:
				var probe_path: String = dl_dir.path_join(".zayntown_write_test")
				var probe := FileAccess.open(probe_path, FileAccess.WRITE)
				if probe != null:
					probe.close()
					DirAccess.remove_absolute(probe_path)
					return dl_dir.path_join(file_name)
	var abs_updates: String = ProjectSettings.globalize_path(UPDATES_DIR)
	DirAccess.make_dir_recursive_absolute(abs_updates)
	return UPDATES_DIR.path_join(file_name)

func _pick_platform_asset(assets: Array) -> Dictionary:
	var want_apk: bool = OS.has_feature("android")
	var want_win: bool = OS.has_feature("windows")
	var want_linux: bool = OS.has_feature("linux") and not OS.has_feature("android")

	var apk_asset: Dictionary = {}
	var win_asset: Dictionary = {}
	var linux_asset: Dictionary = {}

	for item in assets:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = item as Dictionary
		var aname: String = str(asset.get("name", "")).to_lower()
		if aname.ends_with(".apk"):
			apk_asset = asset
		elif aname.contains("windows") and aname.ends_with(".zip"):
			win_asset = asset
		elif aname.contains("linux") and aname.ends_with(".zip"):
			linux_asset = asset

	if want_apk and not apk_asset.is_empty():
		return apk_asset
	if want_win and not win_asset.is_empty():
		return win_asset
	if want_linux and not linux_asset.is_empty():
		return linux_asset
	if not apk_asset.is_empty():
		return apk_asset
	if not win_asset.is_empty():
		return win_asset
	if not linux_asset.is_empty():
		return linux_asset
	return {}

func check_for_updates(silent: bool = false) -> void:
	if is_busy():
		return
	_silent_check = silent
	_mode = RequestMode.CHECK_RELEASE
	_http.download_file = ""

	var headers := PackedStringArray([
		"User-Agent: " + USER_AGENT,
		"Accept: application/vnd.github+json"
	])

	check_started.emit()
	status_changed.emit("Mengecek rilis terbaru di GitHub...")

	var err: Error = _http.request(get_release_api_url(), headers, HTTPClient.METHOD_GET)
	if err != OK:
		_mode = RequestMode.NONE
		var msg: String = "Gagal memulai pengecekan update (kode: %d)." % err
		status_changed.emit(msg)
		if not _silent_check:
			check_failed.emit(msg)

func download_latest_commit() -> void:
	if is_busy():
		return
	var download_url: String = str(_last_release_info.get("download_url", ""))
	var asset_name: String = str(_last_release_info.get("asset_name", "ZaynTown-release.apk"))
	if download_url.is_empty():
		var err_msg: String = "Link unduhan tidak ditemukan. Coba tekan 'Cek Ulang'."
		status_changed.emit(err_msg)
		download_failed.emit(err_msg)
		return

	_current_download_path = _choose_download_target_path(asset_name)
	_last_reported_bytes = -1
	_mode = RequestMode.DOWNLOAD_ASSET
	_http.download_file = _current_download_path

	var headers := PackedStringArray([
		"User-Agent: " + USER_AGENT,
		"Accept: application/octet-stream"
	])

	download_started.emit()
	status_changed.emit("Mengunduh %s..." % asset_name)

	var err: Error = _http.request(download_url, headers, HTTPClient.METHOD_GET)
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

	if finished_mode == RequestMode.CHECK_RELEASE:
		_handle_check_response(result, response_code, body)
	elif finished_mode == RequestMode.DOWNLOAD_ASSET:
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
			http_msg = "Belum ada rilis terbaru di GitHub (HTTP 404)."
		status_changed.emit(http_msg)
		if not _silent_check:
			check_failed.emit(http_msg)
		return

	var json_text: String = body.get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(json_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		var parse_msg: String = "Respons GitHub Releases tidak valid."
		status_changed.emit(parse_msg)
		if not _silent_check:
			check_failed.emit(parse_msg)
		return

	var payload: Dictionary = parsed as Dictionary
	var tag_name: String = str(payload.get("tag_name", "latest"))
	var release_name: String = str(payload.get("name", tag_name))
	var published_at: String = str(payload.get("published_at", ""))
	var html_url: String = str(payload.get("html_url", get_releases_web_url()))
	var assets: Array = []
	if typeof(payload.get("assets", null)) == TYPE_ARRAY:
		assets = payload.get("assets") as Array

	var chosen: Dictionary = _pick_platform_asset(assets)
	if chosen.is_empty():
		var no_asset_msg: String = "Rilis ditemukan (%s), tetapi belum ada file APK/installer siap unduh." % release_name
		status_changed.emit(no_asset_msg)
		if not _silent_check:
			check_failed.emit(no_asset_msg)
		return

	var asset_name: String = str(chosen.get("name", "ZaynTown-release.apk"))
	var asset_url: String = str(chosen.get("browser_download_url", ""))
	var asset_size: int = int(chosen.get("size", 0))
	var asset_updated: String = str(chosen.get("updated_at", published_at))

	var release_id: String = "%s|%s|%s|%d" % [tag_name, asset_name, asset_updated, asset_size]
	var local_id: String = get_local_release_id()
	var local_name: String = get_local_release_name()
	var has_update: bool = local_id.is_empty() or (local_id != release_id)

	_last_release_info = {
		"release_id": release_id,
		"local_id": local_id,
		"local_name": local_name,
		"tag_name": tag_name,
		"name": release_name,
		"asset_name": asset_name,
		"asset_size": asset_size,
		"asset_updated": asset_updated,
		"download_url": asset_url,
		"html_url": html_url,
		"is_apk": asset_name.to_lower().ends_with(".apk"),
		"has_update": has_update
	}

	if has_update:
		status_changed.emit("Update baru tersedia: %s" % asset_name)
	else:
		status_changed.emit("Sudah versi terbaru (%s)." % release_name)

	check_completed.emit(has_update, _last_release_info)

func _handle_download_response(result: int, response_code: int) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		var msg: String = "Unduhan gagal (result: %d, HTTP: %d)." % [result, response_code]
		status_changed.emit(msg)
		download_failed.emit(msg)
		return

	if not FileAccess.file_exists(_current_download_path):
		var missing_msg: String = "File hasil unduhan tidak ditemukan."
		status_changed.emit(missing_msg)
		download_failed.emit(missing_msg)
		return

	_save_local_state(_last_release_info)
	_last_release_info["local_id"] = str(_last_release_info.get("release_id", ""))
	_last_release_info["local_name"] = str(_last_release_info.get("name", ""))
	_last_release_info["has_update"] = false

	var asset_name: String = str(_last_release_info.get("asset_name", "update"))
	status_changed.emit("Unduhan selesai: %s" % asset_name)
	download_completed.emit(_current_download_path, _current_download_path.get_base_dir(), _last_release_info)

func _save_local_state(info: Dictionary) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("update", "release_id", str(info.get("release_id", "")))
	cfg.set_value("update", "release_name", str(info.get("name", "")))
	cfg.set_value("update", "asset_name", str(info.get("asset_name", "")))
	cfg.set_value("update", "updated_at", Time.get_datetime_string_from_system(true))
	cfg.set_value("update", "file_path", _current_download_path)
	cfg.save(STATE_FILE)

func can_apply_to_project() -> bool:
	return false

func apply_to_project() -> int:
	return -1

func open_downloaded_file() -> void:
	if _current_download_path.is_empty():
		return
	var abs_path: String = ProjectSettings.globalize_path(_current_download_path)
	OS.shell_open(abs_path)

func open_browser_download() -> void:
	var url: String = get_last_download_url()
	if url.begins_with("https://") or url.begins_with("http://"):
		OS.shell_open(url)

func open_updates_folder() -> void:
	var abs_path: String = get_updates_folder_path()
	DirAccess.make_dir_recursive_absolute(abs_path)
	OS.shell_open(abs_path)

func open_github_commit_url() -> void:
	var url: String = str(_last_release_info.get("html_url", get_releases_web_url()))
	if url.begins_with("https://") or url.begins_with("http://"):
		OS.shell_open(url)
