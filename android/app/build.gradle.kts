import java.io.File
import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Create a Properties instance
val keystoreProperties = Properties()

// Load properties from the keystore file if it exists
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { inputStream ->
        keystoreProperties.load(inputStream)
    }
}

android {
    namespace = "com.magdata.fanApp.cuencajrs"
    compileSdk = 36
    ndkVersion = "27.0.12077973"

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        multiDexEnabled = true
        applicationId = "com.magdata.fanApp.cuencajrs"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = 90
        versionName = "1.8.9"
        // Ship only the ABIs you need (Play will deliver per-ABI automatically for AAB)
        ndk {
            // For release, these two are usually enough
            abiFilters.clear()
            abiFilters += listOf("armeabi-v7a", "arm64-v8a")
        }
    }

    packaging {
        // DO NOT touch libflutter.so under resources; JNI libs are handled below.
        resources {
            // If you had broad excludes, keep them conservative and never exclude **/*.so
            // excludes += listOf("META-INF/LICENSE*", "META-INF/AL2.0", "META-INF/LGPL2.1")
        }
        jniLibs {
            // Default is fine; don’t exclude libflutter.so
            // useLegacyPackaging = false // default; usually leave as-is
        }
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { File(it.toString()) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
        }
    }

    flavorDimensions += "club"
    productFlavors {
        create("cuencajrs") {
            dimension = "club"
            // ⚠️ NO cambies applicationId aquí: se mantiene el de defaultConfig
            // Nombre visible (sobre-escribe el label flavorizado)
            resValue("string", "app_name", "Cuenca Jrs")
        }
        create("sdquito") {
            dimension = "club"
            // ✔ package nuevo para el segundo club
            applicationId = "com.magdata.fanApp"
            versionCode = 94
            versionName = "1.9.3"
            resValue("string", "app_name", "Leones FC")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}