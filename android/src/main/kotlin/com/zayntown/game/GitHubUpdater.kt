package com.zayntown.game

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.net.Uri
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import kotlin.concurrent.thread

object GitHubUpdater {
    private const val REPO_API = "https://api.github.com/repos/nurzenzayn-bot/Zayn-Town/releases/latest"

    fun check(activity: Activity, currentVersion: String) {
        thread {
            try {
                val conn = URL(REPO_API).openConnection() as HttpURLConnection
                conn.requestMethod = "GET"
                conn.setRequestProperty("Accept", "application/vnd.github+json")
                conn.setRequestProperty("User-Agent", "ZaynTown-libGDX-Updater/2.0")
                conn.connectTimeout = 8000
                conn.readTimeout = 8000

                if (conn.responseCode != 200) {
                    showDialog(activity, "Cek Update", "Belum ada rilis baru di GitHub (v$currentVersion).", null)
                    return@thread
                }

                val body = conn.inputStream.bufferedReader().readText()
                val json = JSONObject(body)
                val latestTag = json.optString("tag_name", currentVersion).removePrefix("v")
                val htmlUrl = json.optString("html_url", "https://github.com/nurzenzayn-bot/Zayn-Town/releases")
                var apkUrl: String? = null
                val assets = json.optJSONArray("assets")
                if (assets != null) {
                    for (i in 0 until assets.length()) {
                        val a = assets.getJSONObject(i)
                        val url = a.optString("browser_download_url", "")
                        if (url.endsWith(".apk")) {
                            apkUrl = url
                            break
                        }
                    }
                }

                val downloadTarget = apkUrl ?: htmlUrl
                if (latestTag != currentVersion) {
                    showDialog(
                        activity,
                        "Update Tersedia (v$latestTag)",
                        "Versi baru Zayn Town tersedia! Versi saat ini: v$currentVersion.",
                        downloadTarget
                    )
                } else {
                    showDialog(activity, "Sudah Terbaru", "Zayn Town v$currentVersion sudah versi paling baru.", null)
                }
            } catch (e: Exception) {
                showDialog(activity, "Gagal Cek Update", "Periksa koneksi internet kamu (${e.message}).", null)
            }
        }
    }

    private fun showDialog(activity: Activity, title: String, msg: String, downloadUrl: String?) {
        activity.runOnUiThread {
            val b = AlertDialog.Builder(activity)
                .setTitle(title)
                .setMessage(msg)
                .setNegativeButton("Tutup", null)
            if (downloadUrl != null) {
                b.setPositiveButton("Unduh APK") { _, _ ->
                    activity.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(downloadUrl)))
                }
            }
            b.show()
        }
    }
}
