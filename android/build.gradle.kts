plugins {
    id("com.android.application")
    kotlin("android")
}

val gdxVersion: String by project
val natives by configurations.creating

android {
    namespace = "com.zayntown.game"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.zayntown.game"
        minSdk = 24
        targetSdk = 34
        versionCode = System.getenv("APP_VERSION_CODE")?.toIntOrNull() ?: 200
        versionName = System.getenv("APP_VERSION_NAME") ?: "2.0.0"
    }

    val releaseKeystorePath = System.getenv("ANDROID_RELEASE_KEYSTORE_PATH")
    val releaseKeystorePass = System.getenv("ANDROID_RELEASE_KEYSTORE_PASSWORD")
    val releaseKeystoreAlias = System.getenv("ANDROID_RELEASE_KEYSTORE_USER")
    val hasReleaseKeystore = !releaseKeystorePath.isNullOrBlank() &&
        !releaseKeystorePass.isNullOrBlank() &&
        !releaseKeystoreAlias.isNullOrBlank() &&
        file(releaseKeystorePath).exists()

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = file(releaseKeystorePath!!)
                storePassword = releaseKeystorePass
                keyAlias = releaseKeystoreAlias
                keyPassword = releaseKeystorePass
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
        debug {
            isMinifyEnabled = false
        }
    }

    sourceSets {
        getByName("main") {
            assets.srcDirs("assets")
            jniLibs.srcDirs("libs")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    implementation(project(":core"))
    implementation("com.badlogicgames.gdx:gdx-backend-android:$gdxVersion")
    implementation("com.badlogicgames.gdx:gdx-freetype:$gdxVersion")

    natives("com.badlogicgames.gdx:gdx-platform:$gdxVersion:natives-armeabi-v7a")
    natives("com.badlogicgames.gdx:gdx-platform:$gdxVersion:natives-arm64-v8a")
    natives("com.badlogicgames.gdx:gdx-platform:$gdxVersion:natives-x86")
    natives("com.badlogicgames.gdx:gdx-platform:$gdxVersion:natives-x86_64")

    natives("com.badlogicgames.gdx:gdx-freetype-platform:$gdxVersion:natives-armeabi-v7a")
    natives("com.badlogicgames.gdx:gdx-freetype-platform:$gdxVersion:natives-arm64-v8a")
    natives("com.badlogicgames.gdx:gdx-freetype-platform:$gdxVersion:natives-x86")
    natives("com.badlogicgames.gdx:gdx-freetype-platform:$gdxVersion:natives-x86_64")
}

val copyAndroidNatives by tasks.registering {
    doLast {
        val abis = listOf("armeabi-v7a", "arm64-v8a", "x86", "x86_64")
        abis.forEach { file("libs/$it").mkdirs() }
        natives.files.forEach { jar ->
            val abi = abis.firstOrNull { jar.name.endsWith("natives-$it.jar") } ?: return@forEach
            copy {
                from(zipTree(jar))
                into(file("libs/$abi"))
                include("*.so")
            }
        }
    }
}

tasks.named("preBuild") {
    dependsOn(copyAndroidNatives)
}
