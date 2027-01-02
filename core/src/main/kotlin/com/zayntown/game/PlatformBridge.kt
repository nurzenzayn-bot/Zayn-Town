package com.zayntown.game

interface PlatformBridge {
    fun checkForUpdates()
    fun showToast(message: String)
    fun getAppVersion(): String
}
