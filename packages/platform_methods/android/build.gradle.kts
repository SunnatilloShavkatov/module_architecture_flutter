plugins {
    id("com.android.library")
}

group = "uz.plugin.platform_methods"
version = "1.0-SNAPSHOT"

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
    }
}

android {
    namespace = "uz.plugin.platform_methods"
    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    defaultConfig {
        minSdk = 26
        consumerProguardFiles("consumer-rules.pro")
    }

    testOptions {
        unitTests.all { it.useJUnitPlatform() }
    }
}

dependencies {
    implementation("com.google.android.play:review:2.0.2")

    testImplementation("org.jetbrains.kotlin:kotlin-test")
}
