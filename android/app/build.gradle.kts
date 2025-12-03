plugins { 
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("com.google.gms.google-services") // Comentado por problemas de versión/plugin
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.jlzt_revealed_new"

    // Compile SDK necesario para los plugins recientes
    compileSdk = 36 // flutter.compileSdkVersion
    // ndkVersion = flutter.ndkVersion // Comentar si no se usa

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "11" // JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.jlzt_revealed"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
    // Otras dependencias Flutter las agregas aquí
}


apply(plugin = "com.google.gms.google-services")
