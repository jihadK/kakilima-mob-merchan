plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "id.kakilima.merchant"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "id.kakilima.merchant"
        minSdk = flutter.minSdkVersion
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
