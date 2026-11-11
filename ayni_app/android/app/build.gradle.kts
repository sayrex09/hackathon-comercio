import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firma de publicación: el keystore y sus contraseñas viven FUERA del repo.
// Ruta por defecto ~/.config/ayni/release/key.properties; se puede cambiar con
// AYNI_KEY_PROPERTIES. Ver docs/ayni-2.0/firma-release.md.
val rutaKeyProperties = System.getenv("AYNI_KEY_PROPERTIES")
    ?: "${System.getProperty("user.home")}/.config/ayni/release/key.properties"
val archivoKeyProperties = file(rutaKeyProperties)
val keyProperties = Properties().apply {
    if (archivoKeyProperties.exists()) {
        FileInputStream(archivoKeyProperties).use { load(it) }
    }
}
// Solo para pruebas locales sin el keystore: AYNI_FIRMA_DEBUG=1 firma el
// release con la clave de debug. Nunca para distribuir.
val permitirFirmaDebug = System.getenv("AYNI_FIRMA_DEBUG") == "1"

android {
    namespace = "pe.ayni.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "pe.ayni.app"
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

    signingConfigs {
        if (archivoKeyProperties.exists()) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = when {
                archivoKeyProperties.exists() -> signingConfigs.getByName("release")
                permitirFirmaDebug -> signingConfigs.getByName("debug")
                else -> null
            }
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
    // Reconocimiento facial dentro del teléfono (RostroCanal.kt). ML Kit con
    // el modelo incluido en el APK (sin Google Play ni red) y LiteRT 1.4
    // (API Interpreter) para el vector de 128 números.
    implementation("com.google.mlkit:face-detection:16.1.7")
    implementation("com.google.ai.edge.litert:litert:1.4.2")
    implementation("androidx.exifinterface:exifinterface:1.4.2")
    // Código QR de «Contacto de confianza» (MensajesCanal.kt), con el modelo
    // incluido en el APK: lee sin red ni Google Play.
    implementation("com.google.mlkit:barcode-scanning:17.3.0")
}

// Falla de forma explícita en vez de producir un release sin firma de publicación.
gradle.taskGraph.whenReady {
    val construyeRelease = allTasks.any {
        it.project == project && it.name.matches(Regex("(assemble|bundle|package)Release"))
    }
    if (construyeRelease && !archivoKeyProperties.exists() && !permitirFirmaDebug) {
        throw GradleException(
            "Falta $rutaKeyProperties: no se puede firmar el release de pe.ayni.app. " +
                "Ver docs/ayni-2.0/firma-release.md (o AYNI_FIRMA_DEBUG=1 solo para pruebas locales).",
        )
    }
}
