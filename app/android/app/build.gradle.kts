plugins {
    id("com.android.application")
    // Flutter 3.35 의 Gradle 플러그인은 Kotlin 을 스스로 붙이지 않아 직접 적어요(gradle.properties 의 builtInKotlin=false).
    // 없으면 아래 kotlin { } 블록을 찾지 못해 빌드가 멈춰요. (3.50 처럼 Kotlin 을 붙여 주는 버전에서도 같은 플러그인이라 문제없어요)
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.goldmagnet.jeju_hanbakwi"
    compileSdk = flutter.compileSdkVersion
    // 플러그인(app_links · shared_preferences · url_launcher)이 NDK 28.2 를 요구해서 가장 높은 버전으로 맞춰요(아래 버전과 호환).
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.goldmagnet.jeju_hanbakwi"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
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
