package com.zayntown.game

import android.os.Bundle
import android.widget.Toast
import com.badlogic.gdx.backends.android.AndroidApplication
import com.badlogic.gdx.backends.android.AndroidApplicationConfiguration

class AndroidLauncher : AndroidApplication(), PlatformBridge {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val config = AndroidApplicationConfiguration().apply {
            useAccelerometer = false
            useCompass = false
            useImmersiveMode = true
            numSamples = 0 // Crisp pixel art without MSAA blur
        }
        initialize(ZaynTownGame(this), config)
    }

    override fun checkForUpdates() {
        GitHubUpdater.check(this, getAppVersion())
    }

    override fun showToast(message: String) {
        runOnUiThread {
            Toast.makeText(this, message, Toast.LENGTH_SHORT).show()
        }
    }

    override fun getAppVersion(): String {
        return try {
            packageManager.getPackageInfo(packageName, 0).versionName ?: "2.0.0-theotown"
        } catch (_: Exception) {
            "2.0.0-theotown"
        }
    }
}
