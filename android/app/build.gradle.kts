
import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

// Load signing properties from android/key.properties
val keystorePropertiesFile = rootProject.file("key.properties")

val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        keystorePropertiesFile.inputStream().use { load(it) }
    }
}

val requiredSigningProperties = listOf(
    "keyAlias",
    "keyPassword",
    "storeFile",
    "storePassword"
)

val missingSigningProperties = requiredSigningProperties.filter {
    keystoreProperties.getProperty(it).isNullOrBlank()
}

// Resolve keystore path relative to android directory
val storeFilePath = keystoreProperties.getProperty("storeFile")

val releaseKeystoreFile = storeFilePath?.let {
    rootProject.file(it)
}

val releaseSigningConfigured =
    missingSigningProperties.isEmpty() &&
    releaseKeystoreFile != null &&
    releaseKeystoreFile.isFile

// Check whether a release build was requested
val releaseTaskRequested = gradle.startParameter.taskNames.any {
    it.substringAfterLast(":").contains("release", ignoreCase = true)
}

// Stop build if signing configuration is invalid
if (releaseTaskRequested && !releaseSigningConfigured) {

    val missing = missingSigningProperties.joinToString()

    val missingFile = if (
        missingSigningProperties.isEmpty() &&
        releaseKeystoreFile?.isFile != true
    ) {
        " Keystore file does not exist: ${releaseKeystoreFile?.absolutePath}"
    } else {
        ""
    }

    throw GradleException(
        "Release signing configuration is invalid. " +
            "Check android/key.properties. " +
            "Missing properties: $missing.$missingFile"
    )
}

android {

    namespace = "com.example.mydoctor"

    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // Release signing configuration
    if (releaseSigningConfigured) {
        signingConfigs {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storePassword = keystoreProperties.getProperty("storePassword")
                storeFile = releaseKeystoreFile
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    defaultConfig {
        applicationId = "com.example.mydoctor"

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            if (releaseSigningConfigured) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11
    }
}

flutter {
    source = "../.."
}
