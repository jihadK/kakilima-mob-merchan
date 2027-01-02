plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "id.kakilima.merchant"
    // flutter_local_notifications & permission_handler butuh compileSdk 37.
    compileSdk = maxOf(37, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications (kanal kl_lokasi) butuh desugaring java.time.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "id.kakilima.merchant"
        // Geofence + layanan latar lokasi (PLAN-02 §0.4) butuh API 24+.
        minSdk = maxOf(24, flutter.minSdkVersion)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = "KAKI LIMA Pedagang"
    }

    // dev & prod dapat terpasang berdampingan di satu HP.
    // Jalankan: flutter run --flavor dev / flutter build apk --flavor prod
    // Alamat API tetap lewat --dart-define=API_BASE_URL (lihat README).
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            manifestPlaceholders["appLabel"] = "KAKI LIMA Pedagang (Dev)"
        }
        create("prod") {
            dimension = "env"
            manifestPlaceholders["appLabel"] = "KAKI LIMA Pedagang"
        }
    }

    buildTypes {
        release {
            // TODO(rilis): ganti dengan signing config dari key.properties (tidak di-commit).
            // Sementara memakai kunci debug agar `flutter run --release` bisa jalan.
            signingConfig = signingConfigs.getByName("debug")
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
