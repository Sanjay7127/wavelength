allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

subprojects {
    afterEvaluate {
        if (project.hasProperty("android")) {
            // Some older plugins (e.g. on_audio_query_android) predate AGP's
            // mandatory `namespace` property and only declare a manifest
            // `package` attribute, which newer AGP versions no longer read.
            // Backfill it from the plugin's own package name if missing.
            val androidExt = project.extensions.findByName("android")
            if (androidExt is com.android.build.gradle.LibraryExtension &&
                androidExt.namespace == null
            ) {
                androidExt.namespace = "com.lucasjosino.on_audio_query"
            }

            project.extensions.configure<com.android.build.gradle.BaseExtension>("android") {
                // Some older plugins default to a lower compileSdk than
                // their own transitive AndroidX dependencies now require;
                // align every subproject with the app's compileSdk.
                compileSdkVersion(37)

                compileOptions {
                    isCoreLibraryDesugaringEnabled = true
                    sourceCompatibility = JavaVersion.VERSION_17
                    targetCompatibility = JavaVersion.VERSION_17
                }

                // Some transitive plugin subprojects (e.g. audio_service)
                // require multidex when core library desugaring is enabled.
                defaultConfig {
                    multiDexEnabled = true
                }
            }

            // Add desugaring dependency to all Android subprojects
            project.dependencies.add("coreLibraryDesugaring", "com.android.tools:desugar_jdk_libs:2.1.5")
        }

        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            compilerOptions {
                jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
            }
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
