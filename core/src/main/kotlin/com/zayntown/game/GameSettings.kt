package com.zayntown.game

import com.badlogic.gdx.Gdx
import com.badlogic.gdx.Preferences

enum class DayCycleMode(val label: String) {
    AUTO("Otomatis"),
    ALWAYS_DAY("Selalu Siang"),
    ALWAYS_NIGHT("Selalu Malam")
}

enum class TrafficDensity(val label: String, val multiplier: Float) {
    LOW("Rendah", 0.5f),
    MEDIUM("Sedang", 1.0f),
    HIGH("Ramai", 1.6f)
}

enum class UiScaleMode(val label: String, val factor: Float) {
    SMALL("Kecil", 0.88f),
    NORMAL("Normal", 1.0f),
    LARGE("Besar", 1.15f)
}

enum class DifficultyMode(val label: String, val startCoins: Int, val upkeepMult: Float) {
    SANDBOX("Sandbox Gratis", 99999, 0f),
    NORMAL("Ekonomi Normal", 5000, 1.0f),
    HARD("Ekonomi Sulit", 2200, 1.35f)
}

class GameSettings {
    private val prefs: Preferences = Gdx.app.getPreferences("ZaynTownSettings")

    // Graphics
    var dayCycleMode: DayCycleMode = DayCycleMode.AUTO
    var showGrid: Boolean = false
    var batterySaver: Boolean = false
    var trafficDensity: TrafficDensity = TrafficDensity.MEDIUM

    // Interface
    var darkMode: Boolean = false
    var showMinimap: Boolean = true
    var showRciGraph: Boolean = true
    var showFps: Boolean = false
    var uiScale: UiScaleMode = UiScaleMode.NORMAL

    // Gameplay
    var difficulty: DifficultyMode = DifficultyMode.SANDBOX
    var autoDisasters: Boolean = true
    var autoSave: Boolean = true

    init {
        load()
    }

    fun load() {
        dayCycleMode = runCatching { DayCycleMode.valueOf(prefs.getString("dayCycleMode", DayCycleMode.AUTO.name)) }.getOrDefault(DayCycleMode.AUTO)
        showGrid = prefs.getBoolean("showGrid", false)
        batterySaver = prefs.getBoolean("batterySaver", false)
        trafficDensity = runCatching { TrafficDensity.valueOf(prefs.getString("trafficDensity", TrafficDensity.MEDIUM.name)) }.getOrDefault(TrafficDensity.MEDIUM)

        darkMode = prefs.getBoolean("darkMode", false)
        showMinimap = prefs.getBoolean("showMinimap", true)
        showRciGraph = prefs.getBoolean("showRciGraph", true)
        showFps = prefs.getBoolean("showFps", false)
        uiScale = runCatching { UiScaleMode.valueOf(prefs.getString("uiScale", UiScaleMode.NORMAL.name)) }.getOrDefault(UiScaleMode.NORMAL)

        difficulty = runCatching { DifficultyMode.valueOf(prefs.getString("difficulty", DifficultyMode.SANDBOX.name)) }.getOrDefault(DifficultyMode.SANDBOX)
        autoDisasters = prefs.getBoolean("autoDisasters", true)
        autoSave = prefs.getBoolean("autoSave", true)
    }

    fun save() {
        prefs.putString("dayCycleMode", dayCycleMode.name)
        prefs.putBoolean("showGrid", showGrid)
        prefs.putBoolean("batterySaver", batterySaver)
        prefs.putString("trafficDensity", trafficDensity.name)

        prefs.putBoolean("darkMode", darkMode)
        prefs.putBoolean("showMinimap", showMinimap)
        prefs.putBoolean("showRciGraph", showRciGraph)
        prefs.putBoolean("showFps", showFps)
        prefs.putString("uiScale", uiScale.name)

        prefs.putString("difficulty", difficulty.name)
        prefs.putBoolean("autoDisasters", autoDisasters)
        prefs.putBoolean("autoSave", autoSave)
        prefs.flush()
    }
}
