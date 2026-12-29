import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Sign release builds only. Never fall back to the Android debug identity.
val signingFile = rootProject.file("key.properties")
val signing = Properties().apply {
    if (signingFile.isFile) signingFile.inputStream().use { load(it) }
    System.getenv("VAULTRA_STORE_FILE")?.let { setProperty("storeFile", it) }
    System.getenv("VAULTRA_STORE_PASSWORD")?.let {
        setProperty("storePassword", it)
        setProperty("keyPassword", it)
        setProperty("keyAlias", "vaultra")
    }
}
val hasSigning = listOf("storeFile", "storePassword", "keyPassword", "keyAlias")
    .all { !signing.getProperty(it).isNullOrBlank() }
gradle.taskGraph.whenReady {
    if (allTasks.any { it.project == project && it.name in listOf("assembleRelease", "packageRelease", "bundleRelease", "signReleaseBundle", "assembleReleaseBundle") }) {
        check(hasSigning && !signing.getProperty("keyAlias").equals("androiddebugkey", true)) {
            "Release signing is required. Use tool/signing.ps1 -Action Android or local android/key.properties."
        }
    }
}

android {
    namespace = "cn.szystudio.vaultra"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "cn.szystudio.vaultra"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    if (hasSigning) {
        signingConfigs.create("distribution") {
            storeFile = rootProject.file(signing.getProperty("storeFile"))
            storePassword = signing.getProperty("storePassword")
            keyAlias = signing.getProperty("keyAlias")
            keyPassword = signing.getProperty("keyPassword")
        }
    }
    buildTypes {
        release {
            if (hasSigning) signingConfig = signingConfigs.getByName("distribution")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

