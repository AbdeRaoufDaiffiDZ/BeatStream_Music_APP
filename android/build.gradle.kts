allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory
    .dir("../../build")
    .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
   afterEvaluate {
        if (plugins.hasPlugin("com.android.application") || 
            plugins.hasPlugin("com.android.library")) {
            
            configure<com.android.build.gradle.BaseExtension> {
                // Change from 35 to 36
                compileSdkVersion(36) 
                buildToolsVersion("36.0.0")

                defaultConfig {
                    // It is often safer to set a numeric target as well
                    targetSdkVersion(36)
                }
                
                if (namespace == null) {
                    namespace = project.group.toString()
                }
            }
        }
    }
    // Ensure the subproject evaluation happens in the right order
    evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}