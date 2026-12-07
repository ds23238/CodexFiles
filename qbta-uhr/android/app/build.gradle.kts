import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release-Signatur aus android/key.properties (nicht im Repository).
val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

android {
    namespace = "de.qbta.qbta_uhr"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "de.qbta.uhr"
        // docs/PLAN.md, Abschnitt 2: Android 8.0+
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Gebündelte Klänge werden direkt per AssetFileDescriptor abgespielt und
    // dürfen deshalb nicht komprimiert sein.
    androidResources {
        noCompress += listOf("wav")
    }

    // Native Bibliotheken komprimiert im APK ablegen: halbiert die
    // Downloadgröße (Budget < 20 MB, docs/PLAN.md Abschnitt 15).
    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }

    // Keine von Google verschlüsselten Abhängigkeits-Metadaten im APK
    // (reproduzierbare Builds für F-Droid).
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    signingConfigs {
        if (keystoreProperties.isNotEmpty()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystoreProperties.isNotEmpty()) {
                signingConfigs.getByName("release")
            } else {
                // Lokale Builds ohne Schlüssel: Debug-Signatur.
                signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.17.0")
}

flutter {
    source = "../.."
}
